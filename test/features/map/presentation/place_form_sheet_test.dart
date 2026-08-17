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
import 'package:paga_aqui/features/map/bloc/map_bloc.dart';
import 'package:paga_aqui/features/map/presentation/place_form_sheet.dart';
import 'package:paga_aqui/features/map/presentation/place_type_chip.dart';
import 'package:paga_aqui/features/map/presentation/place_type_picker_sheet.dart';
import 'package:paga_aqui/features/profile/my_places/bloc/my_places_bloc.dart';
import 'package:paga_aqui/l10n/app_localizations.dart';

class _RecordingPlacesRepository implements PlacesRepository {
  _RecordingPlacesRepository({List<Place> cached = const []})
    : cached = List<Place>.from(cached);

  List<Place> cached;
  List<PlaceType>? lastInsertTypes;
  List<PlaceType>? lastUpdateTypes;
  final _changes = StreamController<PlacesChange>.broadcast();

  Place _place({
    required String id,
    required String title,
    required String description,
    required double lat,
    required double lng,
    required List<PlaceType> types,
    String? createdBy,
  }) => Place(
    id: id,
    title: title,
    description: description,
    lat: lat,
    lng: lng,
    createdAt: DateTime.utc(2026, 1, 1),
    createdBy: createdBy,
    types: types,
  );

  @override
  Stream<PlacesChange> get changes => _changes.stream;

  @override
  Future<List<Place>> loadCached() async => List<Place>.from(cached);

  @override
  bool get isRefreshHintSeen => true;

  @override
  Future<void> markRefreshHintSeen() async {}

  @override
  Future<UnionState<List<Place>>> sync() async => const UnionState.empty();

  @override
  Future<UnionState<List<Place>>> fetchAll() async => const UnionState.empty();

  @override
  Future<UnionState<Place>> insert({
    required String title,
    required String description,
    required double lat,
    required double lng,
    List<PlaceType> types = const [],
  }) async {
    lastInsertTypes = types;
    final place = _place(
      id: 'new',
      title: title,
      description: description,
      lat: lat,
      lng: lng,
      types: types,
    );
    cached = [...cached, place];
    _changes.add(PlacesChange.upserted(place: place));
    return UnionState.data(place);
  }

  @override
  Future<UnionState<Place>> update({
    required String id,
    required String title,
    required String description,
    required double lat,
    required double lng,
    List<PlaceType> types = const [],
  }) async {
    lastUpdateTypes = types;
    final place = _place(
      id: id,
      title: title,
      description: description,
      lat: lat,
      lng: lng,
      types: types,
      createdBy: 'user-1',
    );
    cached = [
      for (final p in cached)
        if (p.id != id) p,
      place,
    ];
    _changes.add(PlacesChange.upserted(place: place));
    return UnionState.data(place);
  }

  @override
  Future<UnionState<Place>> hide(String id) async =>
      const UnionState.error(code: 'unused', message: '');

  @override
  Future<UnionState<Place>> report(String placeId) async =>
      const UnionState.error(code: 'unused', message: '');

  @override
  Future<void> hideOwnedInCache(String userId) async {}
}

Widget _app({
  required Widget Function(Widget child) wrap,
  required Widget home,
}) {
  return wrap(
    MaterialApp(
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
      home: home,
    ),
  );
}

