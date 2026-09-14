import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lottie/lottie.dart';
import 'package:paga_aqui/core/theme/app_color_scheme.dart';
import 'package:paga_aqui/core/platform/android_app_launcher.dart';
import 'package:paga_aqui/core/url_launcher/app_url_launcher.dart';
import 'package:paga_aqui/data/models/contact/contact_message_source.dart';
import 'package:paga_aqui/data/models/license/apklis_license_result.dart';
import 'package:paga_aqui/data/models/license/device_trial.dart';
import 'package:paga_aqui/data/repositories/contact/contact_message_repository.dart';
import 'package:paga_aqui/data/repositories/license/device_trial_repository.dart';
import 'package:paga_aqui/data/repositories/license/license_repository.dart';
import 'package:paga_aqui/data/repositories/onboarding/onboarding_repository.dart';
import 'package:paga_aqui/features/license/bloc/license_bloc.dart';
import 'package:paga_aqui/features/license/license_gate_notifier.dart';
import 'package:paga_aqui/features/license/payment_guide_links.dart';
import 'package:paga_aqui/features/license/presentation/license_page.dart';
import 'package:paga_aqui/features/profile/contact/contact_us_links.dart';
import 'package:paga_aqui/l10n/app_localizations.dart';

class _StuckVerifyRepository implements LicenseRepository {
  _StuckVerifyRepository();

  final verifyGate = Completer<ApklisLicenseResult>();

  @override
  bool get isGateBypassed => false;

  @override
  Future<ApklisLicenseResult> purchaseWithApklis() async {
    return const ApklisLicenseResult(paid: false);
  }

  @override
  Future<ApklisLicenseResult> verifyWithApklis() => verifyGate.future;
}

class _OnboardingDone implements OnboardingRepository {
  @override
  bool get isCompleted => true;

  @override
  Future<void> markCompleted() async {}
}

class _ConsumedTrialRepository implements DeviceTrialRepository {
  DeviceTrial get _consumed {
    final now = DateTime.utc(2026, 9, 12);
    return DeviceTrial(
      status: DeviceTrialStatus.consumed,
      serverNow: now,
      consumedAt: now,
    );
  }

  @override
  Future<DeviceTrial> claimTrial() async => _consumed;

  @override
  Future<DeviceTrial> consumeTrial() async => _consumed;

  @override
  Future<DeviceTrial> getTrial() async => _consumed;
}

class _RecordingUrlLauncher implements AppUrlLauncher {
  _RecordingUrlLauncher({
    this.canLaunchResult = true,
    this.launchResult = true,
    this.throwOnLaunch = false,
  });

  bool canLaunchResult;
  bool launchResult;
  bool throwOnLaunch;
  Completer<bool>? launchDelay;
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
    if (launchDelay != null) return launchDelay!.future;
    return launchResult;
  }
}

class _StuckPurchaseRepository implements LicenseRepository {
  _StuckPurchaseRepository();

  final purchaseGate = Completer<ApklisLicenseResult>();

  @override
  bool get isGateBypassed => false;

  @override
  Future<ApklisLicenseResult> purchaseWithApklis() => purchaseGate.future;

  @override
  Future<ApklisLicenseResult> verifyWithApklis() async {
    return const ApklisLicenseResult(paid: false, statusCode: 402);
  }
}

class _FakePaywallRepository implements LicenseRepository {
  @override
  bool get isGateBypassed => false;

  @override
  Future<ApklisLicenseResult> purchaseWithApklis() async {
    return const ApklisLicenseResult(paid: false);
  }

  @override
  Future<ApklisLicenseResult> verifyWithApklis() async {
    return const ApklisLicenseResult(paid: false, statusCode: 402);
  }
}

class _SecondVerifyHangsRepository implements LicenseRepository {
  final secondVerify = Completer<ApklisLicenseResult>();
  int verifyCalls = 0;

  @override
  bool get isGateBypassed => false;

  @override
  Future<ApklisLicenseResult> purchaseWithApklis() async {
    return const ApklisLicenseResult(paid: false);
  }

  @override
  Future<ApklisLicenseResult> verifyWithApklis() {
    verifyCalls++;
    if (verifyCalls == 1) {
      return Future.value(
        const ApklisLicenseResult(paid: false, statusCode: 403),
      );
    }
    return secondVerify.future;
  }
}

class _RawJsonErrorRepository implements LicenseRepository {
  @override
  bool get isGateBypassed => false;

  @override
  Future<ApklisLicenseResult> purchaseWithApklis() async {
    return const ApklisLicenseResult(paid: false);
  }

  @override
  Future<ApklisLicenseResult> verifyWithApklis() async {
    return const ApklisLicenseResult(
      paid: false,
      statusCode: 402,
      error: '{"detail":"Descripcion del error"}',
    );
  }
}

class _FakeContactRepository implements ContactMessageRepository {
  @override
  Future<void> submit({
    required String message,
    required String phone,
    required String email,
    required ContactMessageSource source,
  }) async {}
}

Widget _licenseTestApp({
  required LicenseBloc bloc,
  _RecordingUrlLauncher? launcher,
  ContactMessageRepository? contactMessageRepository,
  bool disableAnimations = false,
  bool accessibleNavigation = false,
  TextScaler textScaler = TextScaler.noScaling,
}) {
  final urlLauncher = launcher ?? _RecordingUrlLauncher();
  return MaterialApp(
    locale: const Locale('es'),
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
    builder: (context, child) {
      final media = MediaQuery.of(context);
      return MediaQuery(
        data: media.copyWith(
          disableAnimations: disableAnimations,
          accessibleNavigation: accessibleNavigation,
          textScaler: textScaler,
        ),
        child: child!,
      );
    },
    home: BlocProvider.value(
      value: bloc,
      child: LicenseGatePage(
        urlLauncher: urlLauncher,
        contactMessageRepository: contactMessageRepository,
      ),
    ),
  );
}

