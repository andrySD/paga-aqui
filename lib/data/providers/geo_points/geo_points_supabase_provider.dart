import 'package:paga_aqui/data/providers/geo_points/geo_points_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class GeoPointsSupabaseProvider implements GeoPointsProvider {
  GeoPointsSupabaseProvider({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  static const _table = 'geo_points';

  @override
  Future<List<Map<String, dynamic>>> fetchAll() async {
    final rows = await _client
        .from(_table)
        .select()
        .order('created_at', ascending: true);
    return List<Map<String, dynamic>>.from(rows as List);
  }

  @override
  Future<Map<String, dynamic>> insert({
    required double lat,
    required double lng,
  }) async {
    final row = await _client
        .from(_table)
        .insert({'lat': lat, 'lng': lng})
        .select()
        .single();
    return Map<String, dynamic>.from(row);
  }
}
