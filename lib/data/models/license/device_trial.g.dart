// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'device_trial.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_DeviceTrial _$DeviceTrialFromJson(Map<String, dynamic> json) => _DeviceTrial(
  status: $enumDecode(_$DeviceTrialStatusEnumMap, json['status']),
  serverNow: DateTime.parse(json['server_now'] as String),
  startedAt: json['started_at'] == null
      ? null
      : DateTime.parse(json['started_at'] as String),
  expiresAt: json['expires_at'] == null
      ? null
      : DateTime.parse(json['expires_at'] as String),
  consumedAt: json['consumed_at'] == null
      ? null
      : DateTime.parse(json['consumed_at'] as String),
  newlyClaimed: json['newly_claimed'] as bool? ?? false,
);

Map<String, dynamic> _$DeviceTrialToJson(_DeviceTrial instance) =>
    <String, dynamic>{
      'status': _$DeviceTrialStatusEnumMap[instance.status]!,
      'server_now': instance.serverNow.toIso8601String(),
      'started_at': instance.startedAt?.toIso8601String(),
      'expires_at': instance.expiresAt?.toIso8601String(),
      'consumed_at': instance.consumedAt?.toIso8601String(),
      'newly_claimed': instance.newlyClaimed,
    };

const _$DeviceTrialStatusEnumMap = {
  DeviceTrialStatus.unclaimed: 'unclaimed',
  DeviceTrialStatus.active: 'active',
  DeviceTrialStatus.expired: 'expired',
  DeviceTrialStatus.consumed: 'consumed',
};