Future<void> _pumpLicensePage(
  WidgetTester tester,
  LicenseBloc bloc, {
  _RecordingUrlLauncher? launcher,
  ContactMessageRepository? contactMessageRepository,
  bool disableAnimations = false,
  bool accessibleNavigation = false,
  TextScaler textScaler = TextScaler.noScaling,
}) async {
  await tester.pumpWidget(
    _licenseTestApp(
      bloc: bloc,
      launcher: launcher,
      contactMessageRepository: contactMessageRepository,
      disableAnimations: disableAnimations,
      accessibleNavigation: accessibleNavigation,
      textScaler: textScaler,
    ),
  );
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
  });
}

LicenseBloc _paywallBloc() {
  return LicenseBloc(
    licenseRepository: _FakePaywallRepository(),
    trialRepository: _ConsumedTrialRepository(),
    onboardingRepository: _OnboardingDone(),
    urlLauncher: _RecordingUrlLauncher(),
    androidAppLauncher: const UnsupportedAndroidAppLauncher(),
    gateNotifier: LicenseGateNotifier(),
  )..add(const LicenseEvent.retryPressed());
}

Finder _pageScrollable() {
  return find.descendant(
    of: find.byKey(const Key('license-page-scroll')),
    matching: find.byWidgetPredicate(
      (widget) =>
          widget is Scrollable && widget.axisDirection == AxisDirection.down,
    ),
  );
}

Future<void> _reveal(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(finder, 80, scrollable: _pageScrollable());
  await tester.pump();
}

Future<void> _pumpAsync(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
}

