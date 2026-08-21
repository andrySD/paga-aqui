import 'package:http/http.dart' as http;
import 'package:paga_aqui/core/env/app_env.dart';
import 'package:paga_aqui/features/app_update/app_upgrader_messages.dart';
import 'package:upgrader/upgrader.dart';

/// Builds the shared [Upgrader] for Android Appcast → Apklis (never Play Store).
Upgrader createAppUpgrader({
  required AppEnv env,
  http.Client? client,
  UpgraderOS? upgraderOS,
  UpgraderMessages? messages,
  String? minAppVersion,
  bool debugLogging = false,
}) {
  final appcastURL = env.appcastUrl;
  return Upgrader(
    client: client,
    debugLogging: debugLogging,
    messages: messages,
    minAppVersion: minAppVersion,
    upgraderOS: upgraderOS ?? UpgraderOS(),
    storeController: UpgraderStoreController(
      onAndroid: () => UpgraderAppcastStore(appcastURL: appcastURL),
      // Android-only product; other platforms must not hit Play / App Store.
      oniOS: null,
      onFuchsia: null,
      onLinux: null,
      onMacOS: null,
      onWeb: null,
      onWindows: null,
    ),
  );
}

/// [Upgrader] that resolves copy from [AppLocalizations] via [AppUpgraderMessages].
final class AppUpgrader extends Upgrader {
  AppUpgrader({
    required AppEnv env,
    super.client,
    UpgraderOS? upgraderOS,
    super.minAppVersion,
    super.debugLogging = false,
  }) : super(
          upgraderOS: upgraderOS ?? UpgraderOS(),
          storeController: UpgraderStoreController(
            onAndroid: () => UpgraderAppcastStore(appcastURL: env.appcastUrl),
            oniOS: null,
            onFuchsia: null,
            onLinux: null,
            onMacOS: null,
            onWeb: null,
            onWindows: null,
          ),
        );

  @override
  UpgraderMessages determineMessages(context) {
    return AppUpgraderMessages.fromContext(context) ??
        super.determineMessages(context);
  }
}
