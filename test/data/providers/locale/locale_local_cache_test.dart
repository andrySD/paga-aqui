import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paga_aqui/data/providers/locale/locale_local_cache.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SharedPreferences prefs;
  late LocaleLocalCache cache;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    cache = LocaleLocalCache(prefs: prefs);
  });

  test('missing key is no override', () {
    expect(cache.read(), isNull);
    expect(prefs.containsKey(LocaleLocalCache.storageKey), isFalse);
  });

  test('empty string is no override', () async {
    await prefs.setString(LocaleLocalCache.storageKey, '');
    expect(cache.read(), isNull);
  });

  test('unsupported and garbage values are no override', () async {
    for (final raw in ['fr', 'ES', 'en-US', 'true', 'es ']) {
      await prefs.setString(LocaleLocalCache.storageKey, raw);
      expect(cache.read(), isNull, reason: raw);
    }
  });

  test('non-string value at the storage key is no override', () async {
    await prefs.setBool(LocaleLocalCache.storageKey, true);
    expect(cache.read(), isNull);
  });

  test('other prefs keys are not treated as an override', () async {
    await prefs.setString('locale', 'en');
    await prefs.setString('app_locale', 'en');
    await prefs.setString('app_locale_v1_backup', 'en');
    expect(cache.read(), isNull);
  });

  test('es and en round-trip across cache instances', () async {
    await cache.write(const Locale('es'));
    expect(cache.read(), const Locale('es'));
    expect(prefs.getString(LocaleLocalCache.storageKey), 'es');

    await cache.write(const Locale('en'));
    expect(LocaleLocalCache(prefs: prefs).read(), const Locale('en'));
    expect(prefs.getString(LocaleLocalCache.storageKey), 'en');
  });

  test('country variant persists only the supported language code', () async {
    await cache.write(const Locale('en', 'US'));
    expect(cache.read(), const Locale('en'));
    expect(prefs.getString(LocaleLocalCache.storageKey), 'en');
  });

  test('unsupported write preserves an existing valid record', () async {
    await cache.write(const Locale('en'));
    await cache.write(const Locale('fr'));
    await cache.write(const Locale('ES'));

    expect(cache.read(), const Locale('en'));
    expect(prefs.getString(LocaleLocalCache.storageKey), 'en');
  });
}
