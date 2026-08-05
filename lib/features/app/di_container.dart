import 'package:get_it/get_it.dart';
import 'package:paga_aqui/data/providers/geo_points/geo_points_provider.dart';
import 'package:paga_aqui/data/providers/geo_points/geo_points_supabase_provider.dart';
import 'package:paga_aqui/data/repositories/geo_points/geo_points_repository.dart';
import 'package:paga_aqui/data/repositories/geo_points/geo_points_repository_impl.dart';

final di = GetIt.instance;

Future<void> initInjection() async {
  di.registerLazySingleton<GeoPointsProvider>(
    GeoPointsSupabaseProvider.new,
  );
  di.registerLazySingleton<GeoPointsRepository>(
    () => GeoPointsRepositoryImpl(di<GeoPointsProvider>()),
  );
}