Future<void> _openCreate(WidgetTester tester) async {
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

Future<void> _tapSave(WidgetTester tester) async {
  final save = find.text('Save');
  await tester.ensureVisible(save);
  await tester.pumpAndSettle();
  await tester.tap(save);
  await tester.pumpAndSettle();
}

Future<void> _openPicker(WidgetTester tester) async {
  final field = find.byKey(const Key('placeTypesSelectField'));
  await tester.ensureVisible(field);
  await tester.tap(field);
  await tester.pumpAndSettle();
}

Future<void> _tapPickerType(WidgetTester tester, String wire) async {
  final chip = find.byKey(ValueKey('place-type-$wire'));
  await tester.scrollUntilVisible(
    chip,
    200,
    scrollable: find.byType(Scrollable).last,
  );
  await tester.tap(chip);
  await tester.pumpAndSettle();
}

Future<void> _tapPickerDone(WidgetTester tester) async {
  await tester.tap(find.byKey(PlaceTypePickerSheet.doneButtonKey));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('create save without chips sends empty types', (tester) async {
    final repo = _RecordingPlacesRepository();
    final mapBloc = MapBloc(repo);
    addTearDown(mapBloc.close);

    await tester.pumpWidget(
      _app(
        wrap: (child) => BlocProvider.value(value: mapBloc, child: child),
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () =>
                  PlaceFormSheet.showCreate(context, lat: 23.1, lng: -82.4),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );

    await _openCreate(tester);
    expect(find.text('Select categories'), findsOneWidget);
    expect(
      find.text('Optional. Helps others find this place.'),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('place-type-cafe')), findsNothing);
    expect(find.byKey(const ValueKey('place-type-market')), findsNothing);
    expect(find.byType(PlaceTypeChip), findsNothing);

    await tester.enterText(find.byType(TextFormField).first, 'Cafe Havana');
    await _tapSave(tester);

    expect(repo.lastInsertTypes, isEmpty);
  });

  testWidgets('picker selection returns as preview chips and is saved', (
    tester,
  ) async {
    final repo = _RecordingPlacesRepository();
    final mapBloc = MapBloc(repo);
    addTearDown(mapBloc.close);

    await tester.pumpWidget(
      _app(
        wrap: (child) => BlocProvider.value(value: mapBloc, child: child),
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () =>
                  PlaceFormSheet.showCreate(context, lat: 23.1, lng: -82.4),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );

    await _openCreate(tester);
    await tester.enterText(find.byType(TextFormField).first, 'Cafe Havana');
    await _openPicker(tester);
    await _tapPickerType(tester, 'cafe');
    await _tapPickerType(tester, 'restaurant');
    await _tapPickerType(tester, 'market');
    await _tapPickerDone(tester);

    expect(find.text('Edit categories'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('place-type-preview-cafe')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('place-type-preview-restaurant')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('place-type-preview-market')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('place-type-cafe')), findsNothing);
    expect(find.byKey(const ValueKey('place-type-market')), findsNothing);

    await _tapSave(tester);

    expect(repo.lastInsertTypes, [
      PlaceType.restaurant,
      PlaceType.cafe,
      PlaceType.market,
    ]);
  });

  testWidgets('removing a preview chip can save an empty list', (tester) async {
    final repo = _RecordingPlacesRepository();
    final mapBloc = MapBloc(repo);
    addTearDown(mapBloc.close);

    await tester.pumpWidget(
      _app(
        wrap: (child) => BlocProvider.value(value: mapBloc, child: child),
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () =>
                  PlaceFormSheet.showCreate(context, lat: 23.1, lng: -82.4),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );

    await _openCreate(tester);
    await tester.enterText(find.byType(TextFormField).first, 'Cafe Havana');
    await _openPicker(tester);
    await _tapPickerType(tester, 'cafe');
    await _tapPickerDone(tester);

    await tester.tap(find.byTooltip('Remove Café'));
    await tester.pumpAndSettle();
    expect(find.byType(PlaceTypeChip), findsNothing);
    expect(find.text('Select categories'), findsOneWidget);

    await _tapSave(tester);

    expect(repo.lastInsertTypes, isEmpty);
  });

  testWidgets('edit save keeps remaining types after removing one', (
    tester,
  ) async {
    final place = Place(
      id: '1',
      title: 'Old',
      description: 'd',
      lat: 23,
      lng: -82,
      createdAt: DateTime.utc(2026, 1, 1),
      createdBy: 'user-1',
      types: const [PlaceType.cafe, PlaceType.restaurant],
    );
    final repo = _RecordingPlacesRepository(cached: [place]);
    final myPlacesBloc = MyPlacesBloc(repository: repo, userId: 'user-1')
      ..add(const MyPlacesEvent.started());
    addTearDown(myPlacesBloc.close);
    await myPlacesBloc.stream.firstWhere((s) => s.places.length == 1);

    await tester.pumpWidget(
      _app(
        wrap: (child) => BlocProvider.value(value: myPlacesBloc, child: child),
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => PlaceFormSheet.showEdit(context, place: place),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );

    await _openCreate(tester);
    expect(
      find.byKey(const ValueKey('place-type-preview-cafe')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('place-type-preview-restaurant')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('place-type-market')), findsNothing);

    await tester.tap(find.byTooltip('Remove Restaurant'));
    await tester.pumpAndSettle();
    await _tapSave(tester);

    expect(repo.lastUpdateTypes, [PlaceType.cafe]);
  });

  testWidgets('Done without picking keeps empty types on save', (tester) async {
    final repo = _RecordingPlacesRepository();
    final mapBloc = MapBloc(repo);
    addTearDown(mapBloc.close);

    await tester.pumpWidget(
      _app(
        wrap: (child) => BlocProvider.value(value: mapBloc, child: child),
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () =>
                  PlaceFormSheet.showCreate(context, lat: 23.1, lng: -82.4),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );

    await _openCreate(tester);
    await tester.enterText(find.byType(TextFormField).first, 'Cafe Havana');
    await _openPicker(tester);
    await _tapPickerDone(tester);
    expect(find.byType(PlaceTypeChip), findsNothing);
    await _tapSave(tester);

    expect(repo.lastInsertTypes, isEmpty);
  });
}
