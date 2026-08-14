/// Result of an Apklis verify or purchase call.
class ApklisLicenseResult {
  const ApklisLicenseResult({
    required this.paid,
    this.username,
    this.license,
    this.error,
    this.statusCode,
    this.isPluginFailure = false,
  });

  final bool paid;
  final String? username;
  final String? license;
  final String? error;
  final int? statusCode;

  /// True when the native channel threw (network/plugin), not an API status.
  final bool isPluginFailure;
}
