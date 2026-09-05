import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:paga_aqui/core/union_state/union_state.dart';
import 'package:paga_aqui/data/models/place/place.dart';
import 'package:paga_aqui/data/models/place/places_change.dart';
import 'package:paga_aqui/data/repositories/places/places_repository.dart';
import 'package:paga_aqui/features/map/bloc/map_bloc.dart';

class _FakePlacesRepository implements PlacesRepository {
  _FakePlacesRepository({
    List<Place> cached = const [],
    this.fetchResult,
    this.fetchShouldFail = false,
    this.syncShouldFail = false,
  }) : cached = List<Place>.from(cached);

  List<Place> cached;
  UnionState<List<Place>>? fetchResult;
  bool fetchShouldFail;
  bool syncShouldFail;
  int fetchAllCalls = 0;
  int syncCalls = 0;
  int insertCalls = 0;
  bool hintSeen = false;
  final _changes = StreamController<PlacesChange>.broadcast();

  static Place sample({
    String id = 'p1',
    String title = 'Cafe',
    String description = 'x',
    String? createdBy,
    bool isHidden = false,
    List<PlaceType> types = const [],
  }) => Place(
    id: id,
    title: title,
    description: description,
    lat: 23.1,
    lng: -82.4,
    createdAt: DateTime.utc(2026, 1, 1),
    createdBy: createdBy,
    isHidden: isHidden,
    types: types,
  );

  @override
  Stream<PlacesChange> get changes => _changes.stream;

  @override
  Future<List<Place>> loadCached() async => List<Place>.from(cached);

  @override
  bool get isRefreshHintSeen => hintSeen;

  @override
  Future<void> markRefreshHintSeen() async {
    hintSeen = true;
  }

  @override
  Future<UnionState<List<Place>>> sync({bool forceFull = false}) async {
    syncCalls++;
    if (syncShouldFail) {
      return const UnionState.error(code: 'networkFailed', message: 'offline');
    }
    return fetchAll();
  }

  @override
  Future<UnionState<List<Place>>> fetchAll() async {
    fetchAllCalls++;
    if (fetchShouldFail) {
      return const UnionState.error(code: 'networkFailed', message: 'offline');
    }
    final result = fetchResult ?? const UnionState.data([]);
    if (result.isData) {
      cached = List<Place>.from(result.data);
      _changes.add(PlacesChange.replaced(places: cached));
    } else if (result.isEmpty) {
      cached = [];
      _changes.add(const PlacesChange.replaced(places: []));
    }
    return result;
  }

