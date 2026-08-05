abstract class GeoPointsProvider {
  Future<List<Map<String, dynamic>>> fetchAll();

  Future<Map<String, dynamic>> insert({
    required double lat,
    required double lng,
  });
}
