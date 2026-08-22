import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:paga_aqui/core/union_state/union_state.dart';
import 'package:paga_aqui/data/models/place/place.dart';
import 'package:paga_aqui/data/models/place/places_change.dart';
import 'package:paga_aqui/data/repositories/favorites/favorites_repository.dart';
import 'package:paga_aqui/data/repositories/places/places_repository.dart';
import 'package:paga_aqui/features/favorites/bloc/favorites_bloc.dart';

Place _place(String id, {String? title}) => Place(
      id: id,
      title: title ?? id,
      description: '',
      lat: 23,
      lng: -82,
      createdAt: DateTime.utc(2026, 1, 1),
    );

class _FakeFavoritesRepository implements FavoritesRepository {
  _FakeFavoritesRepository({
    List<String> ids = const [],
    List<Place> places = const [],
    Map<String, List<String>>? idsByUser,
    Map<String, List<Place>>? placesByUser,
  })  : ids = List<String>.from(ids),
        places = List<Place>.from(places),
        idsByUser = idsByUser == null
            ? null
            : {
                for (final e in idsByUser.entries)
                  e.key: List<String>.from(e.value),
              },
        placesByUser = placesByUser == null
            ? null
            : {
                for (final e in placesByUser.entries)
                  e.key: List<Place>.from(e.value),
              };

  /// Single-user cache (most tests). Ignored when [idsByUser] is set.
  List<String> ids;
  List<Place> places;

  /// Optional per-user isolation for multi-account cases.
  final Map<String, List<String>>? idsByUser;
  final Map<String, List<Place>>? placesByUser;

  bool failToggle = false;
  bool failSync = false;
  int syncCallCount = 0;

  /// When non-null, [syncFromRemote] waits until this completes.
  Completer<void>? blockSync;

  List<String> _idsFor(String userId) {
    final byUser = idsByUser;
    if (byUser != null) return List<String>.from(byUser[userId] ?? const []);
    return List<String>.from(ids);
  }

  List<Place> _placesFor(String userId) {
    final byUser = placesByUser;
    if (byUser != null) {
      return List<Place>.from(byUser[userId] ?? const []);
    }
    return List<Place>.from(places);
  }

  void _writeIds(String userId, List<String> next) {
    final byUser = idsByUser;
    if (byUser != null) {
      byUser[userId] = List<String>.from(next);
      return;
    }
    ids = List<String>.from(next);
  }

  @override
  List<String> loadCachedIds(String userId) => _idsFor(userId);

  @override
  Future<List<Place>> loadCachedPlaces(String userId) async =>
      _placesFor(userId);

  @override
  Future<UnionState<List<String>>> syncFromRemote(String userId) async {
    syncCallCount++;
    final gate = blockSync;
    if (gate != null) await gate.future;
    if (failSync) {
      return const UnionState.error(code: 'networkFailed', message: 'x');
    }
    final next = _idsFor(userId);
    _writeIds(userId, next);
    return next.isEmpty ? const UnionState.empty() : UnionState.data(next);
  }

  @override
  Future<UnionState<List<String>>> add(String userId, String placeId) async {
    if (failToggle) {
      return const UnionState.error(code: 'networkFailed', message: 'x');
    }
    final next = [placeId, ..._idsFor(userId).where((id) => id != placeId)];
    _writeIds(userId, next);
    places = [
      _place(placeId),
      ...places.where((p) => p.id != placeId),
    ];
    return UnionState.data(next);
  }

  @override
  Future<UnionState<List<String>>> remove(String userId, String placeId) async {
    if (failToggle) {
      return const UnionState.error(code: 'networkFailed', message: 'x');
    }
    final next = [for (final id in _idsFor(userId)) if (id != placeId) id];
    _writeIds(userId, next);
    places = [for (final p in places) if (p.id != placeId) p];
    return next.isEmpty ? const UnionState.empty() : UnionState.data(next);
  }
}

class _FakePlacesRepository implements PlacesRepository {
  final _changes = StreamController<PlacesChange>.broadcast();

  void emitChange(PlacesChange change) => _changes.add(change);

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
  Future<UnionState<List<Place>>> fetchAll() async =>
      const UnionState.empty();

  @override
  Future<UnionState<Place>> insert({
    required String title,
    required String description,
    required double lat,
    required double lng,
    List<PlaceType> types = const [],
  }) async =>
      const UnionState.error(code: 'unused', message: '');

  @override
  Future<UnionState<Place>> update({
    required String id,
    required String title,
    required String description,
    required double lat,
    required double lng,
    List<PlaceType> types = const [],
  }) async =>
      const UnionState.error(code: 'unused', message: '');

  @override
  Future<UnionState<Place>> hide(String id) async =>
      const UnionState.error(code: 'unused', message: '');

  @override
  Future<UnionState<Place>> report(String placeId) async =>
      const UnionState.error(code: 'unused', message: '');

