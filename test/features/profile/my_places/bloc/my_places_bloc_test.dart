import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:paga_aqui/core/union_state/union_state.dart';
import 'package:paga_aqui/data/models/place/place.dart';
import 'package:paga_aqui/data/models/place/places_change.dart';
import 'package:paga_aqui/data/repositories/places/places_repository.dart';
import 'package:paga_aqui/features/profile/my_places/bloc/my_places_bloc.dart';

class _FakePlacesRepository implements PlacesRepository {
  _FakePlacesRepository({List<Place> cached = const []})
    : cached = List<Place>.from(cached);

  List<Place> cached;
  final _changes = StreamController<PlacesChange>.broadcast();
  bool hideShouldFail = false;
  bool updateShouldFail = false;

  @override
  Stream<PlacesChange> get changes => _changes.stream;

  @override
  Future<List<Place>> loadCached() async => List<Place>.from(cached);

  @override
  bool get isRefreshHintSeen => true;

  @override
  Future<void> markRefreshHintSeen() async {}

  @override
  Future<UnionState<List<Place>>> sync({bool forceFull = false}) => fetchAll();

  @override
  Future<UnionState<List<Place>>> fetchAll() async {
    final visible = cached.where((p) => !p.isHidden).toList(growable: false);
    _changes.add(PlacesChange.replaced(places: visible));
    return visible.isEmpty
        ? const UnionState.empty()
        : UnionState.data(visible);
  }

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
  }) async {
    if (updateShouldFail) {
      return const UnionState.error(code: 'networkFailed', message: 'x');
    }
    final place = Place(
      id: id,
      title: title,
      description: description,
      lat: lat,
      lng: lng,
      createdAt: DateTime.utc(2026, 1, 1),
      createdBy: 'user-1',
      types: types,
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
  Future<UnionState<Place>> hide(String id) async {
    if (hideShouldFail) {
      return const UnionState.error(code: 'networkFailed', message: 'x');
    }
    final existing = cached.firstWhere((p) => p.id == id);
    final place = existing.copyWith(isHidden: true);
    cached = [
      for (final p in cached)
        if (p.id != id) p else place,
    ];
    _changes.add(PlacesChange.removed(placeId: id));
    return UnionState.data(place);
  }

  @override
  Future<UnionState<Place>> report(String placeId) async =>
      const UnionState.error(code: 'unused', message: '');

  @override
  Future<void> hideOwnedInCache(String userId) async {}
}

Place _place({
  required String id,
  required String title,
  String description = '',
  String createdBy = 'user-1',
  bool isHidden = false,
}) => Place(
  id: id,
  title: title,
  description: description,
  lat: 23,
  lng: -82,
  createdAt: DateTime.utc(2026, 1, 1),
  createdBy: createdBy,
  isHidden: isHidden,
);

void main() {
  test('started loads only mine and visible places', () async {
    final repo = _FakePlacesRepository(
      cached: [
        _place(id: '1', title: 'Mine'),
        _place(id: '2', title: 'Other', createdBy: 'other'),
        _place(id: '3', title: 'Hidden', isHidden: true),
      ],
    );
    final bloc = MyPlacesBloc(repository: repo, userId: 'user-1')
      ..add(const MyPlacesEvent.started());

    await bloc.stream.firstWhere((s) => s.load.isData);
    expect(bloc.state.places, hasLength(1));
    expect(bloc.state.places.single.id, '1');
    expect(bloc.state.filteredPlaces, hasLength(1));
    await bloc.close();
  });

  test(
    'searchQueryChanged filters title and description with contains',
    () async {
      final repo = _FakePlacesRepository(
        cached: [
          _place(id: '1', title: 'Andry Cafe', description: 'coffee'),
          _place(id: '2', title: 'Other', description: 'dry season notes'),
        ],
      );
      final bloc = MyPlacesBloc(repository: repo, userId: 'user-1')
        ..add(const MyPlacesEvent.started());
      await bloc.stream.firstWhere((s) => s.places.length == 2);

      bloc.add(const MyPlacesEvent.searchQueryChanged(query: 'dry'));
      await bloc.stream.firstWhere((s) => s.query == 'dry');

      expect(bloc.state.filteredPlaces.map((p) => p.id), ['1', '2']);

      bloc.add(const MyPlacesEvent.searchQueryChanged(query: 'Andry'));
      await bloc.stream.firstWhere((s) => s.query == 'Andry');
      expect(bloc.state.filteredPlaces.single.id, '1');
      await bloc.close();
    },
  );

  test('hidePlaceRequested soft-hides and removes from list', () async {
    final repo = _FakePlacesRepository(
      cached: [_place(id: '1', title: 'Mine')],
    );
    final bloc = MyPlacesBloc(repository: repo, userId: 'user-1')
      ..add(const MyPlacesEvent.started());
    await bloc.stream.firstWhere((s) => s.places.length == 1);

    bloc.add(const MyPlacesEvent.hidePlaceRequested(placeId: '1'));
    await bloc.stream.firstWhere((s) => s.placeHide.isData);

    expect(bloc.state.places, isEmpty);
    expect(repo.cached.single.isHidden, isTrue);
    await bloc.close();
  });

  test('updatePlaceRequested updates title via stream', () async {
    final repo = _FakePlacesRepository(
      cached: [_place(id: '1', title: 'Old')],
    );
    final bloc = MyPlacesBloc(repository: repo, userId: 'user-1')
      ..add(const MyPlacesEvent.started());
    await bloc.stream.firstWhere((s) => s.places.length == 1);

    bloc.add(
      const MyPlacesEvent.updatePlaceRequested(
        id: '1',
        title: 'New',
        description: 'd',
        lat: 23,
        lng: -82,
      ),
    );
    await bloc.stream.firstWhere((s) => s.placeSave.isData);

    expect(bloc.state.places.single.title, 'New');
    await bloc.close();
  });

  test('updatePlaceRequested forwards types onto the saved place', () async {
    final repo = _FakePlacesRepository(
      cached: [_place(id: '1', title: 'Old')],
    );
    final bloc = MyPlacesBloc(repository: repo, userId: 'user-1')
      ..add(const MyPlacesEvent.started());
    await bloc.stream.firstWhere((s) => s.places.length == 1);

    bloc.add(
      const MyPlacesEvent.updatePlaceRequested(
        id: '1',
        title: 'Old',
        description: 'd',
        lat: 23,
        lng: -82,
        types: [PlaceType.generalStore, PlaceType.cafe],
      ),
    );
    await bloc.stream.firstWhere((s) => s.placeSave.isData);

    expect(bloc.state.places.single.types, [
      PlaceType.generalStore,
      PlaceType.cafe,
    ]);
    await bloc.close();
  });
}
