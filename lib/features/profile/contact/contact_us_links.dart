/// Support contact endpoints for Paga Aquí.
abstract final class ContactUsLinks {
  static const email = 'pagaaqui.app@gmail.com';
  static const telegramUsername = 'paga_aqui_app';
  static const telegramUrl = 'https://t.me/$telegramUsername';

  static Uri get emailUri => Uri(scheme: 'mailto', path: email);

  /// Opens the Telegram app directly when installed.
  static Uri get telegramAppUri => Uri(
    scheme: 'tg',
    host: 'resolve',
    queryParameters: {'domain': telegramUsername},
  );

  /// HTTPS fallback when Telegram is not installed.
  static Uri get telegramWebUri => Uri.parse(telegramUrl);
}
