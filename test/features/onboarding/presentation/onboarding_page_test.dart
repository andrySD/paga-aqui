import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:paga_aqui/core/theme/app_color_scheme.dart';
import 'package:paga_aqui/core/platform/android_app_launcher.dart';
import 'package:paga_aqui/core/url_launcher/app_url_launcher.dart';
import 'package:paga_aqui/data/models/license/apklis_license_result.dart';
import 'package:paga_aqui/data/models/license/device_trial.dart';
import 'package:paga_aqui/data/repositories/license/device_trial_repository.dart';
import 'package:paga_aqui/data/repositories/license/license_repository.dart';
import 'package:paga_aqui/data/repositories/onboarding/onboarding_repository.dart';
import 'package:paga_aqui/features/app/navigation/app_page_transitions.dart';
import 'package:paga_aqui/features/app/navigation/app_routes.dart';
import 'package:paga_aqui/features/license/bloc/license_bloc.dart';
import 'package:paga_aqui/features/license/license_gate_notifier.dart';
import 'package:paga_aqui/features/onboarding/bloc/onboarding_bloc.dart';
import 'package:paga_aqui/features/onboarding/presentation/onboarding_page.dart';
import 'package:paga_aqui/l10n/app_localizations.dart';

class _FakeOnboardingRepository implements OnboardingRepository {
  _FakeOnboardingRepository({this.markError});

  @override
  bool isCompleted = false;
  Object? markError;
  int markCalls = 0;

  @override
  Future<void> markCompleted() async {
    markCalls++;
    if (markError != null) throw markError!;
    isCompleted = true;
  }
}

class _FakeLicenseRepository implements LicenseRepository {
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

class _FakeTrialRepository implements DeviceTrialRepository {
  DeviceTrial get _result {
    final now = DateTime.utc(2026, 9, 12);
    return DeviceTrial(
      status: DeviceTrialStatus.consumed,
      serverNow: now,
      consumedAt: now,
    );
  }

  @override
  Future<DeviceTrial> claimTrial() async => _result;

  @override
  Future<DeviceTrial> consumeTrial() async => _result;

  @override
  Future<DeviceTrial> getTrial() async => _result;
}

class _FakeUrlLauncher implements AppUrlLauncher {
  @override
  Future<bool> canLaunch(Uri uri) async => true;

  @override
  Future<bool> launch(Uri uri) async => true;
}

Widget _wrap({
  required OnboardingRepository repo,
  Locale locale = const Locale('en'),
  OnboardingBloc? bloc,
}) {
  final onboardingBloc =
      bloc ?? (OnboardingBloc(repo)..add(const OnboardingEvent.started()));
  final licenseBloc = LicenseBloc(
    licenseRepository: _FakeLicenseRepository(),
    trialRepository: _FakeTrialRepository(),
    onboardingRepository: repo,
    urlLauncher: _FakeUrlLauncher(),
    androidAppLauncher: const UnsupportedAndroidAppLauncher(),
    gateNotifier: LicenseGateNotifier(),
  );
  final router = GoRouter(
    initialLocation: OnboardingRoute.path,
    routes: [
      GoRoute(
        path: OnboardingRoute.path,
        pageBuilder: (_, _) => NoTransitionPage<void>(
          child: MultiBlocProvider(
            providers: [
              BlocProvider.value(value: onboardingBloc),
              BlocProvider.value(value: licenseBloc),
            ],
            child: const OnboardingPage(),
          ),
        ),
      ),
      GoRoute(
        path: LicenseRoute.path,
        pageBuilder: (_, _) =>
            const NoTransitionPage<void>(child: Text('license-shell')),
      ),
      GoRoute(
        path: LicenseStartupRoute.path,
        pageBuilder: (_, _) =>
            const NoTransitionPage<void>(child: Text('startup-shell')),
      ),
      GoRoute(
        path: MapRoute.path,
        pageBuilder: (_, _) =>
            const NoTransitionPage<void>(child: Text('map-shell')),
      ),
    ],
  );

  return MaterialApp.router(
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
    routerConfig: router,
  );
}

Future<AppLocalizations> _l10n(Locale locale) {
  return AppLocalizations.delegate.load(locale);
}

/// Lottie loops forever, so [WidgetTester.pumpAndSettle] cannot be used.
Future<void> _pumpUi(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
}

Future<void> _pumpPageTurn(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(AppPageTransitions.duration);
  await tester.pump(const Duration(milliseconds: 50));
}

Finder _visibleText(String text) => find.text(text).hitTestable();

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('shows first page title and next not get-started', (
    tester,
  ) async {
    final l10n = await _l10n(const Locale('en'));
    await tester.pumpWidget(_wrap(repo: _FakeOnboardingRepository()));
    await _pumpUi(tester);

    expect(_visibleText(l10n.onboardingPage1Title), findsOneWidget);
    expect(find.text(l10n.onboardingNext), findsOneWidget);
    expect(find.text(l10n.onboardingGetStarted), findsNothing);
    expect(find.text(l10n.onboardingSkip), findsOneWidget);
  });

