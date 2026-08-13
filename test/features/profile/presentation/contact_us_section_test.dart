import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paga_aqui/core/theme/app_color_scheme.dart';
import 'package:paga_aqui/core/url_launcher/app_url_launcher.dart';
import 'package:paga_aqui/features/profile/contact/contact_us_links.dart';
import 'package:paga_aqui/features/profile/presentation/contact_us_section.dart';
import 'package:paga_aqui/features/profile/presentation/profile_svg_icon.dart';
import 'package:paga_aqui/generated/assets.gen.dart';
import 'package:paga_aqui/l10n/app_localizations.dart';

class _FakeUrlLauncher implements AppUrlLauncher {
  _FakeUrlLauncher({this.canLaunchResult = true});

  bool canLaunchResult;
  Completer<bool>? launchDelay;
  final launched = <Uri>[];

  @override
  Future<bool> canLaunch(Uri uri) async => canLaunchResult;

  @override
  Future<bool> launch(Uri uri) async {
    launched.add(uri);
    if (launchDelay != null) return launchDelay!.future;
    return true;
  }
}

Widget _wrap(AppUrlLauncher launcher, {Locale locale = const Locale('en')}) {
  return MaterialApp(
    locale: locale,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColorScheme.light.markerColor,
      ),
      extensions: const [AppColorScheme.light],
    ),
    home: Scaffold(body: ContactUsSection(urlLauncher: launcher)),
  );
}

Future<AppLocalizations> _l10n([Locale locale = const Locale('en')]) {
  return AppLocalizations.delegate.load(locale);
}

