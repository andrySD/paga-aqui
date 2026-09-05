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
import 'package:paga_aqui/features/app/widgets/attention_badge.dart';
import 'package:paga_aqui/features/map/bloc/map_bloc.dart';
import 'package:paga_aqui/features/map/presentation/map_search_bar.dart';
import 'package:paga_aqui/l10n/app_localizations.dart';

class _FakePlacesRepository implements PlacesRepository {
  _FakePlacesRepository(this.places);

  final List<Place> places;
  final _changes = StreamController<PlacesChange>.broadcast();

  @override
  Stream<PlacesChange> get changes => _changes.stream;

  @override
  Future<List<Place>> loadCached() async => places;

  @override
  bool get isRefreshHintSeen => true;

  @override
  Future<void> markRefreshHintSeen() async {}

  @override
  Future<UnionState<List<Place>>> sync({bool forceFull = false}) async =>
      UnionState.data(places);

  @override
  Future<UnionState<List<Place>>> fetchAll() async => UnionState.data(places);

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

Place _place({
  required String id,
  required String title,
  required PlaceType type,
}) {
  return Place(
    id: id,
    title: title,
    description: 'description',
    lat: 23.1,
    lng: -82.4,
    createdAt: DateTime.utc(2026, 1, 1),
    types: [type],
  );
}

Widget _wrap(
  MapBloc bloc, {
  required Future<void> Function(Place place) onPlaceSelected,
}) {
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
        scrollbarTheme: AppColorScheme.light.scrollbarTheme,
      ),
      home: Scaffold(body: MapSearchBar(onPlaceSelected: onPlaceSelected)),
    ),
  );
}

Future<void> _enterSearch(
  WidgetTester tester,
  MapBloc bloc,
  String query,
) async {
  final changed = bloc.stream.firstWhere((state) => state.searchQuery == query);
  await tester.enterText(find.byType(SearchBar), query);
  await tester.runAsync(() => changed);
  await tester.pump();
}

