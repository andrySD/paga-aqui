import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:mbtiles/mbtiles.dart';
import 'package:paga_aqui/features/map/data/cuba_basemap.dart';
import 'package:paga_aqui/features/map/data/cuba_map_coordinates.dart';
import 'package:paga_aqui/features/map/data/mbtiles_vector_tile_provider.dart';
import 'package:paga_aqui/features/map/presentation/map_page.dart';
import 'package:vector_map_tiles/vector_map_tiles.dart';

/// Golden LatLng → XYZ/TMS identities for landmarks on the cropped Shortbread
/// asset. If any of these drift, places would appear on the wrong local tile.
const _landmarkTiles = <(String, LatLng, int, int, int, int)>[
  // name, point, z, x, y, tmsY
  ('Havana', CubaLandmark.havana, 7, 34, 55, 72),
  ('Havana', CubaLandmark.havana, 10, 277, 444, 579),
  ('Havana', CubaLandmark.havana, 12, 1110, 1777, 2318),
  ('Havana', CubaLandmark.havana, 14, 4443, 7110, 9273),
  ('Santiago', CubaLandmark.santiago, 7, 37, 56, 71),
  ('Santiago', CubaLandmark.santiago, 10, 296, 453, 570),
  ('Santiago', CubaLandmark.santiago, 12, 1185, 1815, 2280),
  ('Santiago', CubaLandmark.santiago, 14, 4741, 7261, 9122),
  ('Camaguey', CubaLandmark.camaguey, 7, 36, 56, 71),
  ('Camaguey', CubaLandmark.camaguey, 10, 290, 449, 574),
  ('Camaguey', CubaLandmark.camaguey, 12, 1161, 1798, 2297),
  ('Camaguey', CubaLandmark.camaguey, 14, 4645, 7195, 9188),
  ('Cienfuegos', CubaLandmark.cienfuegos, 7, 35, 55, 72),
  ('Cienfuegos', CubaLandmark.cienfuegos, 10, 283, 447, 576),
  ('Cienfuegos', CubaLandmark.cienfuegos, 12, 1132, 1789, 2306),
  ('Cienfuegos', CubaLandmark.cienfuegos, 14, 4531, 7157, 9226),
  ('cubaCenter', MapPage.cubaCenter, 7, 35, 56, 71),
  ('cubaCenter', MapPage.cubaCenter, 10, 285, 449, 574),
  ('cubaCenter', MapPage.cubaCenter, 12, 1143, 1797, 2298),
  ('cubaCenter', MapPage.cubaCenter, 14, 4573, 7189, 9194),
];

/// SHA-256 (16 hex chars) of the **decompressed** PBF the provider returns.
const _landmarkTileSha16 = <(String, int, String)>[
  ('Havana', 7, 'c99136e3fb4eb39d'),
  ('Havana', 10, 'a7accea3e31edfa3'),
  ('Havana', 12, '8fb9d170a7de1a7b'),
  ('Havana', 14, '2fe6eaedb70fc7e4'),
  ('Santiago', 7, '49e1909952ed4e62'),
  ('Santiago', 10, 'bdf467a431fcdcc5'),
  ('Santiago', 12, 'a589c63e70fe8390'),
  ('Santiago', 14, 'd84fbaf38b99727d'),
  ('Camaguey', 7, 'fa9a28f2a15196fd'),
  ('Camaguey', 10, 'f1aee3489bb765ce'),
  ('Camaguey', 12, '20eb52b5e384f51d'),
  ('Camaguey', 14, '935a5f9737010e68'),
  ('Cienfuegos', 7, '4fe14150a07114c4'),
  ('Cienfuegos', 10, '8f8c7029ccbc92cb'),
  ('Cienfuegos', 12, '326fa464c4fa6af8'),
  ('Cienfuegos', 14, 'af927fa6cc661b6f'),
  ('cubaCenter', 7, '4f7ee3f35256a5ba'),
  ('cubaCenter', 10, 'c2be10f8d1801f7b'),
  ('cubaCenter', 12, '2fb61dfec8420b0c'),
  ('cubaCenter', 14, '9e839a6dd45b7c07'),
];

