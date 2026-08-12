import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:paga_aqui/data/models/location/user_location.dart';
import 'package:paga_aqui/data/models/route/route.dart';
import 'package:paga_aqui/data/repositories/location/location_repository.dart';
import 'package:paga_aqui/data/repositories/routing/routing_repository.dart';
import 'package:paga_aqui/features/routing/bloc/routing_bloc.dart';

const _destination = LatLng(23.2, -82.3);
const _otherDestination = LatLng(23.3, -82.2);
const _origin = UserLocation(lat: 23.1, lng: -82.4, accuracy: 5);

RoutePlan _route(LatLng destination) => RoutePlan(
  origin: const LatLng(23.1, -82.4),
  destination: destination,
  geometry: [const LatLng(23.1, -82.4), destination],
  distanceMeters: 1200,
  durationSeconds: 300,
);

class _FakeLocationRepository implements LocationRepository {
  _FakeLocationRepository({
    this.serviceEnabled = true,
    this.checkStatus = LocationPermissionStatus.granted,
    this.requestStatus = LocationPermissionStatus.granted,
  });

  bool serviceEnabled;
  LocationPermissionStatus checkStatus;
  LocationPermissionStatus requestStatus;
  int currentPositionCalls = 0;
  int permissionRequests = 0;

  @override
  Future<bool> isLocationServiceEnabled() async => serviceEnabled;

  @override
  Future<LocationPermissionStatus> checkPermission() async => checkStatus;

  @override
  Future<LocationPermissionStatus> requestPermission() async {
    permissionRequests++;
    return requestStatus;
  }

  @override
  Future<UserLocation> currentPosition() async {
    currentPositionCalls++;
    return _origin;
  }

  @override
  Stream<UserLocation> positionStream() => const Stream.empty();

  @override
  Future<bool> openAppSettings() async => true;

  @override
  Future<bool> openLocationSettings() async => true;
}

class _FakeRoutingRepository implements RoutingRepository {
  _FakeRoutingRepository({List<Object>? responses})
    : responses = responses ?? <Object>[];

  final List<Object> responses;
  int calls = 0;
  final List<LatLng> destinations = [];

  @override
  Future<RoutePlan> getRoute({
    required UserLocation origin,
    required LatLng destination,
  }) async {
    calls++;
    destinations.add(destination);
    if (responses.isEmpty) return _route(destination);
    final response = responses.removeAt(0);
    if (response is Exception) throw response;
    return response as RoutePlan;
  }
}

class _DelayedRoutingRepository implements RoutingRepository {
  final List<Completer<RoutePlan>> pending = [];
  final List<LatLng> destinations = [];

  @override
  Future<RoutePlan> getRoute({
    required UserLocation origin,
    required LatLng destination,
  }) {
    destinations.add(destination);
    final completer = Completer<RoutePlan>();
    pending.add(completer);
    return completer.future;
  }
}

