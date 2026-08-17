import 'package:paga_aqui/data/models/place/place_type.dart';
import 'package:paga_aqui/data/models/place/places_sync_result.dart';

abstract class PlacesProvider {
  Future<List<Map<String, dynamic>>> fetchAll();

  /// Incremental sync: [since] null bootstraps all visible places.
  Future<PlacesSyncResult> syncSince(DateTime? since);

  Future<Map<String, dynamic>> insert({
    required String title,
    required String description,
    required double lat,
    required double lng,
    List<PlaceType> types = const [],
  });

  Future<Map<String, dynamic>> update({
    required String id,
    required String title,
    required String description,
    required double lat,
    required double lng,
    List<PlaceType> types = const [],
  });

  /// Soft-hide: sets `is_hidden = true` (no hard DELETE).
  Future<Map<String, dynamic>> hide(String id);

  /// Inserts a report for [placeId] and returns the updated place row.
  Future<Map<String, dynamic>> report(String placeId);
}
