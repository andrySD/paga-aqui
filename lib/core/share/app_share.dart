import 'package:share_plus/share_plus.dart';

enum AppShareResult { success, dismissed, unavailable }

/// App-level text sharing, decoupled from the platform plugin for tests.
abstract class AppShare {
  Future<AppShareResult> shareText(String text);
}

/// [share_plus] backed implementation.
class SharePlusAppShare implements AppShare {
  const SharePlusAppShare();

  @override
  Future<AppShareResult> shareText(String text) async {
    final result = await SharePlus.instance.share(ShareParams(text: text));

    return switch (result.status) {
      ShareResultStatus.success => AppShareResult.success,
      ShareResultStatus.dismissed => AppShareResult.dismissed,
      ShareResultStatus.unavailable => AppShareResult.unavailable,
    };
  }
}
