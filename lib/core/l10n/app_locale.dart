import 'package:flutter/widgets.dart';

/// Cuba-first default; English is optional when the device prefers it.
const Locale kDefaultAppLocale = Locale('es');

/// Picks the first supported locale from the device preference list, or
/// [kDefaultAppLocale] when none match.
Locale resolveAppLocale(
  List<Locale>? deviceLocales,
  Iterable<Locale> supportedLocales,
) {
  if (deviceLocales != null) {
    for (final deviceLocale in deviceLocales) {
      for (final supported in supportedLocales) {
        if (deviceLocale.languageCode == supported.languageCode) {
          return supported;
        }
      }
    }
  }
  return kDefaultAppLocale;
}
