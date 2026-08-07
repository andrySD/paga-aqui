import 'package:get_it/get_it.dart';
import 'package:paga_aqui/data/providers/auth/auth_provider.dart';
import 'package:paga_aqui/data/providers/auth/auth_supabase_provider.dart';
import 'package:paga_aqui/data/providers/places/places_provider.dart';
import 'package:paga_aqui/data/providers/places/places_supabase_provider.dart';
import 'package:paga_aqui/data/repositories/auth/auth_repository.dart';
import 'package:paga_aqui/data/repositories/auth/auth_repository_impl.dart';
import 'package:paga_aqui/data/repositories/places/places_repository.dart';
import 'package:paga_aqui/data/repositories/places/places_repository_impl.dart';

final di = GetIt.instance;

Future<void> initInjection() async {
  di.registerLazySingleton<AuthProvider>(AuthSupabaseProvider.new);
  di.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(di<AuthProvider>()),
  );

  di.registerLazySingleton<PlacesProvider>(PlacesSupabaseProvider.new);
  di.registerLazySingleton<PlacesRepository>(
    () => PlacesRepositoryImpl(di<PlacesProvider>()),
  );
}
