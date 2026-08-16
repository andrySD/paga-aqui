/// Deep link targets for the Apklis store app / web fallback.
abstract final class ApklisLinks {
  static const packageId = 'com.asddev.paga_aqui';

  static Uri get appUri => Uri.parse('apklis://');

  static Uri get storePageUri => Uri.parse(
    'https://www.apklis.cu/application/$packageId',
  );
}
