abstract class FavoritesProvider {
  /// Place IDs favorited by the current user.
  Future<List<String>> fetchAll();

  Future<void> insert(String placeId);

  Future<void> delete(String placeId);
}
