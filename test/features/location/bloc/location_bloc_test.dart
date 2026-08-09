import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:paga_aqui/core/union_state/union_state.dart';
import 'package:paga_aqui/data/models/location/user_location.dart';
import 'package:paga_aqui/data/repositories/location/location_repository.dart';
import 'package:paga_aqui/features/location/bloc/location_bloc.dart';

class _FakeLocationRepository implements LocationRepository {
  _FakeLocationRepository({
    this.serviceEnabled = true,
    this.checkStatus = LocationPermissionStatus.granted,
    LocationPermissionStatus? requestStatus,
    UnionState<UserLocation>? position,
  })  : requestStatus = requestStatus ?? LocationPermissionStatus.granted,
        position = position ??
            const UnionState.data(
              UserLocation(lat: 23.1, lng: -82.4, accuracy: 5),
            );

  bool serviceEnabled;
  LocationPermissionStatus checkStatus;
  LocationPermissionStatus requestStatus;
  UnionState<UserLocation> position;

  int serviceChecks = 0;
  int permissionChecks = 0;
  int permissionRequests = 0;
  int positionReads = 0;
  int appSettingsOpens = 0;
  int locationSettingsOpens = 0;

  /// When set, [getCurrentPosition] waits until this completes.
  Completer<void>? blockPosition;

  @override
  Future<bool> isLocationServiceEnabled() async {
    serviceChecks++;
    return serviceEnabled;
  }

  @override
  Future<LocationPermissionStatus> checkPermission() async {
    permissionChecks++;
    return checkStatus;
  }

  @override
  Future<LocationPermissionStatus> requestPermission() async {
    permissionRequests++;
    return requestStatus;
  }

  @override
  Future<UnionState<UserLocation>> getCurrentPosition() async {
    positionReads++;
    final block = blockPosition;
    if (block != null) await block.future;
    return position;
  }

  @override
  Future<bool> openAppSettings() async {
    appSettingsOpens++;
    return true;
  }

  @override
  Future<bool> openLocationSettings() async {
    locationSettingsOpens++;
    return true;
  }
}

