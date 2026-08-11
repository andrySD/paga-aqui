import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lottie/lottie.dart';
import 'package:paga_aqui/features/onboarding/presentation/dotlottie_decoder.dart';

Future<Uint8List> _load(String name) async {
  final data = await rootBundle.load('assets/onboarding/$name');
  return data.buffer.asUint8List();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('non-zip bytes are not a composition', () async {
    expect(await decodeDotLottie([0, 1, 2, 3]), isNull);
  });

  test('vector-only pages decode without raster assets', () async {
    for (final name in [
      'onboarding_01_map_places.lottie',
      'onboarding_02_collaborative_marker.lottie',
      'onboarding_04_places_list_favorites.lottie',
    ]) {
      final composition = await decodeDotLottie(await _load(name));
      expect(composition, isNotNull, reason: name);
      expect(composition!.duration, greaterThan(Duration.zero), reason: name);
      expect(composition.images, isEmpty, reason: name);
    }
  });

  test('stock decodeZip misses images/ so page 3 would stay blank', () async {
    final bytes = await _load('onboarding_03_tap_to_register.lottie');
    final stock = await LottieComposition.decodeZip(
      bytes,
      filePicker: (files) {
        for (final file in files) {
          if (file.name.startsWith('animations/') &&
              file.name.endsWith('.json')) {
            return file;
          }
        }
        return null;
      },
    );

    expect(stock, isNotNull);
    expect(stock!.images, isNotEmpty);
    expect(
      stock.images.values.every((image) => image.loadedImage == null),
      isTrue,
      reason:
          'JSON path image_N.png does not match zip path images/image_N.png',
    );
  });

  test('page 3 loads every raster frame from images/', () async {
    final composition = await decodeDotLottie(
      await _load('onboarding_03_tap_to_register.lottie'),
    );

    expect(composition, isNotNull);
    expect(composition!.images.length, 38);
    expect(
      composition.images.values.every((image) => image.loadedImage != null),
      isTrue,
    );
    expect(composition.duration, greaterThan(Duration.zero));
  });
}
