import 'dart:convert';

import 'package:paga_aqui/data/providers/map/map_viewport.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Local-only persistence for the last valid map camera.
class MapViewportLocalCache {
  MapViewportLocalCache({required SharedPreferences prefs}) : _prefs = prefs;

  static const storageKey = 'map_viewport_v1';

  final SharedPreferences _prefs;

  /// Returns null for missing, malformed, incomplete, or unsafe records.
  MapViewport? read() {
    final encoded = _prefs.getString(storageKey);
    if (encoded == null || encoded.isEmpty) return null;

    try {
      return MapViewport.fromJson(jsonDecode(encoded));
    } catch (_) {
      return null;
    }
  }

  /// Invalid input is a no-op so a valid saved viewport is never cleared.
  Future<void> write(MapViewport? viewport) async {
    if (viewport == null) return;
    await _prefs.setString(storageKey, jsonEncode(viewport.toJson()));
  }
}
