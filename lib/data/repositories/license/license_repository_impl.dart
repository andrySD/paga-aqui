import 'package:paga_aqui/data/models/license/apklis_license_result.dart';
import 'package:paga_aqui/data/providers/license/apklis_license_client.dart';
import 'package:paga_aqui/data/repositories/license/license_repository.dart';
import 'package:paga_aqui/features/license/apklis_config.dart';

class LicenseRepositoryImpl implements LicenseRepository {
  LicenseRepositoryImpl({required ApklisLicenseClient client}) : _client = client;

  final ApklisLicenseClient _client;

  @override
  bool get isGateBypassed => ApklisConfig.skipLicenseGate || !_client.isSupported;

  @override
  Future<ApklisLicenseResult> verifyWithApklis() {
    return _client.verifyUserLicense(ApklisConfig.packageId);
  }

  @override
  Future<ApklisLicenseResult> purchaseWithApklis() {
    return _client.purchaseLicense(ApklisConfig.licenseId);
  }
}
