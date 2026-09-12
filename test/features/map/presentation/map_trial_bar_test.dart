import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paga_aqui/core/theme/app_color_scheme.dart';
import 'package:paga_aqui/features/map/presentation/map_trial_bar.dart';
import 'package:paga_aqui/l10n/app_localizations.dart';

Widget _app({
  required int days,
  VoidCallback? onBuy,
  ThemeMode themeMode = ThemeMode.light,
  TextScaler textScaler = TextScaler.noScaling,
}) {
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
    darkTheme: ThemeData(
      brightness: Brightness.dark,
      extensions: const [AppColorScheme.dark],
    ),
    themeMode: themeMode,
    builder: (context, child) {
      final media = MediaQuery.of(context);
      return MediaQuery(
        data: media.copyWith(textScaler: textScaler),
        child: child!,
      );
    },
    home: Scaffold(
      body: Align(
        alignment: Alignment.topCenter,
        child: MapTrialBar(remainingDays: days, onBuy: onBuy),
      ),
    ),
  );
}

void main() {
  for (final days in [3, 2, 1]) {
    testWidgets('shows $days remaining trial days', (tester) async {
      await tester.pumpWidget(_app(days: days, onBuy: () {}));

      final expected = days == 1 ? '1 día restante' : '$days días restantes';
      expect(find.text('Período de prueba'), findsOneWidget);
      expect(find.text('Periodo de prueba'), findsNothing);
      expect(find.text('Modo de prueba'), findsNothing);
      expect(find.text(expected), findsOneWidget);
      expect(find.text('Comprar'), findsOneWidget);
    });
  }

  testWidgets('buy action is forwarded once', (tester) async {
    var calls = 0;
    await tester.pumpWidget(_app(days: 2, onBuy: () => calls++));

    await tester.tap(find.byKey(const Key('map-trial-buy-button')));
    await tester.pump();

    expect(calls, 1);
  });

  testWidgets('fills width and handles large text in dark mode', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      _app(
        days: 1,
        onBuy: () {},
        themeMode: ThemeMode.dark,
        textScaler: const TextScaler.linear(1.8),
      ),
    );

    expect(tester.getSize(find.byKey(const Key('map-trial-bar'))).width, 320);
    expect(tester.takeException(), isNull);
  });
}
