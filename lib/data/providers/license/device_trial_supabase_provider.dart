import 'package:paga_aqui/data/models/license/device_trial.dart';
import 'package:paga_aqui/data/providers/license/device_trial_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final class DeviceTrialSupabaseProvider implements DeviceTrialProvider {
  DeviceTrialSupabaseProvider({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  @override
  Future<DeviceTrial> getTrial(String androidId) =>
      _call('get_device_trial', androidId);

  @override
  Future<DeviceTrial> claimTrial(String androidId) async {
    final trial = await _call('claim_device_trial', androidId);
    if (trial.status == DeviceTrialStatus.unclaimed) {
      throw const FormatException(
        'claim_device_trial returned unclaimed state',
      );
    }
    return trial;
  }

  @override
  Future<DeviceTrial> consumeTrial(String androidId) async {
    final trial = await _call('consume_device_trial', androidId);
    if (trial.status != DeviceTrialStatus.consumed) {
      throw const FormatException(
        'consume_device_trial did not return consumed state',
      );
    }
    return trial;
  }

  Future<DeviceTrial> _call(String functionName, String androidId) async {
    final raw = await _client.rpc(
      functionName,
      params: <String, dynamic>{'p_android_id': androidId},
    );
    if (raw is! Map) {
      throw FormatException('$functionName returned an unexpected shape');
    }

    final json = Map<String, dynamic>.from(raw);
    const requiredKeys = {
      'status',
      'server_now',
      'started_at',
      'expires_at',
      'consumed_at',
      'newly_claimed',
    };
    if (!json.keys.toSet().containsAll(requiredKeys)) {
      throw FormatException('$functionName returned an incomplete payload');
    }

    final trial = DeviceTrial.fromJson(json);
    _validate(functionName, trial);
    return trial;
  }

  void _validate(String functionName, DeviceTrial trial) {
    final startedAt = trial.startedAt;
    final expiresAt = trial.expiresAt;

    if (!trial.serverNow.isUtc ||
        (startedAt != null && !startedAt.isUtc) ||
        (expiresAt != null && !expiresAt.isUtc) ||
        (trial.consumedAt != null && !trial.consumedAt!.isUtc)) {
      throw FormatException('$functionName returned a non-UTC timestamp');
    }
    if ((startedAt == null) != (expiresAt == null)) {
      throw FormatException(
        '$functionName returned an incomplete trial window',
      );
    }
    if (startedAt != null &&
        expiresAt!.difference(startedAt) != const Duration(hours: 72)) {
      throw FormatException('$functionName returned an invalid trial window');
    }

    switch (trial.status) {
      case DeviceTrialStatus.unclaimed:
        if (startedAt != null ||
            trial.consumedAt != null ||
            trial.newlyClaimed) {
          throw FormatException(
            '$functionName returned invalid unclaimed state',
          );
        }
        break;
      case DeviceTrialStatus.active:
        if (expiresAt == null ||
            startedAt!.isAfter(trial.serverNow) ||
            !expiresAt.isAfter(trial.serverNow) ||
            trial.consumedAt != null) {
          throw FormatException('$functionName returned invalid active state');
        }
        break;
      case DeviceTrialStatus.expired:
        if (expiresAt == null ||
            startedAt!.isAfter(trial.serverNow) ||
            expiresAt.isAfter(trial.serverNow) ||
            trial.consumedAt != null ||
            trial.newlyClaimed) {
          throw FormatException('$functionName returned invalid expired state');
        }
        break;
      case DeviceTrialStatus.consumed:
        if (trial.consumedAt == null || trial.newlyClaimed) {
          throw FormatException(
            '$functionName returned invalid consumed state',
          );
        }
        break;
    }

    if (trial.newlyClaimed && trial.status != DeviceTrialStatus.active) {
      throw FormatException('$functionName returned invalid claim metadata');
    }
  }
}
