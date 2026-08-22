import 'package:paga_aqui/core/union_state/union_state.dart';
import 'package:paga_aqui/data/models/place/place.dart';
import 'package:paga_aqui/data/models/place/places_change.dart';

abstract class PlacesRepository {
  /// Places from the encrypted local cache (empty if none / corrupt).
  Future<List<Place>> loadCached();

  /// Whether the first-use refresh hint has been dismissed.
  bool get isRefreshHintSeen;

  Future<void> markRefreshHintSeen();

  /// Incremental mutations after successful remote + cache writes.
  Stream<PlacesChange> get changes;

  /// Fetches visible places from remote and replaces the local cache on success.
  /// Equivalent to [sync] with a full snapshot (ignores the incremental cursor).
  Future<UnionState<List<Place>>> fetchAll();

  /// Incremental sync from last cursor; bootstraps when no cursor exists.
  /// When [forceFull] is true, clears the cursor and replaces the cache with
  /// the server's current visible places (hidden rows are dropped).
  Future<UnionState<List<Place>>> sync({bool forceFull = false});

  Future<UnionState<Place>> insert({
    required String title,
    required String description,
    required double lat,
    required double lng,
    List<PlaceType> types = const [],
  });

  Future<UnionState<Place>> update({
    required String id,
    required String title,
    required String description,
    required double lat,
    required double lng,
    List<PlaceType> types = const [],
  });

  /// Soft-hide: remote `is_hidden = true`, upsert cache, emit [PlacesChange.removed].
  Future<UnionState<Place>> hide(String id);

  /// Local-only: drop owned places from cache after a remote bulk hide.
  /// Emits [PlacesChange.replaced] with the remaining visible list. No network.
  Future<void> hideOwnedInCache(String userId);

  /// Report a place; upserts cache and emits [PlacesChange.upserted] on success.
  Future<UnionState<Place>> report(String placeId);
}
