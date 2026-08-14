import 'package:flutter/foundation.dart';

/// Apklis license identifiers and compile-time debug gate bypass.
abstract final class ApklisConfig {
  static const packageId = 'com.asddev.paga_aqui';

  static const licenseId = '91072004-3696-4c4c-b39b-afcd5b16b903';

  /// Debug-only: `fvm flutter run --dart-define=SKIP_APKLIS_LICENSE=true`
  static bool get skipLicenseGate =>
      kDebugMode &&
      const bool.fromEnvironment('SKIP_APKLIS_LICENSE', defaultValue: false);
}
