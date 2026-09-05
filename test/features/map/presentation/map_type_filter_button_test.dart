import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paga_aqui/core/theme/app_color_scheme.dart';
import 'package:paga_aqui/core/union_state/union_state.dart';
import 'package:paga_aqui/data/models/place/place.dart';
import 'package:paga_aqui/data/models/place/places_change.dart';
import 'package:paga_aqui/data/repositories/places/places_repository.dart';
import 'package:paga_aqui/features/app/widgets/app_svg_icon.dart';
import 'package:paga_aqui/features/app/widgets/attention_badge.dart';
import 'package:paga_aqui/features/map/bloc/map_bloc.dart';
import 'package:paga_aqui/features/map/presentation/map_type_filter_button.dart';
import 'package:paga_aqui/features/map/presentation/map_type_filter_sheet.dart';
import 'package:paga_aqui/features/map/presentation/place_type_chip.dart';
import 'package:paga_aqui/l10n/app_localizations.dart';

class _FakePlacesRepository implements PlacesRepository {
  final _changes = StreamController<PlacesChange>.broadcast();

  @override
  Stream<PlacesChange> get changes => _changes.stream;

  @override
  Future<List<Place>> loadCached() async => const [];

  @override
  bool get isRefreshHintSeen => true;

  @override
  Future<void> markRefreshHintSeen() async {}

  @override
  Future<UnionState<List<Place>>> sync({bool forceFull = false}) async =>
      const UnionState.empty();

  @override
  Future<UnionState<List<Place>>> fetchAll() async => const UnionState.empty();

  @override
  Future<UnionState<Place>> insert({
    required String title,
    required String description,
    required double lat,
    required double lng,
    List<PlaceType> types = const [],
  }) async => const UnionState.error(code: 'unused', message: '');

  @override
  Future<UnionState<Place>> update({
    required String id,
    required String title,
    required String description,
    required double lat,
    required double lng,
    List<PlaceType> types = const [],
  }) async => const UnionState.error(code: 'unused', message: '');

  @override
  Future<UnionState<Place>> hide(String id) async =>
      const UnionState.error(code: 'unused', message: '');

  @override
  Future<UnionState<Place>> report(String placeId) async =>
      const UnionState.error(code: 'unused', message: '');

  @override
  Future<void> hideOwnedInCache(String userId) async {}
}

Widget _wrap(MapBloc bloc) {
  return BlocProvider.value(
    value: bloc,
    child: MaterialApp(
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
      home: const Scaffold(body: MapTypeFilterButton()),
    ),
  );
}

Future<void> _openSheet(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Filter places by category'));
  await tester.pumpAndSettle();
}

