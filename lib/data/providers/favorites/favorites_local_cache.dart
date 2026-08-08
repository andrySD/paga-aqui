import 'package:shared_preferences/shared_preferences.dart';

/// Per-user local cache of favorited place IDs (UI source of truth).
class FavoritesLocalCache {
  FavoritesLocalCache({required SharedPreferences prefs}) : _prefs = prefs;

  final SharedPreferences _prefs;

  static String _key(String userId) => 'favorite_place_ids_$userId';

  List<String> read(String userId) {
    final raw = _prefs.getStringList(_key(userId));
    if (raw == null || raw.isEmpty) return const [];
    return List<String>.unmodifiable(raw);
  }

  Future<void> write(String userId, List<String> placeIds) async {
    await _prefs.setStringList(_key(userId), placeIds);
  }

  Future<void> clear(String userId) async {
    await _prefs.remove(_key(userId));
  }
}
