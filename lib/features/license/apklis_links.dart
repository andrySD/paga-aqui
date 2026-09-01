/// Deep link targets for the Apklis store app / web fallback.
abstract final class ApklisLinks {
  static const packageId = 'com.asddev.paga_aqui';

  /// Apklis store app package — used with [AndroidAppLauncher].
  static const apklisPackageName = 'cu.uci.android.apklis';

  /// Public listing for the Apklis app itself.
  static Uri get apklisAppStoreUri =>
      Uri.parse('https://apklis.cu/application/$apklisPackageName');

  /// Paga Aquí listing. Tried first so Apklis v2 can open this app via App Link.
  static Uri get storePageUri =>
      Uri.parse('https://www.apklis.cu/application/$packageId');

  /// Browser fallback when Apklis is not installed.
  static List<Uri> get apklisFallbackUris => [apklisAppStoreUri];
}
