import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mbtiles/mbtiles.dart';
import 'package:paga_aqui/features/map/data/mbtiles_vector_tile_provider.dart';
import 'package:vector_map_tiles/vector_map_tiles.dart';

void main() {
  group('MbtilesVectorTileProvider.xyzToTmsY', () {
    test('flips XYZ row to TMS at common zooms', () {
      expect(MbtilesVectorTileProvider.xyzToTmsY(xyzY: 0, zoom: 0), 0);
      expect(MbtilesVectorTileProvider.xyzToTmsY(xyzY: 0, zoom: 1), 1);
      expect(MbtilesVectorTileProvider.xyzToTmsY(xyzY: 1, zoom: 1), 0);
      expect(MbtilesVectorTileProvider.xyzToTmsY(xyzY: 5, zoom: 3), 2);
    });
  });

  group('MbtilesVectorTileProvider.provide', () {
    late MBTiles mbtiles;
    late MbtilesVectorTileProvider provider;

    setUpAll(() {
      final fixture = File('test/fixtures/tiny_shortbread.mbtiles');
      assert(fixture.existsSync(), 'missing ${fixture.path}');
      mbtiles = MBTiles(mbtilesPath: fixture.path, isPBF: true);
      provider = MbtilesVectorTileProvider(
        mbtiles: mbtiles,
        minimumZoom: 0,
        maximumZoom: 2,
      );
    });

    tearDownAll(() {
      mbtiles.dispose();
    });

    test('returns tile bytes for known XYZ coordinate', () async {
      // Fixture stores z=1,x=0,tmsY=1 → XYZ y=0
      final bytes = await provider.provide(TileIdentity(1, 0, 0));
      expect(bytes, isNotEmpty);
    });

    test('returns empty bytes for missing tile', () async {
      final bytes = await provider.provide(TileIdentity(1, 0, 1));
      expect(bytes, isEmpty);
    });

    test('returns empty bytes for out-of-range zoom', () async {
      final bytes = await provider.provide(TileIdentity(9, 0, 0));
      expect(bytes, isEmpty);
    });
  });
}
