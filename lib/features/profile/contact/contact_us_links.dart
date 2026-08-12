/// Support contact endpoints for Paga Aquí.
abstract final class ContactUsLinks {
  static const email = 'pagaaqui.app@gmail.com';
  static const telegramUrl = 'https://t.me/paga_aqui_app';

  static Uri get emailUri => Uri(scheme: 'mailto', path: email);

  static Uri get telegramUri => Uri.parse(telegramUrl);
}
