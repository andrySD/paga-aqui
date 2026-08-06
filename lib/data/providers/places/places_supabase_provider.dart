import 'package:paga_aqui/data/providers/places/places_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class PlacesSupabaseProvider implements PlacesProvider {
  PlacesSupabaseProvider({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  static const _table = 'places';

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
    required String title,
    required String description,
    required double lat,
    required double lng,
  }) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      throw StateError('Must be signed in to create a place.');
    }

    final row = await _client
        .from(_table)
        .insert({
          'title': title,
          'description': description,
          'lat': lat,
          'lng': lng,
          'created_by': userId,
        })
        .select()
        .single();
    return Map<String, dynamic>.from(row);
  }
}