void main() {
  late Place cafe;
  late Place store;
  late MapBloc bloc;

  setUp(() {
    cafe = _place(id: 'cafe', title: 'Cafe Habana', type: PlaceType.cafe);
    store = _place(
      id: 'store',
      title: 'Mercado Habana',
      type: PlaceType.generalStore,
    );
    bloc = MapBloc(_FakePlacesRepository([cafe, store]))
      ..add(const MapEvent.started());
  });

  tearDown(() => bloc.close());

  testWidgets('shows title results, no-match copy, and clears the query', (
    tester,
  ) async {
    await tester.pumpWidget(_wrap(bloc, onPlaceSelected: (_) async {}));
    await tester.pumpAndSettle();

    await _enterSearch(tester, bloc, 'cafe');
    expect(bloc.state.places, hasLength(2));
    expect(bloc.state.searchQuery, 'cafe');
    expect(bloc.state.searchResults.map((place) => place.id), ['cafe']);
    expect(find.text('Cafe Habana'), findsOneWidget);
    expect(find.text('Mercado Habana'), findsNothing);

    await _enterSearch(tester, bloc, 'missing');
    expect(find.text('No places found'), findsOneWidget);

    final cleared = bloc.stream.firstWhere(
      (state) => state.searchQuery.isEmpty,
    );
    await tester.tap(find.byTooltip('Close'));
    await tester.runAsync(() => cleared);
    await tester.pump();
    expect(bloc.state.searchQuery, isEmpty);
    expect(find.text('No places found'), findsNothing);
  });

  testWidgets('active type filter narrows results and keeps its badge', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(_wrap(bloc, onPlaceSelected: (_) async {}));
    await tester.pumpAndSettle();

    final filtered = bloc.stream.firstWhere(
      (state) => state.isTypeFilterActive,
    );
    bloc.add(const MapEvent.typeFilterToggled(type: PlaceType.cafe));
    await tester.runAsync(() => filtered);
    await tester.pump();
    await _enterSearch(tester, bloc, 'habana');

    expect(find.text('Cafe Habana'), findsOneWidget);
    expect(find.text('Mercado Habana'), findsNothing);
    expect(find.byType(AttentionBadge), findsOneWidget);
    expect(find.bySemanticsLabel('Category filter active'), findsOneWidget);
  });

  testWidgets(
    'tapping a result centers then selects it and dismisses results',
    (tester) async {
      Place? centeredPlace;
      await tester.pumpWidget(
        _wrap(
          bloc,
          onPlaceSelected: (place) async {
            centeredPlace = place;
          },
        ),
      );
      await tester.pumpAndSettle();

      await _enterSearch(tester, bloc, 'cafe');
      final selected = bloc.stream.firstWhere(
        (state) => state.selectedPlaceId == 'cafe',
      );
      final cleared = bloc.stream.firstWhere(
        (state) => state.searchQuery.isEmpty,
      );
      await tester.tap(find.text('Cafe Habana'));
      await tester.runAsync(() async {
        await Future.wait([selected, cleared]);
      });
      await tester.pump();

      expect(centeredPlace, cafe);
      expect(bloc.state.selectedPlaceId, 'cafe');
      expect(bloc.state.centerOnSelection, isFalse);
      expect(bloc.state.searchQuery, isEmpty);
      expect(find.text('Cafe Habana'), findsNothing);
    },
  );

  testWidgets('no-results panel matches the search bar width', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(_wrap(bloc, onPlaceSelected: (_) async {}));
    await tester.pumpAndSettle();

    await _enterSearch(tester, bloc, 'cafe');
    final hits = tester.getRect(find.byKey(MapSearchBar.resultsKey));
    final barWithHits = tester.getRect(find.byType(SearchBar));
    expect(hits.width, closeTo(barWithHits.width, 1));
    expect(hits.left, closeTo(barWithHits.left, 1));

    await _enterSearch(tester, bloc, 'missing');
    final empty = tester.getRect(find.byKey(MapSearchBar.resultsKey));
    final bar = tester.getRect(find.byType(SearchBar));
    expect(find.text('No places found'), findsOneWidget);
    expect(empty.width, closeTo(bar.width, 1));
    expect(empty.left, closeTo(bar.left, 1));
    expect(find.byType(Scrollbar), findsNothing);
  });

  testWidgets('overflowing results show a scrollbar that can still move', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final places = [
      for (var i = 0; i < 12; i++)
        _place(id: 'cafe-$i', title: 'Cafe $i', type: PlaceType.cafe),
    ];
    final overflowBloc = MapBloc(_FakePlacesRepository(places))
      ..add(const MapEvent.started());
    addTearDown(overflowBloc.close);

    await tester.pumpWidget(_wrap(overflowBloc, onPlaceSelected: (_) async {}));
    await tester.pumpAndSettle();
    await _enterSearch(tester, overflowBloc, 'cafe');

    final scrollbar = tester.widget<Scrollbar>(find.byType(Scrollbar));
    expect(scrollbar.thumbVisibility, isTrue);
    expect(scrollbar.trackVisibility, isTrue);

    final resultsScrollable = find.descendant(
      of: find.byKey(MapSearchBar.resultsKey),
      matching: find.byType(Scrollable),
    );
    final position = tester.state<ScrollableState>(resultsScrollable).position;
    expect(position.maxScrollExtent, greaterThan(0));

    await tester.drag(resultsScrollable, const Offset(0, -120));
    await tester.pump();
    expect(position.pixels, greaterThan(0));
    expect(position.pixels, lessThanOrEqualTo(position.maxScrollExtent));
  });

  testWidgets('a short result list does not claim there is more to scroll', (
    tester,
  ) async {
    await tester.pumpWidget(_wrap(bloc, onPlaceSelected: (_) async {}));
    await tester.pumpAndSettle();
    await _enterSearch(tester, bloc, 'cafe');

    expect(find.byType(Scrollbar), findsOneWidget);
    final resultsScrollable = find.descendant(
      of: find.byKey(MapSearchBar.resultsKey),
      matching: find.byType(Scrollable),
    );
    final position = tester.state<ScrollableState>(resultsScrollable).position;
    expect(position.maxScrollExtent, 0);
  });

  testWidgets('results scrollbar ignores inherited MediaQuery top padding', (
    tester,
  ) async {
      tester.view.padding = const FakeViewPadding(top: 48);
    addTearDown(tester.view.resetPadding);
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(_wrap(bloc, onPlaceSelected: (_) async {}));
    await tester.pumpAndSettle();
    await _enterSearch(tester, bloc, 'cafe');

    final listMedia = MediaQuery.of(tester.element(find.byType(ListView)));
    expect(listMedia.padding.top, 0);
    expect(listMedia.padding.bottom, 0);

    final panel = tester.getRect(find.byKey(MapSearchBar.resultsKey));
    final firstTile = tester.getRect(find.byType(ListTile).first);
    expect(firstTile.top - panel.top, lessThan(16));
  });
}
