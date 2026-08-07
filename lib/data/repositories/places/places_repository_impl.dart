import 'package:paga_aqui/core/errors/app_error_mapper.dart';
import 'package:paga_aqui/core/union_state/union_state.dart';
import 'package:paga_aqui/data/models/place/place.dart';
import 'package:paga_aqui/data/providers/places/places_local_cache.dart';
import 'package:paga_aqui/data/providers/places/places_provider.dart';
import 'package:paga_aqui/data/repositories/places/places_repository.dart';

class PlacesRepositoryImpl implements PlacesRepository {
  PlacesRepositoryImpl(this._provider, this._localCache);

  final PlacesProvider _provider;
  final PlacesLocalCache _localCache;

  @override
  Future<List<Place>> loadCached() => _localCache.read();

  @override
  bool get isRefreshHintSeen => _localCache.isRefreshHintSeen;

  @override
  Future<void> markRefreshHintSeen() => _localCache.markRefreshHintSeen();

  @override
  Future<UnionState<List<Place>>> fetchAll() async {
    try {
      final rows = await _provider.fetchAll();
      final places = rows.map(Place.fromJson).toList(growable: false);
      await _localCache.write(places);
      if (places.isEmpty) {
        return const UnionState.empty();
      }
      return UnionState.data(places);
    } catch (e) {
      final appError = appErrorFromObject(e);
      return UnionState.error(code: appError.code, message: e.toString());
    }
  }

  @override
  Future<UnionState<Place>> insert({
    required String title,
    required String description,
    required double lat,
    required double lng,
  }) async {
    try {
      final row = await _provider.insert(
        title: title,
        description: description,
        lat: lat,
        lng: lng,
      );
      final place = Place.fromJson(row);
      await _localCache.upsert(place);
      return UnionState.data(place);
    } catch (e) {
      final appError = appErrorFromObject(e);
      return UnionState.error(code: appError.code, message: e.toString());
    }
  }
}
