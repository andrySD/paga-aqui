import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:paga_aqui/core/env/app_env.dart';
import 'package:paga_aqui/core/env/app_flavor.dart';
import 'package:paga_aqui/core/l10n/app_locale.dart';
import 'package:paga_aqui/core/l10n/locale_cubit.dart';
import 'package:paga_aqui/core/platform/android_app_launcher.dart';
import 'package:paga_aqui/core/theme/app_color_scheme.dart';
import 'package:paga_aqui/core/theme/theme_cubit.dart';
import 'package:paga_aqui/core/url_launcher/app_url_launcher.dart';
import 'package:paga_aqui/data/providers/locale/locale_local_cache.dart';
import 'package:paga_aqui/data/providers/theme/theme_local_cache.dart';
import 'package:paga_aqui/data/repositories/auth/auth_repository.dart';
import 'package:paga_aqui/data/repositories/favorites/favorites_repository.dart';
import 'package:paga_aqui/data/repositories/license/license_repository.dart';
import 'package:paga_aqui/data/repositories/license/device_trial_repository.dart';
import 'package:paga_aqui/data/repositories/onboarding/onboarding_repository.dart';
import 'package:paga_aqui/data/repositories/places/places_repository.dart';
import 'package:paga_aqui/extensions/build_context_extension.dart';
import 'package:paga_aqui/features/app/di_container.dart';
import 'package:paga_aqui/features/app/navigation/app_routes.dart';
import 'package:paga_aqui/features/app/startup/app_startup_splash_controller.dart';
import 'package:paga_aqui/features/app/startup/maintenance_gate_notifier.dart';
import 'package:paga_aqui/features/app/startup/startup_splash_gate.dart';
import 'package:paga_aqui/features/app_update/app_upgrade_alert.dart';
import 'package:paga_aqui/features/app_update/app_upgrader.dart';
import 'package:paga_aqui/features/auth/bloc/auth_bloc.dart';
import 'package:paga_aqui/features/favorites/bloc/favorites_bloc.dart';
import 'package:paga_aqui/features/license/bloc/license_bloc.dart';
import 'package:paga_aqui/features/license/license_gate_notifier.dart';
import 'package:paga_aqui/features/license/license_resume_gate.dart';
import 'package:paga_aqui/features/profile/bloc/creator_alerts_cubit.dart';
import 'package:paga_aqui/l10n/app_localizations.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthState;
import 'package:upgrader/upgrader.dart';

Future<void> main() async {
  final binding = WidgetsFlutterBinding.ensureInitialized();
  const FlutterNativeStartupSplashController().preserve(
    widgetsBinding: binding,
  );

  final flavor = currentAppFlavor();
  await dotenv.load(fileName: flavor.envFileName);
  final env = AppEnv.fromMap(dotenv.env, source: flavor.envFileName);

  await Supabase.initialize(
    url: env.supabaseUrl,
    publishableKey: env.supabaseAnonKey,
  );

  await initInjection(env: env);

  runApp(const MainApp());
}

class MainApp extends StatefulWidget {
  const MainApp({
    super.key,
    this.startupSplashController = const FlutterNativeStartupSplashController(),
  });

