import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:paga_aqui/data/providers/contact/contact_message_supabase_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

ContactMessageSupabaseProvider _providerReturning(
  Object? payload, {
  int status = 200,
  void Function(http.Request request)? inspect,
}) {
  final httpClient = MockClient((request) async {
    inspect?.call(request);
    return http.Response(
      jsonEncode(payload),
      status,
      headers: const {'content-type': 'application/json'},
      request: request,
    );
  });
  final client = SupabaseClient(
    'https://example.supabase.co',
    'anon-key',
    httpClient: httpClient,
  );
  addTearDown(client.dispose);
  return ContactMessageSupabaseProvider(client: client);
}

void main() {
  test('signed-out RPC sends message, contact, and source', () async {
    final provider = _providerReturning(
      {
        'id': '11111111-1111-1111-1111-111111111111',
        'created_at': '2026-09-13T20:00:00Z',
      },
      inspect: (request) {
        expect(request.url.path, '/rest/v1/rpc/submit_contact_message');
        expect(request.headers['authorization'], contains('anon-key'));
        expect(jsonDecode(request.body), {
          'p_message': 'Need help',
          'p_phone': '+5351111111',
          'p_email': '',
          'p_source': 'license',
          'p_android_id': 'device-123',
        });
      },
    );

    await provider.submit(
      message: 'Need help',
      phone: '+5351111111',
      email: '',
      source: 'license',
      androidId: 'device-123',
    );
  });

  test('omitting ANDROID_ID still calls the RPC fail-open', () async {
    final provider = _providerReturning(
      {
        'id': '11111111-1111-1111-1111-111111111111',
        'created_at': '2026-09-13T20:00:00Z',
      },
      inspect: (request) {
        expect(jsonDecode(request.body), {
          'p_message': 'Need help',
          'p_phone': '',
          'p_email': '',
          'p_source': 'license',
          'p_android_id': null,
        });
      },
    );

    await provider.submit(
      message: 'Need help',
      phone: '',
      email: '',
      source: 'license',
    );
  });

  test('rejects a payload without id', () async {
    final provider = _providerReturning({'created_at': '2026-09-13T20:00:00Z'});

    await expectLater(
      provider.submit(
        message: 'Need help',
        phone: '',
        email: 'user@example.com',
        source: 'trial',
      ),
      throwsA(isA<FormatException>()),
    );
  });
}
