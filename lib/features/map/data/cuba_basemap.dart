import 'dart:io';
import 'dart:isolate';

import 'package:flutter/services.dart';
import 'package:mbtiles/mbtiles.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Bundled Cuba Shortbread vector basemap (MBTiles) + install helper.
///
/// SQLite cannot read Flutter assets directly, so we copy the asset into the
/// app support directory once (or when [assetVersion] changes).
class CubaBasemap {
  CubaBasemap._();

  static const assetPath = 'assets/maps/cuba.mbtiles';
  static const styleAssetPath = 'assets/maps/styles/neutrino.json';
  static const fileName = 'cuba.mbtiles';

  /// Source id in Neutrino style — must match [TileProviders] key.
  static const styleSourceId = 'versatiles-shortbread';

  /// Bump when replacing [assetPath] so devices re-copy the new file.
  /// v2 = Shortbread; v3 = raster WebP trial; v4 = Shortbread restore;
  /// v5 = cropped Shortbread (~80 MB, Cuba bounds +1 tile margin).
  static const assetVersion = '5';

  static const minZoom = 5.0;
  static const maxNativeZoom = 14.0;

  /// UI may overzoom past packaged vector tiles.
  static const maxZoom = 18.0;

  /// Coverage for camera clamp (Cuba). MBTiles metadata east bound is buggy.
  static const west = -85.0;
  static const south = 19.7;
  static const east = -74.0;
  static const north = 23.4;

  static Future<String> ensureInstalled() async {
    final support = await getApplicationSupportDirectory();
    final dir = Directory(p.join(support.path, 'maps'));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }

    final versionFile = File(p.join(dir.path, 'cuba.mbtiles.version'));
    final target = File(p.join(dir.path, fileName));
    final installedVersion = await versionFile.exists()
        ? await versionFile.readAsString()
        : '';

    if (!await target.exists() || installedVersion.trim() != assetVersion) {
      final data = await rootBundle.load(assetPath);
      final bytes = data.buffer.asUint8List(
        data.offsetInBytes,
        data.lengthInBytes,
      );
      // Cropped Shortbread write off the UI isolate to avoid jank on first launch.
      final transferable = TransferableTypedData.fromList([bytes]);
      final targetPath = target.path;
      await Isolate.run(() {
        final materialized = transferable.materialize().asUint8List();
        File(targetPath).writeAsBytesSync(materialized, flush: true);
      });
      await versionFile.writeAsString(assetVersion, flush: true);
    }

    return target.path;
  }

  /// Opens Shortbread PBF tiles (gzip-compressed in the archive).
  static MBTiles open(String path) {
    return MBTiles(mbtilesPath: path, isPBF: true);
  }
}
