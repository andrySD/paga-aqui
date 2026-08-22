import 'package:paga_aqui/core/errors/app_error.dart';
import 'package:paga_aqui/data/models/place/place_type.dart';
import 'package:paga_aqui/data/models/place/places_sync_result.dart';
import 'package:paga_aqui/data/providers/places/places_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class PlacesSupabaseProvider implements PlacesProvider {
  PlacesSupabaseProvider({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  static const _table = 'places';
  static const _reportsTable = 'place_reports';

  @override
  Future<PlacesSyncResult> syncSince(DateTime? since) async {
    final params = since == null
        ? <String, dynamic>{}
        : <String, dynamic>{'since': since.toUtc().toIso8601String()};
    final raw = await _client.rpc('sync_places', params: params);
    if (raw is! Map) {
      throw const FormatException('sync_places returned unexpected shape');
    }
    return PlacesSyncResult.fromJson(Map<String, dynamic>.from(raw));
  }

  @override
  Future<List<Map<String, dynamic>>> fetchAll() async {
    final rows = await _client
        .from(_table)
        .select()
        .eq('is_hidden', false)
        .order('created_at', ascending: true);
    return List<Map<String, dynamic>>.from(rows as List);
  }

  @override
  Future<Map<String, dynamic>> insert({
    required String title,
    required String description,
    required double lat,
    required double lng,
    List<PlaceType> types = const [],
  }) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      throw AuthException(
        'Must be signed in with a fresh session to create a place.',
        code: AppError.sessionExpired.code,
      );
    }

    final response = await _client.functions.invoke(
      'moderate-place',
      body: {
        'action': 'insert',
        'title': title,
        'description': description,
        'lat': lat,
        'lng': lng,
        'types': placeTypesToJson(types),
      },
    );
    return _placeRowFromModerateResponse(response);
  }

  @override
  Future<Map<String, dynamic>> update({
    required String id,
    required String title,
    required String description,
    required double lat,
    required double lng,
    List<PlaceType> types = const [],
  }) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      throw AuthException(
        'Must be signed in with a fresh session to update a place.',
        code: AppError.sessionExpired.code,
      );
    }

    final response = await _client.functions.invoke(
      'moderate-place',
      body: {
        'action': 'update',
        'id': id,
        'title': title,
        'description': description,
        'lat': lat,
        'lng': lng,
        'types': placeTypesToJson(types),
      },
    );
    return _placeRowFromModerateResponse(response);
  }

  Map<String, dynamic> _placeRowFromModerateResponse(
    FunctionResponse response,
  ) {
    if (response.status < 200 || response.status >= 300) {
      throw FunctionException(status: response.status, details: response.data);
    }
    final data = response.data;
    if (data is! Map) {
      throw const FormatException('moderate-place returned unexpected shape');
    }
    final place = data['place'];
    if (place is! Map) {
      throw const FormatException('moderate-place missing place row');
    }
    return Map<String, dynamic>.from(place);
  }

  @override
  Future<Map<String, dynamic>> hide(String id) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      throw AuthException(
        'Must be signed in with a fresh session to hide a place.',
        code: AppError.sessionExpired.code,
      );
    }

    final row = await _client
        .from(_table)
        .update({'is_hidden': true})
        .eq('id', id)
        .eq('created_by', userId)
        .select()
        .single();
    return Map<String, dynamic>.from(row);
  }

  @override
  Future<Map<String, dynamic>> report(String placeId) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      throw AuthException(
        'Must be signed in with a fresh session to report a place.',
        code: AppError.sessionExpired.code,
      );
    }

    await _client.from(_reportsTable).insert({
      'place_id': placeId,
      'reporter_id': userId,
    });

    final row = await _client.from(_table).select().eq('id', placeId).single();
    return Map<String, dynamic>.from(row);
  }
}
