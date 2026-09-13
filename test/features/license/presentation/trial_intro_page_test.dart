import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:paga_aqui/core/platform/android_app_launcher.dart';
import 'package:paga_aqui/core/theme/app_color_scheme.dart';
import 'package:paga_aqui/core/url_launcher/app_url_launcher.dart';
import 'package:paga_aqui/data/models/license/apklis_license_result.dart';
import 'package:paga_aqui/data/models/contact/contact_message_source.dart';
import 'package:paga_aqui/data/models/license/device_trial.dart';
import 'package:paga_aqui/data/repositories/contact/contact_message_repository.dart';
import 'package:paga_aqui/data/repositories/license/device_trial_repository.dart';
import 'package:paga_aqui/data/repositories/license/license_repository.dart';
import 'package:paga_aqui/data/repositories/onboarding/onboarding_repository.dart';
import 'package:paga_aqui/features/app/navigation/app_routes.dart';
import 'package:paga_aqui/features/license/bloc/license_bloc.dart';
import 'package:paga_aqui/features/license/license_gate_notifier.dart';
import 'package:paga_aqui/features/license/presentation/trial_intro_page.dart';
import 'package:paga_aqui/l10n/app_localizations.dart';

class _LicenseRepository implements LicenseRepository {
  @override
  bool get isGateBypassed => false;

  @override
  Future<ApklisLicenseResult> purchaseWithApklis() async =>
      const ApklisLicenseResult(paid: false, statusCode: 402);

  @override
  Future<ApklisLicenseResult> verifyWithApklis() async =>
      const ApklisLicenseResult(paid: false, statusCode: 402);
}

class _TrialRepository implements DeviceTrialRepository {
  int claimCalls = 0;

  DeviceTrial get _unclaimed => DeviceTrial(
    status: DeviceTrialStatus.unclaimed,
    serverNow: DateTime.utc(2026, 9, 12),
  );

  DeviceTrial get _active {
    final now = DateTime.utc(2026, 9, 12);
    return DeviceTrial(
      status: DeviceTrialStatus.active,
      serverNow: now,
      startedAt: now,
      expiresAt: now.add(const Duration(hours: 72)),
      newlyClaimed: true,
    );
  }

  DeviceTrial get _consumed {
    final now = DateTime.utc(2026, 9, 12);
    return DeviceTrial(
      status: DeviceTrialStatus.consumed,
      serverNow: now,
      consumedAt: now,
    );
  }

  bool claimAsActive = true;

  @override
  Future<DeviceTrial> claimTrial() async {
    claimCalls++;
    return claimAsActive ? _active : _consumed;
  }

  @override
  Future<DeviceTrial> consumeTrial() async => throw UnimplementedError();

  @override
  Future<DeviceTrial> getTrial() async => _unclaimed;
}

class _OnboardingRepository implements OnboardingRepository {
  @override
  bool get isCompleted => true;

  @override
  Future<void> markCompleted() async {}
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

class _UrlLauncher implements AppUrlLauncher {
  @override
  Future<bool> canLaunch(Uri uri) async => false;

