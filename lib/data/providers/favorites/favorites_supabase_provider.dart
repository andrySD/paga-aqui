import 'package:paga_aqui/core/errors/app_error.dart';
import 'package:paga_aqui/data/providers/favorites/favorites_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class FavoritesSupabaseProvider implements FavoritesProvider {
  FavoritesSupabaseProvider({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  static const _table = 'place_favorites';

  String _requireUserId() {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      throw AuthException(
        'Must be signed in with a fresh session to manage favorites.',
        code: AppError.sessionExpired.code,
      );
    }
    return userId;
  }

  @override
  Future<List<String>> fetchAll() async {
    final userId = _requireUserId();
    final rows = await _client
        .from(_table)
        .select('place_id')
        .eq('user_id', userId)
        .order('created_at', ascending: false);
    return [
      for (final row in List<Map<String, dynamic>>.from(rows as List))
        row['place_id'] as String,
    ];
  }

  @override
  Future<void> insert(String placeId) async {
    final userId = _requireUserId();
    await _client.from(_table).insert({
      'user_id': userId,
      'place_id': placeId,
    });
  }

  @override
  Future<void> delete(String placeId) async {
    final userId = _requireUserId();
    await _client
        .from(_table)
        .delete()
        .eq('user_id', userId)
        .eq('place_id', placeId);
  }
}
