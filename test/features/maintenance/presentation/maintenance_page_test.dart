import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paga_aqui/core/theme/app_color_scheme.dart';
import 'package:paga_aqui/features/maintenance/presentation/maintenance_page.dart';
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
    home: const MaintenancePage(),
  );
}

void main() {
  testWidgets('renders spanish maintenance copy and animation', (tester) async {
    await tester.pumpWidget(_testApp(const Locale('es')));
    await tester.pump();

    expect(find.byKey(const Key('maintenance-animation')), findsOneWidget);
    expect(find.text('Estamos en mantenimiento'), findsOneWidget);
    expect(
      find.text(
        'Estamos haciendo correcciones en Paga Aquí. Por ahora la app no está disponible.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('renders english maintenance copy', (tester) async {
    await tester.pumpWidget(_testApp(const Locale('en')));
    await tester.pump();

    expect(find.text('We are under maintenance'), findsOneWidget);
    expect(
      find.text(
        'We are making corrections in Paga Aquí. The app is temporarily unavailable.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('has no retry or extra actions', (tester) async {
    await tester.pumpWidget(_testApp(const Locale('es')));
    await tester.pump();

    expect(find.text('Reintentar'), findsNothing);
    expect(find.text('Retry'), findsNothing);
    expect(find.byType(TextButton), findsNothing);
    expect(find.byType(FilledButton), findsNothing);
  });
}
