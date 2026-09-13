import 'package:paga_aqui/data/providers/contact/contact_message_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final class ContactMessageSupabaseProvider implements ContactMessageProvider {
  ContactMessageSupabaseProvider({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  @override
  Future<void> submit({
    required String message,
    required String phone,
    required String email,
    required String source,
    String? androidId,
  }) async {
    final raw = await _client.rpc(
      'submit_contact_message',
      params: <String, dynamic>{
        'p_message': message,
        'p_phone': phone,
        'p_email': email,
        'p_source': source,
        'p_android_id': androidId,
      },
    );
    if (raw is! Map || raw['id'] == null) {
      throw const FormatException(
        'submit_contact_message returned an unexpected shape',
      );
    }
  }
}
