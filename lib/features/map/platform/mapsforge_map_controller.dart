import 'package:flutter/services.dart';
import 'package:latlong2/latlong.dart';
import 'package:paga_aqui/data/models/place/place.dart';
import 'package:paga_aqui/data/providers/map/map_viewport.dart';

/// Dart side of the per-view Mapsforge MethodChannel.
class MapsforgeMapController {
  MapsforgeMapController({
    required int viewId,
    BinaryMessenger? binaryMessenger,
  }) : _channel = MethodChannel(
         'com.asddev.paga_aqui/mapsforge_map_$viewId',
         const StandardMethodCodec(),
         binaryMessenger,
       ) {
    _channel.setMethodCallHandler(_onMethodCall);
  }

  final MethodChannel _channel;

  VoidCallback? onMapReady;
  void Function(String code, String message)? onMapError;
  void Function(double lat, double lng)? onMapTap;
  void Function(String placeId)? onMarkerTap;

  Future<void> setPlaces(List<Place> places) {
    return _channel.invokeMethod<void>('setPlaces', [
      for (final place in places) _placePayload(place),
    ]);
  }

  Future<void> setRouteGeometry(List<LatLng> points, {required int color}) {
    return _channel.invokeMethod<void>('setRouteGeometry', <String, Object?>{
      'color': color,
      'points': [
        for (final point in points)
          <String, double>{'lat': point.latitude, 'lng': point.longitude},
      ],
    });
  }

  Future<void> clearRouteGeometry() =>
      _channel.invokeMethod<void>('clearRouteGeometry');

  Future<void> setRouteDestination({
    required String title,
    required double lat,
    required double lng,
  }) {
    return _channel.invokeMethod<void>('setRouteDestination', <String, Object?>{
      'id': '__route_destination__',
      'title': title,
      'lat': lat,
      'lng': lng,
    });
  }

  Future<void> clearRouteDestination() =>
      _channel.invokeMethod<void>('clearRouteDestination');

  Future<void> removePlace(String placeId) {
    return _channel.invokeMethod<void>('removePlace', placeId);
  }

  Future<void> upsertPlace(Place place) {
    return _channel.invokeMethod<void>('upsertPlace', _placePayload(place));
  }

  Map<String, Object?> _placePayload(Place place) => <String, Object?>{
    'id': place.id,
    'title': place.title,
    'lat': place.lat,
    'lng': place.lng,
    'needsAttention': place.needsCreatorAttention,
  };

  Future<void> zoomBy(double delta) {
    return _channel.invokeMethod<void>('zoomBy', <String, Object?>{
      'delta': delta,
    });
  }

  /// Reads the native camera, returning null for any malformed or failed
  /// platform response.
  Future<MapViewport?> getCamera() async {
    try {
      final raw = await _channel.invokeMethod<Object?>('getCamera');
      if (raw is! Map) return null;
      return MapViewport.tryParse(
        lat: raw['lat'],
        lng: raw['lng'],
        zoom: raw['zoom'],
      );
    } catch (_) {
      return null;
    }
  }

  /// Centers the camera on WGS84 [lat]/[lng], optionally setting [zoom].
  ///
  /// When [animate] is true the recenter is smoothly animated (used for live
  /// location follow) instead of jumping instantly.
  Future<void> moveTo({
    required double lat,
    required double lng,
    double? zoom,
    bool animate = false,
  }) {
    return _channel.invokeMethod<void>('moveTo', <String, Object?>{
      'lat': lat,
      'lng': lng,
      'zoom': ?zoom,
      'animate': animate,
    });
  }

  /// Shows/moves the user-location marker at WGS84 [lat]/[lng].
  ///
  /// [color]/[ring] are ARGB ints from [AppColorScheme]; [accuracy] (meters)
  /// draws a translucent accuracy halo when provided. Optional [heading]
  /// (degrees clockwise from north) renders a directional arrow instead of a
  /// plain disc.
  Future<void> setUserLocation({
    required double lat,
    required double lng,
    required int color,
    required int ring,
    double? accuracy,
    double? heading,
  }) {
    return _channel.invokeMethod<void>('setUserLocation', <String, Object?>{
      'lat': lat,
      'lng': lng,
      'color': color,
      'ring': ring,
      'accuracy': ?accuracy,
      'heading': ?heading,
    });
  }

  /// Fast path: update only the arrow bearing (skips accuracy-halo rebuild).
  Future<void> setUserHeading(double? heading) {
    return _channel.invokeMethod<void>('setUserHeading', <String, Object?>{
      'heading': ?heading,
    });
  }

  /// Removes the user-location marker (e.g. when the fix is no longer valid).
  Future<void> clearUserLocation() =>
      _channel.invokeMethod<void>('clearUserLocation');

  Future<void> reload() => _channel.invokeMethod<void>('reload');

  Future<void> setRenderTheme({required bool dark}) {
    return _channel.invokeMethod<void>('setRenderTheme', <String, Object?>{
      'dark': dark,
    });
  }

  Future<void> setMarkerStyle({
    required int markerColor,
    required int attentionMarkerColor,
    required int labelBackground,
    required int labelForeground,
    required int shadowColor,
  }) {
    return _channel.invokeMethod<void>('setMarkerStyle', <String, Object?>{
      'markerColor': markerColor,
      'attentionMarkerColor': attentionMarkerColor,
      'labelBackground': labelBackground,
      'labelForeground': labelForeground,
      'shadowColor': shadowColor,
    });
  }

  Future<void> _onMethodCall(MethodCall call) async {
    switch (call.method) {
      case 'mapReady':
        onMapReady?.call();
      case 'mapError':
        final args = call.arguments;
        if (args is Map) {
          onMapError?.call(
            args['code']?.toString() ?? 'mapTileLoadError',
            args['message']?.toString() ?? '',
          );
        } else {
          onMapError?.call('mapTileLoadError', '');
        }
      case 'mapTap':
        final args = call.arguments;
        if (args is Map) {
          final lat = (args['lat'] as num?)?.toDouble();
          final lng = (args['lng'] as num?)?.toDouble();
          if (lat != null && lng != null) {
            onMapTap?.call(lat, lng);
          }
        }
      case 'markerTap':
        final args = call.arguments;
        if (args is Map) {
          final placeId = args['placeId']?.toString();
          if (placeId != null && placeId.isNotEmpty) {
            onMarkerTap?.call(placeId);
          }
        }
    }
  }

  void dispose() {
    _channel.setMethodCallHandler(null);
    onMapReady = null;
    onMapError = null;
    onMapTap = null;
    onMarkerTap = null;
  }
}
