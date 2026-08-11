import 'package:shared_preferences/shared_preferences.dart';

/// Local-only persistence for first-run onboarding completion.
class OnboardingLocalCache {
  OnboardingLocalCache({required SharedPreferences prefs}) : _prefs = prefs;

  static const storageKey = 'onboarding_completed_v1';

  final SharedPreferences _prefs;

  /// Missing or non-bool values are treated as not completed.
  bool get isCompleted {
    final value = _prefs.get(storageKey);
    if (value is! bool) return false;
    return value;
  }

  Future<void> markCompleted() async {
    await _prefs.setBool(storageKey, true);
  }
}
