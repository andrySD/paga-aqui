import 'package:paga_aqui/core/errors/app_error_mapper.dart';
import 'package:paga_aqui/core/union_state/union_state.dart';
import 'package:paga_aqui/data/models/place/place.dart';
import 'package:paga_aqui/data/providers/favorites/favorites_local_cache.dart';
import 'package:paga_aqui/data/providers/favorites/favorites_provider.dart';
import 'package:paga_aqui/data/repositories/favorites/favorites_repository.dart';
import 'package:paga_aqui/data/repositories/places/places_repository.dart';

class FavoritesRepositoryImpl implements FavoritesRepository {
  FavoritesRepositoryImpl(
    this._provider,
    this._localCache,
    this._placesRepository,
  );

  final FavoritesProvider _provider;
  final FavoritesLocalCache _localCache;
  final PlacesRepository _placesRepository;

  @override
  List<String> loadCachedIds(String userId) => _localCache.read(userId);

  @override
  Future<List<Place>> loadCachedPlaces(String userId) async {
    final ids = _localCache.read(userId);
    if (ids.isEmpty) return const [];

    final byId = {
      for (final place in await _placesRepository.loadCached())
        if (!place.isHidden) place.id: place,
    };

    return [
      for (final id in ids)
        if (byId.containsKey(id)) byId[id]!,
    ];
  }

  @override
  Future<UnionState<List<String>>> syncFromRemote(String userId) async {
    try {
      final ids = await _provider.fetchAll();
      await _localCache.write(userId, ids);
      if (ids.isEmpty) {
        return const UnionState.empty();
      }
      return UnionState.data(ids);
    } catch (e) {
      final appError = appErrorFromObject(e);
      return UnionState.error(code: appError.code, message: e.toString());
    }
  }

  @override
  Future<UnionState<List<String>>> add(String userId, String placeId) async {
    try {
      await _provider.insert(placeId);
      final current = _localCache.read(userId);
      final next = [
        placeId,
        for (final id in current)
          if (id != placeId) id,
      ];
      await _localCache.write(userId, next);
      return UnionState.data(next);
    } catch (e) {
      final appError = appErrorFromObject(e);
      return UnionState.error(code: appError.code, message: e.toString());
    }
  }

  @override
  Future<UnionState<List<String>>> remove(String userId, String placeId) async {
    try {
      await _provider.delete(placeId);
      final next = [
        for (final id in _localCache.read(userId))
          if (id != placeId) id,
      ];
      await _localCache.write(userId, next);
      if (next.isEmpty) {
        return const UnionState.empty();
      }
      return UnionState.data(next);
    } catch (e) {
      final appError = appErrorFromObject(e);
      return UnionState.error(code: appError.code, message: e.toString());
    }
  }
}
