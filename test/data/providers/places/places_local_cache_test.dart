import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paga_aqui/data/models/place/place.dart';
import 'package:paga_aqui/data/providers/places/places_local_cache.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;
  late Map<String, String> secureStore;
  late PlacesLocalCache cache;

  Place place(int i) => Place(
    id: 'id-$i',
    title: 'Place $i',
    description: 'Description for place $i with some extra text.',
    lat: 23.0 + (i * 0.001),
    lng: -82.0 - (i * 0.001),
    createdAt: DateTime.utc(2026, 1, 1).add(Duration(minutes: i)),
  );

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    tempDir = await Directory.systemTemp.createTemp('places_cache_test_');
    secureStore = <String, String>{};
    cache = PlacesLocalCache(
      secureStorage: const FlutterSecureStorage(),
      prefs: prefs,
      backendId: 'https://places.dev.example',
      documentsDirectory: () async => tempDir,
      secureRead: (key) async => secureStore[key],
      secureWrite: (key, value) async {
        secureStore[key] = value;
      },
    );
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('readSnapshot is missing when no file', () async {
    final snapshot = await cache.readSnapshot();
    expect(snapshot.status, PlacesCacheStatus.missing);
    expect(snapshot.places, isEmpty);
    expect(await cache.read(), isEmpty);
  });

  test('readSnapshot is valid empty after write of empty list', () async {
    await cache.write(const []);
    final snapshot = await cache.readSnapshot();
    expect(snapshot.status, PlacesCacheStatus.valid);
    expect(snapshot.places, isEmpty);
    expect(await cache.read(), isEmpty);
  });

  test('write/read round-trip preserves places', () async {
    final places = [place(1), place(2)];
    await cache.write(places);
    final loaded = await cache.read();
    expect(loaded, places);
    expect(secureStore.containsKey('places_aes_key'), isTrue);
  });

  test('write empty persists encrypted empty snapshot', () async {
    await cache.write([place(1)]);
    expect(await File('${tempDir.path}/places_cache.enc').exists(), isTrue);
    await cache.write(const []);
    expect(await File('${tempDir.path}/places_cache.enc').exists(), isTrue);
    expect(
      await File('${tempDir.path}/places_cache.enc.tmp').exists(),
      isFalse,
    );
    final snapshot = await cache.readSnapshot();
    expect(snapshot.status, PlacesCacheStatus.valid);
    expect(snapshot.places, isEmpty);
    expect(await cache.read(), isEmpty);
  });

  test('upsert appends and replaces by id', () async {
    await cache.write([place(1)]);
    await cache.upsert(place(2));
    expect(await cache.read(), [place(1), place(2)]);

    final updated = place(1).copyWith(title: 'Updated');
    await cache.upsert(updated);
    final loaded = await cache.read();
    expect(loaded, hasLength(2));
    expect(loaded.firstWhere((p) => p.id == 'id-1').title, 'Updated');
  });

  test('large list round-trip (1000 places)', () async {
    final places = List.generate(1000, place);
    await cache.write(places);
    final loaded = await cache.read();
    expect(loaded, hasLength(1000));
    expect(loaded.first, places.first);
    expect(loaded.last, places.last);
  });

  test('corrupt blob yields empty list and corrupt snapshot', () async {
    await File(
      '${tempDir.path}/places_cache.enc',
    ).writeAsBytes(List<int>.filled(32, 7));
    expect(await cache.read(), isEmpty);
    expect((await cache.readSnapshot()).status, PlacesCacheStatus.corrupt);
  });

  test('empty existing file is corrupt not missing', () async {
    await File('${tempDir.path}/places_cache.enc').writeAsBytes(const []);
    final snapshot = await cache.readSnapshot();
    expect(snapshot.status, PlacesCacheStatus.corrupt);
    expect(await cache.read(), isEmpty);
  });

  test(
    'replacement write overwrites destination without leftover temp',
    () async {
      await cache.write([place(1)]);
      await cache.write([place(2), place(3)]);

      expect(await cache.read(), [place(2), place(3)]);
      expect(
        await File('${tempDir.path}/places_cache.enc.tmp').exists(),
        isFalse,
      );
    },
  );

  test('refresh hint flag', () async {
    expect(cache.isRefreshHintSeen, isFalse);
    await cache.markRefreshHintSeen();
    expect(cache.isRefreshHintSeen, isTrue);
  });

  test('lastSyncedAt round-trip', () async {
    expect(cache.readLastSyncedAt(), isNull);
    final ts = DateTime.utc(2026, 3, 1, 12);
    await cache.writeLastSyncedAt(ts);
    expect(cache.readLastSyncedAt(), ts);
    await cache.writeLastSyncedAt(null);
    expect(cache.readLastSyncedAt(), isNull);
  });

  test('applySyncDelta upserts, deletes, and drops hidden rows', () async {
    await cache.write([place(1), place(2)]);
    await cache.writeLastSyncedAt(DateTime.utc(2026, 2, 1));

    final merged = await cache.applySyncDelta(
      upserts: [
        place(1).copyWith(title: 'Updated'),
        place(3),
      ],
      deletedIds: const ['id-2'],
    );

    expect(merged.map((p) => p.id), ['id-1', 'id-3']);
    expect(merged.first.title, 'Updated');
    expect((await cache.read()).map((p) => p.id), ['id-1', 'id-3']);
  });

  test(
    'bindBackend wipes places and cursor when backend URL changes',
    () async {
      await cache.bindBackend();
      await cache.write([place(1), place(2)]);
      await cache.writeLastSyncedAt(DateTime.utc(2026, 2, 1));

      final prefs = await SharedPreferences.getInstance();
      final other = PlacesLocalCache(
        secureStorage: const FlutterSecureStorage(),
        prefs: prefs,
        backendId: 'https://places.prod.example',
        documentsDirectory: () async => tempDir,
        secureRead: (key) async => secureStore[key],
        secureWrite: (key, value) async {
          secureStore[key] = value;
        },
      );

      await other.bindBackend();

      expect(await other.read(), isEmpty);
      expect((await other.readSnapshot()).status, PlacesCacheStatus.valid);
      expect(other.readLastSyncedAt(), isNull);
      expect(await File('${tempDir.path}/places_cache.enc').exists(), isTrue);
    },
  );

  test('bindBackend keeps cache when backend URL is unchanged', () async {
    await cache.bindBackend();
    await cache.write([place(1)]);
    await cache.writeLastSyncedAt(DateTime.utc(2026, 2, 1));

    await cache.bindBackend();

    expect(await cache.read(), [place(1)]);
    expect(cache.readLastSyncedAt(), DateTime.utc(2026, 2, 1));
  });

  test(
    'bindBackend does not wipe cache when backend id was never stored',
    () async {
      await cache.write([place(1), place(2)]);
      await cache.writeLastSyncedAt(DateTime.utc(2026, 2, 1));
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('places_cache_backend_id'), isNull);

      await cache.bindBackend();

      expect(await cache.read(), [place(1), place(2)]);
      expect(await File('${tempDir.path}/places_cache.enc').exists(), isTrue);
      expect(cache.readLastSyncedAt(), isNull);
      expect(
        prefs.getString('places_cache_backend_id'),
        'https://places.dev.example',
      );
    },
  );

  test(
    'bindBackend treats whitespace-only stored id as never stored',
    () async {
      await cache.write([place(1)]);
      await cache.writeLastSyncedAt(DateTime.utc(2026, 2, 1));
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('places_cache_backend_id', '  ');

      await cache.bindBackend();

      expect(await cache.read(), [place(1)]);
      expect(cache.readLastSyncedAt(), isNull);
      expect(
        prefs.getString('places_cache_backend_id'),
        'https://places.dev.example',
      );
    },
  );

  test('bindBackend does not wipe when backendId is empty', () async {
    await cache.write([place(1)]);
    await cache.writeLastSyncedAt(DateTime.utc(2026, 2, 1));
    final prefs = await SharedPreferences.getInstance();
    final blank = PlacesLocalCache(
      secureStorage: const FlutterSecureStorage(),
      prefs: prefs,
      backendId: '',
      documentsDirectory: () async => tempDir,
      secureRead: (key) async => secureStore[key],
      secureWrite: (key, value) async {
        secureStore[key] = value;
      },
    );

    await blank.bindBackend();

    expect(await blank.read(), [place(1)]);
    expect(blank.readLastSyncedAt(), DateTime.utc(2026, 2, 1));
    expect(prefs.getString('places_cache_backend_id'), isNull);
  });
}
