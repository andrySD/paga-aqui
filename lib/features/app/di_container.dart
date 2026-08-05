import 'package:get_it/get_it.dart';
import 'package:paga_aqui/data/providers/places/places_provider.dart';
import 'package:paga_aqui/data/providers/places/places_supabase_provider.dart';
import 'package:paga_aqui/data/repositories/places/places_repository.dart';
import 'package:paga_aqui/data/repositories/places/places_repository_impl.dart';

final di = GetIt.instance;

Future<void> initInjection() async {
  di.registerLazySingleton<PlacesProvider>(
    PlacesSupabaseProvider.new,
  );
  di.registerLazySingleton<PlacesRepository>(
    () => PlacesRepositoryImpl(di<PlacesProvider>()),
  );
}