  testWidgets('next advances the title', (tester) async {
    final l10n = await _l10n(const Locale('en'));
    await tester.pumpWidget(_wrap(repo: _FakeOnboardingRepository()));
    await _pumpUi(tester);

    await tester.tap(find.text(l10n.onboardingNext));
    await _pumpPageTurn(tester);

    expect(_visibleText(l10n.onboardingPage2Title), findsOneWidget);
    expect(_visibleText(l10n.onboardingPage1Title), findsNothing);
  });

  testWidgets('last page shows get started not next', (tester) async {
    final l10n = await _l10n(const Locale('en'));
    final repo = _FakeOnboardingRepository();
    await tester.pumpWidget(_wrap(repo: repo));
    await _pumpUi(tester);

    for (var i = 0; i < OnboardingBloc.pageCount - 1; i++) {
      await tester.tap(find.text(l10n.onboardingNext));
      await _pumpPageTurn(tester);
    }

    expect(_visibleText(l10n.onboardingPage4Title), findsOneWidget);
    expect(find.text(l10n.onboardingGetStarted), findsOneWidget);
    expect(find.text(l10n.onboardingNext), findsNothing);
  });

  testWidgets('skip persists and navigates to startup gate', (tester) async {
    final l10n = await _l10n(const Locale('en'));
    final repo = _FakeOnboardingRepository();
    await tester.pumpWidget(_wrap(repo: repo));
    await _pumpUi(tester);

    await tester.tap(find.text(l10n.onboardingSkip));
    await _pumpUi(tester);
    await tester.pump(AppPageTransitions.duration);

    expect(repo.markCalls, 1);
    expect(repo.isCompleted, isTrue);
    expect(find.text('startup-shell'), findsOneWidget);
    expect(find.byType(OnboardingPage), findsNothing);
  });

  testWidgets('get started from last page navigates to startup gate', (
    tester,
  ) async {
    final l10n = await _l10n(const Locale('en'));
    final repo = _FakeOnboardingRepository();
    await tester.pumpWidget(_wrap(repo: repo));
    await _pumpUi(tester);

    for (var i = 0; i < OnboardingBloc.pageCount - 1; i++) {
      await tester.tap(find.text(l10n.onboardingNext));
      await _pumpPageTurn(tester);
    }
    await tester.tap(find.text(l10n.onboardingGetStarted));
    await _pumpUi(tester);
    await tester.pump(AppPageTransitions.duration);

    expect(repo.markCalls, 1);
    expect(find.text('startup-shell'), findsOneWidget);
    expect(find.byType(OnboardingPage), findsNothing);
  });

  testWidgets('system back on page 0 does not leave onboarding', (
    tester,
  ) async {
    final l10n = await _l10n(const Locale('en'));
    await tester.pumpWidget(_wrap(repo: _FakeOnboardingRepository()));
    await _pumpUi(tester);

    await tester.binding.handlePopRoute();
    await _pumpUi(tester);

    expect(_visibleText(l10n.onboardingPage1Title), findsOneWidget);
    expect(find.byType(OnboardingPage), findsOneWidget);
    expect(find.text('map-shell'), findsNothing);
  });

  testWidgets('system back on page 2 returns to page 1', (tester) async {
    final l10n = await _l10n(const Locale('en'));
    await tester.pumpWidget(_wrap(repo: _FakeOnboardingRepository()));
    await _pumpUi(tester);

    await tester.tap(find.text(l10n.onboardingNext));
    await _pumpPageTurn(tester);
    await tester.tap(find.text(l10n.onboardingNext));
    await _pumpPageTurn(tester);
    expect(_visibleText(l10n.onboardingPage3Title), findsOneWidget);

    await tester.binding.handlePopRoute();
    await _pumpPageTurn(tester);

    expect(_visibleText(l10n.onboardingPage2Title), findsOneWidget);
    expect(_visibleText(l10n.onboardingPage3Title), findsNothing);
    expect(find.text('map-shell'), findsNothing);
  });

  testWidgets('locale switch updates copy', (tester) async {
    final en = await _l10n(const Locale('en'));
    final es = await _l10n(const Locale('es'));
    final repo = _FakeOnboardingRepository();

    await tester.pumpWidget(_wrap(repo: repo, locale: const Locale('en')));
    await _pumpUi(tester);
    expect(_visibleText(en.onboardingPage1Title), findsOneWidget);
    expect(find.text(en.onboardingSkip), findsOneWidget);

    await tester.pumpWidget(_wrap(repo: repo, locale: const Locale('es')));
    await _pumpUi(tester);
    expect(_visibleText(es.onboardingPage1Title), findsOneWidget);
    expect(find.text(es.onboardingSkip), findsOneWidget);
    expect(find.text(en.onboardingPage1Title), findsNothing);
  });

  testWidgets('failed persist keeps the user on onboarding', (tester) async {
    final l10n = await _l10n(const Locale('en'));
    final repo = _FakeOnboardingRepository(markError: Exception('disk'));
    await tester.pumpWidget(_wrap(repo: repo));
    await _pumpUi(tester);

    await tester.tap(find.text(l10n.onboardingSkip));
    await _pumpUi(tester);

    expect(repo.markCalls, 1);
    expect(_visibleText(l10n.onboardingPage1Title), findsOneWidget);
    expect(find.text('map-shell'), findsNothing);
  });
}
