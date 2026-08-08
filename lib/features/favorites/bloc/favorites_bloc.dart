import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:paga_aqui/core/union_state/union_state.dart';
import 'package:paga_aqui/data/models/place/place.dart';
import 'package:paga_aqui/data/models/place/places_change.dart';
import 'package:paga_aqui/data/repositories/favorites/favorites_repository.dart';
import 'package:paga_aqui/data/repositories/places/places_repository.dart';

part 'favorites_bloc.freezed.dart';
part 'favorites_event.dart';
part 'favorites_state.dart';

class FavoritesBloc extends Bloc<FavoritesEvent, FavoritesState> {
  FavoritesBloc({
    required FavoritesRepository repository,
    required PlacesRepository placesRepository,
  })  : _repository = repository,
        _placesRepository = placesRepository,
        super(const FavoritesState()) {
    on<_FavoritesEventAuthChanged>(_onAuthChanged);
    on<_FavoritesEventSyncRequested>(_onSyncRequested);
    on<_FavoritesEventRefreshRequested>(_onRefreshRequested);
    on<_FavoritesEventToggleRequested>(_onToggleRequested);
    on<_FavoritesEventToggleHandled>(_onToggleHandled);
    on<_FavoritesEventPlacesCacheChanged>(_onPlacesCacheChanged);

    _placesSubscription = _placesRepository.changes.listen(
      (_) => add(const FavoritesEvent.placesCacheChanged()),
    );
  }

  final FavoritesRepository _repository;
  final PlacesRepository _placesRepository;
  late final StreamSubscription<PlacesChange> _placesSubscription;

  @override
  Future<void> close() async {
    await _placesSubscription.cancel();
    return super.close();
  }

  Future<void> _onAuthChanged(
    _FavoritesEventAuthChanged event,
    Emitter<FavoritesState> emit,
  ) async {
    final userId = event.userId;
    if (userId == null || userId.isEmpty) {
      emit(const FavoritesState());
      return;
    }

    final ids = _repository.loadCachedIds(userId);
    final places = await _repository.loadCachedPlaces(userId);
    emit(
      FavoritesState(
        userId: userId,
        favoritePlaceIds: ids,
        places: places,
        load: ids.isEmpty
            ? const UnionState.empty()
            : UnionState.data(ids),
      ),
    );

    add(const FavoritesEvent.syncRequested());
  }

  Future<void> _onSyncRequested(
    _FavoritesEventSyncRequested event,
    Emitter<FavoritesState> emit,
  ) async {
    final userId = state.userId;
    if (userId == null || userId.isEmpty) return;
    if (state.load.isLoading || state.refresh.isLoading) return;

    emit(state.copyWith(load: const UnionState.loading()));
    final result = await _repository.syncFromRemote(userId);
    if (state.userId != userId) return;

    if (result.isError) {
      // Keep existing local favorites on sync failure.
      final places = await _repository.loadCachedPlaces(userId);
      if (state.userId != userId) return;
      emit(
        state.copyWith(
          places: places,
          load: state.favoritePlaceIds.isEmpty
              ? result
              : UnionState.data(state.favoritePlaceIds),
        ),
      );
      return;
    }

    final ids = result.isEmpty
        ? const <String>[]
        : (result.isData ? result.data : const <String>[]);
    final places = await _repository.loadCachedPlaces(userId);
    if (state.userId != userId) return;
    emit(
      state.copyWith(
        favoritePlaceIds: ids,
        places: places,
        load: ids.isEmpty ? const UnionState.empty() : UnionState.data(ids),
      ),
    );
  }

  Future<void> _onRefreshRequested(
    _FavoritesEventRefreshRequested event,
    Emitter<FavoritesState> emit,
  ) async {
    final userId = state.userId;
    if (userId == null || userId.isEmpty) return;
    if (state.refresh.isLoading || state.load.isLoading) return;

    emit(state.copyWith(refresh: const UnionState.loading()));
    final result = await _repository.syncFromRemote(userId);
    if (state.userId != userId) return;

    if (result.isError) {
      // Keep existing local favorites on refresh failure.
      final places = await _repository.loadCachedPlaces(userId);
      if (state.userId != userId) return;
      emit(
        state.copyWith(
          places: places,
          refresh: result,
        ),
      );
      return;
    }

    final ids = result.isEmpty
        ? const <String>[]
        : (result.isData ? result.data : const <String>[]);
    final places = await _repository.loadCachedPlaces(userId);
    if (state.userId != userId) return;
    emit(
      state.copyWith(
        favoritePlaceIds: ids,
        places: places,
        load: ids.isEmpty ? const UnionState.empty() : UnionState.data(ids),
        refresh: result,
      ),
    );
  }

  Future<void> _onToggleRequested(
    _FavoritesEventToggleRequested event,
    Emitter<FavoritesState> emit,
  ) async {
    final userId = state.userId;
    if (userId == null || userId.isEmpty) return;
    if (state.toggle.isLoading) return;

    final placeId = event.placeId;
    final wasFavorite = state.isFavorite(placeId);
    emit(
      state.copyWith(
        toggle: const UnionState.loading(),
        togglingPlaceId: placeId,
        toggleAdded: !wasFavorite,
      ),
    );

    final result = wasFavorite
        ? await _repository.remove(userId, placeId)
        : await _repository.add(userId, placeId);

    if (result.isError) {
      emit(
        state.copyWith(
          toggle: UnionState.error(
            code: result.errorCode,
            message: result.errorMessage,
          ),
        ),
      );
      return;
    }

    final ids = result.isEmpty
        ? const <String>[]
        : (result.isData ? result.data : const <String>[]);
    final places = await _repository.loadCachedPlaces(userId);
    emit(
      state.copyWith(
        favoritePlaceIds: ids,
        places: places,
        load: ids.isEmpty ? const UnionState.empty() : UnionState.data(ids),
        toggle: UnionState.data(!wasFavorite),
        toggleAdded: !wasFavorite,
      ),
    );
  }

  void _onToggleHandled(
    _FavoritesEventToggleHandled event,
    Emitter<FavoritesState> emit,
  ) {
    emit(
      state.copyWith(
        toggle: const UnionState.initial(),
        togglingPlaceId: null,
      ),
    );
  }

  Future<void> _onPlacesCacheChanged(
    _FavoritesEventPlacesCacheChanged event,
    Emitter<FavoritesState> emit,
  ) async {
    final userId = state.userId;
    if (userId == null || userId.isEmpty) return;
    final places = await _repository.loadCachedPlaces(userId);
    emit(state.copyWith(places: places));
  }
}
