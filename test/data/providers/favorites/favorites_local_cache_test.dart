import 'package:flutter_test/flutter_test.dart';
import 'package:paga_aqui/data/providers/favorites/favorites_local_cache.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FavoritesLocalCache cache;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    cache = FavoritesLocalCache(prefs: prefs);
  });

  test('read returns empty when unset', () {
    expect(cache.read('u1'), isEmpty);
  });

  test('write and read are per user', () async {
    await cache.write('u1', ['a', 'b']);
    await cache.write('u2', ['c']);

    expect(cache.read('u1'), ['a', 'b']);
    expect(cache.read('u2'), ['c']);
  });

  test('clear removes only that user', () async {
    await cache.write('u1', ['a']);
    await cache.write('u2', ['b']);
    await cache.clear('u1');

    expect(cache.read('u1'), isEmpty);
    expect(cache.read('u2'), ['b']);
  });
}
