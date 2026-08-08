import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:paga_aqui/core/union_state/union_state.dart';
import 'package:paga_aqui/data/models/place/place.dart';
import 'package:paga_aqui/data/models/place/places_change.dart';
import 'package:paga_aqui/data/repositories/favorites/favorites_repository.dart';
import 'package:paga_aqui/data/repositories/places/places_repository.dart';
import 'package:paga_aqui/features/favorites/bloc/favorites_bloc.dart';

class _FakeFavoritesRepository implements FavoritesRepository {
  _FakeFavoritesRepository({
    List<String> ids = const [],
    List<Place> places = const [],
  })  : ids = List<String>.from(ids),
        places = List<Place>.from(places);

  List<String> ids;
  List<Place> places;
  bool failToggle = false;
  bool failSync = false;

  @override
  List<String> loadCachedIds(String userId) => List<String>.from(ids);

  @override
  Future<List<Place>> loadCachedPlaces(String userId) async =>
      List<Place>.from(places);

  @override
  Future<UnionState<List<String>>> syncFromRemote(String userId) async {
    if (failSync) {
      return const UnionState.error(code: 'networkFailed', message: 'x');
    }
    return ids.isEmpty ? const UnionState.empty() : UnionState.data(ids);
  }

  @override
  Future<UnionState<List<String>>> add(String userId, String placeId) async {
    if (failToggle) {
      return const UnionState.error(code: 'networkFailed', message: 'x');
    }
    ids = [placeId, ...ids.where((id) => id != placeId)];
    places = [
      Place(
        id: placeId,
        title: placeId,
        description: '',
        lat: 23,
        lng: -82,
        createdAt: DateTime.utc(2026, 1, 1),
      ),
      ...places.where((p) => p.id != placeId),
    ];
    return UnionState.data(ids);
  }

  @override
  Future<UnionState<List<String>>> remove(String userId, String placeId) async {
    if (failToggle) {
      return const UnionState.error(code: 'networkFailed', message: 'x');
    }
    ids = [for (final id in ids) if (id != placeId) id];
    places = [for (final p in places) if (p.id != placeId) p];
    return ids.isEmpty ? const UnionState.empty() : UnionState.data(ids);
  }
}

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
  Future<UnionState<List<Place>>> fetchAll() async =>
      const UnionState.empty();

  @override
  Future<UnionState<Place>> insert({
    required String title,
    required String description,
    required double lat,
    required double lng,
  }) async =>
      const UnionState.error(code: 'unused', message: '');

  @override
  Future<UnionState<Place>> update({
    required String id,
    required String title,
    required String description,
    required double lat,
    required double lng,
  }) async =>
      const UnionState.error(code: 'unused', message: '');

  @override
  Future<UnionState<Place>> hide(String id) async =>
      const UnionState.error(code: 'unused', message: '');

  void dispose() => _changes.close();
}