void main() {
  test('starts idle with no pending prompt', () {
    final bloc = LocationBloc(_FakeLocationRepository());
    expect(bloc.state.prompt, LocationPrompt.none);
    expect(bloc.state.locate.isInitial, isTrue);
    bloc.close();
  });

  test('services off signals servicesDisabled and never touches permission/GPS',
      () async {
    final repo = _FakeLocationRepository(serviceEnabled: false);
    final bloc = LocationBloc(repo);

    bloc.add(const LocationEvent.locateRequested());
    await expectLater(
      bloc.stream,
      emits(
        isA<LocationState>()
            .having((s) => s.prompt, 'prompt', LocationPrompt.servicesDisabled),
      ),
    );

    // Must NOT prompt for permission or read GPS when services are off.
    expect(repo.permissionChecks, 0);
    expect(repo.permissionRequests, 0);
    expect(repo.positionReads, 0);
    await bloc.close();
  });

  test('already-granted skips the rationale and never re-requests permission',
      () async {
    final repo = _FakeLocationRepository(
      checkStatus: LocationPermissionStatus.granted,
    );
    final bloc = LocationBloc(repo);

    bloc.add(const LocationEvent.locateRequested());
    await expectLater(
      bloc.stream,
      emitsInOrder([
        isA<LocationState>().having((s) => s.locate.isLoading, 'loading', true),
        isA<LocationState>().having((s) => s.locate.isData, 'data', true),
      ]),
    );

    // Rationale must never appear and the OS prompt must not fire.
    expect(repo.permissionRequests, 0);
    expect(repo.positionReads, 1);
    expect(bloc.state.prompt, LocationPrompt.none);
    await bloc.close();
  });

  test('denied on check asks for rationale before the OS prompt', () async {
    final repo = _FakeLocationRepository(
      checkStatus: LocationPermissionStatus.denied,
    );
    final bloc = LocationBloc(repo);

    bloc.add(const LocationEvent.locateRequested());
    await expectLater(
      bloc.stream,
      emits(
        isA<LocationState>()
            .having((s) => s.prompt, 'prompt', LocationPrompt.rationale),
      ),
    );

    // The OS prompt must wait for the rationale to be accepted.
    expect(repo.permissionRequests, 0);
    expect(repo.positionReads, 0);
    await bloc.close();
  });

  test('permanently denied on check offers settings, no rationale/request',
      () async {
    final repo = _FakeLocationRepository(
      checkStatus: LocationPermissionStatus.permanentlyDenied,
    );
    final bloc = LocationBloc(repo);

    bloc.add(const LocationEvent.locateRequested());
    await expectLater(
      bloc.stream,
      emits(
        isA<LocationState>().having(
          (s) => s.prompt,
          'prompt',
          LocationPrompt.permanentlyDenied,
        ),
      ),
    );

    expect(repo.permissionRequests, 0);
    expect(repo.positionReads, 0);
    await bloc.close();
  });

  test('restricted on check informs the user (denied) without requesting',
      () async {
    final repo = _FakeLocationRepository(
      checkStatus: LocationPermissionStatus.restricted,
    );
    final bloc = LocationBloc(repo);

    bloc.add(const LocationEvent.locateRequested());
    await expectLater(
      bloc.stream,
      emits(
        isA<LocationState>()
            .having((s) => s.prompt, 'prompt', LocationPrompt.denied),
      ),
    );
    expect(repo.permissionRequests, 0);
    expect(repo.positionReads, 0);
    await bloc.close();
  });

  test('accepting rationale then granted locates the user', () async {
    final repo = _FakeLocationRepository(
      checkStatus: LocationPermissionStatus.denied,
      requestStatus: LocationPermissionStatus.granted,
    );
    final bloc = LocationBloc(repo);

    bloc.add(const LocationEvent.rationaleAccepted());
    await expectLater(
      bloc.stream,
      emitsInOrder([
        isA<LocationState>().having((s) => s.locate.isLoading, 'loading', true),
        isA<LocationState>().having((s) => s.locate.isData, 'data', true),
      ]),
    );
    expect(repo.permissionRequests, 1);
    expect(repo.positionReads, 1);
    await bloc.close();
  });

  test('accepting rationale but denied surfaces denied, no GPS read', () async {
    final repo = _FakeLocationRepository(
      requestStatus: LocationPermissionStatus.denied,
    );
    final bloc = LocationBloc(repo);

    bloc.add(const LocationEvent.rationaleAccepted());
    await expectLater(
      bloc.stream,
      emits(
        isA<LocationState>()
            .having((s) => s.prompt, 'prompt', LocationPrompt.denied),
      ),
    );
    expect(repo.permissionRequests, 1);
    expect(repo.positionReads, 0);
    await bloc.close();
  });

  test('accepting rationale but permanently denied offers settings', () async {
    final repo = _FakeLocationRepository(
      requestStatus: LocationPermissionStatus.permanentlyDenied,
    );
    final bloc = LocationBloc(repo);

    bloc.add(const LocationEvent.rationaleAccepted());
    await expectLater(
      bloc.stream,
      emits(
        isA<LocationState>().having(
          (s) => s.prompt,
          'prompt',
          LocationPrompt.permanentlyDenied,
        ),
      ),
    );
    expect(repo.positionReads, 0);
    await bloc.close();
  });

  test('dismissing the rationale never requests permission or reads GPS',
      () async {
    final repo = _FakeLocationRepository();
    final bloc = LocationBloc(repo);

    bloc.add(const LocationEvent.rationaleDismissed());
    await Future<void>.delayed(Duration.zero);

    expect(bloc.state.prompt, LocationPrompt.none);
    expect(repo.permissionRequests, 0);
    expect(repo.positionReads, 0);
    await bloc.close();
  });

  test('GPS read failure surfaces an error, not a location', () async {
    final repo = _FakeLocationRepository(
      checkStatus: LocationPermissionStatus.granted,
      position: const UnionState.error(code: 'unknown', message: 'no fix'),
    );
    final bloc = LocationBloc(repo);

    bloc.add(const LocationEvent.locateRequested());
    await expectLater(
      bloc.stream,
      emitsInOrder([
        isA<LocationState>().having((s) => s.locate.isLoading, 'loading', true),
        isA<LocationState>().having((s) => s.locate.isError, 'error', true),
      ]),
    );
    await bloc.close();
  });

  test('a second locate while one is in flight is ignored', () async {
    final repo = _FakeLocationRepository(
      checkStatus: LocationPermissionStatus.granted,
    )..blockPosition = Completer<void>();
    final bloc = LocationBloc(repo);

    bloc.add(const LocationEvent.locateRequested());
    await bloc.stream.firstWhere((s) => s.locate.isLoading);

    // Second request must be dropped before any new service/permission work.
    bloc.add(const LocationEvent.locateRequested());
    await Future<void>.delayed(Duration.zero);
    expect(repo.serviceChecks, 1);

    repo.blockPosition!.complete();
    await bloc.stream.firstWhere((s) => s.locate.isData);
    expect(repo.positionReads, 1);
    await bloc.close();
  });

  test('promptHandled clears a pending prompt', () async {
    final repo = _FakeLocationRepository(
      checkStatus: LocationPermissionStatus.permanentlyDenied,
    );
    final bloc = LocationBloc(repo);

    bloc.add(const LocationEvent.locateRequested());
    await bloc.stream.firstWhere(
      (s) => s.prompt == LocationPrompt.permanentlyDenied,
    );

    bloc.add(const LocationEvent.promptHandled());
    await bloc.stream.firstWhere((s) => s.prompt == LocationPrompt.none);
    expect(bloc.state.prompt, LocationPrompt.none);
    await bloc.close();
  });
}
