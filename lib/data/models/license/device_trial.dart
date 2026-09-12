import 'package:freezed_annotation/freezed_annotation.dart';

part 'device_trial.freezed.dart';
part 'device_trial.g.dart';

enum DeviceTrialStatus { unclaimed, active, expired, consumed }

@freezed
abstract class DeviceTrial with _$DeviceTrial {
  const factory DeviceTrial({
    required DeviceTrialStatus status,
    @JsonKey(name: 'server_now') required DateTime serverNow,
    @JsonKey(name: 'started_at') DateTime? startedAt,
    @JsonKey(name: 'expires_at') DateTime? expiresAt,
    @JsonKey(name: 'consumed_at') DateTime? consumedAt,
    @Default(false) @JsonKey(name: 'newly_claimed') bool newlyClaimed,
  }) = _DeviceTrial;

  const DeviceTrial._();

  factory DeviceTrial.fromJson(Map<String, dynamic> json) =>
      _$DeviceTrialFromJson(json);

  Duration get remaining {
    final expiry = expiresAt;
    if (status != DeviceTrialStatus.active || expiry == null) {
      return Duration.zero;
    }
    final value = expiry.difference(serverNow);
    return value.isNegative ? Duration.zero : value;
  }

  int get remainingDays {
    final value = remaining;
    if (value == Duration.zero) return 0;
    final dayMicros = const Duration(days: 1).inMicroseconds;
    return (value.inMicroseconds + dayMicros - 1) ~/ dayMicros;
  }
}