  @override
  Future<bool> launch(Uri uri) async => false;
}

LicenseBloc _bloc(_TrialRepository trial) => LicenseBloc(
  licenseRepository: _LicenseRepository(),
  trialRepository: trial,
  onboardingRepository: _OnboardingRepository(),
  urlLauncher: _UrlLauncher(),
  androidAppLauncher: const UnsupportedAndroidAppLauncher(),
  gateNotifier: LicenseGateNotifier(),
)..add(const LicenseEvent.started());

Widget _localizedApp({
  required Widget home,
  Locale locale = const Locale('es'),
  TextScaler textScaler = TextScaler.noScaling,
}) {
  return MaterialApp(
    locale: locale,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    theme: ThemeData(extensions: const [AppColorScheme.light]),
    builder: (context, child) {
      final media = MediaQuery.of(context);
      return MediaQuery(
        data: media.copyWith(textScaler: textScaler),
        child: child!,
      );
    },
    home: home,
  );
}

Future<void> _pumpAsync(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
  await tester.pump(const Duration(milliseconds: 400));
}

void main() {
  testWidgets('explains trial and claims only after Start trial', (
    tester,
  ) async {
    final trial = _TrialRepository();
    trial.claimAsActive = false;
    final bloc = _bloc(trial);
    addTearDown(bloc.close);

    await tester.pumpWidget(
      _localizedApp(
        home: BlocProvider.value(value: bloc, child: const TrialIntroPage()),
      ),
    );
    await _pumpAsync(tester);

    expect(find.text('Explora Paga Aquí sin límites'), findsOneWidget);
    expect(
      find.text(
        'Activa 72 horas de acceso completo al mapa para ver lugares en los que pagar por transferencia en todo el país.',
      ),
      findsOneWidget,
    );
    expect(
      find.text('El tiempo comienza solo cuando pulses el botón.'),
      findsNothing,
    );
    expect(find.text('72 horas'), findsOneWidget);
    expect(find.text('Mapa completo'), findsOneWidget);
    expect(find.text('Sin funciones bloqueadas'), findsNothing);
    expect(
      tester.widget<Text>(find.text('Mapa completo')).style?.fontWeight,
      isNot(FontWeight.w700),
    );
    expect(
      tester.widget<Text>(find.text('Mapa completo')).style?.fontWeight,
      isNot(FontWeight.bold),
    );
    expect(trial.claimCalls, 0);

    await tester.tap(find.byKey(const Key('trial-start-button')));
    await _pumpAsync(tester);

    expect(trial.claimCalls, 1);
    expect(bloc.state.accessKind, LicenseAccessKind.locked);
  });

  testWidgets('English copy drops the clock sentence and map subtitle', (
    tester,
  ) async {
    final trial = _TrialRepository();
    final bloc = _bloc(trial);
    addTearDown(bloc.close);

    await tester.pumpWidget(
      _localizedApp(
        locale: const Locale('en'),
        home: BlocProvider.value(value: bloc, child: const TrialIntroPage()),
      ),
    );
    await _pumpAsync(tester);

    expect(
      find.text(
        'Activate 72 hours of full map access to see places where you can pay by transfer across the country.',
      ),
      findsOneWidget,
    );
    expect(
      find.text('The clock starts only when you press the button.'),
      findsNothing,
    );
    expect(find.text('Full map'), findsOneWidget);
    expect(find.text('No locked features'), findsNothing);
  });

  testWidgets('buy opens the existing license route in manage mode', (
    tester,
  ) async {
    final trial = _TrialRepository();
    final bloc = _bloc(trial);
    final router = GoRouter(
      initialLocation: TrialRoute.path,
      routes: [
        GoRoute(
          path: TrialRoute.path,
          builder: (_, _) =>
              BlocProvider.value(value: bloc, child: const TrialIntroPage()),
        ),
        GoRoute(
          path: LicenseRoute.path,
          builder: (_, state) =>
              Text('license:${state.uri.queryParameters['manage']}'),
        ),
      ],
    );
    addTearDown(() async {
      router.dispose();
      await bloc.close();
    });

    await tester.pumpWidget(
      MaterialApp.router(
        locale: const Locale('es'),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        theme: ThemeData(extensions: const [AppColorScheme.light]),
        routerConfig: router,
      ),
    );
    await _pumpAsync(tester);

    final buyButton = find.byKey(const Key('trial-buy-button'));
    await tester.ensureVisible(buyButton);
    await tester.tap(buyButton);
    await _pumpAsync(tester);

    expect(find.text('license:true'), findsOneWidget);
    expect(trial.claimCalls, 0);
  });

  testWidgets('remains scrollable on a short screen with large text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 560);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final trial = _TrialRepository();
    final bloc = _bloc(trial);
    addTearDown(bloc.close);

    await tester.pumpWidget(
      _localizedApp(
        textScaler: const TextScaler.linear(1.6),
        home: BlocProvider.value(value: bloc, child: const TrialIntroPage()),
      ),
    );
    await tester.pump();

    expect(find.byType(SingleChildScrollView), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('write-to-us opens the shared sheet without claiming trial', (
    tester,
  ) async {
    final trial = _TrialRepository();
    final bloc = _bloc(trial);
    addTearDown(bloc.close);

    await tester.pumpWidget(
      _localizedApp(
        home: BlocProvider.value(
          value: bloc,
          child: TrialIntroPage(
            contactMessageRepository: _FakeContactRepository(),
          ),
        ),
      ),
    );
    await _pumpAsync(tester);

    final write = find.byKey(const Key('contact-write-trial'));
    await tester.ensureVisible(write);
    await tester.tap(write);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('contact-message-field')), findsOneWidget);
    expect(trial.claimCalls, 0);
  });
}
