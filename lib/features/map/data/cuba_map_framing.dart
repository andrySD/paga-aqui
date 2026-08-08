/// Cuba map framing constants shared by the Mapsforge PlatformView bridge.
///
/// Engine-agnostic: camera clamp, initial framing, and zoom limits.
class CubaMapFraming {
  CubaMapFraming._();

  static const centerLat = 21.5;
  static const centerLng = -79.5;

  /// Fallback / floor for bounds fit. Portrait phones otherwise feel too far.
  static const initialZoom = 6.2;

  /// Camera zoom when focusing a place from Favorites (street / block level).
  static const placeFocusZoom = 17.5;

  static const minZoom = 5.0;
  static const maxZoom = 21.0;

  /// Coverage for camera clamp (Cuba).
  static const west = -85.0;
  static const south = 19.7;
  static const east = -74.0;
  static const north = 23.4;
}

/// Well-known Cuba landmarks used as stable coordinate fixtures in tests.
abstract final class CubaLandmark {
  static const havanaLat = 23.1136;
  static const havanaLng = -82.3666;
  static const santiagoLat = 20.0219;
  static const santiagoLng = -75.8267;
  static const camagueyLat = 21.3808;
  static const camagueyLng = -77.9169;
  static const cienfuegosLat = 22.1498;
  static const cienfuegosLng = -80.4403;
}
