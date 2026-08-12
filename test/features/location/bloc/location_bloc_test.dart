import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:paga_aqui/data/models/location/user_location.dart';
import 'package:paga_aqui/data/repositories/location/location_repository.dart';
import 'package:paga_aqui/features/location/bloc/location_bloc.dart';

UserLocation _loc({
  double lat = 23.1,
  double lng = -82.4,
  double? accuracy = 5,
}) => UserLocation(lat: lat, lng: lng, accuracy: accuracy);

class _FakeLocationRepository implements LocationRepository {
  _FakeLocationRepository({
    this.serviceEnabled = true,
    this.checkStatus = LocationPermissionStatus.granted,
    LocationPermissionStatus? requestStatus,
  }) : requestStatus = requestStatus ?? LocationPermissionStatus.granted;

  bool serviceEnabled;
  LocationPermissionStatus checkStatus;
  LocationPermissionStatus requestStatus;

  int serviceChecks = 0;
  int permissionChecks = 0;
  int permissionRequests = 0;
  int streamStarts = 0;
  int appSettingsOpens = 0;
  int locationSettingsOpens = 0;
  UserLocation currentLocation = _loc();

  StreamController<UserLocation>? _controller;

  bool get hasListener => _controller?.hasListener ?? false;

  void emitPosition(UserLocation location) => _controller?.add(location);
  void emitError(Object error) => _controller?.addError(error);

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
  Stream<UserLocation> positionStream() {
    streamStarts++;
    final controller = StreamController<UserLocation>();
    _controller = controller;
    return controller.stream;
  }

  @override
  Future<UserLocation> currentPosition() async => currentLocation;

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
  test('starts idle: not tracking, no prompt, no fix', () {
    final bloc = LocationBloc(_FakeLocationRepository());
    expect(bloc.state.tracking, isFalse);
    expect(bloc.state.prompt, LocationPrompt.none);
    expect(bloc.state.locate.isInitial, isTrue);
    bloc.close();
  });

  test(
    'services off signals servicesDisabled and never starts the stream',
    () async {
      final repo = _FakeLocationRepository(serviceEnabled: false);
      final bloc = LocationBloc(repo);

      bloc.add(const LocationEvent.locateRequested());
      await expectLater(
        bloc.stream,
        emits(
          isA<LocationState>().having(
            (s) => s.prompt,
            'prompt',
            LocationPrompt.servicesDisabled,
          ),
        ),
      );

      expect(repo.permissionChecks, 0);
      expect(repo.streamStarts, 0);
      expect(bloc.state.tracking, isFalse);
      await bloc.close();
    },
  );

