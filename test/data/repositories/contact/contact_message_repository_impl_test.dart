import 'package:flutter_test/flutter_test.dart';
import 'package:paga_aqui/core/errors/app_error.dart';
import 'package:paga_aqui/core/platform/android_device_id.dart';
import 'package:paga_aqui/data/models/contact/contact_message_source.dart';
import 'package:paga_aqui/data/providers/contact/contact_message_provider.dart';
import 'package:paga_aqui/data/repositories/contact/contact_message_repository_impl.dart';

class _FakeDeviceId implements AndroidDeviceId {
  String value = 'device-123';
  Object? error;

  @override
  Future<String> read() async {
    if (error case final error?) throw error;
    return value;
  }
}

class _FakeProvider implements ContactMessageProvider {
  Object? error;
  final calls =
      <
        ({
          String message,
          String phone,
          String email,
          String source,
          String? androidId,
        })
      >[];

  @override
  Future<void> submit({
    required String message,
    required String phone,
    required String email,
    required String source,
    String? androidId,
  }) async {
    calls.add((
      message: message,
      phone: phone,
      email: email,
      source: source,
      androidId: androidId,
    ));
    if (error case final error?) throw error;
  }
}

ContactMessageRepositoryImpl _repository(
  _FakeProvider provider, {
  AndroidDeviceId? deviceId,
}) {
  return ContactMessageRepositoryImpl(
    provider,
    deviceId: deviceId ?? _FakeDeviceId(),
  );
}

void main() {
  test('signed-out submit forwards ANDROID_ID and source wire value', () async {
    final provider = _FakeProvider();
    final repository = _repository(provider);

    await repository.submit(
      message: 'Need help',
      phone: '+5351111111',
      email: '',
      source: ContactMessageSource.trial,
    );

    expect(provider.calls, hasLength(1));
    expect(provider.calls.single.source, 'trial');
    expect(provider.calls.single.email, '');
    expect(provider.calls.single.androidId, 'device-123');
  });

  test('still submits when ANDROID_ID cannot be read', () async {
    final provider = _FakeProvider();
    final repository = _repository(
      provider,
      deviceId: _FakeDeviceId()..error = const AndroidDeviceIdException(),
    );

    await repository.submit(
      message: 'Need help',
      phone: '',
      email: 'user@example.com',
      source: ContactMessageSource.license,
    );

    expect(provider.calls, hasLength(1));
    expect(provider.calls.single.androidId, isNull);
  });

  test(
    'maps provider failures to AppError and does not swallow them',
    () async {
      final provider = _FakeProvider()
        ..error = Exception('over_request_rate_limit');
      final repository = _repository(provider);

      await expectLater(
        repository.submit(
          message: 'Need help',
          phone: '',
          email: 'user@example.com',
          source: ContactMessageSource.profile,
        ),
        throwsA(AppError.overRequestRateLimit),
      );
      expect(provider.calls, hasLength(1));
      expect(provider.calls.single.androidId, 'device-123');
    },
  );

  test(
    'maps a network-like failure without treating it as already reported',
    () async {
      final provider = _FakeProvider()
        ..error = Exception('SocketException: failed');
      final repository = _repository(provider);

      await expectLater(
        repository.submit(
          message: 'Need help',
          phone: '+5351111111',
          email: '',
          source: ContactMessageSource.license,
        ),
        throwsA(AppError.networkFailed),
      );
    },
  );
}
