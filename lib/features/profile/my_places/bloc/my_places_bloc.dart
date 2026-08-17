import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:paga_aqui/core/union_state/union_state.dart';
import 'package:paga_aqui/data/models/place/place.dart';
import 'package:paga_aqui/data/models/place/places_change.dart';
import 'package:paga_aqui/data/repositories/places/places_repository.dart';

part 'my_places_bloc.freezed.dart';
part 'my_places_event.dart';
part 'my_places_state.dart';

class MyPlacesBloc extends Bloc<MyPlacesEvent, MyPlacesState> {
  MyPlacesBloc({required PlacesRepository repository, required String userId})
    : _repository = repository,
      _userId = userId,
      super(const MyPlacesState()) {
    on<_MyPlacesEventStarted>(_onStarted);
    on<_MyPlacesEventRefreshRequested>(_onRefreshRequested);
    on<_MyPlacesEventSearchQueryChanged>(_onSearchQueryChanged);
    on<_MyPlacesEventUpdatePlaceRequested>(_onUpdatePlaceRequested);
    on<_MyPlacesEventUpdatePlaceHandled>(_onUpdatePlaceHandled);
    on<_MyPlacesEventHidePlaceRequested>(_onHidePlaceRequested);
    on<_MyPlacesEventHidePlaceHandled>(_onHidePlaceHandled);
    on<_MyPlacesEventPlacesChanged>(_onPlacesChanged);

    _changesSubscription = _repository.changes.listen(
      (change) => add(MyPlacesEvent.placesChanged(change: change)),
    );
  }

  final PlacesRepository _repository;
  final String _userId;
  late final StreamSubscription<PlacesChange> _changesSubscription;

  List<Place> _mineVisible(List<Place> places) => places
      .where((p) => !p.isHidden && p.createdBy == _userId)
      .toList(growable: false);

  List<Place> _filter(List<Place> places, String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return places;
    return places
        .where(
          (p) =>
              p.title.toLowerCase().contains(q) ||
              p.description.toLowerCase().contains(q),
        )
        .toList(growable: false);
  }

  MyPlacesState _withPlaces(List<Place> places, {String? query}) {
    final q = query ?? state.query;
    return state.copyWith(
      places: places,
      query: q,
      filteredPlaces: _filter(places, q),
    );
  }

  Future<void> _onStarted(
    _MyPlacesEventStarted event,
    Emitter<MyPlacesState> emit,
  ) async {
    emit(state.copyWith(load: const UnionState.loading()));
    final cached = _mineVisible(await _repository.loadCached());
    emit(
      _withPlaces(cached).copyWith(
        load: cached.isEmpty
            ? const UnionState.empty()
            : UnionState.data(cached),
      ),
    );
  }

  Future<void> _onRefreshRequested(
    _MyPlacesEventRefreshRequested event,
    Emitter<MyPlacesState> emit,
  ) async {
    if (state.refresh.isLoading) return;
    emit(state.copyWith(refresh: const UnionState.loading()));
    final result = await _repository.sync();
    if (result.isError) {
      emit(state.copyWith(refresh: result));
      return;
    }
    // List is refreshed via [PlacesChange.replaced].
    emit(
      state.copyWith(
        refresh: result.isEmpty
            ? const UnionState.empty()
            : UnionState.data(
                _mineVisible(result.isData ? result.data : const []),
              ),
      ),
    );
  }

  void _onSearchQueryChanged(
    _MyPlacesEventSearchQueryChanged event,
    Emitter<MyPlacesState> emit,
  ) {
    emit(_withPlaces(state.places, query: event.query));
  }

  Future<void> _onUpdatePlaceRequested(
    _MyPlacesEventUpdatePlaceRequested event,
    Emitter<MyPlacesState> emit,
  ) async {
    emit(state.copyWith(placeSave: const UnionState.loading()));
    final result = await _repository.update(
      id: event.id,
      title: event.title,
      description: event.description,
      lat: event.lat,
      lng: event.lng,
      types: event.types,
    );
    emit(state.copyWith(placeSave: result));
  }

  void _onUpdatePlaceHandled(
    _MyPlacesEventUpdatePlaceHandled event,
    Emitter<MyPlacesState> emit,
  ) {
    emit(state.copyWith(placeSave: const UnionState.initial()));
  }

  Future<void> _onHidePlaceRequested(
    _MyPlacesEventHidePlaceRequested event,
    Emitter<MyPlacesState> emit,
  ) async {
    emit(state.copyWith(placeHide: const UnionState.loading()));
    final result = await _repository.hide(event.placeId);
    emit(state.copyWith(placeHide: result));
  }

  void _onHidePlaceHandled(
    _MyPlacesEventHidePlaceHandled event,
    Emitter<MyPlacesState> emit,
  ) {
    emit(state.copyWith(placeHide: const UnionState.initial()));
  }

  void _onPlacesChanged(
    _MyPlacesEventPlacesChanged event,
    Emitter<MyPlacesState> emit,
  ) {
    event.change.when(
      removed: (placeId) {
        final next = [
          for (final p in state.places)
            if (p.id != placeId) p,
        ];
        emit(
          _withPlaces(next).copyWith(
            load: next.isEmpty
                ? const UnionState.empty()
                : UnionState.data(next),
          ),
        );
      },
      upserted: (place) {
        if (place.isHidden || place.createdBy != _userId) {
          final next = [
            for (final p in state.places)
              if (p.id != place.id) p,
          ];
          emit(
            _withPlaces(next).copyWith(
              load: next.isEmpty
                  ? const UnionState.empty()
                  : UnionState.data(next),
            ),
          );
          return;
        }
        final without = [
          for (final p in state.places)
            if (p.id != place.id) p,
        ];
        final next = [...without, place];
        emit(_withPlaces(next).copyWith(load: UnionState.data(next)));
      },
      replaced: (places) {
        final next = _mineVisible(places);
        emit(
          _withPlaces(next).copyWith(
            load: next.isEmpty
                ? const UnionState.empty()
                : UnionState.data(next),
          ),
        );
      },
    );
  }

  @override
  Future<void> close() {
    _changesSubscription.cancel();
    return super.close();
  }
}
