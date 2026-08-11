import 'package:flutter_test/flutter_test.dart';
import 'package:lottie/lottie.dart';
import 'package:paga_aqui/features/onboarding/presentation/asset_onboarding_lottie_preloader.dart';
import 'package:paga_aqui/features/onboarding/presentation/dotlottie_decoder.dart';
import 'package:paga_aqui/generated/assets.gen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(Lottie.cache.clear);

  test('raster tap-to-register path is first so it starts earliest', () {
    final paths = AssetOnboardingLottiePreloader.pathsHeavyFirst;
    expect(paths.first, Assets.onboarding.onboarding03TapToRegister.path);
    expect(
      paths.toSet(),
      Assets.onboarding.values.map((asset) => asset.path).toSet(),
    );
  });

  test('one path failure does not skip the remaining loads', () async {
    final loaded = <String>[];
    await preloadOnboardingLottiePaths(
      paths: ['a', 'b', 'c'],
      load: (path) async {
        if (path == 'b') throw Exception('decode failed');
        loaded.add(path);
      },
    );

    expect(loaded, ['a', 'c']);
  });

  test('empty path list is a no-op', () async {
    var loads = 0;
    await preloadOnboardingLottiePaths(
      paths: const [],
      load: (_) async {
        loads++;
      },
    );
    expect(loads, 0);
  });

  test('preload warms cache so the raster page is reused', () async {
    Lottie.cache.clear();
    await const AssetOnboardingLottiePreloader().preload();

    expect(Lottie.cache.count, Assets.onboarding.values.length);

    final path = Assets.onboarding.onboarding03TapToRegister.path;
    final first = await AssetLottie(path, decoder: decodeDotLottie).load();
    final second = await AssetLottie(path, decoder: decodeDotLottie).load();
    expect(identical(first, second), isTrue);
    expect(
      first.images.values.every((image) => image.loadedImage != null),
      isTrue,
    );
  });
}