Future<void> _tapType(WidgetTester tester, String wire) async {
  final chip = find.byKey(ValueKey('map-filter-type-$wire'));
  await tester.ensureVisible(chip);
  await tester.pumpAndSettle();
  await tester.tap(chip);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'badge is off until a type is chosen, then on, then off on clear',
    (tester) async {
      final bloc = MapBloc(_FakePlacesRepository());
      addTearDown(bloc.close);

      await tester.pumpWidget(_wrap(bloc));
      expect(find.byType(AttentionBadge), findsNothing);
      expect(find.byIcon(Icons.filter_list), findsNothing);
      expect(find.byIcon(Icons.filter_alt), findsNothing);

      await _openSheet(tester);
      expect(find.byType(MapTypeFilterSheet), findsOneWidget);
      expect(find.text('🍽️ Food'), findsOneWidget);
      expect(find.text('All'), findsNothing);
      final cafeChip = find.byKey(const ValueKey('map-filter-type-cafe'));
      final chipShadow = tester
          .widget<DecoratedBox>(
            find.descendant(of: cafeChip, matching: find.byType(DecoratedBox)),
          )
          .decoration;
      expect(chipShadow, isA<BoxDecoration>());
      expect((chipShadow as BoxDecoration).boxShadow, isNotEmpty);
      expect(
        tester
            .widget<TextButton>(find.byKey(MapTypeFilterSheet.clearButtonKey))
            .onPressed,
        isNull,
      );

      await tester.tap(find.byKey(const ValueKey('map-filter-type-cafe')));
      await tester.pumpAndSettle();
      expect(bloc.state.typeFilter, [PlaceType.cafe]);

      await tester.tap(find.byKey(MapTypeFilterSheet.doneButtonKey));
      await tester.pumpAndSettle();
      expect(find.byType(MapTypeFilterSheet), findsNothing);
      expect(find.byType(AttentionBadge), findsOneWidget);
      expect(find.bySemanticsLabel('Category filter active'), findsOneWidget);

      await _openSheet(tester);
      await tester.tap(find.byKey(MapTypeFilterSheet.clearButtonKey));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(MapTypeFilterSheet.doneButtonKey));
      await tester.pumpAndSettle();

      expect(bloc.state.typeFilter, isEmpty);
      expect(find.byType(AttentionBadge), findsNothing);
      expect(find.byType(MapTypeFilterSheet), findsNothing);
    },
  );

  testWidgets('tapping a selected type again removes only that type', (
    tester,
  ) async {
    final bloc = MapBloc(_FakePlacesRepository());
    addTearDown(bloc.close);

    await tester.pumpWidget(_wrap(bloc));
    await _openSheet(tester);
    await _tapType(tester, 'cafe');
    await _tapType(tester, 'market');
    expect(bloc.state.typeFilter, [PlaceType.cafe, PlaceType.market]);

    await _tapType(tester, 'cafe');
    expect(bloc.state.typeFilter, [PlaceType.market]);
  });

  testWidgets('choosing another type adds it instead of replacing', (
    tester,
  ) async {
    final bloc = MapBloc(_FakePlacesRepository());
    addTearDown(bloc.close);

    await tester.pumpWidget(_wrap(bloc));
    await _openSheet(tester);
    await tester.tap(find.byKey(const ValueKey('map-filter-type-cafe')));
    await tester.pumpAndSettle();

    await _tapType(tester, 'market');

    expect(bloc.state.typeFilter, [PlaceType.cafe, PlaceType.market]);
  });

  testWidgets('clear does nothing while no types are selected', (tester) async {
    final bloc = MapBloc(_FakePlacesRepository());
    addTearDown(bloc.close);

    await tester.pumpWidget(_wrap(bloc));
    await _openSheet(tester);

    expect(
      tester
          .widget<TextButton>(find.byKey(MapTypeFilterSheet.clearButtonKey))
          .onPressed,
      isNull,
    );
    await tester.tap(find.byKey(MapTypeFilterSheet.clearButtonKey));
    await tester.pumpAndSettle();

    expect(bloc.state.typeFilter, isEmpty);
    expect(find.byType(MapTypeFilterSheet), findsOneWidget);
  });

  testWidgets('title, chips, and done stay stacked without overlapping', (
    tester,
  ) async {
    final bloc = MapBloc(_FakePlacesRepository());
    addTearDown(bloc.close);
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(_wrap(bloc));
    await _openSheet(tester);

    final sheetFinder = find.byType(MapTypeFilterSheet);
    final media = MediaQuery.of(tester.element(sheetFinder));
    final sheet = tester.getRect(sheetFinder);
    expect(sheet.height, closeTo(media.size.height * 0.9, 1));
    expect(sheet.top, greaterThan(media.size.height * 0.08));

    final title = tester.getRect(find.text('Filter map'));
    final subtitle = tester.getRect(
      find.text('Pick one or more categories. Tap again to remove one.'),
    );
    final food = tester.getRect(find.text('🍽️ Food'));
    final done = tester.getRect(find.byKey(MapTypeFilterSheet.doneButtonKey));
    final footer = tester.getRect(find.byKey(MapTypeFilterSheet.footerKey));

    expect(title.bottom, lessThanOrEqualTo(subtitle.top));
    expect(subtitle.bottom, lessThanOrEqualTo(food.top));
    expect(food.bottom, lessThanOrEqualTo(done.top));
    expect(footer.top, greaterThanOrEqualTo(food.bottom));
    final scroller = tester.widget<SingleChildScrollView>(
      find.descendant(
        of: find.byType(MapTypeFilterSheet),
        matching: find.byType(SingleChildScrollView),
      ),
    );
    expect(scroller.clipBehavior, isNot(Clip.none));

    final scrollerBox = tester.getRect(
      find.descendant(
        of: find.byType(MapTypeFilterSheet),
        matching: find.byType(SingleChildScrollView),
      ),
    );
    final leftmostChip = tester.getRect(
      find.byKey(const ValueKey('map-filter-type-restaurant')),
    );
    expect(
      leftmostChip.left - scrollerBox.left,
      greaterThanOrEqualTo(PlaceTypeChip.shadowBleed),
    );

    final lodging = find.byKey(const ValueKey('map-filter-type-lodging'));
    await tester.ensureVisible(lodging);
    await tester.pumpAndSettle();

    final lodgingRect = tester.getRect(lodging);
    final titleAfter = tester.getRect(find.text('Filter map'));
    final doneAfter = tester.getRect(
      find.byKey(MapTypeFilterSheet.doneButtonKey),
    );
    expect(lodgingRect.top, greaterThanOrEqualTo(titleAfter.bottom));
    expect(lodgingRect.bottom, lessThanOrEqualTo(doneAfter.top));
  });

  testWidgets('active badge sits on the filter icon not the button corner', (
    tester,
  ) async {
    final bloc = MapBloc(_FakePlacesRepository());
    addTearDown(bloc.close);

    await tester.pumpWidget(_wrap(bloc));
    await _openSheet(tester);
    await _tapType(tester, 'cafe');
    await tester.tap(find.byKey(MapTypeFilterSheet.doneButtonKey));
    await tester.pumpAndSettle();

    final button = tester.getRect(find.byType(IconButton));
    final icon = tester.getRect(find.byType(AppSvgIcon));
    final badge = tester.getRect(find.byType(AttentionBadge));
    final iconTopRight = Offset(icon.right, icon.top);
    final buttonTopRight = Offset(button.right, button.top);

    expect(
      (badge.center - iconTopRight).distance,
      lessThan((badge.center - buttonTopRight).distance),
    );
    expect(badge.top, greaterThan(button.top));
  });
}
