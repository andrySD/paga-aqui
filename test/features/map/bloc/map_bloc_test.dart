import 'package:flutter_test/flutter_test.dart';
import 'package:paga_aqui/core/union_state/union_state.dart';
import 'package:paga_aqui/data/models/place/place.dart';
import 'package:paga_aqui/data/repositories/places/places_repository.dart';
import 'package:paga_aqui/features/map/bloc/map_bloc.dart';

class _FakePlacesRepository implements PlacesRepository {
  _FakePlacesRepository({
    List<Place> cached = const [],
    this.fetchResult,
    this.fetchShouldFail = false,
  }) : cached = List<Place>.from(cached);

  List<Place> cached;
  UnionState<List<Place>>? fetchResult;
  bool fetchShouldFail;
  int fetchAllCalls = 0;
  bool hintSeen = false;

  static Place sample({
    String id = 'p1',
    String title = 'Cafe',
  }) =>
      Place(
        id: id,
        title: title,
        description: 'x',
        lat: 23.1,
        lng: -82.4,
        createdAt: DateTime.utc(2026, 1, 1),
      );

  @override
  Future<List<Place>> loadCached() async => List<Place>.from(cached);

  @override
  bool get isRefreshHintSeen => hintSeen;

  @override
  Future<void> markRefreshHintSeen() async {
    hintSeen = true;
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
    } else if (result.isEmpty) {
      cached = [];
    }
    return result;
  }

  @override
  Future<UnionState<Place>> insert({
    required String title,
    required String description,
    required double lat,
    required double lng,
  }) async {
    final place = Place(
      id: 'new',
      title: title,
      description: description,
      lat: lat,
      lng: lng,
      createdAt: DateTime.utc(2026, 1, 1),
    );
    cached = [...cached, place];
    return UnionState.data(place);
  }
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
      emits(
        isA<MapState>().having((s) => s.selectedPlaceId, 'id', 'new'),
      ),
    );

    bloc.add(const MapEvent.markerSelectionCleared());
    await expectLater(
      bloc.stream,
      emits(
        isA<MapState>().having((s) => s.selectedPlaceId, 'id', isNull),
      ),
    );
    await bloc.close();
  });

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
    // Allow started handler to finish.
    await Future<void>.delayed(Duration.zero);
    expect(repo.fetchAllCalls, 0);
    await bloc.close();
  });

  test('started with empty cache bootstraps remote fetch', () async {
    final remote = [_FakePlacesRepository.sample(id: 'remote')];
    final repo = _FakePlacesRepository(
      fetchResult: UnionState.data(remote),
    );
    final bloc = MapBloc(repo);
    bloc.add(const MapEvent.started());

    await bloc.stream.firstWhere(
      (s) => s.placesLoad.isData && s.places.length == 1,
    );
    expect(repo.fetchAllCalls, 1);
    expect(bloc.state.places.single.id, 'remote');
    await bloc.close();
  });

  test('placesRefreshRequested updates places on success', () async {
    final initial = [_FakePlacesRepository.sample()];
    final refreshed = [
      _FakePlacesRepository.sample(id: 'p2', title: 'New'),
    ];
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
        isA<MapState>()
            .having((s) => s.showPlacesRefreshHint, 'hint', isFalse),
      ),
    );
    expect(repo.hintSeen, isTrue);
    await bloc.close();
  });
}
