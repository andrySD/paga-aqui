import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:paga_aqui/core/url_launcher/app_url_launcher.dart';
import 'package:paga_aqui/features/license/payment_guide_links.dart';
import 'package:paga_aqui/features/profile/bloc/contact_us_cubit.dart';
import 'package:paga_aqui/features/profile/contact/contact_us_links.dart';

class _FakeUrlLauncher implements AppUrlLauncher {
  _FakeUrlLauncher({
    this.canLaunchResult = true,
    this.launchResult = true,
    this.throwOnLaunch = false,
    this.canLaunchSchemes,
  });

  bool canLaunchResult;
  bool launchResult;
  bool throwOnLaunch;
  Completer<bool>? launchDelay;

  /// When set, [canLaunch] is true only for these schemes (ignores [canLaunchResult]).
  final Set<String>? canLaunchSchemes;

  final launched = <Uri>[];
  int canLaunchCalls = 0;
  int launchCalls = 0;

  @override
  Future<bool> canLaunch(Uri uri) async {
    canLaunchCalls++;
    final schemes = canLaunchSchemes;
    if (schemes != null) return schemes.contains(uri.scheme);
    return canLaunchResult;
  }

  @override
  Future<bool> launch(Uri uri) async {
    launchCalls++;
    launched.add(uri);
    if (throwOnLaunch) {
      throw Exception('launch failed');
    }
    if (launchDelay != null) return launchDelay!.future;
    return launchResult;
  }
}

