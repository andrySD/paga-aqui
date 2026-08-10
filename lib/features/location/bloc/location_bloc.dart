import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:paga_aqui/core/errors/app_error_mapper.dart';
import 'package:paga_aqui/core/union_state/union_state.dart';
import 'package:paga_aqui/data/models/location/user_location.dart';
import 'package:paga_aqui/data/repositories/location/location_repository.dart';

part 'location_bloc.freezed.dart';
part 'location_event.dart';
part 'location_state.dart';

/// Drives the "my location" flow: service + permission checks, the mandatory
/// rationale (shown before the OS prompt), and live position tracking that
/// follows the user as they move.
///
/// Arrow heading is owned by the native Mapsforge layer (device sensors).
/// Optional GPS [UserLocation.heading] is only a seed until sensors report.
class LocationBloc extends Bloc<LocationEvent, LocationState> {
  LocationBloc(this._repository) : super(const LocationState()) {
    on<_LocationEventLocateRequested>(_onLocateRequested);
    on<_LocationEventRationaleAccepted>(_onRationaleAccepted);
    on<_LocationEventRationaleDismissed>(_onRationaleDismissed);
    on<_LocationEventTrackingStopped>(_onTrackingStopped);
    on<_LocationEventPromptHandled>(_onPromptHandled);
    on<_LocationEventPositionChanged>(_onPositionChanged);
    on<_LocationEventTrackingFailed>(_onTrackingFailed);
  }

  final LocationRepository _repository;
  StreamSubscription<UserLocation>? _subscription;

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }

  Future<void> _onLocateRequested(
    _LocationEventLocateRequested event,
    Emitter<LocationState> emit,
  ) async {
    if (state.tracking || state.locate.isLoading) return;

    final servicesEnabled = await _repository.isLocationServiceEnabled();
    if (!servicesEnabled) {
      emit(state.copyWith(prompt: LocationPrompt.servicesDisabled));
      return;
    }

    final permission = await _repository.checkPermission();
    switch (permission) {
      case LocationPermissionStatus.granted:
        _startTracking(emit);
      case LocationPermissionStatus.permanentlyDenied:
        emit(state.copyWith(prompt: LocationPrompt.permanentlyDenied));
      case LocationPermissionStatus.restricted:
        emit(state.copyWith(prompt: LocationPrompt.denied));
      case LocationPermissionStatus.denied:
        emit(state.copyWith(prompt: LocationPrompt.rationale));
    }
  }

  Future<void> _onRationaleAccepted(
    _LocationEventRationaleAccepted event,
    Emitter<LocationState> emit,
  ) async {
    if (state.prompt != LocationPrompt.none) {
      emit(state.copyWith(prompt: LocationPrompt.none));
    }

    final permission = await _repository.requestPermission();
    switch (permission) {
      case LocationPermissionStatus.granted:
        _startTracking(emit);
      case LocationPermissionStatus.permanentlyDenied:
        emit(state.copyWith(prompt: LocationPrompt.permanentlyDenied));
      case LocationPermissionStatus.restricted:
      case LocationPermissionStatus.denied:
        emit(state.copyWith(prompt: LocationPrompt.denied));
    }
  }

  void _onRationaleDismissed(
    _LocationEventRationaleDismissed event,
    Emitter<LocationState> emit,
  ) {
    emit(state.copyWith(prompt: LocationPrompt.none));
  }

  Future<void> _onTrackingStopped(
    _LocationEventTrackingStopped event,
    Emitter<LocationState> emit,
  ) async {
    await _subscription?.cancel();
    _subscription = null;
    emit(
      state.copyWith(
        tracking: false,
        locate: const UnionState.initial(),
      ),
    );
  }

  void _onPromptHandled(
    _LocationEventPromptHandled event,
    Emitter<LocationState> emit,
  ) {
    emit(state.copyWith(prompt: LocationPrompt.none));
  }

  void _onPositionChanged(
    _LocationEventPositionChanged event,
    Emitter<LocationState> emit,
  ) {
    if (!state.tracking) return;
    final previous = state.locate.dataOrNull;
    if (!_shouldAcceptFix(event.location, previous)) return;
    emit(state.copyWith(locate: UnionState.data(event.location)));
  }

  /// Whether [next] should replace the currently shown fix.
  static bool shouldAcceptFix(UserLocation next, UserLocation? previous) {
    if (previous == null) return true;
    final nextAcc = next.accuracy;
    if (nextAcc == null) return true;
    if (nextAcc <= _streetLevelAccuracyMeters) return true;
    final prevAcc = previous.accuracy;
    if (prevAcc == null) return true;
    return nextAcc < prevAcc;
  }

  bool _shouldAcceptFix(UserLocation next, UserLocation? previous) =>
      shouldAcceptFix(next, previous);

  static const double _streetLevelAccuracyMeters = 40;

  Future<void> _onTrackingFailed(
    _LocationEventTrackingFailed event,
    Emitter<LocationState> emit,
  ) async {
    await _subscription?.cancel();
    _subscription = null;
    emit(
      state.copyWith(
        tracking: false,
        locate: UnionState.error(
          code: event.code,
          message: 'tracking failed',
        ),
      ),
    );
  }

  void _startTracking(Emitter<LocationState> emit) {
    emit(
      state.copyWith(
        tracking: true,
        locate: const UnionState.loading(),
        prompt: LocationPrompt.none,
      ),
    );
    _subscription?.cancel();
    _subscription = _repository.positionStream().listen(
      (location) => add(LocationEvent.positionChanged(location: location)),
      onError: (Object error) => add(
        LocationEvent.trackingFailed(code: appErrorFromObject(error).code),
      ),
    );
  }
}
