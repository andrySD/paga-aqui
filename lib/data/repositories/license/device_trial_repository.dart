import 'package:paga_aqui/data/models/license/device_trial.dart';

abstract interface class DeviceTrialRepository {
  Future<DeviceTrial> getTrial();

  Future<DeviceTrial> claimTrial();

  Future<DeviceTrial> consumeTrial();
}