Future<void> _openTipsSheet(WidgetTester tester) async {
  await _reveal(tester, find.byKey(const Key('license-tips-help')));
  await tester.tap(find.byKey(const Key('license-tips-help')));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

void main() {
  testWidgets('shows spinner while remote verify is in flight', (tester) async {
    final repo = _StuckVerifyRepository();
    final bloc = LicenseBloc(
      licenseRepository: repo,
      trialRepository: _ConsumedTrialRepository(),
      onboardingRepository: _OnboardingDone(),
      urlLauncher: _RecordingUrlLauncher(),
      androidAppLauncher: const UnsupportedAndroidAppLauncher(),
      gateNotifier: LicenseGateNotifier(),
    )..add(const LicenseEvent.started());

    addTearDown(() {
      if (!repo.verifyGate.isCompleted) {
        repo.verifyGate.complete(
          const ApklisLicenseResult(paid: false, statusCode: 402),
        );
      }
      bloc.close();
    });

    await _pumpLicensePage(tester, bloc);
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.byKey(const Key('license-tips-help')), findsOneWidget);
    expect(find.textContaining('Transfermóvil puede demorar'), findsNothing);
    expect(find.text('Algunos consejos útiles:'), findsNothing);
    expect(find.text('1.'), findsNothing);
    expect(find.text('2.'), findsNothing);
    expect(find.text('3.'), findsNothing);
    repo.verifyGate.complete(
      const ApklisLicenseResult(paid: false, statusCode: 402),
    );
    await tester.pump();
  });

  testWidgets('hides the previous Apklis error while verify is in flight', (
    tester,
  ) async {
    final repo = _SecondVerifyHangsRepository();
    final bloc = LicenseBloc(
      licenseRepository: repo,
      trialRepository: _ConsumedTrialRepository(),
      onboardingRepository: _OnboardingDone(),
      urlLauncher: _RecordingUrlLauncher(),
      androidAppLauncher: const UnsupportedAndroidAppLauncher(),
      gateNotifier: LicenseGateNotifier(),
    )..add(const LicenseEvent.started());

    await bloc.stream.firstWhere((s) => s.showPaywall);
    addTearDown(() {
      if (!repo.secondVerify.isCompleted) {
        repo.secondVerify.complete(
          const ApklisLicenseResult(paid: false, statusCode: 403),
        );
      }
      bloc.close();
    });

    await _pumpLicensePage(tester, bloc);
    await tester.pump();

    expect(
      find.text('Inicia sesión en Apklis y vuelve a intentarlo.'),
      findsOneWidget,
    );

    await tester.tap(find.text('¿Ya compraste? Verificar licencia'));
    await tester.pump();

    expect(find.text('Comprobando tu licencia…'), findsOneWidget);
    expect(
      find.text('Inicia sesión en Apklis y vuelve a intentarlo.'),
      findsNothing,
    );

    repo.secondVerify.complete(
      const ApklisLicenseResult(paid: false, statusCode: 403),
    );
    await tester.pump();
    await tester.pump();

    expect(
      find.text('Inicia sesión en Apklis y vuelve a intentarlo.'),
      findsOneWidget,
    );
    expect(find.text('Comprobando tu licencia…'), findsNothing);
  });

  testWidgets('shows Transfermóvil tips on paywall before purchase', (
    tester,
  ) async {
    final repo = _FakePaywallRepository();
    final bloc = LicenseBloc(
      licenseRepository: repo,
      trialRepository: _ConsumedTrialRepository(),
      onboardingRepository: _OnboardingDone(),
      urlLauncher: _RecordingUrlLauncher(),
      androidAppLauncher: const UnsupportedAndroidAppLauncher(),
      gateNotifier: LicenseGateNotifier(),
    )..add(const LicenseEvent.retryPressed());

    await bloc.stream.firstWhere((s) => s.showPaywall);
    addTearDown(bloc.close);

    await _pumpLicensePage(tester, bloc);
    await tester.pump();

    expect(
      find.text('¿Problemas para pagar o activar? Ver consejos'),
      findsOneWidget,
    );
    expect(find.text('¿Ya pagaste y no se activó? Ver consejos'), findsNothing);
    expect(find.text('¿No se activa la licencia? Ver consejos'), findsNothing);
    expect(find.text('¿Problemas con el pago? Ver consejos'), findsNothing);
    expect(find.byKey(const Key('license-payment-guide')), findsNothing);
    expect(find.textContaining('¿El pago tarda?'), findsNothing);
    expect(find.textContaining('Transfermóvil puede demorar'), findsNothing);
    expect(find.textContaining('Mantén Apklis abierta'), findsNothing);
    expect(find.text('Comprar licencia'), findsOneWidget);
    expect(find.text('¿Ya compraste? Verificar licencia'), findsOneWidget);
    expect(find.text('Verificar licencia'), findsNothing);
    expect(find.text('Reintentar'), findsNothing);
    expect(find.byKey(const Key('license-purchase-icon')), findsOneWidget);
    expect(find.byKey(const Key('license-verify-icon')), findsOneWidget);
    expect(find.byKey(const Key('license-open-apklis-icon')), findsOneWidget);
    expect(find.text('1.'), findsNothing);
    expect(find.text('2.'), findsNothing);
    expect(find.text('3.'), findsNothing);
  });

  testWidgets('orders animation, copy, actions, help, then contact', (
    tester,
  ) async {
    final bloc = _paywallBloc();
    await bloc.stream.firstWhere((s) => s.showPaywall);
    addTearDown(bloc.close);

    await _pumpLicensePage(tester, bloc);
    await tester.pump();

    final animation = find.byKey(const Key('license-animation'));
    final title = find.text('Activa Paga Aquí');
    final purchase = find.text('Comprar licencia');
    final verify = find.text('¿Ya compraste? Verificar licencia');
    final openApklis = find.text('Abrir Apklis');
    final tipsHelp = find.byKey(const Key('license-tips-help'));
    final contact = find.byKey(const Key('license-contact-email'));
    final purchaseIcon = find.byKey(const Key('license-purchase-icon'));
    final verifyIcon = find.byKey(const Key('license-verify-icon'));
    final openApklisIcon = find.byKey(const Key('license-open-apklis-icon'));

    expect(animation, findsOneWidget);
    expect(find.text('Licencia'), findsNothing);
    expect(find.text('Verificación de licencia'), findsNothing);
    expect(title, findsOneWidget);
    expect(find.textContaining('Tu compra desbloquea la app'), findsOneWidget);
    expect(find.byKey(const Key('license-value-carousel')), findsNothing);
    expect(find.text('Tu licencia marca la diferencia'), findsNothing);
    expect(find.text('Encuentra dónde pagar'), findsNothing);
    expect(find.text('Ayuda a que el proyecto crezca'), findsNothing);
    expect(find.text('Apoya a la comunidad'), findsNothing);
    expect(tipsHelp, findsOneWidget);
    expect(
      tester.getTopLeft(animation).dy,
      lessThan(tester.getTopLeft(title).dy),
    );
    expect(
      tester.getTopLeft(title).dy,
      lessThan(tester.getTopLeft(purchase).dy),
    );
    expect(
      tester.getTopLeft(purchase).dy,
      lessThan(tester.getTopLeft(verify).dy),
    );
    expect(
      tester.getTopLeft(verify).dy,
      lessThan(tester.getTopLeft(openApklis).dy),
    );
    expect(
      tester.getTopLeft(openApklis).dy,
      lessThan(tester.getTopLeft(tipsHelp).dy),
    );
    expect(find.byKey(const Key('license-payment-guide')), findsNothing);
    expect(
      tester.getTopLeft(tipsHelp).dy,
      lessThan(tester.getTopLeft(contact).dy),
    );
    expect(purchaseIcon, findsOneWidget);
    expect(verifyIcon, findsOneWidget);
    expect(openApklisIcon, findsOneWidget);
    expect(
      tester.getTopLeft(purchaseIcon).dx,
      lessThan(tester.getTopLeft(purchase).dx),
    );
    expect(
      tester.getTopLeft(verifyIcon).dx,
      lessThan(tester.getTopLeft(verify).dx),
    );
    expect(
      tester.getTopLeft(openApklisIcon).dx,
      lessThan(tester.getTopLeft(openApklis).dx),
    );
    expect(tester.widget<Text>(openApklis).textAlign, TextAlign.center);
    expect(
      tester
          .widget<Text>(
            find.text('¿Problemas para pagar o activar? Ver consejos'),
          )
          .textAlign,
      TextAlign.start,
    );

    final theme = Theme.of(tester.element(find.byType(LicenseGatePage)));
    final titleWidget = tester.widget<Text>(title);
    final subtitleWidget = tester.widget<Text>(
      find.textContaining('Tu compra desbloquea la app'),
    );
    expect(
      titleWidget.style?.fontSize,
      theme.textTheme.headlineMedium?.fontSize,
    );
    expect(
      titleWidget.style?.fontSize,
      greaterThan(theme.textTheme.headlineSmall?.fontSize ?? 0),
    );
    expect(subtitleWidget.style?.color, AppColorScheme.light.inputLabel);
    expect(subtitleWidget.style?.color, isNot(AppColorScheme.light.inputHint));
  });

  testWidgets('Open Apklis is centered; tips stay left-aligned', (
    tester,
  ) async {
    final bloc = _paywallBloc();
    await bloc.stream.firstWhere((s) => s.showPaywall);
    addTearDown(bloc.close);

    await _pumpLicensePage(tester, bloc);
    await tester.pump();

    final apklis = find.text('Abrir Apklis');
    final apklisIcon = find.byKey(const Key('license-open-apklis-icon'));
    final apklisButton = find.byKey(const Key('license-open-apklis'));
    final tips = find.text('¿Problemas para pagar o activar? Ver consejos');

    final groupCenter =
        (tester.getTopLeft(apklisIcon).dx + tester.getBottomRight(apklis).dx) /
        2;
    expect(groupCenter, closeTo(tester.getRect(apklisButton).center.dx, 16));
    expect(tester.getTopLeft(tips).dx, lessThan(tester.getTopLeft(apklis).dx));
    expect(
      tester.getTopLeft(apklisIcon).dx,
      lessThan(tester.getTopLeft(apklis).dx),
    );
  });

  testWidgets('shows localized AppError instead of raw Apklis JSON', (
    tester,
  ) async {
    final repo = _RawJsonErrorRepository();
    final bloc = LicenseBloc(
      licenseRepository: repo,
      trialRepository: _ConsumedTrialRepository(),
      onboardingRepository: _OnboardingDone(),
      urlLauncher: _RecordingUrlLauncher(),
      androidAppLauncher: const UnsupportedAndroidAppLauncher(),
      gateNotifier: LicenseGateNotifier(),
    )..add(const LicenseEvent.retryPressed());

    await bloc.stream.firstWhere((s) => s.showPaywall);
    addTearDown(bloc.close);

    await _pumpLicensePage(tester, bloc);
    await tester.pump();

    expect(find.textContaining('{"detail"'), findsNothing);
    expect(find.textContaining('Aún no se activa la licencia'), findsOneWidget);
    expect(
      find.textContaining('Aún no aparece el pago de la licencia'),
      findsNothing,
    );
  });

  testWidgets('PopScope blocks back navigation on paywall', (tester) async {
    final repo = _FakePaywallRepository();
    final bloc = LicenseBloc(
      licenseRepository: repo,
      trialRepository: _ConsumedTrialRepository(),
      onboardingRepository: _OnboardingDone(),
      urlLauncher: _RecordingUrlLauncher(),
      androidAppLauncher: const UnsupportedAndroidAppLauncher(),
      gateNotifier: LicenseGateNotifier(),
    )..add(const LicenseEvent.retryPressed());

    await bloc.stream.firstWhere((s) => s.showPaywall);
    addTearDown(bloc.close);

    await _pumpLicensePage(tester, bloc);
    await tester.pump();
    final popScope = tester.widget<PopScope>(find.byType(PopScope));
    expect(popScope.canPop, isFalse);
  });

  testWidgets('opens Transfermóvil tips in a bottom sheet and closes them', (
    tester,
  ) async {
    final repo = _FakePaywallRepository();
    final bloc = LicenseBloc(
      licenseRepository: repo,
      trialRepository: _ConsumedTrialRepository(),
      onboardingRepository: _OnboardingDone(),
      urlLauncher: _RecordingUrlLauncher(),
      androidAppLauncher: const UnsupportedAndroidAppLauncher(),
      gateNotifier: LicenseGateNotifier(),
    )..add(const LicenseEvent.retryPressed());

    await bloc.stream.firstWhere((s) => s.showPaywall);
    addTearDown(bloc.close);

    await _pumpLicensePage(tester, bloc);
    await tester.pump();

    await _openTipsSheet(tester);

    expect(find.text('Entendido'), findsOneWidget);
    expect(find.byKey(const Key('license-payment-guide')), findsOneWidget);
    expect(
      find.textContaining('¿Problemas para pagar? Ver la guía paso a paso'),
      findsOneWidget,
    );
    expect(
      tester.getTopLeft(find.byKey(const Key('license-payment-guide'))).dy,
      lessThan(
        tester.getTopLeft(find.textContaining('¿La verificación falla?')).dy,
      ),
    );
    expect(find.textContaining('¿La verificación falla?'), findsOneWidget);
    expect(find.textContaining('¿El pago tarda?'), findsNothing);
    expect(find.textContaining('Transfermóvil puede demorar'), findsOneWidget);
    expect(find.textContaining('Mantén Apklis abierta'), findsOneWidget);
    expect(find.textContaining('cierra sesión en Apklis'), findsOneWidget);
    expect(find.textContaining('Espera una hora'), findsOneWidget);
    expect(find.text('•'), findsNWidgets(3));
    expect(find.text('1.'), findsNothing);
    expect(find.text('2.'), findsNothing);
    expect(find.text('3.'), findsNothing);

    await tester.tap(find.text('Entendido'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Entendido'), findsNothing);
    expect(find.byKey(const Key('license-payment-guide')), findsNothing);
    expect(find.textContaining('Transfermóvil puede demorar'), findsNothing);
    expect(find.text('Activa Paga Aquí'), findsOneWidget);
    expect(tester.widget<PopScope>(find.byType(PopScope)).canPop, isFalse);
  });

  testWidgets('keeps tips sheet available while remote verify is in flight', (
    tester,
  ) async {
    final repo = _StuckVerifyRepository();
    final bloc = LicenseBloc(
      licenseRepository: repo,
      trialRepository: _ConsumedTrialRepository(),
      onboardingRepository: _OnboardingDone(),
      urlLauncher: _RecordingUrlLauncher(),
      androidAppLauncher: const UnsupportedAndroidAppLauncher(),
      gateNotifier: LicenseGateNotifier(),
    )..add(const LicenseEvent.started());

    addTearDown(() {
      if (!repo.verifyGate.isCompleted) {
        repo.verifyGate.complete(
          const ApklisLicenseResult(paid: false, statusCode: 402),
        );
      }
      bloc.close();
    });

    await _pumpLicensePage(tester, bloc);
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await _openTipsSheet(tester);
    expect(find.text('Entendido'), findsOneWidget);
    expect(find.byKey(const Key('license-payment-guide')), findsOneWidget);
    expect(find.textContaining('Transfermóvil puede demorar'), findsOneWidget);
    repo.verifyGate.complete(
      const ApklisLicenseResult(paid: false, statusCode: 402),
    );
    await tester.pump();
  });

  testWidgets('barrier tap dismisses tips sheet instead of stacking another', (
    tester,
  ) async {
    final repo = _FakePaywallRepository();
    final bloc = LicenseBloc(
      licenseRepository: repo,
      trialRepository: _ConsumedTrialRepository(),
      onboardingRepository: _OnboardingDone(),
      urlLauncher: _RecordingUrlLauncher(),
      androidAppLauncher: const UnsupportedAndroidAppLauncher(),
      gateNotifier: LicenseGateNotifier(),
    )..add(const LicenseEvent.retryPressed());

    await bloc.stream.firstWhere((s) => s.showPaywall);
    addTearDown(bloc.close);

    await _pumpLicensePage(tester, bloc);
    await tester.pump();

    await _openTipsSheet(tester);
    expect(find.text('Entendido'), findsOneWidget);

    await tester.tapAt(const Offset(20, 20));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Entendido'), findsNothing);
    expect(find.textContaining('Transfermóvil puede demorar'), findsNothing);
    expect(
      find.text('¿Problemas para pagar o activar? Ver consejos'),
      findsOneWidget,
    );
  });

  testWidgets('hides purchase icon while purchase is in flight', (
    tester,
  ) async {
    final repo = _StuckPurchaseRepository();
    final bloc = LicenseBloc(
      licenseRepository: repo,
      trialRepository: _ConsumedTrialRepository(),
      onboardingRepository: _OnboardingDone(),
      urlLauncher: _RecordingUrlLauncher(),
      androidAppLauncher: const UnsupportedAndroidAppLauncher(),
      gateNotifier: LicenseGateNotifier(),
    )..add(const LicenseEvent.retryPressed());

    await bloc.stream.firstWhere((s) => s.showPaywall);
    addTearDown(() {
      if (!repo.purchaseGate.isCompleted) {
        repo.purchaseGate.complete(const ApklisLicenseResult(paid: false));
      }
      bloc.close();
    });

    await _pumpLicensePage(tester, bloc);
    await tester.pump();

    await tester.tap(find.text('Comprar licencia'));
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(
      find.byKey(const Key('license-purchase-icon')).hitTestable(),
      findsNothing,
    );
    expect(find.byKey(const Key('license-verify-icon')), findsOneWidget);
    expect(
      tester
          .widget<TextButton>(find.widgetWithText(TextButton, 'Abrir Apklis'))
          .onPressed,
      isNull,
    );
    expect(find.byKey(const Key('license-payment-guide')), findsNothing);
    expect(
      tester
          .widget<IconButton>(find.byKey(const Key('license-contact-email')))
          .onPressed,
      isNotNull,
    );

    await _openTipsSheet(tester);
    expect(
      tester
          .widget<TextButton>(
            find.descendant(
              of: find.byKey(const Key('license-payment-guide')),
              matching: find.byType(TextButton),
            ),
          )
          .onPressed,
      isNotNull,
    );
  });

  testWidgets('license animation repeats when motion is allowed', (
    tester,
  ) async {
    final bloc = _paywallBloc();
    await bloc.stream.firstWhere((s) => s.showPaywall);
    addTearDown(bloc.close);

    await _pumpLicensePage(tester, bloc);
    await tester.pump();

    expect(
      tester
          .widget<LottieBuilder>(find.byKey(const Key('license-animation')))
          .repeat,
      isTrue,
    );
  });

  testWidgets('reduced motion plays license animation once', (tester) async {
    final bloc = _paywallBloc();
    await bloc.stream.firstWhere((s) => s.showPaywall);
    addTearDown(bloc.close);

    await _pumpLicensePage(tester, bloc, disableAnimations: true);
    await tester.pump();

    expect(
      tester
          .widget<LottieBuilder>(find.byKey(const Key('license-animation')))
          .repeat,
      isFalse,
    );
  });

  testWidgets('accessible navigation plays license animation once', (
    tester,
  ) async {
    final bloc = _paywallBloc();
    await bloc.stream.firstWhere((s) => s.showPaywall);
    addTearDown(bloc.close);

    await _pumpLicensePage(tester, bloc, accessibleNavigation: true);
    await tester.pump();

    expect(
      tester
          .widget<LottieBuilder>(find.byKey(const Key('license-animation')))
          .repeat,
      isFalse,
    );
  });

  testWidgets('payment guide launches the WhatsApp channel post URI', (
    tester,
  ) async {
    final launcher = _RecordingUrlLauncher();
    final bloc = _paywallBloc();
    await bloc.stream.firstWhere((s) => s.showPaywall);
    addTearDown(bloc.close);

    await _pumpLicensePage(tester, bloc, launcher: launcher);
    await tester.pump();

    expect(find.byKey(const Key('license-payment-guide')), findsNothing);
    await _openTipsSheet(tester);
    await tester.tap(find.byKey(const Key('license-payment-guide')));
    await _pumpAsync(tester);

    expect(launcher.launched, [PaymentGuideLinks.uri]);
    expect(launcher.launched.single.path, endsWith('/110'));
    expect(launcher.launched.single.host, isNot('chat.whatsapp.com'));
    expect(launcher.launched.single, isNot(ContactUsLinks.whatsappUri));
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('payment guide launch failure shows localized snackbar', (
    tester,
  ) async {
    final launcher = _RecordingUrlLauncher(canLaunchResult: false);
    final bloc = _paywallBloc();
    await bloc.stream.firstWhere((s) => s.showPaywall);
    addTearDown(bloc.close);

    await _pumpLicensePage(tester, bloc, launcher: launcher);
    await tester.pump();

    expect(find.byKey(const Key('license-payment-guide')), findsNothing);
    await _openTipsSheet(tester);
    await tester.tap(find.byKey(const Key('license-payment-guide')));
    await _pumpAsync(tester);

    expect(launcher.launchCalls, 0);
    expect(
      find.text(
        'No se pudo abrir el enlace. Comprueba que tengas la app o el navegador disponible.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('payment guide launch false shows localized snackbar', (
    tester,
  ) async {
    final launcher = _RecordingUrlLauncher(launchResult: false);
    final bloc = _paywallBloc();
    await bloc.stream.firstWhere((s) => s.showPaywall);
    addTearDown(bloc.close);

    await _pumpLicensePage(tester, bloc, launcher: launcher);
    await tester.pump();

    await _openTipsSheet(tester);
    await tester.tap(find.byKey(const Key('license-payment-guide')));
    await _pumpAsync(tester);

    expect(launcher.launched, [PaymentGuideLinks.uri]);
    expect(
      find.text(
        'No se pudo abrir el enlace. Comprueba que tengas la app o el navegador disponible.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('payment guide launch exception shows localized snackbar', (
    tester,
  ) async {
    final launcher = _RecordingUrlLauncher(throwOnLaunch: true);
    final bloc = _paywallBloc();
    await bloc.stream.firstWhere((s) => s.showPaywall);
    addTearDown(bloc.close);

    await _pumpLicensePage(tester, bloc, launcher: launcher);
    await tester.pump();

    await _openTipsSheet(tester);
    await tester.tap(find.byKey(const Key('license-payment-guide')));
    await _pumpAsync(tester);

    expect(
      find.text(
        'No se pudo abrir el enlace. Comprueba que tengas la app o el navegador disponible.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('contact icons launch Profile destinations', (tester) async {
    final launcher = _RecordingUrlLauncher();
    final bloc = _paywallBloc();
    await bloc.stream.firstWhere((s) => s.showPaywall);
    addTearDown(bloc.close);

    await _pumpLicensePage(tester, bloc, launcher: launcher);
    await tester.pump();

    await _reveal(tester, find.byKey(const Key('license-contact-email')));
    await tester.tap(find.byKey(const Key('license-contact-email')));
    await _pumpAsync(tester);
    expect(launcher.launched, [ContactUsLinks.emailUri]);

    await tester.tap(find.byKey(const Key('license-contact-whatsapp')));
    await _pumpAsync(tester);
    expect(launcher.launched.last, ContactUsLinks.whatsappUri);
    expect(launcher.launched.last.host, 'chat.whatsapp.com');
    expect(launcher.launched.last.path, contains('BdxmEEsZCU75XkijoJCvWq'));
    expect(launcher.launched.last, isNot(PaymentGuideLinks.uri));
  });

  testWidgets('contact launch failure shows Profile snackbar copy', (
    tester,
  ) async {
    final launcher = _RecordingUrlLauncher(canLaunchResult: false);
    final bloc = _paywallBloc();
    await bloc.stream.firstWhere((s) => s.showPaywall);
    addTearDown(bloc.close);

    await _pumpLicensePage(tester, bloc, launcher: launcher);
    await tester.pump();

    await _reveal(tester, find.byKey(const Key('license-contact-telegram')));
    await tester.tap(find.byKey(const Key('license-contact-telegram')));
    await _pumpAsync(tester);

    expect(launcher.launched, isEmpty);
    expect(
      find.text(
        'No se pudo abrir el enlace. Comprueba que tengas la app o el navegador disponible.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('repeated contact taps are ignored while launching', (
    tester,
  ) async {
    final delay = Completer<bool>();
    final launcher = _RecordingUrlLauncher()..launchDelay = delay;
    final bloc = _paywallBloc();
    await bloc.stream.firstWhere((s) => s.showPaywall);
    addTearDown(bloc.close);

    await _pumpLicensePage(tester, bloc, launcher: launcher);
    await tester.pump();

    await _reveal(tester, find.byKey(const Key('license-contact-facebook')));
    await tester.tap(find.byKey(const Key('license-contact-facebook')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('license-contact-email')));
    await tester.pump();

    expect(launcher.launchCalls, 1);
    delay.complete(true);
    await _pumpAsync(tester);
  });

  testWidgets('narrow screen and large text do not overflow', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final bloc = _paywallBloc();
    await bloc.stream.firstWhere((s) => s.showPaywall);
    addTearDown(bloc.close);

    await _pumpLicensePage(
      tester,
      bloc,
      textScaler: const TextScaler.linear(2),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('Activa Paga Aquí'), findsOneWidget);
    expect(find.byKey(const Key('license-value-carousel')), findsNothing);
    expect(
      tester.widget<Text>(find.text('Abrir Apklis')).textAlign,
      TextAlign.center,
    );
    await _reveal(tester, find.byKey(const Key('license-contact-email')));
    expect(find.byKey(const Key('license-contact-email')), findsOneWidget);
  });

  testWidgets('tips stay available while remote verify is in flight', (
    tester,
  ) async {
    final repo = _StuckVerifyRepository();
    final launcher = _RecordingUrlLauncher();
    final bloc = LicenseBloc(
      licenseRepository: repo,
      trialRepository: _ConsumedTrialRepository(),
      onboardingRepository: _OnboardingDone(),
      urlLauncher: launcher,
      androidAppLauncher: const UnsupportedAndroidAppLauncher(),
      gateNotifier: LicenseGateNotifier(),
    )..add(const LicenseEvent.started());

    addTearDown(() {
      if (!repo.verifyGate.isCompleted) {
        repo.verifyGate.complete(
          const ApklisLicenseResult(paid: false, statusCode: 402),
        );
      }
      bloc.close();
    });

    await _pumpLicensePage(tester, bloc, launcher: launcher);
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.byKey(const Key('license-payment-guide')), findsNothing);
    expect(find.byKey(const Key('license-tips-help')), findsOneWidget);
    expect(
      tester
          .widget<IconButton>(find.byKey(const Key('license-contact-email')))
          .onPressed,
      isNotNull,
    );

    await _openTipsSheet(tester);
    expect(
      tester
          .widget<TextButton>(
            find.descendant(
              of: find.byKey(const Key('license-payment-guide')),
              matching: find.byType(TextButton),
            ),
          )
          .onPressed,
      isNotNull,
    );

    repo.verifyGate.complete(
      const ApklisLicenseResult(paid: false, statusCode: 402),
    );
    await tester.pump();
  });

  testWidgets('write-to-us button opens the shared sheet', (tester) async {
    final bloc = _paywallBloc();
    await bloc.stream.firstWhere((s) => s.showPaywall);
    addTearDown(bloc.close);

    await _pumpLicensePage(
      tester,
      bloc,
      contactMessageRepository: _FakeContactRepository(),
    );
    await tester.pump();

    await _reveal(tester, find.byKey(const Key('contact-write-license')));
    expect(find.byKey(const Key('license-contact-email')), findsOneWidget);
    expect(find.text('¿Necesitas ayuda?'), findsOneWidget);
    expect(find.text('¿Necesitas ayuda? Contáctanos'), findsNothing);
    expect(find.text('Contáctanos'), findsNothing);
    expect(
      tester.getTopLeft(find.byKey(const Key('contact-write-license'))).dy -
          tester.getBottomLeft(find.text('¿Necesitas ayuda?')).dy,
      greaterThanOrEqualTo(8),
    );
    await tester.tap(find.byKey(const Key('contact-write-license')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byKey(const Key('contact-message-field')), findsOneWidget);
    expect(find.byKey(const Key('contact-message-phone')), findsOneWidget);
    expect(find.byKey(const Key('contact-message-email')), findsOneWidget);
    expect(
      find.text('Describe un problema, una sugerencia o una opinión'),
      findsOneWidget,
    );
    expect(
      find.text('Deja un teléfono o correo para escribirte y ayudarte.'),
      findsNothing,
    );
  });

  testWidgets(
    'trial manage screen goes to the map with a success snack after paid verify',
    (tester) async {
      final license = _MutableLicenseRepository(
        verifyResult: const ApklisLicenseResult(paid: false, statusCode: 402),
      );
      final trial = _MutableTrialRepository(getResult: _activeTrial());
      final bloc = LicenseBloc(
        licenseRepository: license,
        trialRepository: trial,
        onboardingRepository: _OnboardingDone(),
        urlLauncher: _RecordingUrlLauncher(),
        androidAppLauncher: const UnsupportedAndroidAppLauncher(),
        gateNotifier: LicenseGateNotifier(),
      )..add(const LicenseEvent.started());
      await bloc.stream.firstWhere((state) => state.isTrialActive);

      await _pumpManagedLicenseOnRouter(tester, bloc);
      addTearDown(bloc.close);
      await tester.pump();
      expect(find.byType(LicenseGatePage), findsOneWidget);
      expect(find.byKey(const Key('map-dest')), findsNothing);

      license.verifyResult = const ApklisLicenseResult(paid: true);
      bloc.add(const LicenseEvent.appResumed());
      await bloc.stream.firstWhere((state) => state.isPaid);
      await tester.pump();

      expect(find.byKey(const Key('map-dest')), findsOneWidget);
      expect(find.byType(LicenseGatePage), findsNothing);
      expect(find.text('Licencia comprada correctamente.'), findsOneWidget);
      expect(find.byType(SnackBar), findsOneWidget);
    },
  );

  testWidgets('unpaid manage screen stays put when resume stays unpaid', (
    tester,
  ) async {
    final license = _MutableLicenseRepository();
    final trial = _MutableTrialRepository(getResult: _consumedTrial());
    final bloc = LicenseBloc(
      licenseRepository: license,
      trialRepository: trial,
      onboardingRepository: _OnboardingDone(),
      urlLauncher: _RecordingUrlLauncher(),
      androidAppLauncher: const UnsupportedAndroidAppLauncher(),
      gateNotifier: LicenseGateNotifier(),
    )..add(const LicenseEvent.started());
    await bloc.stream.firstWhere((state) => state.showPaywall);

    await _pumpManagedLicenseOnRouter(tester, bloc);
    addTearDown(bloc.close);
    await tester.pump();

    bloc.add(const LicenseEvent.appResumed());
    await tester.pump();
    await tester.pump();

    expect(find.byType(LicenseGatePage), findsOneWidget);
    expect(find.byKey(const Key('map-dest')), findsNothing);
    expect(find.byType(SnackBar), findsNothing);
    expect(bloc.state.isPaid, isFalse);
  });

  testWidgets(
    'locked paywall goes to the map with a success snack after paid verify',
    (tester) async {
      final license = _MutableLicenseRepository();
      final trial = _MutableTrialRepository(getResult: _consumedTrial());
      final bloc = LicenseBloc(
        licenseRepository: license,
        trialRepository: trial,
        onboardingRepository: _OnboardingDone(),
        urlLauncher: _RecordingUrlLauncher(),
        androidAppLauncher: const UnsupportedAndroidAppLauncher(),
        gateNotifier: LicenseGateNotifier(),
      )..add(const LicenseEvent.started());
      await bloc.stream.firstWhere((state) => state.showPaywall);

      await _pumpManagedLicenseOnRouter(tester, bloc);
      addTearDown(bloc.close);
      await tester.pump();

      license.verifyResult = const ApklisLicenseResult(paid: true);
      bloc.add(const LicenseEvent.retryPressed());
      await bloc.stream.firstWhere((state) => state.isPaid);
      await tester.pump();

      expect(find.byKey(const Key('map-dest')), findsOneWidget);
      expect(find.byType(LicenseGatePage), findsNothing);
      expect(find.text('Licencia comprada correctamente.'), findsOneWidget);
    },
  );

  testWidgets(
    'already-paid manage screen stays put after another paid verify',
    (tester) async {
      final license = _MutableLicenseRepository(
        verifyResult: const ApklisLicenseResult(paid: true),
      );
      final trial = _MutableTrialRepository(getResult: _consumedTrial());
      final bloc = LicenseBloc(
        licenseRepository: license,
        trialRepository: trial,
        onboardingRepository: _OnboardingDone(),
        urlLauncher: _RecordingUrlLauncher(),
        androidAppLauncher: const UnsupportedAndroidAppLauncher(),
        gateNotifier: LicenseGateNotifier(),
      )..add(const LicenseEvent.started());
      await bloc.stream.firstWhere((state) => state.isPaid);

      await _pumpManagedLicenseOnRouter(tester, bloc);
      addTearDown(bloc.close);
      await tester.pump();
      expect(find.byType(LicenseGatePage), findsOneWidget);

      bloc.add(const LicenseEvent.appResumed());
      await bloc.stream.firstWhere(
        (state) => state.isPaid && !state.isChecking,
      );
      await tester.pump();

      expect(find.byType(LicenseGatePage), findsOneWidget);
      expect(find.byKey(const Key('map-dest')), findsNothing);
      expect(find.byType(SnackBar), findsNothing);
      expect(bloc.state.isPaid, isTrue);
    },
  );
}

DeviceTrial _activeTrial() {
  final now = DateTime.utc(2026, 9, 12, 12);
  return DeviceTrial(
    status: DeviceTrialStatus.active,
    serverNow: now,
    startedAt: now,
    expiresAt: now.add(const Duration(hours: 72)),
  );
}

DeviceTrial _consumedTrial() {
  final now = DateTime.utc(2026, 9, 12);
  return DeviceTrial(
    status: DeviceTrialStatus.consumed,
    serverNow: now,
    consumedAt: now,
  );
}

class _MutableLicenseRepository implements LicenseRepository {
  _MutableLicenseRepository({
    this.verifyResult = const ApklisLicenseResult(paid: false, statusCode: 402),
  });

  ApklisLicenseResult verifyResult;

  @override
  bool get isGateBypassed => false;

  @override
  Future<ApklisLicenseResult> purchaseWithApklis() async {
    return const ApklisLicenseResult(paid: false);
  }

  @override
  Future<ApklisLicenseResult> verifyWithApklis() async => verifyResult;
}

class _MutableTrialRepository implements DeviceTrialRepository {
  _MutableTrialRepository({required this.getResult});

  DeviceTrial getResult;

  @override
  Future<DeviceTrial> claimTrial() async => getResult;

  @override
  Future<DeviceTrial> consumeTrial() async => _consumedTrial();

  @override
  Future<DeviceTrial> getTrial() async => getResult;
}

Future<void> _pumpManagedLicenseOnRouter(
  WidgetTester tester,
  LicenseBloc bloc,
) async {
  final router = GoRouter(
    initialLocation: '/license?manage=true',
    routes: [
      GoRoute(
        path: '/map',
        pageBuilder: (_, __) => const NoTransitionPage<void>(
          child: Scaffold(body: Text('map-dest', key: Key('map-dest'))),
        ),
      ),
      GoRoute(
        path: '/license',
        pageBuilder: (_, __) => NoTransitionPage<void>(
          child: LicenseGatePage(
            manageMode: true,
            urlLauncher: _RecordingUrlLauncher(),
            contactMessageRepository: _FakeContactRepository(),
          ),
        ),
      ),
    ],
  );
  addTearDown(router.dispose);
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
  });

  await tester.pumpWidget(
    BlocProvider.value(
      value: bloc,
      child: MaterialApp.router(
        locale: const Locale('es'),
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
        routerConfig: router,
        builder: (context, child) {
          return MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: child!,
          );
        },
      ),
    ),
  );
}