  final AppStartupSplashController startupSplashController;

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> with WidgetsBindingObserver {
  final LicenseResumeGate _licenseResumeGate = LicenseResumeGate();
  final StartupSplashGate _startupSplashGate = StartupSplashGate();
  late final LicenseGateNotifier _gateNotifier = di<LicenseGateNotifier>();
  late final MaintenanceGateNotifier _maintenanceGateNotifier =
      di<MaintenanceGateNotifier>();
  late final OnboardingRepository _onboardingRepository =
      di<OnboardingRepository>();
  bool _startupSplashRemovalQueued = false;
  bool _licenseStarted = false;

  late final LicenseBloc _licenseBloc = LicenseBloc(
    licenseRepository: di<LicenseRepository>(),
    trialRepository: di<DeviceTrialRepository>(),
    onboardingRepository: _onboardingRepository,
    urlLauncher: di<AppUrlLauncher>(),
    androidAppLauncher: di<AndroidAppLauncher>(),
    gateNotifier: _gateNotifier,
  );

  late final Upgrader _upgrader = AppUpgrader(
    env: di<AppEnv>(),
    debugLogging: kDebugMode,
  );

  // Keep a single router instance — recreating it in build() resets navigation.
  late final GoRouter _router = buildAppRouter(
    refreshListenable: Listenable.merge([
      _gateNotifier,
      _maintenanceGateNotifier,
    ]),
    maintenanceGateStatus: () => _maintenanceGateNotifier.status,
    licenseGateStatus: () => _gateNotifier.status,
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _gateNotifier.addListener(_handleGateChanged);
    _maintenanceGateNotifier.addListener(_handleMaintenanceGateChanged);
    _maybeRemoveStartupSplash();
    unawaited(_refreshMaintenanceGate(fromResume: false));
  }

  @override
  void dispose() {
    _gateNotifier.removeListener(_handleGateChanged);
    _maintenanceGateNotifier.removeListener(_handleMaintenanceGateChanged);
    WidgetsBinding.instance.removeObserver(this);
    _licenseBloc.close();
    super.dispose();
  }

  void _handleGateChanged() {
    _maybeRemoveStartupSplash();
  }

  void _handleMaintenanceGateChanged() {
    _maybeRemoveStartupSplash();
    _maybeStartLicenseAfterMaintenance(fromResume: false);
  }

  void _maybeStartLicenseAfterMaintenance({required bool fromResume}) {
    if (!_maintenanceGateNotifier.isDisabled) return;
    if (!_licenseStarted) {
      _licenseStarted = true;
      _licenseBloc.add(const LicenseEvent.started());
      return;
    }
    if (fromResume) {
      _licenseBloc.add(const LicenseEvent.appResumed());
    }
  }

  void _maybeRemoveStartupSplash() {
    if (!_startupSplashGate.shouldRemove(
      maintenanceGateStatus: _maintenanceGateNotifier.status,
      isOnboardingCompleted: _onboardingRepository.isCompleted,
      licenseGateStatus: _gateNotifier.status,
    )) {
      return;
    }
    if (_startupSplashRemovalQueued) return;
    _startupSplashRemovalQueued = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startupSplashRemovalQueued = false;
      if (!mounted) return;
      if (!_startupSplashGate.shouldRemove(
        maintenanceGateStatus: _maintenanceGateNotifier.status,
        isOnboardingCompleted: _onboardingRepository.isCompleted,
        licenseGateStatus: _gateNotifier.status,
      )) {
        return;
      }
      widget.startupSplashController.remove();
      _startupSplashGate.markRemoved();
    });
  }

  Future<void> _refreshMaintenanceGate({required bool fromResume}) async {
    await _maintenanceGateNotifier.refresh(
      enterPending: !fromResume,
      keepLastOnFailure: _licenseBloc.keepsMapOnResumeFailure,
    );
    if (!mounted) return;
    _maybeStartLicenseAfterMaintenance(fromResume: fromResume);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_licenseResumeGate.consume(state)) {
      unawaited(_refreshMaintenanceGate(fromResume: true));
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _licenseBloc),
        BlocProvider(
          create: (_) => AuthBloc(
            di<AuthRepository>(),
            placesRepository: di<PlacesRepository>(),
          )..add(const AuthEvent.started()),
        ),
        BlocProvider(
          create: (_) => FavoritesBloc(
            repository: di<FavoritesRepository>(),
            placesRepository: di<PlacesRepository>(),
          ),
        ),
        BlocProvider(create: (_) => CreatorAlertsCubit(di<PlacesRepository>())),
        BlocProvider(create: (_) => LocaleCubit(di<LocaleLocalCache>())),
        BlocProvider(create: (_) => ThemeCubit(di<ThemeLocalCache>())),
      ],
      child: BlocListener<LicenseBloc, LicenseState>(
        listenWhen: (previous, current) =>
            previous.isUnlocked && !current.isUnlocked,
        listener: (context, state) {
          if (_gateNotifier.status != LicenseGateStatus.locked) return;
          if (_maintenanceGateNotifier.isPending ||
              _maintenanceGateNotifier.isEnabled ||
              _maintenanceGateNotifier.isUnreachable) {
            return;
          }
          final location = _router.state.matchedLocation;
          if (location == LicenseRoute.path ||
              location == OnboardingRoute.path ||
              location == MaintenanceRoute.path ||
              location == ConnectionErrorRoute.path) {
            return;
          }
          const LicenseRoute().go(context);
        },
        child: BlocListener<AuthBloc, AuthState>(
          listenWhen: (previous, current) =>
              previous.user?.id != current.user?.id,
          listener: (context, state) {
            context.read<FavoritesBloc>().add(
              FavoritesEvent.authChanged(userId: state.user?.id),
            );
            context.read<CreatorAlertsCubit>().authChanged(
              userId: state.user?.id,
            );
          },
          child: BlocBuilder<LocaleCubit, LocaleState>(
            buildWhen: (previous, current) =>
                previous.overrideLocale != current.overrideLocale,
            builder: (context, localeState) {
              return BlocBuilder<ThemeCubit, ThemeState>(
                buildWhen: (previous, current) =>
                    previous.overrideMode != current.overrideMode,
                builder: (context, themeState) {
                  return MaterialApp.router(
                    onGenerateTitle: (context) => context.l10n.appTitle,
                    debugShowCheckedModeBanner: false,
                    locale: localeState.overrideLocale,
                    localizationsDelegates: const [
                      AppLocalizations.delegate,
                      GlobalMaterialLocalizations.delegate,
                      GlobalWidgetsLocalizations.delegate,
                      GlobalCupertinoLocalizations.delegate,
                    ],
                    localeListResolutionCallback: resolveAppLocale,
                    localeResolutionCallback: (locale, supportedLocales) =>
                        resolveAppLocale(
                          locale != null ? [locale] : null,
                          supportedLocales,
                        ),
                    supportedLocales: AppLocalizations.supportedLocales,
                    theme: ThemeData(
                      colorScheme: ColorScheme.fromSeed(
                        seedColor: AppColorScheme.light.markerColor,
                      ),
                      extensions: const [AppColorScheme.light],
                      scrollbarTheme: AppColorScheme.light.scrollbarTheme,
                    ),
                    darkTheme: ThemeData(
                      colorScheme: ColorScheme.fromSeed(
                        seedColor: AppColorScheme.dark.markerColor,
                        brightness: Brightness.dark,
                      ),
                      extensions: const [AppColorScheme.dark],
                      scrollbarTheme: AppColorScheme.dark.scrollbarTheme,
                    ),
                    themeMode: themeState.overrideMode ?? ThemeMode.system,
                    routerConfig: _router,
                    builder: (context, child) {
                      return AppUpgradeAlert(
                        upgrader: _upgrader,
                        navigatorKey: rootNavigatorKey,
                        barrierDismissible: false,
                        shouldPopScope: () => false,
                        child: child ?? const SizedBox.shrink(),
                      );
                    },
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
