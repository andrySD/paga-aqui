abstract class PlacesProvider {
  Future<List<Map<String, dynamic>>> fetchAll();

  Future<Map<String, dynamic>> insert({
    required String title,
    required String description,
    required double lat,
    required double lng,
  });
}
