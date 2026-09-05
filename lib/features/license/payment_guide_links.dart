import 'package:paga_aqui/core/url_launcher/app_url_launcher.dart';

/// WhatsApp channel post with the payment steps. Distinct from Contact WhatsApp.
abstract final class PaymentGuideLinks {
  static const url =
      'https://whatsapp.com/channel/0029VbDSgUa3LdQZclYxvx2Y/110';

  static Uri get uri => Uri.parse(url);

  static Future<bool> open(AppUrlLauncher launcher) async {
    try {
      if (!await launcher.canLaunch(uri)) return false;
      return await launcher.launch(uri);
    } catch (_) {
      return false;
    }
  }
}