void main() {
  group('CubaMapCoordinates — deterministic LatLng → tile', () {
    test('same LatLng always yields the same XYZ at every zoom', () {
      for (final (name, point, z, x, y, tmsY) in _landmarkTiles) {
        final once = CubaMapCoordinates.latLngToTile(point, z);
        final twice = CubaMapCoordinates.latLngToTile(point, z);
        expect(once, twice, reason: '$name z$z must be stable');
        expect(
          (once.z, once.x, once.y),
          (z, x, y),
          reason: '$name z$z golden XYZ',
        );
        expect(
          CubaMapCoordinates.xyzToTmsY(xyzY: once.y, zoom: z),
          tmsY,
          reason: '$name z$z golden TMS',
        );
      }
    });

    test('latLngToMbtilesTile matches provider XYZ→TMS conversion', () {
      for (final (name, point, z, x, y, tmsY) in _landmarkTiles) {
        final tile = CubaMapCoordinates.latLngToMbtilesTile(point, z);
        expect(tile.x, x, reason: name);
        expect(tile.y, y, reason: name);
        expect(tile.tmsY, tmsY, reason: name);
        expect(
          MbtilesVectorTileProvider.xyzToTmsY(xyzY: tile.y, zoom: z),
          tile.tmsY,
        );
      }
    });

    test('tiny coordinate jitter does not flip landmark tiles at z10', () {
      const base = CubaLandmark.havana;
      for (final d in [-1e-6, 0.0, 1e-6]) {
        final tile = CubaMapCoordinates.latLngToTile(
          LatLng(base.latitude + d, base.longitude + d),
          10,
        );
        expect((tile.x, tile.y), (277, 444));
      }
    });

    test('all landmarks stay inside Cuba camera bounds', () {
      final bounds = MapPage.cubaBounds;
      for (final point in [
        CubaLandmark.havana,
        CubaLandmark.santiago,
        CubaLandmark.camaguey,
        CubaLandmark.cienfuegos,
        MapPage.cubaCenter,
      ]) {
        expect(bounds.contains(point), isTrue, reason: '$point');
      }
    });
  });

  group('flutter_map EPSG:3857 — same LatLng → same screen point', () {
    late MapCamera camera;

    setUp(() {
      camera = MapCamera(
        crs: const Epsg3857(),
        center: MapPage.cubaCenter,
        zoom: MapPage.initialZoom,
        rotation: 0,
        nonRotatedSize: const Size(390, 844),
        minZoom: CubaBasemap.minZoom,
        maxZoom: CubaBasemap.maxZoom,
      );
    });

    test('project → unproject round-trips landmarks within 1e-9°', () {
      for (final point in [
        CubaLandmark.havana,
        CubaLandmark.santiago,
        CubaLandmark.camaguey,
        CubaLandmark.cienfuegos,
        MapPage.cubaCenter,
      ]) {
        final projected = camera.projectAtZoom(point);
        final back = camera.unprojectAtZoom(projected);
        expect(back.latitude, closeTo(point.latitude, 1e-9));
        expect(back.longitude, closeTo(point.longitude, 1e-9));
      }
    });

    test('screen offsets are identical across repeated projections', () {
      for (final point in [
        CubaLandmark.havana,
        CubaLandmark.santiago,
        MapPage.cubaCenter,
      ]) {
        final a = camera.latLngToScreenOffset(point);
        final b = camera.latLngToScreenOffset(point);
        expect(a, b);
        expect(a.dx.isFinite, isTrue);
        expect(a.dy.isFinite, isTrue);
      }
    });

    test('landmark screen offsets stay stable at initial framing', () {
      final havana = camera.latLngToScreenOffset(CubaLandmark.havana);
      final santiago = camera.latLngToScreenOffset(CubaLandmark.santiago);
      final center = camera.latLngToScreenOffset(MapPage.cubaCenter);

      // Center sits on the canvas midpoint for this framing.
      expect(center, const Offset(195, 422));

      // Same camera, same points → same pixels, always.
      for (var i = 0; i < 5; i++) {
        expect(camera.latLngToScreenOffset(CubaLandmark.havana), havana);
        expect(camera.latLngToScreenOffset(CubaLandmark.santiago), santiago);
        expect(camera.latLngToScreenOffset(MapPage.cubaCenter), center);
      }

      // Relative ordering on screen: Havana west, Santiago east of center.
      expect(havana.dx, lessThan(center.dx));
      expect(santiago.dx, greaterThan(center.dx));
    });

    test('containCenter constraint keeps camera center inside Cuba bounds', () {
      final constrained = CameraConstraint.containCenter(
        bounds: MapPage.cubaBounds,
      ).constrain(camera);
      expect(constrained, isNotNull);
      expect(MapPage.cubaBounds.contains(constrained!.center), isTrue);
    });
  });

  group('local Shortbread MBTiles — landmark tiles never move', () {
    late MBTiles mbtiles;
    late MbtilesVectorTileProvider provider;
    late bool hasProductionAsset;

    setUpAll(() {
      final asset = File('assets/maps/cuba.mbtiles');
      hasProductionAsset = asset.existsSync() && asset.lengthSync() > 1_000_000;
      if (!hasProductionAsset) {
        return;
      }
      mbtiles = MBTiles(mbtilesPath: asset.path, isPBF: true);
      provider = MbtilesVectorTileProvider(
        mbtiles: mbtiles,
        minimumZoom: 0,
        maximumZoom: CubaBasemap.maxNativeZoom.round(),
      );
    });

    tearDownAll(() {
      if (hasProductionAsset) {
        mbtiles.dispose();
      }
    });

    test('golden landmark tiles exist and keep stable SHA-256 prefix', () async {
      if (!hasProductionAsset) {
        // ignore: avoid_print
        print('SKIP: assets/maps/cuba.mbtiles missing or not LFS-pulled');
        return;
      }

      final byKey = {
        for (final (name, z, sha) in _landmarkTileSha16) '$name@$z': sha,
      };

      for (final (name, point, z, x, y, tmsY) in _landmarkTiles) {
        final tile = CubaMapCoordinates.latLngToMbtilesTile(point, z);
        expect(tile.x, x);
        expect(tile.y, y);
        expect(tile.tmsY, tmsY);

        final bytes = await provider.provide(TileIdentity(z, x, y));
        expect(bytes, isNotEmpty, reason: '$name z$z must resolve locally');

        final sha = sha256.convert(bytes).toString().substring(0, 16);
        expect(
          sha,
          byKey['$name@$z'],
          reason:
              '$name z$z tile content changed — basemap crop/version drift?',
        );

        // Round-trip: same LatLng → same provider bytes every time.
        final again = await provider.provide(TileIdentity(z, x, y));
        expect(again, bytes);
      }
    });

    test('marker LatLngs for landmarks always hit the same XYZ tile', () {
      if (!hasProductionAsset) return;

      for (final (name, point, z, x, y, _) in _landmarkTiles.where(
        (e) => e.$3 == 12,
      )) {
        final tile = CubaMapCoordinates.latLngToTile(point, z);
        expect((tile.x, tile.y), (x, y), reason: name);
      }
    });
  });

  group('MapPage framing constants stay fixed', () {
    test('cubaCenter and camera bounds are the shipped values', () {
      expect(MapPage.cubaCenter, const LatLng(21.5, -79.5));
      expect(CubaBasemap.west, -85.0);
      expect(CubaBasemap.south, 19.7);
      expect(CubaBasemap.east, -74.0);
      expect(CubaBasemap.north, 23.4);
      expect(MapPage.cubaBounds.west, CubaBasemap.west);
      expect(MapPage.cubaBounds.east, CubaBasemap.east);
    });
  });
}
