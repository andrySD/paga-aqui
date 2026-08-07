import 'dart:math' as math;

import 'package:latlong2/latlong.dart';

/// Deterministic Web Mercator / slippy-map math for the Cuba offline basemap.
///
/// Same formulas as OSM / flutter_map EPSG:3857 tile indexing. Use these
/// helpers (not ad-hoc math) so a given [LatLng] always resolves to the same
/// XYZ tile and TMS row in [MbtilesVectorTileProvider].
class CubaMapCoordinates {
  CubaMapCoordinates._();

  /// Slippy-map / XYZ tile column for [longitude] at integer [zoom].
  static double longitudeToTileX(double longitude, int zoom) {
    final n = 1 << zoom;
    return (longitude + 180.0) / 360.0 * n;
  }

  /// Slippy-map / XYZ tile row for [latitude] at integer [zoom] (y=0 is north).
  static double latitudeToTileY(double latitude, int zoom) {
    final n = 1 << zoom;
    final latRad = latitude * math.pi / 180.0;
    final sinLat = math.sin(latRad);
    // Equivalent to asinh(tan(lat)) without dart:math.asinh.
    final mercN = math.log((1 + sinLat) / (1 - sinLat)) / 2;
    return (1.0 - mercN / math.pi) / 2.0 * n;
  }

  /// Floor XYZ tile indices covering [point] at [zoom].
  static ({int z, int x, int y}) latLngToTile(LatLng point, int zoom) {
    assert(zoom >= 0 && zoom <= 30);
    final x = longitudeToTileX(point.longitude, zoom).floor();
    final y = latitudeToTileY(point.latitude, zoom).floor();
    final maxIndex = (1 << zoom) - 1;
    return (
      z: zoom,
      x: x.clamp(0, maxIndex),
      y: y.clamp(0, maxIndex),
    );
  }

  /// MBTiles TMS row for an XYZ [y] at [zoom].
  static int xyzToTmsY({required int xyzY, required int zoom}) {
    return ((1 << zoom) - 1) - xyzY;
  }

  /// Floor XYZ + TMS identity for [point] at [zoom].
  static ({int z, int x, int y, int tmsY}) latLngToMbtilesTile(
    LatLng point,
    int zoom,
  ) {
    final tile = latLngToTile(point, zoom);
    return (
      z: tile.z,
      x: tile.x,
      y: tile.y,
      tmsY: xyzToTmsY(xyzY: tile.y, zoom: zoom),
    );
  }
}

/// Well-known Cuba landmarks used as stable coordinate fixtures in tests.
abstract final class CubaLandmark {
  static const havana = LatLng(23.1136, -82.3666);
  static const santiago = LatLng(20.0219, -75.8267);
  static const camaguey = LatLng(21.3808, -77.9169);
  static const cienfuegos = LatLng(22.1498, -80.4403);
}
