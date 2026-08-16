import 'dart:io';

import 'package:apklis_license_validator/apklis_license_payment_status.dart';
import 'package:apklis_license_validator/apklis_license_validator.dart';
import 'package:flutter/services.dart';
import 'package:paga_aqui/data/models/license/apklis_license_result.dart';

abstract class ApklisLicenseClient {
  bool get isSupported;

  Future<ApklisLicenseResult> verifyUserLicense(String packageId);

  Future<ApklisLicenseResult> purchaseLicense(String licenseId);
}

class AndroidApklisLicenseClient implements ApklisLicenseClient {
  @override
  bool get isSupported => Platform.isAndroid;

  @override
  Future<ApklisLicenseResult> verifyUserLicense(String packageId) async {
    if (!isSupported) {
      return const ApklisLicenseResult(paid: false);
    }
    try {
      final status = await ApklisLicenseValidator.verifyUserLicense(packageId);
      return _mapStatus(status);
    } on PlatformException catch (e) {
      return ApklisLicenseResult(
        paid: false,
        error: e.message ?? e.code,
        isPluginFailure: true,
      );
    }
  }

  @override
  Future<ApklisLicenseResult> purchaseLicense(String licenseId) async {
    if (!isSupported) {
      return const ApklisLicenseResult(paid: false);
    }
    try {
      final status = await ApklisLicenseValidator.purchaseLicense(licenseId);
      return _mapStatus(status);
    } on PlatformException catch (e) {
      return ApklisLicenseResult(
        paid: false,
        error: e.message ?? e.code,
        isPluginFailure: true,
      );
    }
  }

  ApklisLicenseResult _mapStatus(ApklisLicensePaymentStatus status) {
    return ApklisLicenseResult(
      paid: status.paid,
      username: status.username,
      license: status.license,
      error: status.error,
      statusCode: status.statusCode,
    );
  }
}

class UnsupportedApklisLicenseClient implements ApklisLicenseClient {
  @override
  bool get isSupported => false;

  @override
  Future<ApklisLicenseResult> purchaseLicense(String licenseId) async {
    return const ApklisLicenseResult(paid: false);
  }

  @override
  Future<ApklisLicenseResult> verifyUserLicense(String packageId) async {
    return const ApklisLicenseResult(paid: false);
  }
}

ApklisLicenseClient createApklisLicenseClient() {
  if (Platform.isAndroid) {
    return AndroidApklisLicenseClient();
  }
  return UnsupportedApklisLicenseClient();
}
