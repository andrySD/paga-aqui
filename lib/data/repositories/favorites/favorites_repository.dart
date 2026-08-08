import 'package:paga_aqui/core/union_state/union_state.dart';
import 'package:paga_aqui/data/models/place/place.dart';

abstract class FavoritesRepository {
  /// Place IDs from the local cache for [userId] (empty if none).
  List<String> loadCachedIds(String userId);

  /// Resolve favorited places from the places cache (skips missing/hidden).
  Future<List<Place>> loadCachedPlaces(String userId);

  /// Fetch from cloud and replace the local ID cache.
  Future<UnionState<List<String>>> syncFromRemote(String userId);

  /// Cloud-first add; on success updates local cache.
  Future<UnionState<List<String>>> add(String userId, String placeId);

  /// Cloud-first remove; on success updates local cache.
  Future<UnionState<List<String>>> remove(String userId, String placeId);
}