  @override
  Future<void> hideOwnedInCache(String userId) async {}

  void dispose() => _changes.close();
}

Future<void> _waitAuthSyncSettled(FavoritesBloc bloc) async {
  var sawLoading = false;
  await bloc.stream.firstWhere((s) {
    if (s.userId != null && s.load.isLoading) sawLoading = true;
    return sawLoading && s.userId != null && !s.load.isLoading;
  });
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
      places: [_place('a', title: 'A')],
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

  test('authChanged with null clears state and in-flight sync must not resurrect',
      () async {
    final gate = Completer<void>();
    final favRepo = _FakeFavoritesRepository(ids: ['a'], places: [_place('a')])
      ..blockSync = gate;
    final bloc = FavoritesBloc(
      repository: favRepo,
      placesRepository: placesRepo,
    );

    bloc.add(const FavoritesEvent.authChanged(userId: 'u1'));
    await bloc.stream.firstWhere((s) => s.load.isLoading);

    bloc.add(const FavoritesEvent.authChanged());
    await bloc.stream.firstWhere((s) => s.userId == null);

    favRepo.ids = ['resurrected'];
    gate.complete();
    await Future<void>.delayed(Duration.zero);

    expect(bloc.state.userId, isNull);
    expect(bloc.state.favoritePlaceIds, isEmpty);
    expect(bloc.state.refresh.isInitial, isTrue);

    await bloc.close();
  });

  test('authChanged switches user without leaking prior favorites', () async {
    final favRepo = _FakeFavoritesRepository(
      idsByUser: {
        'u1': ['a'],
        'u2': ['b'],
      },
      placesByUser: {
        'u1': [_place('a')],
        'u2': [_place('b')],
      },
    );
    final bloc = FavoritesBloc(
      repository: favRepo,
      placesRepository: placesRepo,
    );

    bloc.add(const FavoritesEvent.authChanged(userId: 'u1'));
    await _waitAuthSyncSettled(bloc);
    expect(bloc.state.favoritePlaceIds, ['a']);

    bloc.add(const FavoritesEvent.authChanged(userId: 'u2'));
    await bloc.stream.firstWhere(
      (s) => s.userId == 'u2' && s.favoritePlaceIds.contains('b'),
    );
    expect(bloc.state.favoritePlaceIds, isNot(contains('a')));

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

  test('auth sync failure keeps local favorites and does not mark refresh error',
      () async {
    final place = _place('a', title: 'A');
    final favRepo = _FakeFavoritesRepository(ids: ['a'], places: [place])
      ..failSync = true;
    final bloc = FavoritesBloc(
      repository: favRepo,
      placesRepository: placesRepo,
    );

    bloc.add(const FavoritesEvent.authChanged(userId: 'u1'));
    await _waitAuthSyncSettled(bloc);

    expect(bloc.state.favoritePlaceIds, ['a']);
    expect(bloc.state.places, [place]);
    expect(bloc.state.load.isData, isTrue);
    // Manual-refresh snacks must not fire from auth sync failure.
    expect(bloc.state.refresh.isInitial, isTrue);
    expect(bloc.state.refresh.isError, isFalse);

    await bloc.close();
  });

  test('refreshRequested updates ids and refresh state on success', () async {
    final place = _place('b', title: 'B');
    final favRepo = _FakeFavoritesRepository(ids: ['a']);
    final bloc = FavoritesBloc(
      repository: favRepo,
      placesRepository: placesRepo,
    );

    bloc.add(const FavoritesEvent.authChanged(userId: 'u1'));
    await _waitAuthSyncSettled(bloc);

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

  test('refreshRequested empty remote clears list and sets refresh empty',
      () async {
    final favRepo = _FakeFavoritesRepository(
      ids: ['a'],
      places: [_place('a')],
    );
    final bloc = FavoritesBloc(
      repository: favRepo,
      placesRepository: placesRepo,
    );

    bloc.add(const FavoritesEvent.authChanged(userId: 'u1'));
    await _waitAuthSyncSettled(bloc);

    favRepo.ids = [];
    favRepo.places = [];
    bloc.add(const FavoritesEvent.refreshRequested());
    await expectLater(
      bloc.stream,
      emitsThrough(
        isA<FavoritesState>()
            .having((s) => s.favoritePlaceIds, 'ids', isEmpty)
            .having((s) => s.places, 'places', isEmpty)
            .having((s) => s.refresh.isEmpty, 'refresh empty', isTrue)
            .having((s) => s.refresh.isError, 'not error', isFalse)
            .having((s) => s.load.isEmpty, 'load empty', isTrue),
      ),
    );

    await bloc.close();
  });

  test('refreshRequested keeps prior favorites on failure', () async {
    final place = _place('a', title: 'A');
    final favRepo = _FakeFavoritesRepository(ids: ['a'], places: [place]);
    final bloc = FavoritesBloc(
      repository: favRepo,
      placesRepository: placesRepo,
    );

    bloc.add(const FavoritesEvent.authChanged(userId: 'u1'));
    await _waitAuthSyncSettled(bloc);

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

  test('refreshRequested while signed out is a no-op', () async {
    final favRepo = _FakeFavoritesRepository();
    final bloc = FavoritesBloc(
      repository: favRepo,
      placesRepository: placesRepo,
    );

    final before = favRepo.syncCallCount;
    bloc.add(const FavoritesEvent.refreshRequested());
    await Future<void>.delayed(Duration.zero);

    expect(favRepo.syncCallCount, before);
    expect(bloc.state.refresh.isInitial, isTrue);
    expect(bloc.state.userId, isNull);

    await bloc.close();
  });

  test('refreshRequested ignored while auth load is in flight', () async {
    final gate = Completer<void>();
    final favRepo = _FakeFavoritesRepository(ids: ['a'], places: [_place('a')])
      ..blockSync = gate;
    final bloc = FavoritesBloc(
      repository: favRepo,
      placesRepository: placesRepo,
    );

    bloc.add(const FavoritesEvent.authChanged(userId: 'u1'));
    await bloc.stream.firstWhere((s) => s.load.isLoading);
    expect(favRepo.syncCallCount, 1);

    bloc.add(const FavoritesEvent.refreshRequested());
    await Future<void>.delayed(Duration.zero);

    // Must not start a second sync while load is busy.
    expect(favRepo.syncCallCount, 1);
    expect(bloc.state.refresh.isLoading, isFalse);

    gate.complete();
    await Future<void>.delayed(Duration.zero);
    expect(bloc.state.load.isLoading, isFalse);
    expect(bloc.state.refresh.isInitial, isTrue);

    await bloc.close();
  });

  test('second refreshRequested ignored while refresh is loading', () async {
    final gate = Completer<void>();
    final favRepo = _FakeFavoritesRepository(ids: ['a'], places: [_place('a')]);
    final bloc = FavoritesBloc(
      repository: favRepo,
      placesRepository: placesRepo,
    );

    bloc.add(const FavoritesEvent.authChanged(userId: 'u1'));
    await _waitAuthSyncSettled(bloc);
    final afterAuth = favRepo.syncCallCount;

    favRepo.blockSync = gate;
    bloc.add(const FavoritesEvent.refreshRequested());
    await bloc.stream.firstWhere((s) => s.refresh.isLoading);
    expect(favRepo.syncCallCount, afterAuth + 1);

    bloc.add(const FavoritesEvent.refreshRequested());
    await Future<void>.delayed(Duration.zero);
    expect(favRepo.syncCallCount, afterAuth + 1);

    gate.complete();
    await bloc.stream.firstWhere((s) => s.refresh.isData);

    await bloc.close();
  });

  test('sign-out mid refresh must not resurrect favorites', () async {
    final gate = Completer<void>();
    final favRepo = _FakeFavoritesRepository(ids: ['a'], places: [_place('a')]);
    final bloc = FavoritesBloc(
      repository: favRepo,
      placesRepository: placesRepo,
    );

    bloc.add(const FavoritesEvent.authChanged(userId: 'u1'));
    await _waitAuthSyncSettled(bloc);

    favRepo.blockSync = gate;
    bloc.add(const FavoritesEvent.refreshRequested());
    await bloc.stream.firstWhere((s) => s.refresh.isLoading);

    bloc.add(const FavoritesEvent.authChanged());
    await bloc.stream.firstWhere((s) => s.userId == null);

    favRepo.ids = ['b'];
    favRepo.places = [_place('b')];
    gate.complete();
    await Future<void>.delayed(Duration.zero);

    expect(bloc.state.userId, isNull);
    expect(bloc.state.favoritePlaceIds, isEmpty);
    expect(bloc.state.places, isEmpty);

    await bloc.close();
  });

  test('placesCacheChanged reloads places without wiping favorite ids', () async {
    final favRepo = _FakeFavoritesRepository(
      ids: ['a'],
      places: [_place('a', title: 'Old')],
    );
    final bloc = FavoritesBloc(
      repository: favRepo,
      placesRepository: placesRepo,
    );

    bloc.add(const FavoritesEvent.authChanged(userId: 'u1'));
    await _waitAuthSyncSettled(bloc);

    favRepo.places = [_place('a', title: 'New')];
    placesRepo.emitChange(
      PlacesChange.upserted(place: _place('a', title: 'New')),
    );
    await expectLater(
      bloc.stream,
      emitsThrough(
        isA<FavoritesState>()
            .having((s) => s.favoritePlaceIds, 'ids', ['a'])
            .having((s) => s.places.single.title, 'title', 'New'),
      ),
    );

    await bloc.close();
  });
}
