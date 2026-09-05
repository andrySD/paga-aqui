import 'package:flutter_test/flutter_test.dart';
import 'package:paga_aqui/core/url_launcher/app_url_launcher.dart';
import 'package:paga_aqui/features/license/payment_guide_links.dart';
import 'package:paga_aqui/features/profile/contact/contact_us_links.dart';

class _FakeUrlLauncher implements AppUrlLauncher {
  _FakeUrlLauncher({
    this.canLaunchResult = true,
    this.launchResult = true,
    this.throwOnLaunch = false,
  });

  bool canLaunchResult;
  bool launchResult;
  bool throwOnLaunch;
  final launched = <Uri>[];
  int launchCalls = 0;

  @override
  Future<bool> canLaunch(Uri uri) async => canLaunchResult;

  @override
  Future<bool> launch(Uri uri) async {
    launchCalls++;
    launched.add(uri);
    if (throwOnLaunch) {
      throw Exception('launch failed');
    }
    return launchResult;
  }
}

void main() {
  test('payment guide is the WhatsApp channel post, not the contact group', () {
    expect(
      PaymentGuideLinks.uri,
      Uri.parse('https://whatsapp.com/channel/0029VbDSgUa3LdQZclYxvx2Y/110'),
    );
    expect(PaymentGuideLinks.uri.path, contains('0029VbDSgUa3LdQZclYxvx2Y'));
    expect(PaymentGuideLinks.uri.path, endsWith('/110'));
    expect(PaymentGuideLinks.uri.host, isNot('chat.whatsapp.com'));
    expect(PaymentGuideLinks.uri, isNot(ContactUsLinks.whatsappUri));
  });

  test('contact WhatsApp is the group invite, not the payment-guide post', () {
    expect(
      ContactUsLinks.whatsappUri,
      Uri.parse(
        'https://chat.whatsapp.com/BdxmEEsZCU75XkijoJCvWq?s=cl&p=i&mlu=4&ilr=4',
      ),
    );
    expect(ContactUsLinks.whatsappUri.host, 'chat.whatsapp.com');
    expect(ContactUsLinks.whatsappUri.path, contains('BdxmEEsZCU75XkijoJCvWq'));
    expect(ContactUsLinks.whatsappUri.path, isNot(contains('/110')));
  });

  test('open launches the channel post, not the contact group', () async {
    final launcher = _FakeUrlLauncher();

    expect(await PaymentGuideLinks.open(launcher), isTrue);
    expect(launcher.launched, [PaymentGuideLinks.uri]);
    expect(launcher.launched.single, isNot(ContactUsLinks.whatsappUri));
  });

  test('open skips launch when canLaunch is false', () async {
    final launcher = _FakeUrlLauncher(canLaunchResult: false);

    expect(await PaymentGuideLinks.open(launcher), isFalse);
    expect(launcher.launchCalls, 0);
  });

  test('open treats launch false as failure', () async {
    final launcher = _FakeUrlLauncher(launchResult: false);

    expect(await PaymentGuideLinks.open(launcher), isFalse);
    expect(launcher.launched, [PaymentGuideLinks.uri]);
  });

  test('open treats launch exceptions as failure', () async {
    final launcher = _FakeUrlLauncher(throwOnLaunch: true);

    expect(await PaymentGuideLinks.open(launcher), isFalse);
  });
}