void main() {
  test('toggleExpanded flips and clears prior launch failure', () async {
    final launcher = _FakeUrlLauncher(canLaunchResult: false);
    final cubit = ContactUsCubit(launcher)..toggleExpanded();
    await cubit.openEmail();
    expect(cubit.state.launchFailure, ContactUsChannel.email);
    expect(cubit.state.isExpanded, isTrue);

    cubit.toggleExpanded();
    expect(cubit.state.isExpanded, isFalse);
    expect(cubit.state.launchFailure, isNull);

    cubit.toggleExpanded();
    expect(cubit.state.isExpanded, isTrue);
    await cubit.close();
  });

  test('collapse is a no-op when already collapsed without failure', () {
    final cubit = ContactUsCubit(_FakeUrlLauncher());
    final before = cubit.state;
    cubit.collapse();
    expect(identical(cubit.state, before) || cubit.state == before, isTrue);
    cubit.close();
  });

  test('openEmail launches mailto and collapses on success', () async {
    final launcher = _FakeUrlLauncher();
    final cubit = ContactUsCubit(launcher);

    cubit.toggleExpanded();
    await cubit.openEmail();

    expect(launcher.launched, [ContactUsLinks.emailUri]);
    expect(cubit.state.isExpanded, isFalse);
    expect(cubit.state.isLaunching, isFalse);
    expect(cubit.state.launchFailure, isNull);
    await cubit.close();
  });

  test('openTelegram prefers tg:// app URI and collapses', () async {
    final launcher = _FakeUrlLauncher();
    final cubit = ContactUsCubit(launcher);

    await cubit.openTelegram();

    expect(launcher.launched, [ContactUsLinks.telegramAppUri]);
    expect(cubit.state.isExpanded, isFalse);
    await cubit.close();
  });

  test('openTelegram falls back to https when tg:// is unavailable', () async {
    final launcher = _FakeUrlLauncher(canLaunchSchemes: {'https'});
    final cubit = ContactUsCubit(launcher)..toggleExpanded();

    await cubit.openTelegram();

    expect(launcher.launched, [ContactUsLinks.telegramWebUri]);
    expect(cubit.state.isExpanded, isFalse);
    expect(cubit.state.launchFailure, isNull);
    await cubit.close();
  });

  test('openWhatsApp launches https and collapses', () async {
    final launcher = _FakeUrlLauncher();
    final cubit = ContactUsCubit(launcher)..toggleExpanded();

    await cubit.openWhatsApp();

    expect(launcher.launched, [ContactUsLinks.whatsappUri]);
    expect(launcher.launched.single.host, 'chat.whatsapp.com');
    expect(launcher.launched.single.path, contains('BdxmEEsZCU75XkijoJCvWq'));
    expect(launcher.launched.single, isNot(PaymentGuideLinks.uri));
    expect(cubit.state.isExpanded, isFalse);
    expect(cubit.state.isLaunching, isFalse);
    expect(cubit.state.launchFailure, isNull);
    await cubit.close();
  });

  test('openFacebook launches https and collapses', () async {
    final launcher = _FakeUrlLauncher();
    final cubit = ContactUsCubit(launcher)..toggleExpanded();

    await cubit.openFacebook();

    expect(launcher.launched, [ContactUsLinks.facebookUri]);
    expect(cubit.state.isExpanded, isFalse);
    expect(cubit.state.isLaunching, isFalse);
    expect(cubit.state.launchFailure, isNull);
    await cubit.close();
  });

  test('canLaunch false records failure and keeps expansion', () async {
    final launcher = _FakeUrlLauncher(canLaunchResult: false);
    final cubit = ContactUsCubit(launcher)..toggleExpanded();

    await cubit.openEmail();

    expect(launcher.launchCalls, 0);
    expect(cubit.state.launchFailure, ContactUsChannel.email);
    expect(cubit.state.isExpanded, isTrue);
    expect(cubit.state.isLaunching, isFalse);
    await cubit.close();
  });

  test('launch false on all Telegram URIs records failure', () async {
    final launcher = _FakeUrlLauncher(launchResult: false);
    final cubit = ContactUsCubit(launcher)..toggleExpanded();

    await cubit.openTelegram();

    expect(launcher.launched, [
      ContactUsLinks.telegramAppUri,
      ContactUsLinks.telegramWebUri,
    ]);
    expect(cubit.state.launchFailure, ContactUsChannel.telegram);
    expect(cubit.state.isExpanded, isTrue);
    await cubit.close();
  });

  test(
    'canLaunch false records WhatsApp failure and keeps expansion',
    () async {
      final launcher = _FakeUrlLauncher(canLaunchResult: false);
      final cubit = ContactUsCubit(launcher)..toggleExpanded();

      await cubit.openWhatsApp();

      expect(launcher.launchCalls, 0);
      expect(cubit.state.launchFailure, ContactUsChannel.whatsapp);
      expect(cubit.state.isExpanded, isTrue);
      expect(cubit.state.isLaunching, isFalse);
      await cubit.close();
    },
  );

  test('launch false on Facebook URI records failure', () async {
    final launcher = _FakeUrlLauncher(launchResult: false);
    final cubit = ContactUsCubit(launcher)..toggleExpanded();

    await cubit.openFacebook();

    expect(launcher.launched, [ContactUsLinks.facebookUri]);
    expect(cubit.state.launchFailure, ContactUsChannel.facebook);
    expect(cubit.state.isExpanded, isTrue);
    expect(cubit.state.isLaunching, isFalse);
    await cubit.close();
  });

  test('launch exception is treated as failure', () async {
    final launcher = _FakeUrlLauncher(throwOnLaunch: true);
    final cubit = ContactUsCubit(launcher);

    await cubit.openEmail();

    expect(cubit.state.launchFailure, ContactUsChannel.email);
    expect(cubit.state.isLaunching, isFalse);
    await cubit.close();
  });

  test('ignores concurrent open while first launch is in flight', () async {
    final delay = Completer<bool>();
    final launcher = _FakeUrlLauncher()..launchDelay = delay;
    final cubit = ContactUsCubit(launcher);

    final first = cubit.openEmail();
    await Future<void>.delayed(Duration.zero);
    expect(cubit.state.isLaunching, isTrue);

    await cubit.openTelegram();
    await cubit.openWhatsApp();
    expect(launcher.launchCalls, 1);

    delay.complete(true);
    await first;
    expect(launcher.launched, [ContactUsLinks.emailUri]);
    expect(cubit.state.isLaunching, isFalse);
    await cubit.close();
  });

  test('does not emit after close during in-flight launch', () async {
    final delay = Completer<bool>();
    final launcher = _FakeUrlLauncher()..launchDelay = delay;
    final cubit = ContactUsCubit(launcher);

    final pending = cubit.openEmail();
    await Future<void>.delayed(Duration.zero);
    await cubit.close();

    delay.complete(true);
    await pending;
    // No throw; state stays at last emit before close.
  });
}
