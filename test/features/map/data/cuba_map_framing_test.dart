import 'package:flutter_test/flutter_test.dart';
import 'package:paga_aqui/data/providers/map/map_viewport.dart';
import 'package:paga_aqui/features/map/data/cuba_map_framing.dart';
import 'package:paga_aqui/features/map/presentation/map_page.dart';

void main() {
  group('CubaMapFraming', () {
    test('camera constants match the shipped Cuba framing', () {
      expect(CubaMapFraming.centerLat, 21.5);
      expect(CubaMapFraming.centerLng, -79.5);
      expect(CubaMapFraming.initialZoom, 6.2);
      expect(CubaMapFraming.placeFocusZoom, 17.5);
      expect(CubaMapFraming.minZoom, 5.0);
      expect(CubaMapFraming.maxZoom, 21.0);
      expect(CubaMapFraming.west, -85.0);
      expect(CubaMapFraming.south, 19.7);
      expect(CubaMapFraming.east, -74.0);
      expect(CubaMapFraming.north, 23.4);
    });

    test('MapPage framing aliases stay aligned', () {
      expect(MapPage.centerLat, CubaMapFraming.centerLat);
      expect(MapPage.centerLng, CubaMapFraming.centerLng);
      expect(MapPage.initialZoom, CubaMapFraming.initialZoom);
      expect(MapPage.initialZoom, greaterThan(CubaMapFraming.minZoom));
    });

    test('landmarks stay inside Cuba camera bounds', () {
      bool inside(double lat, double lng) {
        return lat >= CubaMapFraming.south &&
            lat <= CubaMapFraming.north &&
            lng >= CubaMapFraming.west &&
            lng <= CubaMapFraming.east;
      }

      expect(inside(CubaLandmark.havanaLat, CubaLandmark.havanaLng), isTrue);
      expect(inside(CubaLandmark.santiagoLat, CubaLandmark.santiagoLng), isTrue);
      expect(inside(CubaLandmark.camagueyLat, CubaLandmark.camagueyLng), isTrue);
      expect(
        inside(CubaLandmark.cienfuegosLat, CubaLandmark.cienfuegosLng),
        isTrue,
      );
    });

    test('viewport validation accepts inclusive boundaries', () {
      expect(
        MapViewport.tryCreate(
          lat: CubaMapFraming.south,
          lng: CubaMapFraming.west,
          zoom: CubaMapFraming.minZoom,
        ),
        isNotNull,
      );
      expect(
        MapViewport.tryCreate(
          lat: CubaMapFraming.north,
          lng: CubaMapFraming.east,
          zoom: CubaMapFraming.maxZoom,
        ),
        isNotNull,
      );
    });

    test('viewport validation rejects non-finite and out-of-range values', () {
      expect(
        MapViewport.tryCreate(lat: double.nan, lng: -79.5, zoom: 6.2),
        isNull,
      );
      expect(
        MapViewport.tryCreate(lat: 21.5, lng: double.infinity, zoom: 6.2),
        isNull,
      );
      expect(MapViewport.tryCreate(lat: 19.699, lng: -79.5, zoom: 6.2), isNull);
      expect(
        MapViewport.tryCreate(lat: 21.5, lng: -79.5, zoom: 21.001),
        isNull,
      );
    });
  });
}
