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
    on<_MapEventCreateDraftStarted>(_onCreateDraftStarted);
    on<_MapEventCreateDraftCleared>(_onCreateDraftCleared);
    on<_MapEventTypeFilterToggled>(_onTypeFilterToggled);
    on<_MapEventTypeFilterCleared>(_onTypeFilterCleared);
    on<_MapEventSearchQueryChanged>(_onSearchQueryChanged);
    on<_MapEventRetryPressed>(_onRetryPressed);
    on<_MapEventMapReady>(_onMapReady);
    on<_MapEventPlacesChanged>(_onPlacesChanged);

    _changesSubscription = _repository.changes.listen(
      (change) => add(MapEvent.placesChanged(change: change)),
    );
  }

  /// Client-only id for the in-progress create-place pin (not persisted).
  static const createDraftPlaceId = '__create_draft__';

  /// Whether selecting [place] should open [PlaceDetailsSheet].
  ///
  /// Create-draft selection only drives the bounce; the create form owns UI.
  /// Committing draft → real also skips details so the form is not covered.
  static bool shouldOpenPlaceDetails({
    required String? previousSelectedId,
    required Place place,
  }) {
    if (place.id == createDraftPlaceId) return false;
    if (previousSelectedId == createDraftPlaceId) return false;
    return true;
  }

  final PlacesRepository _repository;
  late final StreamSubscription<PlacesChange> _changesSubscription;

  static List<Place> _visible(List<Place> places) =>
      places.where((p) => !p.isHidden).toList(growable: false);

  static bool _sameTypes(List<PlaceType> left, List<PlaceType> right) {
    if (identical(left, right)) return true;
    if (left.length != right.length) return false;
    for (var i = 0; i < left.length; i++) {
      if (left[i] != right[i]) return false;
    }
    return true;
  }

  static List<PlaceType> _canonicalTypes(Set<PlaceType> selected) {
    return [
      for (final type in PlaceType.values)
        if (selected.contains(type)) type,
    ];
  }

  static bool _isCreateDraft(Place place) => place.id == createDraftPlaceId;

  static Place? _draftFrom(List<Place> places) {
    for (final place in places) {
      if (_isCreateDraft(place)) return place;
    }
    return null;
  }

  static List<Place> _withoutDraft(List<Place> places) => [
        for (final place in places)
          if (!_isCreateDraft(place)) place,
      ];

  static Place _createDraftPlace({required double lat, required double lng}) =>
      Place(
        id: createDraftPlaceId,
        title: '',
        description: '',
        lat: lat,
        lng: lng,
        createdAt: DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      );

  static List<Place> _forMap(List<Place> places, List<PlaceType> filter) {
    if (filter.isEmpty) return places;
    return [
      for (final place in places)
        if (_isCreateDraft(place) || place.types.any(filter.contains)) place,
    ];
  }

  static bool _matchesFilter(Place place, List<PlaceType> filter) {
    if (filter.isEmpty) return true;
    if (_isCreateDraft(place)) return true;
    return place.types.any(filter.contains);
  }

  static String? _selectedIfVisible({
    required String? selectedPlaceId,
    required List<Place> places,
    required List<PlaceType> filter,
  }) {
    if (selectedPlaceId == null) return null;
    for (final place in places) {
      if (place.id == selectedPlaceId) {
        return _matchesFilter(place, filter) ? selectedPlaceId : null;
      }
    }
    return selectedPlaceId;
  }

  static PlaceMapPatch _upsertPatch(Place place, List<PlaceType> filter) {
    return _matchesFilter(place, filter)
        ? PlaceMapPatch.upserted(place: place)
        : PlaceMapPatch.removed(placeId: place.id);
  }

  Future<void> _onStarted(
    _MapEventStarted event,
    Emitter<MapState> emit,
  ) async {
    final cached = _visible(await _repository.loadCached());
    final filter = state.typeFilter;
    emit(
      state.copyWith(
        places: cached,
        lastPatch: PlaceMapPatch.replaced(places: _forMap(cached, filter)),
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
    final result = await _repository.sync();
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
    final result = await _repository.sync();

    if (result.isError) {
      // Keep existing places and on-disk cache untouched by failed fetchAll.
      emit(state.copyWith(placesRefresh: result));
      return;
    }

    if (!_repository.isRefreshHintSeen) {
      await _repository.markRefreshHintSeen();
    }

    emit(state.copyWith(placesRefresh: result, showPlacesRefreshHint: false));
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
      types: event.types,
    );
    // Commit draft in this handler so the sheet dismiss path never races
    // createDraftCleared against PlacesChange.upserted.
    if (result.isData && _draftFrom(state.places) != null) {
      _emitDraftCommitted(result.data, emit, placeSave: result);
      return;
    }
    emit(state.copyWith(placeSave: result));
  }

  void _emitDraftCommitted(
    Place place,
    Emitter<MapState> emit, {
    UnionState<Place>? placeSave,
  }) {
    final without = [
      for (final p in state.places)
        if (p.id != place.id && !_isCreateDraft(p)) p,
    ];
    final next = [...without, place];
    var filter = state.typeFilter;
    if (!_matchesFilter(place, filter)) {
      filter = const [];
    }
    emit(
      state.copyWith(
        places: next,
        typeFilter: filter,
        selectedPlaceId: place.id,
        centerOnSelection: false,
        lastPatch: PlaceMapPatch.draftCommitted(
          draftId: createDraftPlaceId,
          place: place,
        ),
        placeSave: placeSave ?? state.placeSave,
      ),
    );
  }

  void _onSavePlaceHandled(
    _MapEventSavePlaceHandled event,
    Emitter<MapState> emit,
  ) {
    emit(state.copyWith(placeSave: const UnionState.initial()));
  }

  void _emitTypeFilter(List<PlaceType> next, Emitter<MapState> emit) {
    if (_sameTypes(state.typeFilter, next)) return;
    final selectedPlaceId = _selectedIfVisible(
      selectedPlaceId: state.selectedPlaceId,
      places: state.places,
      filter: next,
    );
    emit(
      state.copyWith(
        typeFilter: next,
        selectedPlaceId: selectedPlaceId,
        lastPatch: PlaceMapPatch.replaced(
          places: _forMap(state.places, next),
        ),
      ),
    );
  }

  void _onTypeFilterToggled(
    _MapEventTypeFilterToggled event,
    Emitter<MapState> emit,
  ) {
    final selected = state.typeFilter.toSet();
    if (!selected.add(event.type)) {
      selected.remove(event.type);
    }
    _emitTypeFilter(_canonicalTypes(selected), emit);
  }

  void _onTypeFilterCleared(
    _MapEventTypeFilterCleared event,
    Emitter<MapState> emit,
  ) {
    _emitTypeFilter(const [], emit);
  }

  void _onSearchQueryChanged(
    _MapEventSearchQueryChanged event,
    Emitter<MapState> emit,
  ) {
    emit(state.copyWith(searchQuery: event.query));
  }

  void _onPlacesChanged(_MapEventPlacesChanged event, Emitter<MapState> emit) {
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
            selectedPlaceId: state.selectedPlaceId == placeId
                ? null
                : state.selectedPlaceId,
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

        final hadDraft = _draftFrom(state.places) != null;
        if (hadDraft) {
          _emitDraftCommitted(place, emit);
          return;
        }

        final without = [
          for (final p in state.places)
            if (p.id != place.id) p,
        ];
        final next = [...without, place];
        var filter = state.typeFilter;
        var selectedPlaceId = state.selectedPlaceId;

        if (selectedPlaceId == place.id && !_matchesFilter(place, filter)) {
          // Late favorites focus: keep selection, show the pin.
          filter = const [];
        } else if (selectedPlaceId != place.id) {
          selectedPlaceId = _selectedIfVisible(
            selectedPlaceId: selectedPlaceId,
            places: next,
            filter: filter,
          );
        }
        emit(
          state.copyWith(
            places: next,
            typeFilter: filter,
            selectedPlaceId: selectedPlaceId,
            lastPatch: !_sameTypes(filter, state.typeFilter)
                ? PlaceMapPatch.replaced(places: _forMap(next, filter))
                : _upsertPatch(place, filter),
          ),
        );
      },
      replaced: (places) {
        final draft = _draftFrom(state.places);
        final visible = [
          ..._visible(places),
          ?draft,
        ];
        var filter = state.typeFilter;
        final selected = state.selectedPlaceId;
        if (selected != null) {
          for (final place in visible) {
            if (place.id == selected && !_matchesFilter(place, filter)) {
              filter = const [];
              break;
            }
          }
        }
        emit(
          state.copyWith(
            places: visible,
            typeFilter: filter,
            lastPatch: PlaceMapPatch.replaced(places: _forMap(visible, filter)),
          ),
        );
      },
    );
  }

  void _onCreateDraftStarted(
    _MapEventCreateDraftStarted event,
    Emitter<MapState> emit,
  ) {
    final draft = _createDraftPlace(lat: event.lat, lng: event.lng);
    final next = [..._withoutDraft(state.places), draft];
    emit(
      state.copyWith(
        places: next,
        selectedPlaceId: createDraftPlaceId,
        centerOnSelection: false,
        lastPatch: PlaceMapPatch.upserted(place: draft),
      ),
    );
  }

  void _onCreateDraftCleared(
    _MapEventCreateDraftCleared event,
    Emitter<MapState> emit,
  ) {
    if (_draftFrom(state.places) == null) return;
    final next = _withoutDraft(state.places);
    emit(
      state.copyWith(
        places: next,
        selectedPlaceId: state.selectedPlaceId == createDraftPlaceId
            ? null
            : state.selectedPlaceId,
        centerOnSelection: false,
        lastPatch: const PlaceMapPatch.removed(placeId: createDraftPlaceId),
      ),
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
      state.copyWith(selectedPlaceId: event.placeId, centerOnSelection: false),
    );
  }

  void _onMarkerSelectionCleared(
    _MapEventMarkerSelectionCleared event,
    Emitter<MapState> emit,
  ) {
    emit(state.copyWith(selectedPlaceId: null, centerOnSelection: false));
  }

  void _onFocusPlaceRequested(
    _MapEventFocusPlaceRequested event,
    Emitter<MapState> emit,
  ) {
    var filter = state.typeFilter;
    PlaceMapPatch? lastPatch = state.lastPatch;
    for (final place in state.places) {
      if (place.id == event.placeId && !_matchesFilter(place, filter)) {
        filter = const [];
        lastPatch = PlaceMapPatch.replaced(
          places: _forMap(state.places, filter),
        );
        break;
      }
    }
    emit(
      state.copyWith(
        selectedPlaceId: event.placeId,
        centerOnSelection: true,
        typeFilter: filter,
        lastPatch: lastPatch,
      ),
    );
  }

  void _onRetryPressed(_MapEventRetryPressed event, Emitter<MapState> emit) {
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

  void _onMapReady(_MapEventMapReady event, Emitter<MapState> emit) {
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