  @override
  Future<UnionState<Place>> insert({
    required String title,
    required String description,
    required double lat,
    required double lng,
    List<PlaceType> types = const [],
  }) async {
    insertCalls++;
    final place = Place(
      id: 'new',
      title: title,
      description: description,
      lat: lat,
      lng: lng,
      createdAt: DateTime.utc(2026, 1, 1),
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
    final place = Place(
      id: id,
      title: title,
      description: description,
      lat: lat,
      lng: lng,
      createdAt: DateTime.utc(2026, 1, 1),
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

void main() {
  test('starts with basemap loading', () {
    final bloc = MapBloc(_FakePlacesRepository());
    expect(bloc.state.basemapLoading, isTrue);
    expect(bloc.state.mapReady, isFalse);
    bloc.close();
  });

  test('mapReady clears loading and error flags', () async {
    final bloc = MapBloc(_FakePlacesRepository());
    bloc.add(const MapEvent.mapReady());
    await expectLater(
      bloc.stream,
      emits(
        isA<MapState>()
            .having((s) => s.mapReady, 'mapReady', isTrue)
            .having((s) => s.basemapLoading, 'basemapLoading', isFalse)
            .having((s) => s.basemapError, 'basemapError', isFalse),
      ),
    );
    await bloc.close();
  });

  test('mapErrorReported marks basemap error', () async {
    final bloc = MapBloc(_FakePlacesRepository());
    bloc.add(const MapEvent.mapErrorReported(code: 'mapTileLoadError'));
    await expectLater(
      bloc.stream,
      emits(
        isA<MapState>()
            .having((s) => s.basemapError, 'basemapError', isTrue)
            .having((s) => s.basemapLoading, 'basemapLoading', isFalse)
            .having((s) => s.mapReady, 'mapReady', isFalse),
      ),
    );
    await bloc.close();
  });

  test('markerSelected and cleared update selection', () async {
    final bloc = MapBloc(_FakePlacesRepository());

    bloc.add(
      const MapEvent.savePlaceRequested(
        title: 'Cafe',
        description: 'x',
        lat: 23.1,
        lng: -82.4,
      ),
    );
    await bloc.stream.firstWhere((s) => s.places.isNotEmpty);

    bloc.add(const MapEvent.markerSelected(placeId: 'new'));
    await expectLater(
      bloc.stream,
      emits(isA<MapState>().having((s) => s.selectedPlaceId, 'id', 'new')),
    );

    bloc.add(const MapEvent.markerSelectionCleared());
    await expectLater(
      bloc.stream,
      emits(isA<MapState>().having((s) => s.selectedPlaceId, 'id', isNull)),
    );
    await bloc.close();
  });

  test('markerSelected with the same placeId does not re-emit', () async {
    final bloc = MapBloc(_FakePlacesRepository());
    bloc.add(
      const MapEvent.savePlaceRequested(
        title: 'Cafe',
        description: 'x',
        lat: 23.1,
        lng: -82.4,
      ),
    );
    await bloc.stream.firstWhere((s) => s.places.isNotEmpty);

    bloc.add(const MapEvent.markerSelected(placeId: 'new'));
    await bloc.stream.firstWhere((s) => s.selectedPlaceId == 'new');

    final extra = <MapState>[];
    final sub = bloc.stream.listen(extra.add);
    bloc.add(const MapEvent.markerSelected(placeId: 'new'));
    await Future<void>.delayed(Duration.zero);
    expect(
      extra,
      isEmpty,
      reason: 're-tap must bounce in onMarkerTap, not via a new MapState',
    );
    await sub.cancel();
    await bloc.close();
  });

  test(
    'focusPlaceRequested selects place and requests camera center',
    () async {
      final bloc = MapBloc(_FakePlacesRepository());
      bloc.add(const MapEvent.focusPlaceRequested(placeId: 'fav-1'));
      await expectLater(
        bloc.stream,
        emits(
          isA<MapState>()
              .having((s) => s.selectedPlaceId, 'id', 'fav-1')
              .having((s) => s.centerOnSelection, 'center', isTrue),
        ),
      );
      await bloc.close();
    },
  );

  test('started hydrates from cache without remote fetch', () async {
    final repo = _FakePlacesRepository(
      cached: [_FakePlacesRepository.sample()],
    );
    final bloc = MapBloc(repo);
    bloc.add(const MapEvent.started());

    await expectLater(
      bloc.stream,
      emits(
        isA<MapState>()
            .having((s) => s.places, 'places', hasLength(1))
            .having((s) => s.placesLoad.isData, 'placesLoad.data', isTrue),
      ),
    );
    await Future<void>.delayed(Duration.zero);
    expect(repo.syncCalls, 0);
    await bloc.close();
  });

  test('started with empty cache bootstraps remote fetch', () async {
    final remote = [_FakePlacesRepository.sample(id: 'remote')];
    final repo = _FakePlacesRepository(fetchResult: UnionState.data(remote));
    final bloc = MapBloc(repo);
    bloc.add(const MapEvent.started());

    await bloc.stream.firstWhere(
      (s) => s.placesLoad.isData && s.places.length == 1,
    );
    expect(repo.syncCalls, 1);
    expect(bloc.state.places.single.id, 'remote');
    await bloc.close();
  });

  test('placesRefreshRequested updates places on success', () async {
    final initial = [_FakePlacesRepository.sample()];
    final refreshed = [_FakePlacesRepository.sample(id: 'p2', title: 'New')];
    final repo = _FakePlacesRepository(
      cached: initial,
      fetchResult: UnionState.data(refreshed),
    );
    final bloc = MapBloc(repo);
    bloc.add(const MapEvent.started());
    await bloc.stream.firstWhere((s) => s.places.length == 1);

    bloc.add(const MapEvent.placesRefreshRequested());
    await bloc.stream.firstWhere(
      (s) => s.placesRefresh.isData && s.places.single.id == 'p2',
    );
    expect(bloc.state.places.single.title, 'New');
    expect(repo.hintSeen, isTrue);
    expect(bloc.state.showPlacesRefreshHint, isFalse);
    await bloc.close();
  });

  test('placesRefreshRequested keeps places on failure', () async {
    final initial = [_FakePlacesRepository.sample()];
    final repo = _FakePlacesRepository(
      cached: initial,
      fetchShouldFail: true,
      syncShouldFail: true,
    );
    final bloc = MapBloc(repo);
    bloc.add(const MapEvent.started());
    await bloc.stream.firstWhere((s) => s.places.length == 1);

    bloc.add(const MapEvent.placesRefreshRequested());
    await bloc.stream.firstWhere((s) => s.placesRefresh.isError);

    expect(bloc.state.places, initial);
    expect(bloc.state.placesRefresh.errorCode, 'networkFailed');
    await bloc.close();
  });

  test('placesRefreshHintDismissed hides hint', () async {
    final repo = _FakePlacesRepository(
      cached: [_FakePlacesRepository.sample()],
    );
    final bloc = MapBloc(repo);
    bloc.add(const MapEvent.started());
    await bloc.stream.firstWhere((s) => s.showPlacesRefreshHint);

    bloc.add(const MapEvent.placesRefreshHintDismissed());
    await expectLater(
      bloc.stream,
      emits(
        isA<MapState>().having((s) => s.showPlacesRefreshHint, 'hint', isFalse),
      ),
    );
    expect(repo.hintSeen, isTrue);
    await bloc.close();
  });

  test(
    'placesChanged removed drops place without full replace patch',
    () async {
      final repo = _FakePlacesRepository(
        cached: [
          _FakePlacesRepository.sample(id: 'a'),
          _FakePlacesRepository.sample(id: 'b', title: 'B'),
        ],
      );
      final bloc = MapBloc(repo);
      bloc.add(const MapEvent.started());
      await bloc.stream.firstWhere((s) => s.places.length == 2);

      bloc.add(
        const MapEvent.placesChanged(
          change: PlacesChange.removed(placeId: 'a'),
        ),
      );
      await bloc.stream.firstWhere((s) => s.places.length == 1);

      expect(bloc.state.places.single.id, 'b');
      expect(
        bloc.state.lastPatch,
        isA<PlaceMapPatchRemoved>().having((p) => p.placeId, 'id', 'a'),
      );
      await bloc.close();
    },
  );

  test('started ignores hidden places from cache', () async {
    final repo = _FakePlacesRepository(
      cached: [
        _FakePlacesRepository.sample(id: 'visible'),
        _FakePlacesRepository.sample(id: 'gone', isHidden: true),
      ],
    );
    final bloc = MapBloc(repo);
    bloc.add(const MapEvent.started());
    await bloc.stream.firstWhere((s) => s.placesLoad.isData);

    expect(bloc.state.places, hasLength(1));
    expect(bloc.state.places.single.id, 'visible');
    await bloc.close();
  });

  test('savePlaceRequested forwards types onto the inserted place', () async {
    final repo = _FakePlacesRepository();
    final bloc = MapBloc(repo);
    bloc.add(
      const MapEvent.savePlaceRequested(
        title: 'Cafe',
        description: 'x',
        lat: 23.1,
        lng: -82.4,
        types: [PlaceType.cafe, PlaceType.fastFood],
      ),
    );
    await bloc.stream.firstWhere((s) => s.placeSave.isData);
    expect(bloc.state.places.single.types, [
      PlaceType.cafe,
      PlaceType.fastFood,
    ]);
    await bloc.close();
  });

  group('map search', () {
    test('empty and whitespace-only queries return no results', () async {
      final repo = _FakePlacesRepository(
        cached: [_FakePlacesRepository.sample(title: 'Cafe Habana')],
      );
      final bloc = MapBloc(repo)..add(const MapEvent.started());
      await bloc.stream.firstWhere((s) => s.places.isNotEmpty);

      expect(bloc.state.searchResults, isEmpty);
      bloc.add(const MapEvent.searchQueryChanged(query: '   '));
      await bloc.stream.firstWhere((s) => s.searchQuery == '   ');

      expect(bloc.state.searchResults, isEmpty);
      await bloc.close();
    });

    test(
      'matches title case-insensitively but not description alone',
      () async {
        final repo = _FakePlacesRepository(
          cached: [
            _FakePlacesRepository.sample(id: 'title', title: 'Café Habana'),
            _FakePlacesRepository.sample(
              id: 'description',
              title: 'Mercado',
              description: 'Café Habana',
            ),
          ],
        );
        final bloc = MapBloc(repo)..add(const MapEvent.started());
        await bloc.stream.firstWhere((s) => s.places.length == 2);

        bloc.add(const MapEvent.searchQueryChanged(query: 'CAFÉ'));
        await bloc.stream.firstWhere((s) => s.searchQuery == 'CAFÉ');

        expect(bloc.state.searchResults.map((place) => place.id), ['title']);
        await bloc.close();
      },
    );

    test(
      'active type filter narrows results and clear restores them',
      () async {
        final repo = _FakePlacesRepository(
          cached: [
            _FakePlacesRepository.sample(
              id: 'cafe',
              title: 'La Esquina',
              types: const [PlaceType.cafe],
            ),
            _FakePlacesRepository.sample(
              id: 'store',
              title: 'La Esquina Mercado',
              types: const [PlaceType.generalStore],
            ),
          ],
        );
        final bloc = MapBloc(repo)..add(const MapEvent.started());
        await bloc.stream.firstWhere((s) => s.places.length == 2);
        bloc.add(const MapEvent.searchQueryChanged(query: 'esquina'));
        await bloc.stream.firstWhere((s) => s.searchQuery == 'esquina');
        expect(bloc.state.searchResults.map((place) => place.id), [
          'cafe',
          'store',
        ]);

        bloc.add(const MapEvent.typeFilterToggled(type: PlaceType.cafe));
        await bloc.stream.firstWhere((s) => s.isTypeFilterActive);
        expect(bloc.state.searchResults.map((place) => place.id), ['cafe']);

        bloc.add(const MapEvent.typeFilterCleared());
        await bloc.stream.firstWhere((s) => !s.isTypeFilterActive);
        expect(bloc.state.searchResults.map((place) => place.id), [
          'cafe',
          'store',
        ]);
        await bloc.close();
      },
    );

    test('query does not change markers or emit a map patch', () async {
      final repo = _FakePlacesRepository(
        cached: [
          _FakePlacesRepository.sample(id: 'cafe', title: 'Cafe Habana'),
          _FakePlacesRepository.sample(id: 'store', title: 'Mercado'),
        ],
      );
      final bloc = MapBloc(repo)..add(const MapEvent.started());
      await bloc.stream.firstWhere((s) => s.places.length == 2);
      final patch = bloc.state.lastPatch;
      final markerIds = bloc.state.placesForMap
          .map((place) => place.id)
          .toList();

      bloc.add(const MapEvent.searchQueryChanged(query: 'cafe'));
      await bloc.stream.firstWhere((s) => s.searchQuery == 'cafe');

      expect(bloc.state.lastPatch, same(patch));
      expect(bloc.state.placesForMap.map((place) => place.id), markerIds);
      await bloc.close();
    });

    test('create draft is excluded even when its title matches', () {
      final draft = _FakePlacesRepository.sample(
        id: MapBloc.createDraftPlaceId,
        title: 'Cafe draft',
      );
      final state = MapState(places: [draft], searchQuery: 'cafe');

      expect(state.searchResults, isEmpty);
    });
  });

  test(
    'type filter hides uncategorized and non-matching places on the map',
    () async {
      final repo = _FakePlacesRepository(
        cached: [
          _FakePlacesRepository.sample(id: 'empty'),
          _FakePlacesRepository.sample(
            id: 'multi',
            types: const [PlaceType.cafe, PlaceType.fastFood],
          ),
          _FakePlacesRepository.sample(
            id: 'store',
            types: const [PlaceType.generalStore],
          ),
        ],
      );
      final bloc = MapBloc(repo)..add(const MapEvent.started());
      await bloc.stream.firstWhere((s) => s.places.length == 3);

      bloc.add(const MapEvent.typeFilterToggled(type: PlaceType.cafe));
      await bloc.stream.firstWhere(
        (s) => s.typeFilter.length == 1 && s.typeFilter.first == PlaceType.cafe,
      );

      expect(bloc.state.places.map((p) => p.id), ['empty', 'multi', 'store']);
      expect(bloc.state.placesForMap.map((p) => p.id), ['multi']);
      expect(bloc.state.isTypeFilterActive, isTrue);
      expect(
        bloc.state.lastPatch,
        isA<PlaceMapPatchReplaced>().having(
          (p) => p.places.map((e) => e.id).toList(),
          'ids',
          ['multi'],
        ),
      );
      await bloc.close();
    },
  );

  test('clearing the type filter restores every visible marker', () async {
    final repo = _FakePlacesRepository(
      cached: [
        _FakePlacesRepository.sample(id: 'empty'),
        _FakePlacesRepository.sample(id: 'cafe', types: const [PlaceType.cafe]),
      ],
    );
    final bloc = MapBloc(repo)..add(const MapEvent.started());
    await bloc.stream.firstWhere((s) => s.places.length == 2);
    bloc.add(const MapEvent.typeFilterToggled(type: PlaceType.cafe));
    await bloc.stream.firstWhere((s) => s.isTypeFilterActive);

    bloc.add(const MapEvent.typeFilterCleared());
    await bloc.stream.firstWhere((s) => !s.isTypeFilterActive);

    expect(bloc.state.placesForMap.map((p) => p.id), ['empty', 'cafe']);
    expect(
      bloc.state.lastPatch,
      isA<PlaceMapPatchReplaced>().having(
        (p) => p.places.map((e) => e.id).toList(),
        'ids',
        ['empty', 'cafe'],
      ),
    );
    await bloc.close();
  });

  test(
    'upsert that fails the active filter stays in state but patches removed',
    () async {
      final repo = _FakePlacesRepository(
        cached: [
          _FakePlacesRepository.sample(
            id: 'cafe',
            types: const [PlaceType.cafe],
          ),
        ],
      );
      final bloc = MapBloc(repo)..add(const MapEvent.started());
      await bloc.stream.firstWhere((s) => s.places.length == 1);
      bloc.add(const MapEvent.typeFilterToggled(type: PlaceType.cafe));
      await bloc.stream.firstWhere((s) => s.isTypeFilterActive);

      final outsider = _FakePlacesRepository.sample(
        id: 'store',
        types: const [PlaceType.generalStore],
      );
      bloc.add(
        MapEvent.placesChanged(change: PlacesChange.upserted(place: outsider)),
      );
      await bloc.stream.firstWhere((s) => s.places.length == 2);

      expect(bloc.state.placesForMap.map((p) => p.id), ['cafe']);
      expect(
        bloc.state.lastPatch,
        isA<PlaceMapPatchRemoved>().having((p) => p.placeId, 'id', 'store'),
      );
      await bloc.close();
    },
  );

  test('filtering out the selected pin clears selection', () async {
    final repo = _FakePlacesRepository(
      cached: [
        _FakePlacesRepository.sample(
          id: 'store',
          types: const [PlaceType.generalStore],
        ),
        _FakePlacesRepository.sample(id: 'cafe', types: const [PlaceType.cafe]),
      ],
    );
    final bloc = MapBloc(repo)..add(const MapEvent.started());
    await bloc.stream.firstWhere((s) => s.places.length == 2);
    bloc.add(const MapEvent.markerSelected(placeId: 'store'));
    await bloc.stream.firstWhere((s) => s.selectedPlaceId == 'store');

    bloc.add(const MapEvent.typeFilterToggled(type: PlaceType.cafe));
    await bloc.stream.firstWhere(
      (s) => s.typeFilter.length == 1 && s.typeFilter.first == PlaceType.cafe,
    );

    expect(bloc.state.selectedPlaceId, isNull);
    await bloc.close();
  });

  test(
    'focusPlaceRequested on a filtered-out favorite clears the filter',
    () async {
      final repo = _FakePlacesRepository(
        cached: [
          _FakePlacesRepository.sample(
            id: 'store',
            types: const [PlaceType.generalStore],
          ),
          _FakePlacesRepository.sample(
            id: 'cafe',
            types: const [PlaceType.cafe],
          ),
        ],
      );
      final bloc = MapBloc(repo)..add(const MapEvent.started());
      await bloc.stream.firstWhere((s) => s.places.length == 2);
      bloc.add(const MapEvent.typeFilterToggled(type: PlaceType.cafe));
      await bloc.stream.firstWhere((s) => s.isTypeFilterActive);

      bloc.add(const MapEvent.focusPlaceRequested(placeId: 'store'));
      await bloc.stream.firstWhere((s) => s.selectedPlaceId == 'store');

      expect(bloc.state.typeFilter, isEmpty);
      expect(bloc.state.centerOnSelection, isTrue);
      expect(
        bloc.state.lastPatch,
        isA<PlaceMapPatchReplaced>().having(
          (p) => p.places.map((e) => e.id).toList(),
          'ids',
          ['store', 'cafe'],
        ),
      );
      await bloc.close();
    },
  );

  test('clearing an empty type filter does not re-emit', () async {
    final repo = _FakePlacesRepository(
      cached: [
        _FakePlacesRepository.sample(types: const [PlaceType.cafe]),
      ],
    );
    final bloc = MapBloc(repo)..add(const MapEvent.started());
    await bloc.stream.firstWhere((s) => s.places.length == 1);
    bloc.add(const MapEvent.typeFilterToggled(type: PlaceType.cafe));
    await bloc.stream.firstWhere(
      (s) => s.typeFilter.length == 1 && s.typeFilter.first == PlaceType.cafe,
    );

    final extra = <MapState>[];
    final sub = bloc.stream.listen(extra.add);
    bloc.add(const MapEvent.typeFilterCleared());
    bloc.add(const MapEvent.typeFilterCleared());
    await Future<void>.delayed(Duration.zero);
    expect(extra, hasLength(1));
    expect(extra.single.isTypeFilterActive, isFalse);
    await sub.cancel();
    await bloc.close();
  });

  test('toggling a second type keeps both (OR match on the map)', () async {
    final repo = _FakePlacesRepository(
      cached: [
        _FakePlacesRepository.sample(id: 'cafe', types: const [PlaceType.cafe]),
        _FakePlacesRepository.sample(
          id: 'store',
          types: const [PlaceType.generalStore],
        ),
        _FakePlacesRepository.sample(id: 'empty'),
      ],
    );
    final bloc = MapBloc(repo)..add(const MapEvent.started());
    await bloc.stream.firstWhere((s) => s.places.length == 3);
    bloc.add(const MapEvent.typeFilterToggled(type: PlaceType.cafe));
    await bloc.stream.firstWhere((s) => s.isTypeFilterActive);
    bloc.add(const MapEvent.typeFilterToggled(type: PlaceType.generalStore));
    await bloc.stream.firstWhere((s) => s.typeFilter.length == 2);

    expect(bloc.state.typeFilter, [PlaceType.cafe, PlaceType.generalStore]);
    expect(bloc.state.placesForMap.map((p) => p.id), ['cafe', 'store']);
    expect(bloc.state.placesForMap.map((p) => p.id), isNot(contains('empty')));
    await bloc.close();
  });

  test('toggling the last selected type restores every marker', () async {
    final repo = _FakePlacesRepository(
      cached: [
        _FakePlacesRepository.sample(id: 'empty'),
        _FakePlacesRepository.sample(id: 'cafe', types: const [PlaceType.cafe]),
      ],
    );
    final bloc = MapBloc(repo)..add(const MapEvent.started());
    await bloc.stream.firstWhere((s) => s.places.length == 2);
    bloc.add(const MapEvent.typeFilterToggled(type: PlaceType.cafe));
    await bloc.stream.firstWhere((s) => s.isTypeFilterActive);
    bloc.add(const MapEvent.typeFilterToggled(type: PlaceType.cafe));
    await bloc.stream.firstWhere((s) => !s.isTypeFilterActive);

    expect(bloc.state.typeFilter, isEmpty);
    expect(bloc.state.placesForMap.map((p) => p.id), ['empty', 'cafe']);
    await bloc.close();
  });

  test(
    'removing one of two types keeps the other filter on the map',
    () async {
      final repo = _FakePlacesRepository(
        cached: [
          _FakePlacesRepository.sample(
            id: 'cafe',
            types: const [PlaceType.cafe],
          ),
          _FakePlacesRepository.sample(
            id: 'store',
            types: const [PlaceType.generalStore],
          ),
        ],
      );
      final bloc = MapBloc(repo)..add(const MapEvent.started());
      await bloc.stream.firstWhere((s) => s.places.length == 2);
      bloc.add(const MapEvent.typeFilterToggled(type: PlaceType.cafe));
      bloc.add(const MapEvent.typeFilterToggled(type: PlaceType.generalStore));
      await bloc.stream.firstWhere((s) => s.typeFilter.length == 2);

      bloc.add(const MapEvent.typeFilterToggled(type: PlaceType.cafe));
      await bloc.stream.firstWhere((s) => s.typeFilter.length == 1);

      expect(bloc.state.typeFilter, [PlaceType.generalStore]);
      expect(bloc.state.placesForMap.map((p) => p.id), ['store']);
      await bloc.close();
    },
  );

  group('create draft marker (#83)', () {
    test('createDraftStarted upserts draft and selects it', () async {
      final repo = _FakePlacesRepository(
        cached: [_FakePlacesRepository.sample()],
      );
      final bloc = MapBloc(repo)..add(const MapEvent.started());
      await bloc.stream.firstWhere((s) => s.places.isNotEmpty);

      bloc.add(const MapEvent.createDraftStarted(lat: 23.2, lng: -82.5));
      await bloc.stream.firstWhere(
        (s) => s.selectedPlaceId == MapBloc.createDraftPlaceId,
      );

      expect(repo.insertCalls, 0);
      expect(
        bloc.state.places.where((p) => p.id == MapBloc.createDraftPlaceId),
        hasLength(1),
      );
      expect(
        bloc.state.lastPatch,
        isA<PlaceMapPatchUpserted>().having(
          (p) => p.place.id,
          'id',
          MapBloc.createDraftPlaceId,
        ),
      );
      expect(bloc.state.selectedPlace?.lat, 23.2);
      expect(bloc.state.selectedPlace?.lng, -82.5);
      await bloc.close();
    });

    test('createDraftCleared removes draft and clears selection', () async {
      final bloc = MapBloc(_FakePlacesRepository());
      bloc.add(const MapEvent.createDraftStarted(lat: 23.1, lng: -82.4));
      await bloc.stream.firstWhere(
        (s) => s.selectedPlaceId == MapBloc.createDraftPlaceId,
      );

      bloc.add(const MapEvent.createDraftCleared());
      await bloc.stream.firstWhere((s) => s.selectedPlaceId == null);

      expect(
        bloc.state.places.any((p) => p.id == MapBloc.createDraftPlaceId),
        isFalse,
      );
      expect(
        bloc.state.lastPatch,
        isA<PlaceMapPatchRemoved>().having(
          (p) => p.placeId,
          'id',
          MapBloc.createDraftPlaceId,
        ),
      );
      await bloc.close();
    });

    test(
      'save with draft commits to real id without leaving a duplicate',
      () async {
        final repo = _FakePlacesRepository();
        final bloc = MapBloc(repo);
        bloc.add(const MapEvent.createDraftStarted(lat: 23.1, lng: -82.4));
        await bloc.stream.firstWhere(
          (s) => s.selectedPlaceId == MapBloc.createDraftPlaceId,
        );

        bloc.add(
          const MapEvent.savePlaceRequested(
            title: 'New Cafe',
            description: 'notes',
            lat: 23.1,
            lng: -82.4,
            types: [PlaceType.cafe],
          ),
        );
        late PlaceMapPatchDraftCommitted committed;
        await bloc.stream.firstWhere((s) {
          final patch = s.lastPatch;
          if (s.placeSave.isData &&
              s.selectedPlaceId == 'new' &&
              patch is PlaceMapPatchDraftCommitted) {
            committed = patch;
            return true;
          }
          return false;
        });

        expect(repo.insertCalls, 1);
        expect(
          bloc.state.places.where((p) => p.id == MapBloc.createDraftPlaceId),
          isEmpty,
        );
        expect(bloc.state.places.where((p) => p.id == 'new'), hasLength(1));
        expect(bloc.state.selectedPlaceId, 'new');
        expect(committed.draftId, MapBloc.createDraftPlaceId);
        expect(committed.place.title, 'New Cafe');

        // Stream upsert must not resurrect the draft.
        await Future<void>.delayed(Duration.zero);
        expect(
          bloc.state.places.where((p) => p.id == MapBloc.createDraftPlaceId),
          isEmpty,
        );
        expect(bloc.state.places.where((p) => p.id == 'new'), hasLength(1));
        await bloc.close();
      },
    );

    test(
      'createDraftStarted while another place is selected replaces selection',
      () async {
        final repo = _FakePlacesRepository(
          cached: [_FakePlacesRepository.sample(id: 'existing')],
        );
        final bloc = MapBloc(repo)..add(const MapEvent.started());
        await bloc.stream.firstWhere((s) => s.places.isNotEmpty);
        bloc.add(const MapEvent.markerSelected(placeId: 'existing'));
        await bloc.stream.firstWhere((s) => s.selectedPlaceId == 'existing');

        bloc.add(const MapEvent.createDraftStarted(lat: 23.3, lng: -82.6));
        await bloc.stream.firstWhere(
          (s) => s.selectedPlaceId == MapBloc.createDraftPlaceId,
        );

        expect(bloc.state.selectedPlaceId, MapBloc.createDraftPlaceId);
        expect(bloc.state.places.map((p) => p.id), [
          'existing',
          MapBloc.createDraftPlaceId,
        ]);
        await bloc.close();
      },
    );

    test(
      'rapid createDraftStarted keeps a single draft at the latest coords',
      () async {
        final bloc = MapBloc(_FakePlacesRepository());
        bloc.add(const MapEvent.createDraftStarted(lat: 23.1, lng: -82.4));
        bloc.add(const MapEvent.createDraftStarted(lat: 23.9, lng: -82.9));
        await bloc.stream.firstWhere(
          (s) =>
              s.selectedPlaceId == MapBloc.createDraftPlaceId &&
              s.selectedPlace?.lat == 23.9,
        );

        expect(
          bloc.state.places.where((p) => p.id == MapBloc.createDraftPlaceId),
          hasLength(1),
        );
        expect(bloc.state.selectedPlace?.lng, -82.9);
        await bloc.close();
      },
    );

    test('draft stays visible when a type filter is active', () async {
      final repo = _FakePlacesRepository(
        cached: [
          _FakePlacesRepository.sample(
            id: 'cafe',
            types: const [PlaceType.cafe],
          ),
        ],
      );
      final bloc = MapBloc(repo)..add(const MapEvent.started());
      await bloc.stream.firstWhere((s) => s.places.isNotEmpty);
      bloc.add(const MapEvent.typeFilterToggled(type: PlaceType.cafe));
      await bloc.stream.firstWhere((s) => s.typeFilter.isNotEmpty);

      bloc.add(const MapEvent.createDraftStarted(lat: 23.1, lng: -82.4));
      await bloc.stream.firstWhere(
        (s) => s.selectedPlaceId == MapBloc.createDraftPlaceId,
      );

      expect(
        bloc.state.placesForMap.map((p) => p.id),
        containsAll(['cafe', MapBloc.createDraftPlaceId]),
      );
      await bloc.close();
    });

    test('repository replaced sync keeps in-memory draft', () async {
      final repo = _FakePlacesRepository(
        cached: [_FakePlacesRepository.sample(id: 'a')],
        fetchResult: UnionState.data([
          _FakePlacesRepository.sample(id: 'a'),
          _FakePlacesRepository.sample(id: 'b'),
        ]),
      );
      final bloc = MapBloc(repo)..add(const MapEvent.started());
      await bloc.stream.firstWhere((s) => s.places.isNotEmpty);
      bloc.add(const MapEvent.createDraftStarted(lat: 23.1, lng: -82.4));
      await bloc.stream.firstWhere(
        (s) => s.selectedPlaceId == MapBloc.createDraftPlaceId,
      );

      bloc.add(const MapEvent.placesRefreshRequested());
      await bloc.stream.firstWhere(
        (s) =>
            s.places.any((p) => p.id == 'b') &&
            s.places.any((p) => p.id == MapBloc.createDraftPlaceId),
      );

      expect(
        bloc.state.places.map((p) => p.id),
        containsAll(['a', 'b', MapBloc.createDraftPlaceId]),
      );
      await bloc.close();
    });

    test('shouldOpenPlaceDetails skips draft and draft→real commit', () {
      final draft = Place(
        id: MapBloc.createDraftPlaceId,
        title: '',
        description: '',
        lat: 23.1,
        lng: -82.4,
        createdAt: DateTime.utc(2026, 1, 1),
      );
      final real = _FakePlacesRepository.sample(id: 'new', title: 'Cafe');

      expect(
        MapBloc.shouldOpenPlaceDetails(previousSelectedId: null, place: draft),
        isFalse,
      );
      expect(
        MapBloc.shouldOpenPlaceDetails(
          previousSelectedId: MapBloc.createDraftPlaceId,
          place: real,
        ),
        isFalse,
      );
      expect(
        MapBloc.shouldOpenPlaceDetails(previousSelectedId: null, place: real),
        isTrue,
      );
      expect(
        MapBloc.shouldOpenPlaceDetails(
          previousSelectedId: 'other',
          place: real,
        ),
        isTrue,
      );
    });
  });
}
