import 'package:flutter_test/flutter_test.dart';
import 'package:paga_aqui/core/union_state/union_state.dart';
import 'package:paga_aqui/data/models/place/place.dart';
import 'package:paga_aqui/data/models/place/places_change.dart';
import 'package:paga_aqui/data/providers/favorites/favorites_local_cache.dart';
import 'package:paga_aqui/data/providers/favorites/favorites_provider.dart';
import 'package:paga_aqui/data/repositories/favorites/favorites_repository_impl.dart';
import 'package:paga_aqui/data/repositories/places/places_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeFavoritesProvider implements FavoritesProvider {
  List<String> remote = [];
  bool failNext = false;

  @override
  Future<List<String>> fetchAll() async {
    if (failNext) {
      failNext = false;
      throw Exception('network');
    }
    return List<String>.from(remote);
  }

  @override
  Future<void> insert(String placeId) async {
    if (failNext) {
      failNext = false;
      throw Exception('network');
    }
    remote = [placeId, ...remote.where((id) => id != placeId)];
  }

  @override
  Future<void> delete(String placeId) async {
    if (failNext) {
      failNext = false;
      throw Exception('network');
    }
    remote = [for (final id in remote) if (id != placeId) id];
  }
}

class _FakePlacesRepository implements PlacesRepository {
  _FakePlacesRepository(this.cached);

  List<Place> cached;

  @override
  Stream<PlacesChange> get changes => const Stream.empty();

  @override
  Future<List<Place>> loadCached() async => List<Place>.from(cached);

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
}

Place _place(String id, {bool isHidden = false}) => Place(
      id: id,
      title: id,
      description: '',
      lat: 23,
      lng: -82,
      createdAt: DateTime.utc(2026, 1, 1),
      isHidden: isHidden,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _FakeFavoritesProvider provider;
  late FavoritesLocalCache cache;
  late FavoritesRepositoryImpl repo;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    cache = FavoritesLocalCache(prefs: prefs);
    provider = _FakeFavoritesProvider();
    repo = FavoritesRepositoryImpl(
      provider,
      cache,
      _FakePlacesRepository([
        _place('a'),
        _place('b'),
        _place('hidden', isHidden: true),
      ]),
    );
  });

  test('add writes cloud then local', () async {
    final result = await repo.add('u1', 'a');
    expect(result.isData, isTrue);
    expect(provider.remote, ['a']);
    expect(cache.read('u1'), ['a']);
  });

  test('add failure does not write local', () async {
    provider.failNext = true;
    final result = await repo.add('u1', 'a');
    expect(result.isError, isTrue);
    expect(cache.read('u1'), isEmpty);
  });

  test('remove writes cloud then local', () async {
    await cache.write('u1', ['a', 'b']);
    provider.remote = ['a', 'b'];
    final result = await repo.remove('u1', 'a');
    expect(result.isData, isTrue);
    expect(provider.remote, ['b']);
    expect(cache.read('u1'), ['b']);
  });

  test('syncFromRemote replaces local ids', () async {
    await cache.write('u1', ['stale']);
    provider.remote = ['a', 'b'];
    final result = await repo.syncFromRemote('u1');
    expect(result.isData, isTrue);
    expect(cache.read('u1'), ['a', 'b']);
  });

  test('loadCachedPlaces skips missing and hidden', () async {
    await cache.write('u1', ['a', 'hidden', 'missing']);
    final places = await repo.loadCachedPlaces('u1');
    expect(places.map((p) => p.id), ['a']);
  });
}
