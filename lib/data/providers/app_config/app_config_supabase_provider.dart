import 'package:paga_aqui/data/models/app_config/app_config.dart';
import 'package:paga_aqui/data/providers/app_config/app_config_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AppConfigSupabaseProvider implements AppConfigProvider {
  AppConfigSupabaseProvider({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  static const _table = 'app_config';

  @override
  Future<AppConfig> fetch() async {
    final row = await _client
        .from(_table)
        .select('maintenance_mode')
        .eq('singleton', true)
        .single();
    return AppConfig.fromJson(Map<String, dynamic>.from(row));
  }
}
