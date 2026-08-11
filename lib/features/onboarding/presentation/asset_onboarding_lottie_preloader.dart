import 'package:lottie/lottie.dart';
import 'package:paga_aqui/features/onboarding/onboarding_animation_preloader.dart';
import 'package:paga_aqui/features/onboarding/presentation/dotlottie_decoder.dart';
import 'package:paga_aqui/generated/assets.gen.dart';

/// Loads onboarding `.lottie` assets into [Lottie.cache].
///
/// The raster page (tap-to-register) is started first so it has the longest
/// head start while the user is still on page 1.
class AssetOnboardingLottiePreloader implements OnboardingAnimationPreloader {
  const AssetOnboardingLottiePreloader();

  @override
  Future<void> preload() {
    return preloadOnboardingLottiePaths(paths: pathsHeavyFirst, load: _load);
  }

  static List<String> get pathsHeavyFirst {
    final heavy = Assets.onboarding.onboarding03TapToRegister.path;
    return [
      heavy,
      for (final asset in Assets.onboarding.values)
        if (asset.path != heavy) asset.path,
    ];
  }

  static Future<void> _load(String path) async {
    await AssetLottie(path, decoder: decodeDotLottie).load();
  }
}

/// Loads each path independently so one failure does not skip the rest.
Future<void> preloadOnboardingLottiePaths({
  required List<String> paths,
  required Future<void> Function(String path) load,
}) async {
  await Future.wait([
    for (final path in paths) _loadIgnoringErrors(load, path),
  ]);
}

Future<void> _loadIgnoringErrors(
  Future<void> Function(String path) load,
  String path,
) async {
  try {
    await load(path);
  } catch (_) {}
}
