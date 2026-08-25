import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paga_aqui/data/models/place/place.dart';
import 'package:paga_aqui/data/models/place/places_change.dart';
import 'package:paga_aqui/data/models/place/places_sync_result.dart';
import 'package:paga_aqui/data/providers/places/places_local_cache.dart';
import 'package:paga_aqui/data/providers/places/places_provider.dart';
import 'package:paga_aqui/data/repositories/places/places_repository_impl.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeProvider implements PlacesProvider {
  final Map<String, Map<String, dynamic>> rows = {};
  Exception? reportError;
  Exception? syncError;
  final Set<String> reportedBy = {};
  DateTime? lastSyncSince;
  PlacesSyncResult Function(DateTime? since)? syncHandler;

  Place _placeFromRow(Map<String, dynamic> row) => Place.fromJson(row);

  @override
  Future<PlacesSyncResult> syncSince(DateTime? since) async {
    lastSyncSince = since;
    if (syncError != null) throw syncError!;
    if (syncHandler != null) return syncHandler!(since);

    if (since == null) {
      final upserts = rows.values
          .where((r) => r['is_hidden'] != true)
          .map(_placeFromRow)
          .toList(growable: false);
      return PlacesSyncResult(
        upserts: upserts,
        deletedIds: const [],
        serverTime: DateTime.utc(2026, 3, 1),
      );
    }

    return PlacesSyncResult(
      upserts: const [],
      deletedIds: const [],
      serverTime: DateTime.utc(2026, 3, 2),
    );
  }

  @override
  Future<List<Map<String, dynamic>>> fetchAll() async =>
      rows.values.where((r) => r['is_hidden'] != true).toList(growable: false);

  @override
  Future<Map<String, dynamic>> insert({
    required String title,
    required String description,
    required double lat,
    required double lng,
    List<PlaceType> types = const [],
  }) async {
    final row = {
      'id': 'p1',
      'title': title,
      'description': description,
      'lat': lat,
      'lng': lng,
      'created_at': DateTime.utc(2026, 1, 1).toIso8601String(),
      'created_by': 'u1',
      'is_hidden': false,
      'report_count': 0,
      'types': placeTypesToJson(types),
    };
    rows['p1'] = row;
    return row;
  }

  @override
  Future<Map<String, dynamic>> update({
    required String id,
    required String title,
    required String description,
    required double lat,
    required double lng,
    List<PlaceType> types = const [],
  }) async {
    final row = Map<String, dynamic>.from(rows[id]!);
    row['title'] = title;
    row['description'] = description;
    row['lat'] = lat;
    row['lng'] = lng;
    row['types'] = placeTypesToJson(types);
    // Simulate creator-update reset trigger.
    row['report_count'] = 0;
    row['report_threshold_at'] = null;
    rows[id] = row;
    return row;
  }

  @override
  Future<Map<String, dynamic>> hide(String id) async {
    final row = Map<String, dynamic>.from(rows[id]!);
    row['is_hidden'] = true;
    rows[id] = row;
    return row;
  }

  @override
  Future<Map<String, dynamic>> report(String placeId) async {
    if (reportError != null) throw reportError!;
    if (reportedBy.contains(placeId)) {
      throw Exception('duplicate key value violates unique constraint');
    }
    reportedBy.add(placeId);
    final row = Map<String, dynamic>.from(rows[placeId]!);
    final count = (row['report_count'] as int? ?? 0) + 1;
    row['report_count'] = count;
    if (count > 10) {
      row['report_threshold_at'] ??= DateTime.utc(2026, 2, 1).toIso8601String();
    }
    rows[placeId] = row;
    return row;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _FakeProvider provider;
  late PlacesLocalCache cache;
  late PlacesRepositoryImpl repo;
  late Directory tempDir;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final secure = <String, String>{};
    tempDir = await Directory.systemTemp.createTemp('places_repo_test_');
    cache = PlacesLocalCache(
      secureStorage: const FlutterSecureStorage(),
      prefs: prefs,
      backendId: 'https://places.dev.example',
      documentsDirectory: () async => tempDir,
      secureRead: (key) async => secure[key],
      secureWrite: (key, value) async {
        secure[key] = value;
      },
    );
    provider = _FakeProvider();
    repo = PlacesRepositoryImpl(provider, cache);
    await cache.bindBackend();
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('insert persists types on remote row and cache', () async {
    final result = await repo.insert(
      title: 'A',
      description: 'd',
      lat: 1,
      lng: 2,
      types: const [PlaceType.cafe, PlaceType.fastFood],
    );

    expect(result.isData, isTrue);
    expect(result.data.types, [PlaceType.cafe, PlaceType.fastFood]);
    expect(provider.rows['p1']!['types'], ['cafe', 'fast_food']);
    final cached = await cache.read();
    expect(cached.single.types, [PlaceType.cafe, PlaceType.fastFood]);
  });

  test(
    'hide updates remote, upserts cache, emits removed (no delete)',
    () async {
      await repo.insert(title: 'A', description: 'd', lat: 1, lng: 2);

      final changes = repo.changes.take(1).toList();
      final result = await repo.hide('p1');
      final emitted = await changes;

      expect(result.isData, isTrue);
      expect(result.data.isHidden, isTrue);
      expect(provider.rows['p1']!['is_hidden'], isTrue);
      expect(provider.rows.containsKey('p1'), isTrue);

      final cached = await cache.read();
      expect(cached.single.isHidden, isTrue);

      expect(emitted, hasLength(1));
      expect(
        emitted.single,
        isA<PlacesChangeRemoved>().having((c) => c.placeId, 'id', 'p1'),
      );
    },
  );

  test('update emits upserted', () async {
    await repo.insert(title: 'A', description: 'd', lat: 1, lng: 2);
    final changes = repo.changes.take(1).toList();
    final result = await repo.update(
      id: 'p1',
      title: 'B',
      description: 'e',
      lat: 1,
      lng: 2,
    );
    final emitted = await changes;

    expect(result.data.title, 'B');
    expect(
      emitted.single,
      isA<PlacesChangeUpserted>().having((c) => c.place.title, 'title', 'B'),
    );
  });

  test('report upserts cache and emits upserted with raised count', () async {
    await repo.insert(title: 'A', description: 'd', lat: 1, lng: 2);

    final changes = repo.changes.take(1).toList();
    final result = await repo.report('p1');
    final emitted = await changes;

    expect(result.isData, isTrue);
    expect(result.data.reportCount, 1);
    expect(provider.rows['p1']!['report_count'], 1);

    final cached = await cache.read();
    expect(cached.single.reportCount, 1);
    expect(
      emitted.single,
      isA<PlacesChangeUpserted>().having(
        (c) => c.place.reportCount,
        'reportCount',
        1,
      ),
    );
  });

  test('report failure leaves cache unchanged', () async {
    await repo.insert(title: 'A', description: 'd', lat: 1, lng: 2);
    provider.reportError = Exception('offline');

    final before = await cache.read();
    final result = await repo.report('p1');

    expect(result.isError, isTrue);
    final after = await cache.read();
    expect(after.single.reportCount, before.single.reportCount);
  });

  test(
    'duplicate report maps to already_reported without raising count twice',
    () async {
      await repo.insert(title: 'A', description: 'd', lat: 1, lng: 2);
      final first = await repo.report('p1');
      expect(first.isData, isTrue);
      expect(first.data.reportCount, 1);

      final second = await repo.report('p1');
      expect(second.isError, isTrue);
      expect(second.errorCode, 'already_reported');
      expect(provider.rows['p1']!['report_count'], 1);
    },
  );

  test('update after reports resets report_count in returned place', () async {
    await repo.insert(title: 'A', description: 'd', lat: 1, lng: 2);
    provider.rows['p1']!['report_count'] = 11;
    provider.rows['p1']!['report_threshold_at'] = DateTime.utc(
      2026,
      2,
      1,
    ).toIso8601String();

    final result = await repo.update(
      id: 'p1',
      title: 'B',
      description: 'e',
      lat: 1,
      lng: 2,
    );

    expect(result.data.reportCount, 0);
    expect(result.data.reportThresholdAt, isNull);
    expect(result.data.needsCreatorAttention, isFalse);
  });

  test('bootstrap sync replaces cache, sets cursor, emits replaced', () async {
    provider.rows['p1'] = {
      'id': 'p1',
      'title': 'Remote',
      'description': 'd',
      'lat': 1.0,
      'lng': 2.0,
      'created_at': DateTime.utc(2026, 1, 1).toIso8601String(),
      'created_by': 'u1',
      'is_hidden': false,
      'report_count': 0,
    };

    final changes = repo.changes.take(1).toList();
    final result = await repo.sync();
    final emitted = await changes;

    expect(result.isData, isTrue);
    expect(result.data.single.title, 'Remote');
    expect(provider.lastSyncSince, isNull);
    expect(cache.readLastSyncedAt(), DateTime.utc(2026, 3, 1));
    expect(
      emitted.single,
      isA<PlacesChangeReplaced>().having((c) => c.places.single.id, 'id', 'p1'),
    );
  });

  test(
    'incremental sync merges upserts and deletions without full replace',
    () async {
      await cache.write([
        Place(
          id: 'p1',
          title: 'Old',
          description: 'd',
          lat: 1,
          lng: 2,
          createdAt: DateTime.utc(2026, 1, 1),
        ),
        Place(
          id: 'p2',
          title: 'Keep',
          description: 'd',
          lat: 1,
          lng: 2,
          createdAt: DateTime.utc(2026, 1, 2),
        ),
      ]);
      await cache.writeLastSyncedAt(DateTime.utc(2026, 2, 1));

      provider.syncHandler = (_) => PlacesSyncResult(
        upserts: [
          Place(
            id: 'p1',
            title: 'New',
            description: 'd',
            lat: 1,
            lng: 2,
            createdAt: DateTime.utc(2026, 1, 1),
          ),
        ],
        deletedIds: const ['p2'],
        serverTime: DateTime.utc(2026, 3, 2),
      );

      final changes = repo.changes.take(2).toList();
      final result = await repo.sync();
      final emitted = await changes;

      expect(result.isData, isTrue);
      expect(result.data.map((p) => p.id), ['p1']);
      expect(result.data.single.title, 'New');
      expect(cache.readLastSyncedAt(), DateTime.utc(2026, 3, 2));
      expect(emitted.whereType<PlacesChangeRemoved>(), hasLength(1));
      expect(emitted.whereType<PlacesChangeUpserted>(), hasLength(1));
      expect(emitted.whereType<PlacesChangeReplaced>(), isEmpty);
    },
  );

  test('sync failure leaves cache and cursor untouched', () async {
    await cache.write([
      Place(
        id: 'p1',
        title: 'Cached',
        description: 'd',
        lat: 1,
        lng: 2,
        createdAt: DateTime.utc(2026, 1, 1),
      ),
    ]);
    await cache.writeLastSyncedAt(DateTime.utc(2026, 2, 1));
    provider.syncError = Exception('offline');

    final result = await repo.sync();

    expect(result.isError, isTrue);
    expect((await cache.read()).single.title, 'Cached');
    expect(cache.readLastSyncedAt(), DateTime.utc(2026, 2, 1));
  });

  test(
    'empty incremental from a new backend drops stale cache instead of keeping it',
    () async {
      final prefs = await SharedPreferences.getInstance();
      final prodCache = PlacesLocalCache(
        secureStorage: const FlutterSecureStorage(),
        prefs: prefs,
        backendId: 'https://places.prod.example',
        documentsDirectory: () async => tempDir,
        secureRead: (key) async => null,
        secureWrite: (key, value) async {},
      );

      await cache.write([
        Place(
          id: 'stale',
          title: 'From old backend',
          description: 'd',
          lat: 1,
          lng: 2,
          createdAt: DateTime.utc(2026, 1, 1),
        ),
      ]);
      await cache.writeLastSyncedAt(DateTime.utc(2026, 2, 1));

      provider.rows.clear();
      final prodRepo = PlacesRepositoryImpl(provider, prodCache);
      final changes = prodRepo.changes.take(1).toList();
      final result = await prodRepo.sync();
      final emitted = await changes;

      expect(result.isEmpty, isTrue);
      expect(await prodCache.read(), isEmpty);
      expect(provider.lastSyncSince, isNull);
      expect(
        emitted.single,
        isA<PlacesChangeReplaced>().having((c) => c.places, 'places', isEmpty),
      );
    },
  );

  test(
    'empty incremental delta on the same backend must not wipe a valid cache',
    () async {
      await cache.write([
        Place(
          id: 'p1',
          title: 'Still on server',
          description: 'd',
          lat: 1,
          lng: 2,
          createdAt: DateTime.utc(2026, 1, 1),
        ),
      ]);
      await cache.writeLastSyncedAt(DateTime.utc(2026, 2, 1));

      final result = await repo.sync();

      expect(result.isData, isTrue);
      expect(result.data.single.id, 'p1');
      expect(provider.lastSyncSince, DateTime.utc(2026, 2, 1));
      expect((await cache.read()).single.title, 'Still on server');
    },
  );

  test(
    'missing cache with live cursor heals via full snapshot and emits replaced',
    () async {
      await cache.writeLastSyncedAt(DateTime.utc(2026, 2, 1));
      provider.rows['p1'] = {
        'id': 'p1',
        'title': 'Recovered',
        'description': 'd',
        'lat': 1.0,
        'lng': 2.0,
        'created_at': DateTime.utc(2026, 1, 1).toIso8601String(),
        'created_by': 'u1',
        'is_hidden': false,
        'report_count': 0,
      };

      expect((await cache.readSnapshot()).status, PlacesCacheStatus.missing);

      final changes = repo.changes.take(1).toList();
      final result = await repo.sync();
      final emitted = await changes;

      expect(result.isData, isTrue);
      expect(result.data.single.title, 'Recovered');
      expect(provider.lastSyncSince, isNull);
      expect(cache.readLastSyncedAt(), DateTime.utc(2026, 3, 1));
      expect((await cache.readSnapshot()).status, PlacesCacheStatus.valid);
      expect(
        emitted.single,
        isA<PlacesChangeReplaced>().having(
          (c) => c.places.single.id,
          'id',
          'p1',
        ),
      );
    },
  );

  test('corrupt cache with live cursor heals via full snapshot', () async {
    await File(
      '${tempDir.path}/places_cache.enc',
    ).writeAsBytes(List<int>.filled(32, 7));
    await cache.writeLastSyncedAt(DateTime.utc(2026, 2, 1));
    provider.rows['p1'] = {
      'id': 'p1',
      'title': 'Healed',
      'description': 'd',
      'lat': 1.0,
      'lng': 2.0,
      'created_at': DateTime.utc(2026, 1, 1).toIso8601String(),
      'created_by': 'u1',
      'is_hidden': false,
      'report_count': 0,
    };

    expect((await cache.readSnapshot()).status, PlacesCacheStatus.corrupt);

    final changes = repo.changes.take(1).toList();
    final result = await repo.sync();
    final emitted = await changes;

    expect(result.isData, isTrue);
    expect(result.data.single.title, 'Healed');
    expect(provider.lastSyncSince, isNull);
    expect((await cache.read()).single.title, 'Healed');
    expect(
      emitted.single,
      isA<PlacesChangeReplaced>().having((c) => c.places.single.id, 'id', 'p1'),
    );
  });

  test(
    'failed recovery leaves persisted cursor and broken cache intact',
    () async {
      await File(
        '${tempDir.path}/places_cache.enc',
      ).writeAsBytes(List<int>.filled(32, 7));
      await cache.writeLastSyncedAt(DateTime.utc(2026, 2, 1));
      provider.syncError = Exception('offline');

      final result = await repo.sync();

      expect(result.isError, isTrue);
      expect(provider.lastSyncSince, isNull);
      expect(cache.readLastSyncedAt(), DateTime.utc(2026, 2, 1));
      expect((await cache.readSnapshot()).status, PlacesCacheStatus.corrupt);
    },
  );

  test('valid empty snapshot with live cursor stays incremental', () async {
    await cache.write(const []);
    await cache.writeLastSyncedAt(DateTime.utc(2026, 2, 1));

    final result = await repo.sync();

    expect(result.isEmpty, isTrue);
    expect(provider.lastSyncSince, DateTime.utc(2026, 2, 1));
    expect((await cache.readSnapshot()).status, PlacesCacheStatus.valid);
    expect(await cache.read(), isEmpty);
    expect(cache.readLastSyncedAt(), DateTime.utc(2026, 3, 2));
  });

  test(
    'legacy missing file with live cursor full-syncs once then stays incremental',
    () async {
      await cache.writeLastSyncedAt(DateTime.utc(2026, 2, 1));
      expect((await cache.readSnapshot()).status, PlacesCacheStatus.missing);

      final first = await repo.sync();

      expect(first.isEmpty, isTrue);
      expect(provider.lastSyncSince, isNull);
      expect((await cache.readSnapshot()).status, PlacesCacheStatus.valid);
      expect(await cache.read(), isEmpty);
      expect(cache.readLastSyncedAt(), DateTime.utc(2026, 3, 1));

      final second = await repo.sync();

      expect(second.isEmpty, isTrue);
      expect(provider.lastSyncSince, DateTime.utc(2026, 3, 1));
      expect(cache.readLastSyncedAt(), DateTime.utc(2026, 3, 2));
    },
  );

  test(
    'loadCached keeps upgrade cache when backend id was never stored',
    () async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('places_cache_backend_id');
      await cache.write([
        Place(
          id: 'p1',
          title: 'Offline',
          description: 'd',
          lat: 1,
          lng: 2,
          createdAt: DateTime.utc(2026, 1, 1),
        ),
      ]);
      await cache.writeLastSyncedAt(DateTime.utc(2026, 2, 1));

      final loaded = await repo.loadCached();

      expect(loaded.single.title, 'Offline');
      expect(cache.readLastSyncedAt(), isNull);
      expect(
        prefs.getString('places_cache_backend_id'),
        'https://places.dev.example',
      );
    },
  );

  test(
    'first stamp forces a full snapshot so an empty new backend replaces stale rows',
    () async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('places_cache_backend_id');
      await cache.write([
        Place(
          id: 'stale',
          title: 'From pre-flavor install',
          description: 'd',
          lat: 1,
          lng: 2,
          createdAt: DateTime.utc(2026, 1, 1),
        ),
      ]);
      await cache.writeLastSyncedAt(DateTime.utc(2026, 2, 1));
      provider.rows.clear();

      final changes = repo.changes.take(1).toList();
      final result = await repo.sync();
      final emitted = await changes;

      expect(result.isEmpty, isTrue);
      expect(await cache.read(), isEmpty);
      expect(provider.lastSyncSince, isNull);
      expect(
        emitted.single,
        isA<PlacesChangeReplaced>().having((c) => c.places, 'places', isEmpty),
      );
    },
  );

  test(
    'hideOwnedInCache drops owned rows locally and emits replaced',
    () async {
      await cache.write([
        Place(
          id: 'mine',
          title: 'Mine',
          description: 'd',
          lat: 1,
          lng: 2,
          createdAt: DateTime.utc(2026, 1, 1),
          createdBy: 'u1',
        ),
        Place(
          id: 'other',
          title: 'Other',
          description: 'd',
          lat: 3,
          lng: 4,
          createdAt: DateTime.utc(2026, 1, 1),
          createdBy: 'u2',
        ),
      ]);

      final changes = repo.changes.take(1).toList();
      await repo.hideOwnedInCache('u1');
      final emitted = await changes;
      final cached = await cache.read();

      expect(cached.single.id, 'other');
      expect(provider.rows, isEmpty);
      expect(
        emitted.single,
        isA<PlacesChangeReplaced>().having(
          (c) => c.places.single.id,
          'id',
          'other',
        ),
      );
    },
  );
}
