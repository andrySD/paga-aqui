import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paga_aqui/data/providers/theme/theme_local_cache.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SharedPreferences prefs;
  late ThemeLocalCache cache;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    cache = ThemeLocalCache(prefs: prefs);
  });

  test('missing key is no override', () {
    expect(cache.read(), isNull);
    expect(prefs.containsKey(ThemeLocalCache.storageKey), isFalse);
  });

  test('empty string is no override', () async {
    await prefs.setString(ThemeLocalCache.storageKey, '');
    expect(cache.read(), isNull);
  });

  test('unsupported and garbage values are no override', () async {
    for (final raw in ['system', 'SYSTEM', 'Light', 'dark ', 'true', '1']) {
      await prefs.setString(ThemeLocalCache.storageKey, raw);
      expect(cache.read(), isNull, reason: raw);
    }
  });

  test('non-string value at the storage key is no override', () async {
    await prefs.setBool(ThemeLocalCache.storageKey, true);
    expect(cache.read(), isNull);
  });

  test('other prefs keys are not treated as an override', () async {
    await prefs.setString('theme', 'dark');
    await prefs.setString('app_theme', 'dark');
    await prefs.setString('app_theme_mode_v1_backup', 'dark');
    expect(cache.read(), isNull);
  });

  test('light and dark round-trip across cache instances', () async {
    await cache.write(ThemeMode.light);
    expect(cache.read(), ThemeMode.light);
    expect(prefs.getString(ThemeLocalCache.storageKey), 'light');

    await cache.write(ThemeMode.dark);
    expect(ThemeLocalCache(prefs: prefs).read(), ThemeMode.dark);
    expect(prefs.getString(ThemeLocalCache.storageKey), 'dark');
  });

  test('system write preserves an existing valid record', () async {
    await cache.write(ThemeMode.dark);
    await cache.write(ThemeMode.system);

    expect(cache.read(), ThemeMode.dark);
    expect(prefs.getString(ThemeLocalCache.storageKey), 'dark');
  });
}