void main() {
  testWidgets('starts collapsed without email or telegram options', (
    tester,
  ) async {
    final l10n = await _l10n();
    await tester.pumpWidget(_wrap(_FakeUrlLauncher()));
    await tester.pump();

    expect(find.text(l10n.profileContact), findsOneWidget);
    expect(find.byKey(const Key('profileContactOptions')), findsNothing);
    expect(find.text(l10n.profileContactEmail), findsNothing);
    expect(find.text(l10n.profileContactTelegram), findsNothing);
    expect(find.text(ContactUsLinks.email), findsNothing);
  });

  testWidgets('tap expands with animation and shows both options', (
    tester,
  ) async {
    final l10n = await _l10n();
    await tester.pumpWidget(_wrap(_FakeUrlLauncher()));
    await tester.pump();

    await tester.tap(find.byKey(const Key('profileContact')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));

    expect(find.byKey(const Key('profileContactOptions')), findsOneWidget);
    expect(find.text(l10n.profileContactEmail), findsOneWidget);
    expect(find.text(l10n.profileContactTelegram), findsOneWidget);
    expect(find.text(ContactUsLinks.email), findsNothing);
  });

  testWidgets('second tap collapses options', (tester) async {
    final l10n = await _l10n();
    await tester.pumpWidget(_wrap(_FakeUrlLauncher()));
    await tester.pump();

    await tester.tap(find.byKey(const Key('profileContact')));
    await tester.pumpAndSettle();
    expect(find.text(l10n.profileContactEmail), findsOneWidget);

    await tester.tap(find.byKey(const Key('profileContact')));
    await tester.pumpAndSettle();
    expect(find.text(l10n.profileContactEmail), findsNothing);
    expect(find.byKey(const Key('profileContactOptions')), findsNothing);
  });

  testWidgets('email option launches mailto URI', (tester) async {
    final launcher = _FakeUrlLauncher();
    await tester.pumpWidget(_wrap(launcher));
    await tester.pump();

    await tester.tap(find.byKey(const Key('profileContact')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('profileContactEmail')));
    await tester.pumpAndSettle();

    expect(launcher.launched, [ContactUsLinks.emailUri]);
    expect(find.byKey(const Key('profileContactOptions')), findsNothing);
  });

  testWidgets('telegram option prefers tg:// app URI', (tester) async {
    final launcher = _FakeUrlLauncher();
    await tester.pumpWidget(_wrap(launcher));
    await tester.pump();

    await tester.tap(find.byKey(const Key('profileContact')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('profileContactTelegram')));
    await tester.pumpAndSettle();

    expect(launcher.launched, [ContactUsLinks.telegramAppUri]);
  });

  testWidgets('launch failure shows snackbar and keeps menu expanded', (
    tester,
  ) async {
    final l10n = await _l10n();
    final launcher = _FakeUrlLauncher(canLaunchResult: false);
    await tester.pumpWidget(_wrap(launcher));
    await tester.pump();

    await tester.tap(find.byKey(const Key('profileContact')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('profileContactEmail')));
    await tester.pumpAndSettle();

    expect(find.text(l10n.profileContactLaunchError), findsOneWidget);
    expect(find.text(l10n.profileContactEmail), findsOneWidget);
    expect(launcher.launched, isEmpty);
  });

  testWidgets('spanish locale localizes contact actions', (tester) async {
    const locale = Locale('es');
    final l10n = await _l10n(locale);
    await tester.pumpWidget(_wrap(_FakeUrlLauncher(), locale: locale));
    await tester.pump();

    await tester.tap(find.byKey(const Key('profileContact')));
    await tester.pumpAndSettle();

    expect(find.text(l10n.profileContact), findsOneWidget);
    expect(find.text(l10n.profileContactEmail), findsOneWidget);
    expect(find.text(l10n.profileContactTelegram), findsOneWidget);
    expect(find.text('Contact us'), findsNothing);
    expect(find.text('Email'), findsNothing);
  });

  testWidgets('options stay disabled while a launch is in flight', (
    tester,
  ) async {
    final delay = Completer<bool>();
    final launcher = _FakeUrlLauncher()..launchDelay = delay;
    await tester.pumpWidget(_wrap(launcher));
    await tester.pump();

    await tester.tap(find.byKey(const Key('profileContact')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('profileContactEmail')));
    await tester.pump();

    final emailTile = tester.widget<ListTile>(
      find.descendant(
        of: find.byKey(const Key('profileContactEmail')),
        matching: find.byType(ListTile),
      ),
    );
    expect(emailTile.enabled, isFalse);
    expect(emailTile.onTap, isNull);

    delay.complete(true);
    await tester.pumpAndSettle();
  });

  testWidgets(
    'contact us, email, and telegram use distinct rounded outline icons',
    (tester) async {
      await tester.pumpWidget(_wrap(_FakeUrlLauncher()));
      await tester.pump();

      await tester.tap(find.byKey(const Key('profileContact')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('profileContactIcon')), findsOneWidget);
      expect(find.byKey(const Key('profileContactEmailIcon')), findsOneWidget);
      expect(
        find.byKey(const Key('profileContactTelegramIcon')),
        findsOneWidget,
      );

      // Parent Contáctenos must not reuse the email/telegram Material mail icons.
      expect(find.byIcon(Icons.mail_outline), findsNothing);
      expect(find.byIcon(Icons.email_outlined), findsNothing);
      expect(find.byIcon(Icons.send_outlined), findsNothing);
      expect(find.byIcon(Icons.expand_more), findsNothing);
      expect(find.byKey(const Key('profileContactExpandIcon')), findsOneWidget);
    },
  );

  testWidgets(
    'contact chevron starts right and rotates down when expanded',
    (tester) async {
      await tester.pumpWidget(_wrap(_FakeUrlLauncher()));
      await tester.pump();

      AnimatedRotation rotation() => tester.widget<AnimatedRotation>(
        find.descendant(
          of: find.byKey(const Key('profileContact')),
          matching: find.byType(AnimatedRotation),
        ),
      );

      expect(rotation().turns, 0);
      final expandIcon = tester.widget<ProfileSvgIcon>(
        find.byKey(const Key('profileContactExpandIcon')),
      );
      expect(expandIcon.asset.path, Assets.icons.profileChevronRight.path);

      await tester.tap(find.byKey(const Key('profileContact')));
      await tester.pump();
      expect(rotation().turns, 0.25);

      await tester.pump(const Duration(milliseconds: 200));
      expect(rotation().turns, 0.25);

      await tester.tap(find.byKey(const Key('profileContact')));
      await tester.pump();
      expect(rotation().turns, 0);
    },
  );
}
