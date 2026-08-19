import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paga_aqui/core/theme/app_color_scheme.dart';
import 'package:paga_aqui/features/connection_error/presentation/connection_error_page.dart';
import 'package:paga_aqui/l10n/app_localizations.dart';

Widget _testApp(Locale locale) {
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
    home: const ConnectionErrorPage(),
  );
}

void main() {
  testWidgets('renders spanish connection error copy and animation', (
    tester,
  ) async {
    await tester.pumpWidget(_testApp(const Locale('es')));
    await tester.pump();

    expect(find.byKey(const Key('connection-error-animation')), findsOneWidget);
    expect(find.text('Sin conexión'), findsOneWidget);
    expect(find.text('Reintentar'), findsOneWidget);
  });

  testWidgets('renders english connection error copy', (tester) async {
    await tester.pumpWidget(_testApp(const Locale('en')));
    await tester.pump();

    expect(find.text('No connection'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets('does not show maintenance copy', (tester) async {
    await tester.pumpWidget(_testApp(const Locale('es')));
    await tester.pump();

    expect(find.text('Estamos en mantenimiento'), findsNothing);
    expect(find.byKey(const Key('maintenance-animation')), findsNothing);
  });
}
