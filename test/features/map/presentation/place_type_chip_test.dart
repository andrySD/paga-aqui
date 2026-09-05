import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paga_aqui/core/theme/app_color_scheme.dart';
import 'package:paga_aqui/features/map/presentation/place_type_chip.dart';
import 'package:paga_aqui/l10n/app_localizations.dart';

Widget _app({
  required bool selected,
  VoidCallback? onDeleted,
  String? deleteSemanticsLabel,
}) {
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
      useMaterial3: true,
      extensions: const [AppColorScheme.light],
    ),
    home: Scaffold(
      body: Center(
        child: PlaceTypeChip(
          key: const Key('chip'),
          label: 'Café',
          selected: selected,
          onPressed: () {},
          onDeleted: onDeleted,
          deleteSemanticsLabel: deleteSemanticsLabel,
        ),
      ),
    ),
  );
}

void main() {
  testWidgets(
    'selecting keeps the reserved check slot so width does not jump',
    (tester) async {
      await tester.pumpWidget(_app(selected: false));
      final unselected = tester.getSize(find.byKey(const Key('chip')));

      await tester.pumpWidget(_app(selected: true));
      await tester.pump();
      expect(tester.getSize(find.byKey(const Key('chip'))), unselected);

      await tester.pump(const Duration(milliseconds: 80));
      expect(tester.getSize(find.byKey(const Key('chip'))), unselected);

      await tester.pumpAndSettle();
      final selected = tester.getSize(find.byKey(const Key('chip')));
      expect(selected.width, unselected.width);
      expect(selected.height, unselected.height);
    },
  );

  testWidgets('deselecting mid check animation does not change chip size', (
    tester,
  ) async {
    await tester.pumpWidget(_app(selected: true));
    await tester.pumpAndSettle();
    final selected = tester.getSize(find.byKey(const Key('chip')));

    await tester.pumpWidget(_app(selected: false));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 40));
    expect(tester.getSize(find.byKey(const Key('chip'))), selected);

    await tester.pump(const Duration(milliseconds: 80));
    expect(tester.getSize(find.byKey(const Key('chip'))), selected);

    await tester.pumpAndSettle();
    expect(tester.getSize(find.byKey(const Key('chip'))), selected);
  });

  testWidgets('does not wrap the check in a FilterChip avatar circle', (
    tester,
  ) async {
    await tester.pumpWidget(_app(selected: true));
    await tester.pumpAndSettle();
    expect(find.byType(FilterChip), findsNothing);
    expect(find.byType(CircleAvatar), findsNothing);
  });

  testWidgets(
    'paints the same box shadow selected, unselected, and with delete',
    (tester) async {
      await tester.pumpWidget(_app(selected: false));
      _expectCreatePlaceShadow();

      await tester.pumpWidget(_app(selected: true));
      await tester.pumpAndSettle();
      _expectCreatePlaceShadow();

      await tester.pumpWidget(
        _app(selected: true, onDeleted: () {}, deleteSemanticsLabel: 'Remove'),
      );
      await tester.pumpAndSettle();
      _expectCreatePlaceShadow();
    },
  );

  testWidgets('does not use an elevated PhysicalShape instead of BoxShadow', (
    tester,
  ) async {
    await tester.pumpWidget(_app(selected: false));
    final elevated = [
      for (final element
          in find
              .descendant(
                of: find.byKey(const Key('chip')),
                matching: find.byType(PhysicalShape),
              )
              .evaluate())
        if ((element.widget as PhysicalShape).elevation > 0)
          element.widget as PhysicalShape,
    ];
    expect(elevated, isEmpty);
    _expectCreatePlaceShadow();
  });
}

void _expectCreatePlaceShadow() {
  final box = find.descendant(
    of: find.byKey(const Key('chip')),
    matching: find.byType(DecoratedBox),
  );
  expect(box, findsOneWidget);
  final decoration = (box.evaluate().single.widget as DecoratedBox).decoration;
  expect(decoration, isA<BoxDecoration>());
  expect((decoration as BoxDecoration).boxShadow, isNotEmpty);
  final shadow = decoration.boxShadow!.first;
  expect(
    PlaceTypeChip.shadowBleed,
    greaterThanOrEqualTo(shadow.blurRadius + shadow.offset.dx.abs()),
  );
}
