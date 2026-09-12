import 'package:paga_aqui/data/models/license/device_trial.dart';

abstract interface class DeviceTrialProvider {
  Future<DeviceTrial> getTrial(String androidId);

  Future<DeviceTrial> claimTrial(String androidId);

  Future<DeviceTrial> consumeTrial(String androidId);
}
