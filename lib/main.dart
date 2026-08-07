import 'dart:ui' show PlatformDispatcher;

import 'package:executor_lib/executor_lib.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:paga_aqui/core/theme/app_color_scheme.dart';
import 'package:paga_aqui/data/repositories/auth/auth_repository.dart';
import 'package:paga_aqui/extensions/build_context_extension.dart';
import 'package:paga_aqui/features/app/di_container.dart';
import 'package:paga_aqui/features/app/navigation/app_routes.dart';
import 'package:paga_aqui/features/auth/bloc/auth_bloc.dart';
import 'package:paga_aqui/features/map/data/cuba_basemap_loader.dart';
import 'package:paga_aqui/l10n/app_localizations.dart';
import 'package:sqlite3_flutter_libs/sqlite3_flutter_libs.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // vector_map_tiles cancels in-flight work on pan/zoom; those are expected.
  final previousOnError = PlatformDispatcher.instance.onError;
  PlatformDispatcher.instance.onError = (error, stack) {
    if (error is CancellationException) return true;
    return previousOnError?.call(error, stack) ?? false;
  };

  // Bundles libsqlite3 for MBTiles (sqlite3 2.x + sqlite3_flutter_libs 0.5.x).
  await applyWorkaroundToOpenSqlite3OnOldAndroidVersions();

  await dotenv.load(fileName: '.env');

  final supabaseUrl = dotenv.env['SUPABASE_URL'] ?? '';
  final supabaseAnonKey = dotenv.env['SUPABASE_ANON_KEY'] ?? '';

  if (supabaseUrl.isEmpty || supabaseAnonKey.isEmpty) {
    throw StateError(
      'Missing SUPABASE_URL or SUPABASE_ANON_KEY in .env. '
      'See README.md for the expected values.',
    );
  }

  await Supabase.initialize(
    url: supabaseUrl,
    publishableKey: supabaseAnonKey,
  );

  await initInjection();

  // Overlap Shortbread install + Neutrino theme parse with first frames.
  CubaBasemapLoader.prewarm();

  runApp(const MainApp());
}

class MainApp extends StatefulWidget {
  const MainApp({super.key});

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  // Keep a single router instance — recreating it in build() resets navigation.
  late final GoRouter _router = buildAppRouter();

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AuthBloc(di<AuthRepository>())
        ..add(const AuthEvent.started()),
      child: MaterialApp.router(
        onGenerateTitle: (context) => context.l10n.appTitle,
        debugShowCheckedModeBanner: false,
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
        routerConfig: _router,
      ),
    );
  }
}
