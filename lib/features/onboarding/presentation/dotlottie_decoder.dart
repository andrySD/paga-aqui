import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:archive/archive.dart';
import 'package:lottie/lottie.dart';

/// Decodes a `.lottie` (dotLottie) zip.
///
/// Stock [LottieComposition.decodeZip] only matches images at
/// `{dirName}/{fileName}`. Our tap-to-register asset stores PNGs under
/// `images/` while the JSON uses an empty `u` and `p: image_N.png`, so
/// those frames would never load (blank page). This decoder also matches
/// by basename.
Future<LottieComposition?> decodeDotLottie(List<int> bytes) async {
  if (bytes.length < 2 || bytes[0] != 0x50 || bytes[1] != 0x4B) {
    return null;
  }

  final archive = ZipDecoder().decodeBytes(bytes);
  final jsonFile = _firstAnimationJson(archive);
  if (jsonFile == null) return null;

  final composition = LottieComposition.parseJsonBytes(jsonFile.content);

  await Future.wait([
    for (final image in composition.images.values) _loadRaster(archive, image),
  ]);

  return composition;
}

Future<void> _loadRaster(Archive archive, LottieImageAsset image) async {
  final found = _archiveImage(archive, image);
  if (found == null) return;
  image.loadedImage = await _decodeImage(found.content);
}

ArchiveFile? _firstAnimationJson(Archive archive) {
  for (final file in archive.files) {
    if (!file.isFile) continue;
    if (file.name.startsWith('animations/') && file.name.endsWith('.json')) {
      return file;
    }
  }
  return null;
}

ArchiveFile? _archiveImage(Archive archive, LottieImageAsset image) {
  final relative = _normalize('${image.dirName}/${image.fileName}');
  final base = _basename(image.fileName).toLowerCase();

  ArchiveFile? byBasename;
  for (final file in archive.files) {
    if (!file.isFile) continue;
    final name = _normalize(file.name);
    if (name == relative) return file;
    if (byBasename == null && _basename(name).toLowerCase() == base) {
      byBasename = file;
    }
  }
  return byBasename;
}

String _normalize(String path) {
  var out = path.replaceAll(r'\', '/');
  while (out.contains('//')) {
    out = out.replaceAll('//', '/');
  }
  if (out.startsWith('./')) out = out.substring(2);
  if (out.startsWith('/')) out = out.substring(1);
  return out.toLowerCase();
}

String _basename(String path) {
  final slash = path.lastIndexOf('/');
  return slash < 0 ? path : path.substring(slash + 1);
}

Future<ui.Image> _decodeImage(Uint8List bytes) async {
  final codec = await ui.instantiateImageCodec(bytes);
  final frame = await codec.getNextFrame();
  return frame.image;
}
