import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:paga_aqui/data/models/license/device_trial.dart';
import 'package:paga_aqui/data/providers/license/device_trial_supabase_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Map<String, dynamic> _activePayload({
  String status = 'active',
  String startedAt = '2026-09-12T12:00:00Z',
  String expiresAt = '2026-09-15T12:00:00Z',
  String serverNow = '2026-09-12T12:00:00Z',
  String? consumedAt,
  bool newlyClaimed = false,
}) {
  return <String, dynamic>{
    'status': status,
    'server_now': serverNow,
    'started_at': startedAt,
    'expires_at': expiresAt,
    'consumed_at': consumedAt,
    'newly_claimed': newlyClaimed,
  };
}

DeviceTrialSupabaseProvider _providerReturning(
  Object? payload, {
  void Function(http.Request request)? inspect,
}) {
  final httpClient = MockClient((request) async {
    inspect?.call(request);
    return http.Response(
      jsonEncode(payload),
      200,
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
  return DeviceTrialSupabaseProvider(client: client);
}

void main() {
  test(
    'parses active trial and sends the raw ID only as an RPC argument',
    () async {
      final provider = _providerReturning(
        _activePayload(newlyClaimed: true),
        inspect: (request) {
          expect(request.url.path, '/rest/v1/rpc/claim_device_trial');
          expect(jsonDecode(request.body), {'p_android_id': 'device-123'});
        },
      );

      final result = await provider.claimTrial('device-123');

      expect(result.status, DeviceTrialStatus.active);
      expect(result.remaining, const Duration(hours: 72));
      expect(result.remainingDays, 3);
      expect(result.newlyClaimed, isTrue);
    },
  );

  test('rejects a non-object RPC payload', () async {
    final provider = _providerReturning(<Object?>[]);

    await expectLater(
      provider.getTrial('device-123'),
      throwsA(isA<FormatException>()),
    );
  });

  test('rejects missing explicit timestamp fields', () async {
    final payload = _activePayload()..remove('consumed_at');
    final provider = _providerReturning(payload);

    await expectLater(
      provider.getTrial('device-123'),
      throwsA(isA<FormatException>()),
    );
  });

  test('rejects an incomplete trial window', () async {
    final payload = _activePayload()..['expires_at'] = null;
    final provider = _providerReturning(payload);

    await expectLater(
      provider.getTrial('device-123'),
      throwsA(isA<FormatException>()),
    );
  });

  test('rejects a trial window that is not exactly 72 hours', () async {
    final provider = _providerReturning(
      _activePayload(expiresAt: '2026-09-15T11:00:00Z'),
    );

    await expectLater(
      provider.getTrial('device-123'),
      throwsA(isA<FormatException>()),
    );
  });

  test('rejects active status at or after expiry', () async {
    final provider = _providerReturning(
      _activePayload(serverNow: '2026-09-15T12:00:00Z'),
    );

    await expectLater(
      provider.getTrial('device-123'),
      throwsA(isA<FormatException>()),
    );
  });

  test('claim cannot return unclaimed', () async {
    final provider = _providerReturning({
      'status': 'unclaimed',
      'server_now': '2026-09-12T12:00:00Z',
      'started_at': null,
      'expires_at': null,
      'consumed_at': null,
      'newly_claimed': false,
    });

    await expectLater(
      provider.claimTrial('device-123'),
      throwsA(isA<FormatException>()),
    );
  });

  test('consume cannot return a non-consumed state', () async {
    final provider = _providerReturning(_activePayload());

    await expectLater(
      provider.consumeTrial('device-123'),
      throwsA(isA<FormatException>()),
    );
  });
}
