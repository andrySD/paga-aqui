abstract class PlacesProvider {
  Future<List<Map<String, dynamic>>> fetchAll();

  Future<Map<String, dynamic>> insert({
    required String title,
    required String description,
    required double lat,
    required double lng,
  });

  Future<Map<String, dynamic>> update({
    required String id,
    required String title,
    required String description,
    required double lat,
    required double lng,
  });

  /// Soft-hide: sets `is_hidden = true` (no hard DELETE).
  Future<Map<String, dynamic>> hide(String id);

  /// Inserts a report for [placeId] and returns the updated place row.
  Future<Map<String, dynamic>> report(String placeId);
}
