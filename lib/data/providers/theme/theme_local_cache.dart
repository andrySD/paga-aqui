import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Local-only persistence for a user-chosen app theme override.
class ThemeLocalCache {
  ThemeLocalCache({required SharedPreferences prefs}) : _prefs = prefs;

  static const storageKey = 'app_theme_mode_v1';

  static const _light = 'light';
  static const _dark = 'dark';

  final SharedPreferences _prefs;

  /// Returns null for missing, wrong-typed, empty, or unsupported values.
  ThemeMode? read() {
    final value = _prefs.get(storageKey);
    if (value is! String || value.isEmpty) return null;
    return switch (value) {
      _light => ThemeMode.light,
      _dark => ThemeMode.dark,
      _ => null,
    };
  }

  /// Unsupported modes are a no-op so a valid saved override is never cleared.
  Future<void> write(ThemeMode mode) async {
    final value = switch (mode) {
      ThemeMode.light => _light,
      ThemeMode.dark => _dark,
      ThemeMode.system => null,
    };
    if (value == null) return;
    await _prefs.setString(storageKey, value);
  }
}