void main() {
  late _FakePlacesRepository placesRepo;

  setUp(() {
    placesRepo = _FakePlacesRepository();
  });

  tearDown(() {
    placesRepo.dispose();
  });

  test('authChanged loads local then syncs', () async {
    final favRepo = _FakeFavoritesRepository(
      ids: ['a'],
      places: [
        Place(
          id: 'a',
          title: 'A',
          description: '',
          lat: 23,
          lng: -82,
          createdAt: DateTime.utc(2026, 1, 1),
        ),
      ],
    );
    final bloc = FavoritesBloc(
      repository: favRepo,
      placesRepository: placesRepo,
    );

    bloc.add(const FavoritesEvent.authChanged(userId: 'u1'));
    await expectLater(
      bloc.stream,
      emitsThrough(
        isA<FavoritesState>()
            .having((s) => s.userId, 'userId', 'u1')
            .having((s) => s.favoritePlaceIds, 'ids', ['a'])
            .having((s) => s.places, 'places', hasLength(1)),
      ),
    );

    await bloc.close();
  });

  test('authChanged with null clears state', () async {
    final favRepo = _FakeFavoritesRepository(ids: ['a']);
    final bloc = FavoritesBloc(
      repository: favRepo,
      placesRepository: placesRepo,
    );

    bloc.add(const FavoritesEvent.authChanged(userId: 'u1'));
    await bloc.stream.firstWhere(
      (s) => s.userId == 'u1' && s.favoritePlaceIds.contains('a'),
    );

    bloc.add(const FavoritesEvent.authChanged());
    await bloc.stream.firstWhere((s) => s.userId == null);

    // Allow any in-flight sync to finish; it must not resurrect favorites.
    await Future<void>.delayed(Duration.zero);
    expect(bloc.state.userId, isNull);
    expect(bloc.state.favoritePlaceIds, isEmpty);

    await bloc.close();
  });

  test('toggleRequested adds then removes', () async {
    final favRepo = _FakeFavoritesRepository();
    final bloc = FavoritesBloc(
      repository: favRepo,
      placesRepository: placesRepo,
    );

    bloc.add(const FavoritesEvent.authChanged(userId: 'u1'));
    await bloc.stream.firstWhere((s) => s.userId == 'u1');

    bloc.add(const FavoritesEvent.toggleRequested(placeId: 'a'));
    await expectLater(
      bloc.stream,
      emitsThrough(
        isA<FavoritesState>()
            .having((s) => s.isFavorite('a'), 'fav', isTrue)
            .having((s) => s.toggle.isData, 'toggle data', isTrue)
            .having((s) => s.toggleAdded, 'added', isTrue),
      ),
    );

    bloc.add(const FavoritesEvent.toggleHandled());
    await bloc.stream.firstWhere((s) => s.toggle.isInitial);

    bloc.add(const FavoritesEvent.toggleRequested(placeId: 'a'));
    await expectLater(
      bloc.stream,
      emitsThrough(
        isA<FavoritesState>()
            .having((s) => s.isFavorite('a'), 'fav', isFalse)
            .having((s) => s.toggleAdded, 'added', isFalse),
      ),
    );

    await bloc.close();
  });

  test('toggleRequested keeps local ids on cloud failure', () async {
    final favRepo = _FakeFavoritesRepository(ids: ['a'])..failToggle = true;
    final bloc = FavoritesBloc(
      repository: favRepo,
      placesRepository: placesRepo,
    );

    bloc.add(const FavoritesEvent.authChanged(userId: 'u1'));
    await bloc.stream.firstWhere((s) => s.userId == 'u1');

    bloc.add(const FavoritesEvent.toggleRequested(placeId: 'a'));
    await expectLater(
      bloc.stream,
      emitsThrough(
        isA<FavoritesState>()
            .having((s) => s.toggle.isError, 'error', isTrue)
            .having((s) => s.favoritePlaceIds, 'ids', ['a']),
      ),
    );

    await bloc.close();
  });

  test('refreshRequested updates ids and refresh state on success', () async {
    final place = Place(
      id: 'b',
      title: 'B',
      description: '',
      lat: 23,
      lng: -82,
      createdAt: DateTime.utc(2026, 1, 1),
    );
    final favRepo = _FakeFavoritesRepository(ids: ['a']);
    final bloc = FavoritesBloc(
      repository: favRepo,
      placesRepository: placesRepo,
    );

    bloc.add(const FavoritesEvent.authChanged(userId: 'u1'));
    // Wait until auth hydrate + auto-sync have both settled.
    var sawAuthSyncLoading = false;
    await bloc.stream.firstWhere((s) {
      if (s.userId == 'u1' && s.load.isLoading) sawAuthSyncLoading = true;
      return sawAuthSyncLoading && s.userId == 'u1' && !s.load.isLoading;
    });

    favRepo.ids = ['b'];
    favRepo.places = [place];
    bloc.add(const FavoritesEvent.refreshRequested());
    await expectLater(
      bloc.stream,
      emitsThrough(
        isA<FavoritesState>()
            .having((s) => s.favoritePlaceIds, 'ids', ['b'])
            .having((s) => s.places, 'places', [place])
            .having((s) => s.refresh.isData, 'refresh data', isTrue),
      ),
    );

    await bloc.close();
  });

  test('refreshRequested keeps prior favorites on failure', () async {
    final place = Place(
      id: 'a',
      title: 'A',
      description: '',
      lat: 23,
      lng: -82,
      createdAt: DateTime.utc(2026, 1, 1),
    );
    final favRepo = _FakeFavoritesRepository(ids: ['a'], places: [place]);
    final bloc = FavoritesBloc(
      repository: favRepo,
      placesRepository: placesRepo,
    );

    bloc.add(const FavoritesEvent.authChanged(userId: 'u1'));
    var sawAuthSyncLoading = false;
    await bloc.stream.firstWhere((s) {
      if (s.userId == 'u1' && s.load.isLoading) sawAuthSyncLoading = true;
      return sawAuthSyncLoading && s.userId == 'u1' && !s.load.isLoading;
    });

    favRepo.failSync = true;
    bloc.add(const FavoritesEvent.refreshRequested());
    await expectLater(
      bloc.stream,
      emitsThrough(
        isA<FavoritesState>()
            .having((s) => s.refresh.isError, 'refresh error', isTrue)
            .having((s) => s.favoritePlaceIds, 'ids', ['a'])
            .having((s) => s.places, 'places', [place]),
      ),
    );

    await bloc.close();
  });
}
