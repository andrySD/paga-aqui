import 'package:paga_aqui/core/union_state/union_state.dart';
import 'package:paga_aqui/data/models/place/place.dart';

abstract class PlacesRepository {
  /// Places from the encrypted local cache (empty if none / corrupt).
  Future<List<Place>> loadCached();

  /// Whether the first-use refresh hint has been dismissed.
  bool get isRefreshHintSeen;

  Future<void> markRefreshHintSeen();

  /// Fetches from remote and replaces the local cache on success.
  Future<UnionState<List<Place>>> fetchAll();

  Future<UnionState<Place>> insert({
    required String title,
    required String description,
    required double lat,
    required double lng,
  });
}
