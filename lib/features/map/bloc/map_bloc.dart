import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:paga_aqui/core/union_state/union_state.dart';
import 'package:paga_aqui/data/models/place/place.dart';
import 'package:paga_aqui/data/models/place/places_change.dart';
import 'package:paga_aqui/data/repositories/places/places_repository.dart';

part 'map_bloc.freezed.dart';
part 'map_event.dart';
part 'map_state.dart';
part 'place_map_patch.dart';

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
    on<_MapEventFocusPlaceRequested>(_onFocusPlaceRequested);
    on<_MapEventRetryPressed>(_onRetryPressed);
    on<_MapEventMapReady>(_onMapReady);
    on<_MapEventPlacesChanged>(_onPlacesChanged);

    _changesSubscription = _repository.changes.listen(
      (change) => add(MapEvent.placesChanged(change: change)),
    );
  }

  final PlacesRepository _repository;
  late final StreamSubscription<PlacesChange> _changesSubscription;

  static List<Place> _visible(List<Place> places) =>
      places.where((p) => !p.isHidden).toList(growable: false);

  Future<void> _onStarted(
    _MapEventStarted event,
    Emitter<MapState> emit,
  ) async {
    final cached = _visible(await _repository.loadCached());
    emit(
      state.copyWith(
        places: cached,
        lastPatch: PlaceMapPatch.replaced(places: cached),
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
    // Visible list is applied via [PlacesChange.replaced] from the repository.
    final result = await _repository.fetchAll();
    if (result.isError) {
      emit(state.copyWith(placesLoad: result));
      return;
    }
    if (result.isEmpty) {
      emit(state.copyWith(placesLoad: result));
      return;
    }
    if (result.isData) {
      emit(state.copyWith(placesLoad: result));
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

    emit(
      state.copyWith(
        placesRefresh: result,
        showPlacesRefreshHint: false,
      ),
    );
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
    // Visible list update comes from [PlacesChange.upserted].
    emit(state.copyWith(placeSave: result));
  }

  void _onSavePlaceHandled(
    _MapEventSavePlaceHandled event,
    Emitter<MapState> emit,
  ) {
    emit(state.copyWith(placeSave: const UnionState.initial()));
  }

  void _onPlacesChanged(
    _MapEventPlacesChanged event,
    Emitter<MapState> emit,
  ) {
    event.change.when(
      removed: (placeId) {
        final next = [
          for (final p in state.places)
            if (p.id != placeId) p,
        ];
        emit(
          state.copyWith(
            places: next,
            lastPatch: PlaceMapPatch.removed(placeId: placeId),
            selectedPlaceId:
                state.selectedPlaceId == placeId ? null : state.selectedPlaceId,
          ),
        );
      },
      upserted: (place) {
        if (place.isHidden) {
          final next = [
            for (final p in state.places)
              if (p.id != place.id) p,
          ];
          emit(
            state.copyWith(
              places: next,
              lastPatch: PlaceMapPatch.removed(placeId: place.id),
              selectedPlaceId: state.selectedPlaceId == place.id
                  ? null
                  : state.selectedPlaceId,
            ),
          );
          return;
        }
        final without = [
          for (final p in state.places)
            if (p.id != place.id) p,
        ];
        final next = [...without, place];
        emit(
          state.copyWith(
            places: next,
            lastPatch: PlaceMapPatch.upserted(place: place),
          ),
        );
      },
      replaced: (places) {
        final visible = _visible(places);
        emit(
          state.copyWith(
            places: visible,
            lastPatch: PlaceMapPatch.replaced(places: visible),
          ),
        );
      },
    );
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
    emit(
      state.copyWith(
        selectedPlaceId: event.placeId,
        centerOnSelection: false,
      ),
    );
  }

  void _onMarkerSelectionCleared(
    _MapEventMarkerSelectionCleared event,
    Emitter<MapState> emit,
  ) {
    emit(
      state.copyWith(
        selectedPlaceId: null,
        centerOnSelection: false,
      ),
    );
  }

  void _onFocusPlaceRequested(
    _MapEventFocusPlaceRequested event,
    Emitter<MapState> emit,
  ) {
    emit(
      state.copyWith(
        selectedPlaceId: event.placeId,
        centerOnSelection: true,
      ),
    );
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
        centerOnSelection: false,
        placesLoad: const UnionState.initial(),
        placesRefresh: const UnionState.initial(),
        placeSave: const UnionState.initial(),
        lastPatch: null,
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

  @override
  Future<void> close() {
    _changesSubscription.cancel();
    return super.close();
  }
}
