import 'package:flutter_test/flutter_test.dart';
import 'package:paga_aqui/data/providers/onboarding/onboarding_local_cache.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SharedPreferences prefs;
  late OnboardingLocalCache cache;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    cache = OnboardingLocalCache(prefs: prefs);
  });

  test('missing key is not completed', () {
    expect(cache.isCompleted, isFalse);
    expect(prefs.containsKey(OnboardingLocalCache.storageKey), isFalse);
  });

  test('explicit false is not completed', () async {
    await prefs.setBool(OnboardingLocalCache.storageKey, false);
    expect(cache.isCompleted, isFalse);
  });

  test('markCompleted persists true across cache instances', () async {
    await cache.markCompleted();
    expect(cache.isCompleted, isTrue);

    final reread = OnboardingLocalCache(prefs: prefs);
    expect(reread.isCompleted, isTrue);
    expect(prefs.getBool(OnboardingLocalCache.storageKey), isTrue);
  });

  test('markCompleted is idempotent', () async {
    await cache.markCompleted();
    await cache.markCompleted();
    expect(cache.isCompleted, isTrue);
    expect(prefs.getBool(OnboardingLocalCache.storageKey), isTrue);
  });

  test('other prefs keys are not treated as completed', () async {
    await prefs.setBool('places_refresh_hint_seen', true);
    await prefs.setBool('onboarding_completed', true);
    await prefs.setString('onboarding_completed_v1_backup', 'true');

    expect(cache.isCompleted, isFalse);
  });

  test('non-bool value at the storage key is not completed', () async {
    await prefs.setString(OnboardingLocalCache.storageKey, 'true');
    expect(cache.isCompleted, isFalse);

    await cache.markCompleted();
    expect(cache.isCompleted, isTrue);
  });
}
