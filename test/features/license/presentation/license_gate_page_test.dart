import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paga_aqui/core/theme/app_color_scheme.dart';
import 'package:paga_aqui/core/platform/android_app_launcher.dart';
import 'package:paga_aqui/core/url_launcher/app_url_launcher.dart';
import 'package:paga_aqui/data/models/license/apklis_license_result.dart';
import 'package:paga_aqui/data/repositories/license/license_repository.dart';
import 'package:paga_aqui/data/repositories/onboarding/onboarding_repository.dart';
import 'package:paga_aqui/features/license/bloc/license_bloc.dart';
import 'package:paga_aqui/features/license/license_gate_notifier.dart';
import 'package:paga_aqui/features/license/presentation/license_page.dart';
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

class _UrlLauncher implements AppUrlLauncher {
  @override
  Future<bool> canLaunch(Uri uri) async => true;

  @override
  Future<bool> launch(Uri uri) async => true;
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

Widget _licenseTestApp({required LicenseBloc bloc}) {
  return MaterialApp(
    locale: const Locale('es'),
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    theme: ThemeData(extensions: const [AppColorScheme.light]),
    home: BlocProvider.value(value: bloc, child: const LicenseGatePage()),
  );
}

Future<void> _pumpLicensePage(WidgetTester tester, LicenseBloc bloc) async {
  await tester.pumpWidget(_licenseTestApp(bloc: bloc));
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
  });
}

Future<void> _openTipsSheet(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('license-tips-help')));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

void main() {
  testWidgets('shows spinner while remote verify is in flight', (tester) async {
    final repo = _StuckVerifyRepository();
    final bloc = LicenseBloc(
      licenseRepository: repo,
      onboardingRepository: _OnboardingDone(),
      urlLauncher: _UrlLauncher(),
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

  testWidgets('shows Transfermóvil tips on paywall before purchase', (
    tester,
  ) async {
    final repo = _FakePaywallRepository();
    final bloc = LicenseBloc(
      licenseRepository: repo,
      onboardingRepository: _OnboardingDone(),
      urlLauncher: _UrlLauncher(),
      androidAppLauncher: const UnsupportedAndroidAppLauncher(),
      gateNotifier: LicenseGateNotifier(),
    )..add(const LicenseEvent.retryPressed());

    await bloc.stream.firstWhere((s) => s.showPaywall);
    addTearDown(bloc.close);

    await _pumpLicensePage(tester, bloc);
    await tester.pump();

    expect(
      find.text('¿No se activa la licencia? Ver consejos'),
      findsOneWidget,
    );
    expect(find.text('¿Problemas con el pago? Ver consejos'), findsNothing);
    expect(find.textContaining('¿El pago tarda?'), findsNothing);
    expect(find.textContaining('Transfermóvil puede demorar'), findsNothing);
    expect(find.textContaining('Mantén Apklis abierta'), findsNothing);
    expect(find.text('Comprar licencia'), findsOneWidget);
    expect(find.text('Verificar licencia'), findsOneWidget);
    expect(find.text('Reintentar'), findsNothing);
    expect(find.byKey(const Key('license-purchase-icon')), findsOneWidget);
    expect(find.byKey(const Key('license-verify-icon')), findsOneWidget);
    expect(find.byKey(const Key('license-open-apklis-icon')), findsOneWidget);
    expect(find.text('1.'), findsNothing);
    expect(find.text('2.'), findsNothing);
    expect(find.text('3.'), findsNothing);
  });

  testWidgets('orders animation, copy, actions, then tips', (tester) async {
    final repo = _FakePaywallRepository();
    final bloc = LicenseBloc(
      licenseRepository: repo,
      onboardingRepository: _OnboardingDone(),
      urlLauncher: _UrlLauncher(),
      androidAppLauncher: const UnsupportedAndroidAppLauncher(),
      gateNotifier: LicenseGateNotifier(),
    )..add(const LicenseEvent.retryPressed());

    await bloc.stream.firstWhere((s) => s.showPaywall);
    addTearDown(bloc.close);

    await _pumpLicensePage(tester, bloc);
    await tester.pump();

    final animation = find.byKey(const Key('license-animation'));
    final title = find.text('Verificación de licencia');
    final purchase = find.text('Comprar licencia');
    final verify = find.text('Verificar licencia');
    final tipsHelp = find.byKey(const Key('license-tips-help'));
    final purchaseIcon = find.byKey(const Key('license-purchase-icon'));
    final verifyIcon = find.byKey(const Key('license-verify-icon'));
    final openApklisIcon = find.byKey(const Key('license-open-apklis-icon'));

    expect(animation, findsOneWidget);
    expect(find.text('Licencia'), findsNothing);
    expect(title, findsOneWidget);
    expect(
      find.textContaining('Verificamos tu compra para activar Paga Aquí'),
      findsOneWidget,
    );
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
      lessThan(tester.getTopLeft(tipsHelp).dy),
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

    final theme = Theme.of(tester.element(find.byType(LicenseGatePage)));
    final titleWidget = tester.widget<Text>(title);
    final subtitleWidget = tester.widget<Text>(
      find.textContaining('Verificamos tu compra para activar Paga Aquí'),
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

  testWidgets('shows localized AppError instead of raw Apklis JSON', (
    tester,
  ) async {
    final repo = _RawJsonErrorRepository();
    final bloc = LicenseBloc(
      licenseRepository: repo,
      onboardingRepository: _OnboardingDone(),
      urlLauncher: _UrlLauncher(),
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
      onboardingRepository: _OnboardingDone(),
      urlLauncher: _UrlLauncher(),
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
      onboardingRepository: _OnboardingDone(),
      urlLauncher: _UrlLauncher(),
      androidAppLauncher: const UnsupportedAndroidAppLauncher(),
      gateNotifier: LicenseGateNotifier(),
    )..add(const LicenseEvent.retryPressed());

    await bloc.stream.firstWhere((s) => s.showPaywall);
    addTearDown(bloc.close);

    await _pumpLicensePage(tester, bloc);
    await tester.pump();

    await _openTipsSheet(tester);

    expect(find.text('Entendido'), findsOneWidget);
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
    expect(find.textContaining('Transfermóvil puede demorar'), findsNothing);
    expect(find.text('Verificación de licencia'), findsOneWidget);
    expect(tester.widget<PopScope>(find.byType(PopScope)).canPop, isFalse);
  });

  testWidgets('keeps tips sheet available while remote verify is in flight', (
    tester,
  ) async {
    final repo = _StuckVerifyRepository();
    final bloc = LicenseBloc(
      licenseRepository: repo,
      onboardingRepository: _OnboardingDone(),
      urlLauncher: _UrlLauncher(),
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
      onboardingRepository: _OnboardingDone(),
      urlLauncher: _UrlLauncher(),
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
      find.text('¿No se activa la licencia? Ver consejos'),
      findsOneWidget,
    );
  });

  testWidgets('hides purchase icon while purchase is in flight', (
    tester,
  ) async {
    final repo = _StuckPurchaseRepository();
    final bloc = LicenseBloc(
      licenseRepository: repo,
      onboardingRepository: _OnboardingDone(),
      urlLauncher: _UrlLauncher(),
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
  });
}
