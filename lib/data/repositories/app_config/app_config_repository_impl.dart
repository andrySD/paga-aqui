import 'package:paga_aqui/data/providers/app_config/app_config_provider.dart';
import 'package:paga_aqui/data/repositories/app_config/app_config_repository.dart';

class AppConfigRepositoryImpl implements AppConfigRepository {
  AppConfigRepositoryImpl(this._provider);

  final AppConfigProvider _provider;

  @override
  Future<bool> fetchMaintenanceMode() async {
    final config = await _provider.fetch();
    return config.maintenanceMode;
  }
}
