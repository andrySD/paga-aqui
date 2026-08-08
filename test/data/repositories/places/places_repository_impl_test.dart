import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paga_aqui/data/models/place/places_change.dart';
import 'package:paga_aqui/data/providers/places/places_local_cache.dart';
import 'package:paga_aqui/data/providers/places/places_provider.dart';
import 'package:paga_aqui/data/repositories/places/places_repository_impl.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeProvider implements PlacesProvider {
  final Map<String, Map<String, dynamic>> rows = {};

  @override
  Future<List<Map<String, dynamic>>> fetchAll() async => rows.values
      .where((r) => r['is_hidden'] != true)
      .toList(growable: false);

  @override
  Future<Map<String, dynamic>> insert({
    required String title,
    required String description,
    required double lat,
    required double lng,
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
  }) async {
    final row = Map<String, dynamic>.from(rows[id]!);
    row['title'] = title;
    row['description'] = description;
    row['lat'] = lat;
    row['lng'] = lng;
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
      documentsDirectory: () async => tempDir,
      secureRead: (key) async => secure[key],
      secureWrite: (key, value) async {
        secure[key] = value;
      },
    );
    provider = _FakeProvider();
    repo = PlacesRepositoryImpl(provider, cache);
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('hide updates remote, upserts cache, emits removed (no delete)', () async {
    await repo.insert(
      title: 'A',
      description: 'd',
      lat: 1,
      lng: 2,
    );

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
  });

  test('update emits upserted', () async {
    await repo.insert(
      title: 'A',
      description: 'd',
      lat: 1,
      lng: 2,
    );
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
      isA<PlacesChangeUpserted>()
          .having((c) => c.place.title, 'title', 'B'),
    );
  });
}
