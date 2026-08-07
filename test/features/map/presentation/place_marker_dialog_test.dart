import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paga_aqui/core/theme/app_color_scheme.dart';
import 'package:paga_aqui/data/models/place/place.dart';
import 'package:paga_aqui/features/map/presentation/place_details_dialog.dart';
import 'package:paga_aqui/features/map/presentation/place_marker.dart';
import 'package:paga_aqui/l10n/app_localizations.dart';

Place _samplePlace({
  String title = 'Cafe La Habana',
  String description = 'Accepts transfers until 8pm',
}) {
  return Place(
    id: 'p1',
    title: title,
    description: description,
    lat: 23.1,
    lng: -82.4,
    createdAt: DateTime.utc(2026, 1, 1),
  );
}

Widget _wrap(Widget child) {
  return MaterialApp(
    locale: const Locale('en'),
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
    home: Scaffold(body: child),
  );
}

void main() {
  group('PlaceMarker', () {
    testWidgets('shows place title label', (tester) async {
      await tester.pumpWidget(
        _wrap(
          PlaceMarker(
            place: _samplePlace(),
            markerColor: AppColorScheme.light.markerColor,
          ),
        ),
      );

      expect(find.text('Cafe La Habana'), findsOneWidget);
      expect(find.byIcon(Icons.location_on), findsOneWidget);
    });

    testWidgets('tap opens place details dialog', (tester) async {
      await tester.pumpWidget(
        _wrap(
          PlaceMarker(
            place: _samplePlace(),
            markerColor: AppColorScheme.light.markerColor,
          ),
        ),
      );

      await tester.tap(find.byType(PlaceMarker));
      await tester.pumpAndSettle();

      expect(find.byType(PlaceDetailsDialog), findsOneWidget);
      expect(find.text('Accepts transfers until 8pm'), findsOneWidget);
      expect(find.text('Close'), findsOneWidget);
    });
  });

  group('PlaceDetailsDialog', () {
    testWidgets('shows title and description then closes', (tester) async {
      await tester.pumpWidget(
        _wrap(
          Builder(
            builder: (context) {
              return TextButton(
                onPressed: () => PlaceDetailsDialog.show(
                  context,
                  place: _samplePlace(),
                ),
                child: const Text('open'),
              );
            },
          ),
        ),
      );

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      expect(find.text('Cafe La Habana'), findsOneWidget);
      expect(find.text('Accepts transfers until 8pm'), findsOneWidget);

      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();

      expect(find.byType(PlaceDetailsDialog), findsNothing);
    });

    testWidgets('omits empty description', (tester) async {
      await tester.pumpWidget(
        _wrap(
          PlaceDetailsDialog(
            place: _samplePlace(description: '   '),
          ),
        ),
      );

      expect(find.text('Cafe La Habana'), findsOneWidget);
      expect(find.text('   '), findsNothing);
    });
  });
}
