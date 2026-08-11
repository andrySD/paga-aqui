import 'package:flutter_test/flutter_test.dart';
import 'package:paga_aqui/data/providers/map/map_viewport.dart';
import 'package:paga_aqui/data/providers/map/map_viewport_local_cache.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SharedPreferences prefs;
  late MapViewportLocalCache cache;

  const validJson = '{"version":1,"lat":23.1136,"lng":-82.3666,"zoom":17.5}';
  final validViewport = MapViewport.tryCreate(
    lat: 23.1136,
    lng: -82.3666,
    zoom: 17.5,
  )!;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    cache = MapViewportLocalCache(prefs: prefs);
  });

  Future<void> seed(String raw) async {
    await prefs.setString(MapViewportLocalCache.storageKey, raw);
  }

  test('missing record uses default behavior', () {
    expect(cache.read(), isNull);
  });

  test('malformed JSON is ignored', () async {
    await seed('{not-json');
    expect(cache.read(), isNull);
  });

  test('wrong JSON root is ignored', () async {
    await seed('[]');
    expect(cache.read(), isNull);
  });

  test('missing version or camera field is ignored', () async {
    await seed('{"lat":23.1,"lng":-82.4,"zoom":6.2}');
    expect(cache.read(), isNull);

    await seed('{"version":1,"lat":23.1,"lng":-82.4}');
    expect(cache.read(), isNull);
  });

  test('wrong version and field types are ignored', () async {
    await seed('{"version":2,"lat":23.1,"lng":-82.4,"zoom":6.2}');
    expect(cache.read(), isNull);

    await seed('{"version":1.0,"lat":23.1,"lng":-82.4,"zoom":6.2}');
    expect(cache.read(), isNull);

    await seed('{"version":1,"lat":"23.1","lng":-82.4,"zoom":6.2}');
    expect(cache.read(), isNull);
  });

  test('non-finite JSON numbers are ignored', () async {
    await seed('{"version":1,"lat":1e999,"lng":-82.4,"zoom":6.2}');
    expect(cache.read(), isNull);
  });

  test('out-of-bounds camera is ignored', () async {
    for (final raw in [
      '{"version":1,"lat":19.6999,"lng":-82.4,"zoom":6.2}',
      '{"version":1,"lat":23.4001,"lng":-82.4,"zoom":6.2}',
      '{"version":1,"lat":23.1,"lng":-85.0001,"zoom":6.2}',
      '{"version":1,"lat":23.1,"lng":-73.9999,"zoom":6.2}',
      '{"version":1,"lat":23.1,"lng":-82.4,"zoom":4.999}',
      '{"version":1,"lat":23.1,"lng":-82.4,"zoom":21.001}',
    ]) {
      await seed(raw);
      expect(cache.read(), isNull, reason: raw);
    }
  });

  test('boundary camera values are accepted', () async {
    await seed('{"version":1,"lat":19.7,"lng":-85.0,"zoom":5.0}');
    expect(
      cache.read(),
      MapViewport.tryCreate(lat: 19.7, lng: -85.0, zoom: 5.0),
    );

    await seed('{"version":1,"lat":23.4,"lng":-74.0,"zoom":21.0}');
    expect(
      cache.read(),
      MapViewport.tryCreate(lat: 23.4, lng: -74.0, zoom: 21.0),
    );
  });

  test('valid viewport round-trips as one versioned JSON record', () async {
    await cache.write(validViewport);

    expect(cache.read(), validViewport);
    expect(prefs.getString(MapViewportLocalCache.storageKey), validJson);
  });

  test('invalid write preserves an existing valid record', () async {
    await cache.write(validViewport);
    final invalid = MapViewport.tryCreate(
      lat: double.nan,
      lng: validViewport.lng,
      zoom: validViewport.zoom,
    );

    await cache.write(invalid);

    expect(cache.read(), validViewport);
    expect(prefs.getString(MapViewportLocalCache.storageKey), validJson);
  });
}
