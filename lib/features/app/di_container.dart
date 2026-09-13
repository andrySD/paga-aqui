import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:paga_aqui/core/env/app_env.dart';
import 'package:paga_aqui/core/platform/android_app_launcher.dart';
import 'package:paga_aqui/core/platform/android_device_id.dart';
import 'package:paga_aqui/core/share/app_share.dart';
import 'package:paga_aqui/core/url_launcher/app_url_launcher.dart';
import 'package:paga_aqui/data/providers/contact/contact_message_provider.dart';
import 'package:paga_aqui/data/providers/contact/contact_message_supabase_provider.dart';
import 'package:paga_aqui/data/providers/app_config/app_config_provider.dart';
import 'package:paga_aqui/data/providers/app_config/app_config_supabase_provider.dart';
import 'package:paga_aqui/data/providers/auth/auth_provider.dart';
import 'package:paga_aqui/data/providers/auth/auth_supabase_provider.dart';
import 'package:paga_aqui/data/providers/favorites/favorites_local_cache.dart';
import 'package:paga_aqui/data/providers/favorites/favorites_provider.dart';
import 'package:paga_aqui/data/providers/favorites/favorites_supabase_provider.dart';
import 'package:paga_aqui/data/providers/license/apklis_license_client.dart';
import 'package:paga_aqui/data/providers/license/device_trial_provider.dart';
import 'package:paga_aqui/data/providers/license/device_trial_supabase_provider.dart';
import 'package:paga_aqui/data/providers/locale/locale_local_cache.dart';
import 'package:paga_aqui/data/providers/map/map_viewport_local_cache.dart';
import 'package:paga_aqui/data/providers/onboarding/onboarding_local_cache.dart';
import 'package:paga_aqui/data/providers/places/places_local_cache.dart';
import 'package:paga_aqui/data/providers/places/places_provider.dart';
import 'package:paga_aqui/data/providers/places/places_supabase_provider.dart';
import 'package:paga_aqui/data/providers/theme/theme_local_cache.dart';
import 'package:paga_aqui/data/repositories/contact/contact_message_repository.dart';
import 'package:paga_aqui/data/repositories/contact/contact_message_repository_impl.dart';
import 'package:paga_aqui/data/repositories/app_config/app_config_repository.dart';
import 'package:paga_aqui/data/repositories/app_config/app_config_repository_impl.dart';
import 'package:paga_aqui/data/repositories/auth/auth_repository.dart';
import 'package:paga_aqui/data/repositories/auth/auth_repository_impl.dart';
import 'package:paga_aqui/data/repositories/favorites/favorites_repository.dart';
import 'package:paga_aqui/data/repositories/favorites/favorites_repository_impl.dart';
import 'package:paga_aqui/data/repositories/license/device_trial_repository.dart';
import 'package:paga_aqui/data/repositories/license/device_trial_repository_impl.dart';
import 'package:paga_aqui/data/repositories/license/license_repository.dart';
import 'package:paga_aqui/data/repositories/license/license_repository_impl.dart';
import 'package:paga_aqui/data/repositories/location/location_repository.dart';
import 'package:paga_aqui/data/repositories/location/location_repository_impl.dart';
import 'package:paga_aqui/data/repositories/onboarding/onboarding_repository.dart';
import 'package:paga_aqui/data/repositories/onboarding/onboarding_repository_impl.dart';
import 'package:paga_aqui/features/license/license_gate_notifier.dart';
import 'package:paga_aqui/features/onboarding/onboarding_animation_preloader.dart';
import 'package:paga_aqui/features/onboarding/presentation/asset_onboarding_lottie_preloader.dart';
import 'package:paga_aqui/data/repositories/places/places_repository.dart';
import 'package:paga_aqui/data/repositories/places/places_repository_impl.dart';
import 'package:paga_aqui/features/app/startup/maintenance_gate_notifier.dart';
import 'package:shared_preferences/shared_preferences.dart';

final di = GetIt.instance;

