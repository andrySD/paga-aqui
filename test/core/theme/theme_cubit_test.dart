import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paga_aqui/core/theme/theme_cubit.dart';
import 'package:paga_aqui/data/providers/theme/theme_local_cache.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _ControllableThemeCache extends ThemeLocalCache {
  _ControllableThemeCache(SharedPreferences prefs) : super(prefs: prefs);

  Completer<void>? writeDelay;
  Object? writeError;

  @override
  Future<void> write(ThemeMode mode) async {
    final delay = writeDelay;
    if (delay != null) await delay.future;
    final error = writeError;
    if (error != null) throw error;
    await super.write(mode);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SharedPreferences prefs;
  late _ControllableThemeCache cache;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    cache = _ControllableThemeCache(prefs);
  });

  test('no preference starts with a null override', () {
    final cubit = ThemeCubit(cache);
    expect(cubit.state.overrideMode, isNull);
    cubit.close();
  });

  test('invalid cache is treated as no preference', () async {
    await prefs.setString(ThemeLocalCache.storageKey, 'system');
    final cubit = ThemeCubit(cache);
    expect(cubit.state.overrideMode, isNull);
    await cubit.close();
  });

  test('saved preference is loaded as the override', () async {
    await cache.write(ThemeMode.dark);
    final cubit = ThemeCubit(cache);
    expect(cubit.state.overrideMode, ThemeMode.dark);
    await cubit.close();
  });

  test('no pref and light brightness toggles to dark and persists', () async {
    final cubit = ThemeCubit(cache);
    await cubit.toggle(currentBrightness: Brightness.light);

    expect(cubit.state.overrideMode, ThemeMode.dark);
    expect(cache.read(), ThemeMode.dark);
    await cubit.close();
  });

  test('no pref and dark brightness toggles to light and persists', () async {
    final cubit = ThemeCubit(cache);
    await cubit.toggle(currentBrightness: Brightness.dark);

    expect(cubit.state.overrideMode, ThemeMode.light);
    expect(cache.read(), ThemeMode.light);
    await cubit.close();
  });

  test('toggle uses effective brightness not a stale stored mode', () async {
    await cache.write(ThemeMode.light);
    final cubit = ThemeCubit(cache);

    await cubit.toggle(currentBrightness: Brightness.dark);

    expect(cubit.state.overrideMode, ThemeMode.light);
    expect(cache.read(), ThemeMode.light);
    await cubit.close();
  });

  test('persist failure does not change state or wipe a valid value', () async {
    await cache.write(ThemeMode.dark);
    cache.writeError = Exception('prefs failed');
    final cubit = ThemeCubit(cache);
    final before = cubit.state;

    await cubit.toggle(currentBrightness: Brightness.dark);

    expect(identical(cubit.state, before) || cubit.state == before, isTrue);
    expect(cubit.state.overrideMode, ThemeMode.dark);
    cache.writeError = null;
    expect(cache.read(), ThemeMode.dark);
    await cubit.close();
  });

  test('does not emit after close while write is in flight', () async {
    final delay = Completer<void>();
    cache.writeDelay = delay;
    final cubit = ThemeCubit(cache);

    final pending = cubit.toggle(currentBrightness: Brightness.light);
    await cubit.close();
    delay.complete();
    await pending;

    expect(cubit.state.overrideMode, isNull);
    expect(cache.read(), ThemeMode.dark);
  });
}
