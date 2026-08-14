import 'package:paga_aqui/data/models/license/apklis_license_result.dart';

abstract class LicenseRepository {
  /// Debug skip or non-Android platforms bypass the gate entirely.
  bool get isGateBypassed;

  Future<ApklisLicenseResult> verifyWithApklis();

  Future<ApklisLicenseResult> purchaseWithApklis();
}