  test('granted starts tracking and follows position updates', () async {
    final repo = _FakeLocationRepository(
      checkStatus: LocationPermissionStatus.granted,
    );
    final bloc = LocationBloc(repo);

    bloc.add(const LocationEvent.locateRequested());
    // Acquiring the first fix.
    await bloc.stream.firstWhere((s) => s.tracking && s.locate.isLoading);
    expect(repo.streamStarts, 1);
    expect(repo.permissionRequests, 0);

    repo.emitPosition(_loc(lat: 23.10));
    await bloc.stream.firstWhere((s) => s.locate.dataOrNull?.lat == 23.10);

    // A second update must move the dot without dropping tracking.
    repo.emitPosition(_loc(lat: 23.20));
    await bloc.stream.firstWhere((s) => s.locate.dataOrNull?.lat == 23.20);
    expect(bloc.state.tracking, isTrue);
    expect(repo.streamStarts, 1);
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
        isA<LocationState>().having(
          (s) => s.prompt,
          'prompt',
          LocationPrompt.rationale,
        ),
      ),
    );
    expect(repo.permissionRequests, 0);
    expect(repo.streamStarts, 0);
    await bloc.close();
  });

  test(
    'permanently denied on check offers settings, no rationale/stream',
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
      expect(repo.streamStarts, 0);
      await bloc.close();
    },
  );

  test(
    'restricted on check informs the user (denied) without a stream',
    () async {
      final repo = _FakeLocationRepository(
        checkStatus: LocationPermissionStatus.restricted,
      );
      final bloc = LocationBloc(repo);

      bloc.add(const LocationEvent.locateRequested());
      await expectLater(
        bloc.stream,
        emits(
          isA<LocationState>().having(
            (s) => s.prompt,
            'prompt',
            LocationPrompt.denied,
          ),
        ),
      );
      expect(repo.streamStarts, 0);
      await bloc.close();
    },
  );

  test('accepting rationale then granted starts tracking', () async {
    final repo = _FakeLocationRepository(
      checkStatus: LocationPermissionStatus.denied,
      requestStatus: LocationPermissionStatus.granted,
    );
    final bloc = LocationBloc(repo);

    bloc.add(const LocationEvent.rationaleAccepted());
    await bloc.stream.firstWhere((s) => s.tracking && s.locate.isLoading);
    expect(repo.permissionRequests, 1);
    expect(repo.streamStarts, 1);

    repo.emitPosition(_loc());
    await bloc.stream.firstWhere((s) => s.locate.isData);
    await bloc.close();
  });

  test('accepting rationale but denied surfaces denied, no stream', () async {
    final repo = _FakeLocationRepository(
      requestStatus: LocationPermissionStatus.denied,
    );
    final bloc = LocationBloc(repo);

    bloc.add(const LocationEvent.rationaleAccepted());
    await expectLater(
      bloc.stream,
      emits(
        isA<LocationState>().having(
          (s) => s.prompt,
          'prompt',
          LocationPrompt.denied,
        ),
      ),
    );
    expect(repo.permissionRequests, 1);
    expect(repo.streamStarts, 0);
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
    expect(repo.streamStarts, 0);
    await bloc.close();
  });

  test(
    'dismissing the rationale never requests permission or starts a stream',
    () async {
      final repo = _FakeLocationRepository();
      final bloc = LocationBloc(repo);

      bloc.add(const LocationEvent.rationaleDismissed());
      await Future<void>.delayed(Duration.zero);

      expect(bloc.state.prompt, LocationPrompt.none);
      expect(repo.permissionRequests, 0);
      expect(repo.streamStarts, 0);
      await bloc.close();
    },
  );

  test(
    'stream error stops tracking, surfaces error, and cancels the stream',
    () async {
      final repo = _FakeLocationRepository(
        checkStatus: LocationPermissionStatus.granted,
      );
      final bloc = LocationBloc(repo);

      bloc.add(const LocationEvent.locateRequested());
      await bloc.stream.firstWhere((s) => s.tracking && s.locate.isLoading);

      repo.emitError(Exception('service lost'));
      await bloc.stream.firstWhere((s) => s.locate.isError && !s.tracking);
      expect(repo.hasListener, isFalse);
      await bloc.close();
    },
  );

  test('stopping tracking cancels the stream and drops the fix', () async {
    final repo = _FakeLocationRepository(
      checkStatus: LocationPermissionStatus.granted,
    );
    final bloc = LocationBloc(repo);

    bloc.add(const LocationEvent.locateRequested());
    await bloc.stream.firstWhere((s) => s.tracking && s.locate.isLoading);
    repo.emitPosition(_loc());
    await bloc.stream.firstWhere((s) => s.locate.isData);

    bloc.add(const LocationEvent.trackingStopped());
    await bloc.stream.firstWhere((s) => !s.tracking && s.locate.isInitial);
    expect(repo.hasListener, isFalse);
    await bloc.close();
  });

  test('a second locate while tracking is ignored (no new stream)', () async {
    final repo = _FakeLocationRepository(
      checkStatus: LocationPermissionStatus.granted,
    );
    final bloc = LocationBloc(repo);

    bloc.add(const LocationEvent.locateRequested());
    await bloc.stream.firstWhere((s) => s.tracking);

    bloc.add(const LocationEvent.locateRequested());
    await Future<void>.delayed(Duration.zero);
    expect(repo.streamStarts, 1);
    expect(repo.serviceChecks, 1);
    await bloc.close();
  });

  test('position updates after stop are ignored', () async {
    final repo = _FakeLocationRepository();
    final bloc = LocationBloc(repo);

    // Not tracking: a stray positionChanged must not populate a fix.
    bloc.add(LocationEvent.positionChanged(location: _loc()));
    await Future<void>.delayed(Duration.zero);
    expect(bloc.state.locate.isInitial, isTrue);
    expect(bloc.state.tracking, isFalse);
    await bloc.close();
  });

  test(
    'rejects noisier fix after a good one (emulator Routes stop jitter)',
    () async {
      final repo = _FakeLocationRepository(
        checkStatus: LocationPermissionStatus.granted,
      );
      final bloc = LocationBloc(repo);

      bloc.add(const LocationEvent.locateRequested());
      await bloc.stream.firstWhere((s) => s.tracking && s.locate.isLoading);

      // Good street-level fix on "San Anselmo".
      repo.emitPosition(_loc(lat: 23.10, lng: -82.40, accuracy: 10));
      await bloc.stream.firstWhere((s) => s.locate.dataOrNull?.lat == 23.10);

      // Noisy Routes-stop reading ~1 street east with a huge accuracy halo.
      // Must NOT yank the blue dot.
      repo.emitPosition(_loc(lat: 23.1005, lng: -82.399, accuracy: 90));
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.locate.dataOrNull?.lat, 23.10);
      expect(bloc.state.locate.dataOrNull?.lng, -82.40);
      expect(bloc.state.locate.dataOrNull?.accuracy, 10);
      await bloc.close();
    },
  );

  test('accepts a more accurate fix even when previous was noisy', () async {
    final repo = _FakeLocationRepository(
      checkStatus: LocationPermissionStatus.granted,
    );
    final bloc = LocationBloc(repo);

    bloc.add(const LocationEvent.locateRequested());
    await bloc.stream.firstWhere((s) => s.tracking && s.locate.isLoading);

    repo.emitPosition(_loc(lat: 23.10, accuracy: 95));
    await bloc.stream.firstWhere((s) => s.locate.dataOrNull?.accuracy == 95);

    repo.emitPosition(_loc(lat: 23.11, accuracy: 12));
    await bloc.stream.firstWhere(
      (s) =>
          s.locate.dataOrNull?.lat == 23.11 &&
          s.locate.dataOrNull?.accuracy == 12,
    );
    await bloc.close();
  });

  test('accepts successive street-level fixes while moving', () async {
    final repo = _FakeLocationRepository(
      checkStatus: LocationPermissionStatus.granted,
    );
    final bloc = LocationBloc(repo);

    bloc.add(const LocationEvent.locateRequested());
    await bloc.stream.firstWhere((s) => s.tracking && s.locate.isLoading);

    repo.emitPosition(_loc(lat: 23.10, accuracy: 15));
    await bloc.stream.firstWhere((s) => s.locate.dataOrNull?.lat == 23.10);

    repo.emitPosition(_loc(lat: 23.1002, accuracy: 18));
    await bloc.stream.firstWhere((s) => s.locate.dataOrNull?.lat == 23.1002);
    expect(bloc.state.locate.dataOrNull?.accuracy, 18);
    await bloc.close();
  });

  test('shouldAcceptFix keeps first fix and drops worse accuracy', () {
    const good = UserLocation(lat: 1, lng: 2, accuracy: 12);
    const noisy = UserLocation(lat: 1.001, lng: 2.001, accuracy: 80);
    expect(LocationBloc.shouldAcceptFix(good, null), isTrue);
    expect(LocationBloc.shouldAcceptFix(noisy, good), isFalse);
    expect(LocationBloc.shouldAcceptFix(good, noisy), isTrue);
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

  test('forwards GPS course heading on position updates', () async {
    final repo = _FakeLocationRepository();
    final bloc = LocationBloc(repo);

    bloc.add(const LocationEvent.locateRequested());
    await bloc.stream.firstWhere((s) => s.tracking && s.locate.isLoading);

    repo.emitPosition(
      const UserLocation(lat: 23.1, lng: -82.4, accuracy: 5, heading: 90),
    );
    await bloc.stream.firstWhere((s) => s.locate.isData);
    expect(bloc.state.locate.dataOrNull?.heading, 90);
    await bloc.close();
  });

  test('sanitizeHeading drops invalid GPS course values', () {
    expect(UserLocation.sanitizeHeading(null), isNull);
    expect(UserLocation.sanitizeHeading(-1), isNull);
    expect(UserLocation.sanitizeHeading(double.nan), isNull);
    expect(UserLocation.sanitizeHeading(361), isNull);
    expect(UserLocation.sanitizeHeading(0), 0);
    expect(UserLocation.sanitizeHeading(180), 180);
    expect(UserLocation.sanitizeHeading(360), 360);
  });
}
