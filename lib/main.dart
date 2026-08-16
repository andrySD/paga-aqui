import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:paga_aqui/core/l10n/app_locale.dart';
import 'package:paga_aqui/core/l10n/locale_cubit.dart';
import 'package:paga_aqui/core/theme/app_color_scheme.dart';
import 'package:paga_aqui/core/theme/theme_cubit.dart';
import 'package:paga_aqui/core/url_launcher/app_url_launcher.dart';
import 'package:paga_aqui/data/providers/locale/locale_local_cache.dart';
import 'package:paga_aqui/data/providers/theme/theme_local_cache.dart';
import 'package:paga_aqui/data/repositories/auth/auth_repository.dart';
import 'package:paga_aqui/data/repositories/favorites/favorites_repository.dart';
import 'package:paga_aqui/data/repositories/license/license_repository.dart';
import 'package:paga_aqui/data/repositories/onboarding/onboarding_repository.dart';
import 'package:paga_aqui/data/repositories/places/places_repository.dart';
import 'package:paga_aqui/extensions/build_context_extension.dart';
import 'package:paga_aqui/features/app/di_container.dart';
import 'package:paga_aqui/features/app/navigation/app_routes.dart';
import 'package:paga_aqui/features/auth/bloc/auth_bloc.dart';
import 'package:paga_aqui/features/favorites/bloc/favorites_bloc.dart';
import 'package:paga_aqui/features/license/bloc/license_bloc.dart';
import 'package:paga_aqui/features/license/license_gate_notifier.dart';
import 'package:paga_aqui/features/license/license_resume_gate.dart';
import 'package:paga_aqui/features/profile/bloc/creator_alerts_cubit.dart';
import 'package:paga_aqui/l10n/app_localizations.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthState;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await dotenv.load(fileName: '.env');

  final supabaseUrl = dotenv.env['SUPABASE_URL'] ?? '';
  final supabaseAnonKey = dotenv.env['SUPABASE_ANON_KEY'] ?? '';

  if (supabaseUrl.isEmpty || supabaseAnonKey.isEmpty) {
    throw StateError(
      'Missing SUPABASE_URL or SUPABASE_ANON_KEY in .env. '
      'See README.md for the expected values.',
    );
  }

  await Supabase.initialize(url: supabaseUrl, publishableKey: supabaseAnonKey);

  await initInjection();

  runApp(const MainApp());
}

class MainApp extends StatefulWidget {
  const MainApp({super.key});

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> with WidgetsBindingObserver {
  final LicenseResumeGate _licenseResumeGate = LicenseResumeGate();
  late final LicenseGateNotifier _gateNotifier = di<LicenseGateNotifier>();

  late final LicenseBloc _licenseBloc = LicenseBloc(
    licenseRepository: di<LicenseRepository>(),
    onboardingRepository: di<OnboardingRepository>(),
    urlLauncher: di<AppUrlLauncher>(),
    gateNotifier: _gateNotifier,
  )..add(const LicenseEvent.started());

  // Keep a single router instance — recreating it in build() resets navigation.
  late final GoRouter _router = buildAppRouter(
    refreshListenable: _gateNotifier,
    isLicenseUnlocked: () => _gateNotifier.isUnlocked,
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _licenseBloc.close();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_licenseResumeGate.consume(state)) {
      _licenseBloc.add(const LicenseEvent.appResumed());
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
          final location = _router.state.matchedLocation;
          if (location == LicenseRoute.path ||
              location == OnboardingRoute.path) {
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
