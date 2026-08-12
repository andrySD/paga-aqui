import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:latlong2/latlong.dart';
import 'package:paga_aqui/core/union_state/union_state.dart';
import 'package:paga_aqui/data/models/route/route.dart';
import 'package:paga_aqui/data/repositories/location/location_repository.dart';
import 'package:paga_aqui/data/repositories/routing/routing_repository.dart';

part 'routing_bloc.freezed.dart';
part 'routing_event.dart';
part 'routing_state.dart';

class RoutingBloc extends Bloc<RoutingEvent, RoutingState> {
  RoutingBloc({
    required LocationRepository locationRepository,
    required RoutingRepository routingRepository,
  }) : _locationRepository = locationRepository,
       _routingRepository = routingRepository,
       super(const RoutingState()) {
    on<_RoutingEventRouteRequested>(_onRouteRequested);
    on<_RoutingEventRetryPressed>(_onRetryPressed);
    on<_RoutingEventRationaleAccepted>(_onRationaleAccepted);
    on<_RoutingEventRationaleDismissed>(_onRationaleDismissed);
    on<_RoutingEventPromptHandled>(_onPromptHandled);
  }

  final LocationRepository _locationRepository;
  final RoutingRepository _routingRepository;
  int _requestGeneration = 0;

  Future<void> _onRouteRequested(
    _RoutingEventRouteRequested event,
    Emitter<RoutingState> emit,
  ) async {
    if (state.route.isLoading &&
        _samePoint(state.destination, event.destination)) {
      return;
    }
    final generation = _beginRequest(event.destination, emit);
    await _resolvePermissionAndRoute(
      destination: event.destination,
      generation: generation,
      requestPermission: false,
      emit: emit,
    );
  }

  Future<void> _onRetryPressed(
    _RoutingEventRetryPressed event,
    Emitter<RoutingState> emit,
  ) async {
    final destination = state.destination;
    if (destination == null || state.route.isLoading) return;

    final generation = _beginRequest(destination, emit);
    await _resolvePermissionAndRoute(
      destination: destination,
      generation: generation,
      requestPermission: false,
      emit: emit,
    );
  }

  Future<void> _onRationaleAccepted(
    _RoutingEventRationaleAccepted event,
    Emitter<RoutingState> emit,
  ) async {
    final destination = state.destination;
    if (destination == null || state.prompt != RoutingPrompt.rationale) return;

    final generation = _beginRequest(destination, emit);
    await _resolvePermissionAndRoute(
      destination: destination,
      generation: generation,
      requestPermission: true,
      emit: emit,
    );
  }

  void _onRationaleDismissed(
    _RoutingEventRationaleDismissed event,
    Emitter<RoutingState> emit,
  ) {
    if (state.prompt == RoutingPrompt.rationale) {
      emit(state.copyWith(prompt: RoutingPrompt.none));
    }
  }

  void _onPromptHandled(
    _RoutingEventPromptHandled event,
    Emitter<RoutingState> emit,
  ) {
    emit(state.copyWith(prompt: RoutingPrompt.none));
  }

  int _beginRequest(LatLng destination, Emitter<RoutingState> emit) {
    final generation = ++_requestGeneration;
    emit(
      state.copyWith(
        destination: destination,
        route: const UnionState.loading(),
        prompt: RoutingPrompt.none,
      ),
    );
    return generation;
  }

  Future<void> _resolvePermissionAndRoute({
    required LatLng destination,
    required int generation,
    required bool requestPermission,
    required Emitter<RoutingState> emit,
  }) async {
    try {
      final serviceEnabled = await _locationRepository
          .isLocationServiceEnabled();
      if (!_isCurrent(generation)) return;
      if (!serviceEnabled) {
        _emitPrompt(generation, RoutingPrompt.servicesDisabled, emit);
        return;
      }

      final permission = requestPermission
          ? await _locationRepository.requestPermission()
          : await _locationRepository.checkPermission();
      if (!_isCurrent(generation)) return;

      switch (permission) {
        case LocationPermissionStatus.granted:
          await _fetchRoute(
            destination: destination,
            generation: generation,
            emit: emit,
          );
        case LocationPermissionStatus.denied:
          _emitPrompt(
            generation,
            requestPermission ? RoutingPrompt.denied : RoutingPrompt.rationale,
            emit,
          );
        case LocationPermissionStatus.permanentlyDenied:
          _emitPrompt(generation, RoutingPrompt.permanentlyDenied, emit);
        case LocationPermissionStatus.restricted:
          _emitPrompt(generation, RoutingPrompt.denied, emit);
      }
    } catch (_) {
      _emitError(generation, RoutingErrorKind.service.name, emit);
    }
  }

  Future<void> _fetchRoute({
    required LatLng destination,
    required int generation,
    required Emitter<RoutingState> emit,
  }) async {
    try {
      final origin = await _locationRepository.currentPosition();
      if (!_isCurrent(generation)) return;
      final route = await _routingRepository.getRoute(
        origin: origin,
        destination: destination,
      );
      if (!_isCurrent(generation)) return;
      emit(
        state.copyWith(
          route: UnionState.data(route),
          prompt: RoutingPrompt.none,
        ),
      );
    } on NoRouteException {
      if (_isCurrent(generation)) {
        emit(state.copyWith(route: const UnionState.empty()));
      }
    } on RoutingException catch (error) {
      _emitError(generation, error.kind.name, emit);
    } catch (_) {
      _emitError(generation, RoutingErrorKind.service.name, emit);
    }
  }

  void _emitPrompt(
    int generation,
    RoutingPrompt prompt,
    Emitter<RoutingState> emit,
  ) {
    if (!_isCurrent(generation)) return;
    emit(state.copyWith(route: const UnionState.initial(), prompt: prompt));
  }

  void _emitError(int generation, String code, Emitter<RoutingState> emit) {
    if (!_isCurrent(generation)) return;
    emit(
      state.copyWith(
        route: UnionState.error(code: code),
        prompt: RoutingPrompt.none,
      ),
    );
  }

  bool _isCurrent(int generation) => generation == _requestGeneration;

  static bool _samePoint(LatLng? first, LatLng second) =>
      first?.latitude == second.latitude &&
      first?.longitude == second.longitude;
}
