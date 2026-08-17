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
import 'package:paga_aqui/features/map/presentation/map_type_filter_button.dart';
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

void main() {
  testWidgets('badge is off until a type is chosen, then on, then off on All', (
    tester,
  ) async {
    final bloc = MapBloc(_FakePlacesRepository());
    addTearDown(bloc.close);

    await tester.pumpWidget(_wrap(bloc));
    expect(find.byType(AttentionBadge), findsNothing);
    expect(find.byIcon(Icons.filter_list), findsNothing);
    expect(find.byIcon(Icons.filter_alt), findsNothing);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    expect(find.text('Café'), findsNothing);
    expect(find.text('Pharmacy'), findsNothing);
    await tester.tap(find.text('🍽️ Food'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Café'));
    await tester.pumpAndSettle();

    expect(bloc.state.typeFilter, PlaceType.cafe);
    expect(find.byType(AttentionBadge), findsOneWidget);
    expect(find.bySemanticsLabel('Type filter active'), findsOneWidget);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('All'));
    await tester.pumpAndSettle();

    expect(bloc.state.typeFilter, isNull);
    expect(find.byType(AttentionBadge), findsNothing);
  });
}