void main() {
  test('success requests one fix and stores the provider route', () async {
    final location = _FakeLocationRepository();
    final routing = _FakeRoutingRepository();
    final bloc = RoutingBloc(
      locationRepository: location,
      routingRepository: routing,
    );
    addTearDown(bloc.close);

    bloc.add(const RoutingEvent.routeRequested(destination: _destination));
    await bloc.stream.firstWhere((state) => state.route.isData);

    expect(bloc.state.route.data, _route(_destination));
    expect(location.currentPositionCalls, 1);
    expect(routing.calls, 1);
  });

  test('services disabled never requests permission or a route', () async {
    final location = _FakeLocationRepository(serviceEnabled: false);
    final routing = _FakeRoutingRepository();
    final bloc = RoutingBloc(
      locationRepository: location,
      routingRepository: routing,
    );
    addTearDown(bloc.close);

    bloc.add(const RoutingEvent.routeRequested(destination: _destination));
    await bloc.stream.firstWhere(
      (state) => state.prompt == RoutingPrompt.servicesDisabled,
    );

    expect(location.permissionRequests, 0);
    expect(location.currentPositionCalls, 0);
    expect(routing.calls, 0);
    expect(bloc.state.route.isInitial, isTrue);
  });

  test(
    'denied permission requires rationale and then surfaces denial',
    () async {
      final location = _FakeLocationRepository(
        checkStatus: LocationPermissionStatus.denied,
        requestStatus: LocationPermissionStatus.denied,
      );
      final routing = _FakeRoutingRepository();
      final bloc = RoutingBloc(
        locationRepository: location,
        routingRepository: routing,
      );
      addTearDown(bloc.close);

      bloc.add(const RoutingEvent.routeRequested(destination: _destination));
      await bloc.stream.firstWhere(
        (state) => state.prompt == RoutingPrompt.rationale,
      );
      expect(location.permissionRequests, 0);

      bloc.add(const RoutingEvent.rationaleAccepted());
      await bloc.stream.firstWhere(
        (state) => state.prompt == RoutingPrompt.denied,
      );

      expect(location.permissionRequests, 1);
      expect(routing.calls, 0);
      expect(bloc.state.route.isInitial, isTrue);
    },
  );

  test(
    'permanently denied permission signals settings and can be handled',
    () async {
      final location = _FakeLocationRepository(
        checkStatus: LocationPermissionStatus.permanentlyDenied,
      );
      final bloc = RoutingBloc(
        locationRepository: location,
        routingRepository: _FakeRoutingRepository(),
      );
      addTearDown(bloc.close);

      bloc.add(const RoutingEvent.routeRequested(destination: _destination));
      await bloc.stream.firstWhere(
        (state) => state.prompt == RoutingPrompt.permanentlyDenied,
      );
      bloc.add(const RoutingEvent.promptHandled());
      await bloc.stream.firstWhere(
        (state) => state.prompt == RoutingPrompt.none,
      );

      expect(bloc.state.prompt, RoutingPrompt.none);
      expect(bloc.state.route.isInitial, isTrue);
    },
  );

  test(
    'no route remains distinct from provider errors and retry succeeds',
    () async {
      final routing = _FakeRoutingRepository(
        responses: [const NoRouteException(), _route(_destination)],
      );
      final bloc = RoutingBloc(
        locationRepository: _FakeLocationRepository(),
        routingRepository: routing,
      );
      addTearDown(bloc.close);

      bloc.add(const RoutingEvent.routeRequested(destination: _destination));
      await bloc.stream.firstWhere((state) => state.route.isEmpty);
      expect(bloc.state.route.isError, isFalse);

      bloc.add(const RoutingEvent.retryPressed());
      await bloc.stream.firstWhere((state) => state.route.isData);
      expect(routing.calls, 2);
    },
  );

  test('network errors expose retryable error state', () async {
    final bloc = RoutingBloc(
      locationRepository: _FakeLocationRepository(),
      routingRepository: _FakeRoutingRepository(
        responses: [const RoutingException(RoutingErrorKind.network)],
      ),
    );
    addTearDown(bloc.close);

    bloc.add(const RoutingEvent.routeRequested(destination: _destination));
    await bloc.stream.firstWhere((state) => state.route.isError);

    expect(bloc.state.route.errorCode, RoutingErrorKind.network.name);
    expect(bloc.state.route.isData, isFalse);
  });

  test(
    'identical route requests do not duplicate work while loading',
    () async {
      final routing = _DelayedRoutingRepository();
      final bloc = RoutingBloc(
        locationRepository: _FakeLocationRepository(),
        routingRepository: routing,
      );
      addTearDown(bloc.close);

      bloc.add(const RoutingEvent.routeRequested(destination: _destination));
      await bloc.stream.firstWhere((state) => state.route.isLoading);
      await Future<void>.delayed(Duration.zero);
      bloc.add(const RoutingEvent.routeRequested(destination: _destination));
      await Future<void>.delayed(Duration.zero);

      expect(routing.destinations, [_destination]);
      expect(bloc.state.route.isLoading, isTrue);
      routing.pending.single.complete(_route(_destination));
      await bloc.stream.firstWhere((state) => state.route.isData);
    },
  );

  test(
    'late response for an older destination cannot overwrite the newer one',
    () async {
      final routing = _DelayedRoutingRepository();
      final bloc = RoutingBloc(
        locationRepository: _FakeLocationRepository(),
        routingRepository: routing,
      );
      addTearDown(bloc.close);

      bloc.add(const RoutingEvent.routeRequested(destination: _destination));
      await bloc.stream.firstWhere((state) => state.route.isLoading);
      await Future<void>.delayed(Duration.zero);
      bloc.add(
        const RoutingEvent.routeRequested(destination: _otherDestination),
      );
      await bloc.stream.firstWhere(
        (state) =>
            state.route.isLoading && state.destination == _otherDestination,
      );
      await Future<void>.delayed(Duration.zero);

      routing.pending[0].complete(_route(_destination));
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.route.isLoading, isTrue);
      expect(bloc.state.destination, _otherDestination);
      expect(bloc.state.route.dataOrNull, isNull);

      routing.pending[1].complete(_route(_otherDestination));
      await bloc.stream.firstWhere(
        (state) => state.route.dataOrNull?.destination == _otherDestination,
      );
      expect(bloc.state.route.data.destination, _otherDestination);
    },
  );
}
