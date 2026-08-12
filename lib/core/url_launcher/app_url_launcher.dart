import 'package:url_launcher/url_launcher.dart';

/// App-level URL opening, decoupled from the plugin for tests.
abstract class AppUrlLauncher {
  /// Whether the platform can handle [uri].
  Future<bool> canLaunch(Uri uri);

  /// Opens [uri] in an external app / browser.
  ///
  /// Returns `false` when the launch is rejected by the platform.
  Future<bool> launch(Uri uri);
}

/// [url_launcher] backed implementation.
class UrlLauncherImpl implements AppUrlLauncher {
  const UrlLauncherImpl();

  @override
  Future<bool> canLaunch(Uri uri) => canLaunchUrl(uri);

  @override
  Future<bool> launch(Uri uri) => launchUrl(
    uri,
    mode: LaunchMode.externalApplication,
  );
}
