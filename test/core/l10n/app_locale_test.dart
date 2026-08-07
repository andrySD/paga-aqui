import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paga_aqui/core/l10n/app_locale.dart';
import 'package:paga_aqui/l10n/app_localizations.dart';

void main() {
  const supported = AppLocalizations.supportedLocales;

  test('defaults to Spanish when device locales are missing', () {
    expect(resolveAppLocale(null, supported), kDefaultAppLocale);
    expect(resolveAppLocale([], supported), kDefaultAppLocale);
  });

  test('defaults to Spanish for unsupported device locales', () {
    expect(
      resolveAppLocale([const Locale('fr')], supported),
      kDefaultAppLocale,
    );
  });

  test('honors English when the device prefers it', () {
    expect(
      resolveAppLocale([const Locale('en', 'US')], supported),
      const Locale('en'),
    );
  });

  test('honors Spanish when the device prefers it', () {
    expect(
      resolveAppLocale([const Locale('es', 'CU')], supported),
      const Locale('es'),
    );
  });

  test('uses first supported match in device preference order', () {
    expect(
      resolveAppLocale(
        [const Locale('en'), const Locale('es')],
        supported,
      ),
      const Locale('en'),
    );
    expect(
      resolveAppLocale(
        [const Locale('es'), const Locale('en')],
        supported,
      ),
      const Locale('es'),
    );
  });

  test('lists Spanish before English in supportedLocales', () {
    expect(supported.first, kDefaultAppLocale);
  });
}
