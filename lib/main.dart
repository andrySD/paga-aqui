import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:paga_aqui/core/theme/app_color_scheme.dart';
import 'package:paga_aqui/data/repositories/geo_points/geo_points_repository.dart';
import 'package:paga_aqui/extensions/l10n_extension.dart';
import 'package:paga_aqui/features/app/di_container.dart';
import 'package:paga_aqui/features/map/bloc/map_bloc.dart';
import 'package:paga_aqui/features/map/presentation/map_page.dart';
import 'package:paga_aqui/l10n/app_localizations.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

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

  await Supabase.initialize(
    url: supabaseUrl,
    publishableKey: supabaseAnonKey,
  );

  await initInjection();

  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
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
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColorScheme.dark.markerColor,
          brightness: Brightness.dark,
        ),
        extensions: const [AppColorScheme.dark],
      ),
      home: BlocProvider(
        create: (_) => MapBloc(di<GeoPointsRepository>())
          ..add(const MapEvent.started()),
        child: const MapPage(),
      ),
    );
  }
}