Future<void> initInjection({required AppEnv env}) async {
  final prefs = await SharedPreferences.getInstance();
  di.registerSingleton<AppEnv>(env);
  di.registerSingleton<SharedPreferences>(prefs);
  di.registerLazySingleton<FlutterSecureStorage>(
    () => const FlutterSecureStorage(aOptions: AndroidOptions()),
  );
  di.registerLazySingleton<PlacesLocalCache>(
    () => PlacesLocalCache(
      secureStorage: di<FlutterSecureStorage>(),
      prefs: di<SharedPreferences>(),
      backendId: env.supabaseUrl,
    ),
  );
  di.registerLazySingleton<FavoritesLocalCache>(
    () => FavoritesLocalCache(prefs: di<SharedPreferences>()),
  );
  di.registerLazySingleton<MapViewportLocalCache>(
    () => MapViewportLocalCache(prefs: di<SharedPreferences>()),
  );
  di.registerLazySingleton<OnboardingLocalCache>(
    () => OnboardingLocalCache(prefs: di<SharedPreferences>()),
  );
  di.registerLazySingleton<LocaleLocalCache>(
    () => LocaleLocalCache(prefs: di<SharedPreferences>()),
  );
  di.registerLazySingleton<ThemeLocalCache>(
    () => ThemeLocalCache(prefs: di<SharedPreferences>()),
  );

  di.registerLazySingleton<AuthProvider>(
    () => AuthSupabaseProvider(googleWebClientId: env.googleWebClientId),
  );
  di.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(di<AuthProvider>()),
  );

  di.registerLazySingleton<PlacesProvider>(PlacesSupabaseProvider.new);
  di.registerLazySingleton<PlacesRepository>(
    () => PlacesRepositoryImpl(di<PlacesProvider>(), di<PlacesLocalCache>()),
  );

  di.registerLazySingleton<LocationRepository>(LocationRepositoryImpl.new);
  di.registerLazySingleton<AppShare>(SharePlusAppShare.new);
  di.registerLazySingleton<AppUrlLauncher>(UrlLauncherImpl.new);
  di.registerLazySingleton<AndroidAppLauncher>(createAndroidAppLauncher);
  di.registerLazySingleton<AndroidDeviceId>(PackageAndroidDeviceId.new);

  di.registerLazySingleton<LicenseGateNotifier>(LicenseGateNotifier.new);
  di.registerLazySingleton<AppConfigProvider>(AppConfigSupabaseProvider.new);
  di.registerLazySingleton<AppConfigRepository>(
    () => AppConfigRepositoryImpl(di<AppConfigProvider>()),
  );
  di.registerLazySingleton<MaintenanceGateNotifier>(
    () => MaintenanceGateNotifier(di<AppConfigRepository>()),
  );

  di.registerLazySingleton<ApklisLicenseClient>(createApklisLicenseClient);

  di.registerLazySingleton<LicenseRepository>(
    () => LicenseRepositoryImpl(client: di<ApklisLicenseClient>()),
  );
  di.registerLazySingleton<DeviceTrialProvider>(
    DeviceTrialSupabaseProvider.new,
  );
  di.registerLazySingleton<DeviceTrialRepository>(
    () => DeviceTrialRepositoryImpl(
      deviceId: di<AndroidDeviceId>(),
      provider: di<DeviceTrialProvider>(),
    ),
  );
  di.registerLazySingleton<ContactMessageProvider>(
    ContactMessageSupabaseProvider.new,
  );
  di.registerLazySingleton<ContactMessageRepository>(
    () => ContactMessageRepositoryImpl(
      di<ContactMessageProvider>(),
      deviceId: di<AndroidDeviceId>(),
    ),
  );

  di.registerLazySingleton<OnboardingRepository>(
    () => OnboardingRepositoryImpl(di<OnboardingLocalCache>()),
  );
  di.registerLazySingleton<OnboardingAnimationPreloader>(
    () => const AssetOnboardingLottiePreloader(),
  );

  di.registerLazySingleton<FavoritesProvider>(FavoritesSupabaseProvider.new);
  di.registerLazySingleton<FavoritesRepository>(
    () => FavoritesRepositoryImpl(
      di<FavoritesProvider>(),
      di<FavoritesLocalCache>(),
      di<PlacesRepository>(),
    ),
  );
}
