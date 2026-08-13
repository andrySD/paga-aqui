import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Local-only persistence for a user-chosen app locale override.
class LocaleLocalCache {
  LocaleLocalCache({required SharedPreferences prefs}) : _prefs = prefs;

  static const storageKey = 'app_locale_v1';

  static const _supportedLanguageCodes = {'es', 'en'};

  final SharedPreferences _prefs;

  /// Returns null for missing, wrong-typed, empty, or unsupported values.
  Locale? read() {
    final value = _prefs.get(storageKey);
    if (value is! String || value.isEmpty) return null;
    if (!_supportedLanguageCodes.contains(value)) return null;
    return Locale(value);
  }

  /// Unsupported locales are a no-op so a valid saved override is never cleared.
  Future<void> write(Locale locale) async {
    final code = locale.languageCode;
    if (!_supportedLanguageCodes.contains(code)) return;
    await _prefs.setString(storageKey, code);
  }
}
