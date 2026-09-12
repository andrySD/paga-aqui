import 'package:flutter_test/flutter_test.dart';
import 'package:paga_aqui/core/platform/android_device_id.dart';
import 'package:paga_aqui/data/models/license/device_trial.dart';
import 'package:paga_aqui/data/providers/license/device_trial_provider.dart';
import 'package:paga_aqui/data/repositories/license/device_trial_repository_impl.dart';

DeviceTrial _unclaimed() => DeviceTrial(
  status: DeviceTrialStatus.unclaimed,
  serverNow: DateTime.utc(2026, 9, 12),
);

class _FakeDeviceId implements AndroidDeviceId {
  String value = 'device-id';
  Object? error;
  int calls = 0;

  @override
  Future<String> read() async {
    calls++;
    if (error case final error?) throw error;
    return value;
  }
}

class _RecordingProvider implements DeviceTrialProvider {
  final ids = <String>[];

  @override
  Future<DeviceTrial> claimTrial(String androidId) async {
    ids.add(androidId);
    return _unclaimed();
  }

  @override
  Future<DeviceTrial> consumeTrial(String androidId) async {
    ids.add(androidId);
    return _unclaimed();
  }

  @override
  Future<DeviceTrial> getTrial(String androidId) async {
    ids.add(androidId);
    return _unclaimed();
  }
}

void main() {
  test('reads ANDROID_ID afresh for every server operation', () async {
    final deviceId = _FakeDeviceId();
    final provider = _RecordingProvider();
    final repository = DeviceTrialRepositoryImpl(
      deviceId: deviceId,
      provider: provider,
    );

    await repository.getTrial();
    deviceId.value = 'changed-device-id';
    await repository.claimTrial();
    await repository.consumeTrial();

    expect(deviceId.calls, 3);
    expect(provider.ids, [
      'device-id',
      'changed-device-id',
      'changed-device-id',
    ]);
  });

  test('never calls Supabase when ANDROID_ID cannot be read', () async {
    final deviceId = _FakeDeviceId()..error = const AndroidDeviceIdException();
    final provider = _RecordingProvider();
    final repository = DeviceTrialRepositoryImpl(
      deviceId: deviceId,
      provider: provider,
    );

    await expectLater(
      repository.consumeTrial(),
      throwsA(isA<AndroidDeviceIdException>()),
    );
    expect(provider.ids, isEmpty);
  });
}
