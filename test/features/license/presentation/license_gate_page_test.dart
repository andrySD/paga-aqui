import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paga_aqui/core/theme/app_color_scheme.dart';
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
    theme: ThemeData(
      extensions: const [AppColorScheme.light],
    ),
    home: BlocProvider.value(
      value: bloc,
      child: const LicenseGatePage(),
    ),
  );
}

void main() {
  testWidgets('shows spinner while remote verify is in flight', (tester) async {
    final repo = _StuckVerifyRepository();
    final bloc = LicenseBloc(
      licenseRepository: repo,
      onboardingRepository: _OnboardingDone(),
      urlLauncher: _UrlLauncher(),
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

    await tester.pumpWidget(
      _licenseTestApp(bloc: bloc),
    );
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Si el pago no aparece'), findsOneWidget);
    expect(
      find.textContaining('Transfermóvil a menudo no notifica'),
      findsOneWidget,
    );
  });

  testWidgets('shows Transfermóvil tips on paywall before purchase', (
    tester,
  ) async {
    final repo = _FakePaywallRepository();
    final bloc = LicenseBloc(
      licenseRepository: repo,
      onboardingRepository: _OnboardingDone(),
      urlLauncher: _UrlLauncher(),
      gateNotifier: LicenseGateNotifier(),
    )..add(const LicenseEvent.retryPressed());

    await bloc.stream.firstWhere((s) => s.showPaywall);
    addTearDown(bloc.close);

    await tester.pumpWidget(_licenseTestApp(bloc: bloc));
    await tester.pump();

    expect(find.text('Si el pago no aparece'), findsOneWidget);
    expect(
      find.textContaining('Mantén Apklis abierta'),
      findsOneWidget,
    );
    expect(
      find.textContaining('cierra sesión en Apklis'),
      findsOneWidget,
    );
    expect(
      find.textContaining('dentro de 1 hora'),
      findsOneWidget,
    );
    expect(find.text('Comprar licencia'), findsOneWidget);
  });

  testWidgets('shows localized AppError instead of raw Apklis JSON', (
    tester,
  ) async {
    final repo = _RawJsonErrorRepository();
    final bloc = LicenseBloc(
      licenseRepository: repo,
      onboardingRepository: _OnboardingDone(),
      urlLauncher: _UrlLauncher(),
      gateNotifier: LicenseGateNotifier(),
    )..add(const LicenseEvent.retryPressed());

    await bloc.stream.firstWhere((s) => s.showPaywall);
    addTearDown(bloc.close);

    await tester.pumpWidget(_licenseTestApp(bloc: bloc));
    await tester.pump();

    expect(find.textContaining('{"detail"'), findsNothing);
    expect(
      find.textContaining('Aún no aparece el pago de la licencia'),
      findsOneWidget,
    );
  });

  testWidgets('PopScope blocks back navigation on paywall', (tester) async {
    final repo = _FakePaywallRepository();
    final bloc = LicenseBloc(
      licenseRepository: repo,
      onboardingRepository: _OnboardingDone(),
      urlLauncher: _UrlLauncher(),
      gateNotifier: LicenseGateNotifier(),
    )..add(const LicenseEvent.retryPressed());

    await bloc.stream.firstWhere((s) => s.showPaywall);
    addTearDown(bloc.close);

    await tester.pumpWidget(_licenseTestApp(bloc: bloc));
    await tester.pump();
    final popScope = tester.widget<PopScope>(find.byType(PopScope));
    expect(popScope.canPop, isFalse);
  });
}
