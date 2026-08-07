import 'dart:typed_data';

import 'package:mbtiles/mbtiles.dart';
import 'package:paga_aqui/features/map/data/cuba_map_coordinates.dart';
import 'package:vector_map_tiles/vector_map_tiles.dart';

/// Reads Shortbread vector tiles (PBF) from a local MBTiles database.
class MbtilesVectorTileProvider extends VectorTileProvider {
  MbtilesVectorTileProvider({
    required this.mbtiles,
    this.minimumZoom = 0,
    this.maximumZoom = 14,
    this.tileOffset = TileOffset.DEFAULT,
  });

  final MBTiles mbtiles;

  @override
  final int minimumZoom;

  @override
  final int maximumZoom;

  @override
  final TileOffset tileOffset;

  @override
  TileProviderType get type => TileProviderType.vector;

  /// MBTiles stores TMS row; flutter_map / vector_map_tiles use XYZ y.
  static int xyzToTmsY({required int xyzY, required int zoom}) =>
      CubaMapCoordinates.xyzToTmsY(xyzY: xyzY, zoom: zoom);

  @override
  Future<Uint8List> provide(TileIdentity tile) async {
    if (tile.z > maximumZoom || tile.z < minimumZoom || !tile.isValid()) {
      return Uint8List(0);
    }

    final tmsY = CubaMapCoordinates.xyzToTmsY(xyzY: tile.y, zoom: tile.z);
    final bytes = mbtiles.getTile(tile.z, tile.x, tmsY);
    if (bytes == null || bytes.isEmpty) {
      // Missing ocean/edge tiles are normal — do not throw (avoids error UX).
      return Uint8List(0);
    }
    return bytes;
  }
}
