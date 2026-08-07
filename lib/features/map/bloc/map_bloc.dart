import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:paga_aqui/core/union_state/union_state.dart';
import 'package:paga_aqui/data/models/place/place.dart';
import 'package:paga_aqui/data/repositories/places/places_repository.dart';

part 'map_bloc.freezed.dart';
part 'map_event.dart';
part 'map_state.dart';

class MapBloc extends Bloc<MapEvent, MapState> {
  MapBloc(this._repository) : super(const MapState(basemapLoading: true)) {
    on<_MapEventStarted>(_onStarted);
    on<_MapEventPlacesRefreshRequested>(_onPlacesRefreshRequested);
    on<_MapEventPlacesRefreshHintDismissed>(_onPlacesRefreshHintDismissed);
    on<_MapEventSavePlaceRequested>(_onSavePlaceRequested);
    on<_MapEventSavePlaceHandled>(_onSavePlaceHandled);
    on<_MapEventMapErrorReported>(_onMapErrorReported);
    on<_MapEventMarkerSelected>(_onMarkerSelected);
    on<_MapEventMarkerSelectionCleared>(_onMarkerSelectionCleared);
    on<_MapEventRetryPressed>(_onRetryPressed);
    on<_MapEventMapReady>(_onMapReady);
  }

  final PlacesRepository _repository;

  Future<void> _onStarted(
    _MapEventStarted event,
    Emitter<MapState> emit,
  ) async {
    final cached = await _repository.loadCached();
    emit(
      state.copyWith(
        places: cached,
        showPlacesRefreshHint: !_repository.isRefreshHintSeen,
        placesLoad: cached.isEmpty
            ? const UnionState.loading()
            : UnionState.data(cached),
        placesRefresh: const UnionState.initial(),
      ),
    );

    if (cached.isNotEmpty) {
      return;
    }

    // Bootstrap: first launch / empty cache — fetch once from remote.
    final result = await _repository.fetchAll();
    if (result.isError) {
      emit(state.copyWith(placesLoad: result));
      return;
    }
    if (result.isEmpty) {
      emit(
        state.copyWith(
          places: const [],
          placesLoad: result,
        ),
      );
      return;
    }
    if (result.isData) {
      emit(
        state.copyWith(
          places: result.data,
          placesLoad: result,
        ),
      );
    }
  }

  Future<void> _onPlacesRefreshRequested(
    _MapEventPlacesRefreshRequested event,
    Emitter<MapState> emit,
  ) async {
    if (state.placesRefresh.isLoading) return;

    emit(state.copyWith(placesRefresh: const UnionState.loading()));
    final result = await _repository.fetchAll();

    if (result.isError) {
      // Keep existing places and on-disk cache untouched by failed fetchAll.
      emit(state.copyWith(placesRefresh: result));
      return;
    }

    if (!_repository.isRefreshHintSeen) {
      await _repository.markRefreshHintSeen();
    }

    if (result.isEmpty) {
      emit(
        state.copyWith(
          places: const [],
          placesRefresh: result,
          showPlacesRefreshHint: false,
        ),
      );
      return;
    }

    if (result.isData) {
      emit(
        state.copyWith(
          places: result.data,
          placesRefresh: result,
          showPlacesRefreshHint: false,
        ),
      );
    }
  }

  Future<void> _onPlacesRefreshHintDismissed(
    _MapEventPlacesRefreshHintDismissed event,
    Emitter<MapState> emit,
  ) async {
    await _repository.markRefreshHintSeen();
    emit(state.copyWith(showPlacesRefreshHint: false));
  }

  Future<void> _onSavePlaceRequested(
    _MapEventSavePlaceRequested event,
    Emitter<MapState> emit,
  ) async {
    emit(state.copyWith(placeSave: const UnionState.loading()));
    final result = await _repository.insert(
      title: event.title,
      description: event.description,
      lat: event.lat,
      lng: event.lng,
    );
    if (result.isError) {
      emit(state.copyWith(placeSave: result));
      return;
    }
    if (result.isData) {
      emit(
        state.copyWith(
          places: [...state.places, result.data],
          placeSave: result,
        ),
      );
    }
  }

  void _onSavePlaceHandled(
    _MapEventSavePlaceHandled event,
    Emitter<MapState> emit,
  ) {
    emit(state.copyWith(placeSave: const UnionState.initial()));
  }

  void _onMapErrorReported(
    _MapEventMapErrorReported event,
    Emitter<MapState> emit,
  ) {
    emit(
      state.copyWith(
        basemapLoading: false,
        basemapError: true,
        basemapErrorCode: event.code,
        mapReady: false,
      ),
    );
  }

  void _onMarkerSelected(
    _MapEventMarkerSelected event,
    Emitter<MapState> emit,
  ) {
    emit(state.copyWith(selectedPlaceId: event.placeId));
  }

  void _onMarkerSelectionCleared(
    _MapEventMarkerSelectionCleared event,
    Emitter<MapState> emit,
  ) {
    emit(state.copyWith(selectedPlaceId: null));
  }

  void _onRetryPressed(
    _MapEventRetryPressed event,
    Emitter<MapState> emit,
  ) {
    emit(
      state.copyWith(
        basemapLoading: true,
        basemapError: false,
        mapReady: false,
        selectedPlaceId: null,
        placesLoad: const UnionState.initial(),
        placesRefresh: const UnionState.initial(),
        placeSave: const UnionState.initial(),
      ),
    );
    add(const MapEvent.started());
  }

  void _onMapReady(
    _MapEventMapReady event,
    Emitter<MapState> emit,
  ) {
    emit(
      state.copyWith(
        mapReady: true,
        basemapLoading: false,
        basemapError: false,
      ),
    );
  }
}
