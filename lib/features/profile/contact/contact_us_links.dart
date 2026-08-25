/// Support contact endpoints for Paga Aquí.
abstract final class ContactUsLinks {
  static const email = 'pagaaqui.app@gmail.com';
  static const telegramUsername = 'paga_aqui_app';
  static const telegramUrl = 'https://t.me/$telegramUsername';
  static const whatsappUrl =
      'https://whatsapp.com/channel/0029VbDSgUa3LdQZclYxvx2Y';
  static const facebookUrl =
      'https://www.facebook.com/people/Paga-Aqui/61593576754741/';

  static Uri get emailUri => Uri(scheme: 'mailto', path: email);

  /// Opens the Telegram app directly when installed.
  static Uri get telegramAppUri => Uri(
    scheme: 'tg',
    host: 'resolve',
    queryParameters: {'domain': telegramUsername},
  );

  /// HTTPS fallback when Telegram is not installed.
  static Uri get telegramWebUri => Uri.parse(telegramUrl);

  static Uri get whatsappUri => Uri.parse(whatsappUrl);

  static Uri get facebookUri => Uri.parse(facebookUrl);
}
