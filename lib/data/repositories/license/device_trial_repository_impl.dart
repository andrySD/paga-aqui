import 'package:paga_aqui/core/platform/android_device_id.dart';
import 'package:paga_aqui/data/models/license/device_trial.dart';
import 'package:paga_aqui/data/providers/license/device_trial_provider.dart';
import 'package:paga_aqui/data/repositories/license/device_trial_repository.dart';

final class DeviceTrialRepositoryImpl implements DeviceTrialRepository {
  const DeviceTrialRepositoryImpl({
    required AndroidDeviceId deviceId,
    required DeviceTrialProvider provider,
  }) : _deviceId = deviceId,
       _provider = provider;

  final AndroidDeviceId _deviceId;
  final DeviceTrialProvider _provider;

  @override
  Future<DeviceTrial> getTrial() async {
    final androidId = await _deviceId.read();
    return _provider.getTrial(androidId);
  }

  @override
  Future<DeviceTrial> claimTrial() async {
    final androidId = await _deviceId.read();
    return _provider.claimTrial(androidId);
  }

  @override
  Future<DeviceTrial> consumeTrial() async {
    final androidId = await _deviceId.read();
    return _provider.consumeTrial(androidId);
  }
}
