import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paga_aqui/core/l10n/locale_cubit.dart';
import 'package:paga_aqui/data/providers/locale/locale_local_cache.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _ControllableLocaleCache extends LocaleLocalCache {
  _ControllableLocaleCache(SharedPreferences prefs) : super(prefs: prefs);

  Completer<void>? writeDelay;
  Object? writeError;

  @override
  Future<void> write(Locale locale) async {
    final delay = writeDelay;
    if (delay != null) await delay.future;
    final error = writeError;
    if (error != null) throw error;
    await super.write(locale);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SharedPreferences prefs;
  late _ControllableLocaleCache cache;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    cache = _ControllableLocaleCache(prefs);
  });

  test('no preference starts with a null override', () {
    final cubit = LocaleCubit(cache);
    expect(cubit.state.overrideLocale, isNull);
    cubit.close();
  });

  test('invalid cache is treated as no preference', () async {
    await prefs.setString(LocaleLocalCache.storageKey, 'fr');
    final cubit = LocaleCubit(cache);
    expect(cubit.state.overrideLocale, isNull);
    await cubit.close();
  });

  test('saved preference is loaded as the override', () async {
    await cache.write(const Locale('en'));
    final cubit = LocaleCubit(cache);
    expect(cubit.state.overrideLocale, const Locale('en'));
    await cubit.close();
  });

  test(
    'no pref and displayed Spanish toggles to English and persists',
    () async {
      final cubit = LocaleCubit(cache);
      await cubit.toggle(currentLocale: const Locale('es'));

      expect(cubit.state.overrideLocale, const Locale('en'));
      expect(cache.read(), const Locale('en'));
      await cubit.close();
    },
  );

  test(
    'no pref and displayed English toggles to Spanish and persists',
    () async {
      final cubit = LocaleCubit(cache);
      await cubit.toggle(currentLocale: const Locale('en'));

      expect(cubit.state.overrideLocale, const Locale('es'));
      expect(cache.read(), const Locale('es'));
      await cubit.close();
    },
  );

  test(
    'saved English toggles to Spanish regardless of displayed locale',
    () async {
      await cache.write(const Locale('en'));
      final cubit = LocaleCubit(cache);

      await cubit.toggle(currentLocale: const Locale('es'));

      expect(cubit.state.overrideLocale, const Locale('es'));
      expect(cache.read(), const Locale('es'));
      await cubit.close();
    },
  );

  test('persist failure does not change state or wipe a valid value', () async {
    await cache.write(const Locale('en'));
    cache.writeError = Exception('prefs failed');
    final cubit = LocaleCubit(cache);
    final before = cubit.state;

    await cubit.toggle(currentLocale: const Locale('en'));

    expect(identical(cubit.state, before) || cubit.state == before, isTrue);
    expect(cubit.state.overrideLocale, const Locale('en'));
    cache.writeError = null;
    expect(cache.read(), const Locale('en'));
    await cubit.close();
  });

  test('does not emit after close while write is in flight', () async {
    final delay = Completer<void>();
    cache.writeDelay = delay;
    final cubit = LocaleCubit(cache);

    final pending = cubit.toggle(currentLocale: const Locale('es'));
    await cubit.close();
    delay.complete();
    await pending;

    expect(cubit.state.overrideLocale, isNull);
    expect(cache.read(), const Locale('en'));
  });
}
