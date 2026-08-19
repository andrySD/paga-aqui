import 'package:paga_aqui/data/models/app_config/app_config.dart';

abstract class AppConfigProvider {
  Future<AppConfig> fetch();
}
