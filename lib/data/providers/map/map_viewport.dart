import 'package:paga_aqui/features/map/data/cuba_map_framing.dart';

/// Valid camera state for the Cuba map.
final class MapViewport {
  const MapViewport._({
    required this.lat,
    required this.lng,
    required this.zoom,
  });

  final double lat;
  final double lng;
  final double zoom;

  /// Creates a viewport only when all values are finite and inside Cuba.
  static MapViewport? tryCreate({
    required double lat,
    required double lng,
    required double zoom,
  }) {
    if (!lat.isFinite ||
        !lng.isFinite ||
        !zoom.isFinite ||
        lat < CubaMapFraming.south ||
        lat > CubaMapFraming.north ||
        lng < CubaMapFraming.west ||
        lng > CubaMapFraming.east ||
        zoom < CubaMapFraming.minZoom ||
        zoom > CubaMapFraming.maxZoom) {
      return null;
    }
    return MapViewport._(lat: lat, lng: lng, zoom: zoom);
  }

  /// Decodes an untrusted platform response containing lat/lng/zoom fields.
  static MapViewport? tryParse({
    required Object? lat,
    required Object? lng,
    required Object? zoom,
  }) {
    if (lat is! num || lng is! num || zoom is! num) return null;
    return tryCreate(
      lat: lat.toDouble(),
      lng: lng.toDouble(),
      zoom: zoom.toDouble(),
    );
  }

  /// Decodes the versioned record stored by [MapViewportLocalCache].
  static MapViewport? fromJson(Object? raw) {
    if (raw is! Map || raw['version'] is! int || raw['version'] != 1) {
      return null;
    }
    return tryParse(lat: raw['lat'], lng: raw['lng'], zoom: raw['zoom']);
  }

  Map<String, Object> toJson() => <String, Object>{
    'version': 1,
    'lat': lat,
    'lng': lng,
    'zoom': zoom,
  };

  @override
  bool operator ==(Object other) {
    return other is MapViewport &&
        other.lat == lat &&
        other.lng == lng &&
        other.zoom == zoom;
  }

  @override
  int get hashCode => Object.hash(lat, lng, zoom);
}
