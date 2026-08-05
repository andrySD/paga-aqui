// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'union_state.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UnionStateInitial<T> _$UnionStateInitialFromJson<T>(
  Map<String, dynamic> json,
  T Function(Object? json) fromJsonT,
) => UnionStateInitial<T>($type: json['state'] as String?);

Map<String, dynamic> _$UnionStateInitialToJson<T>(
  UnionStateInitial<T> instance,
  Object? Function(T value) toJsonT,
) => <String, dynamic>{'state': instance.$type};

UnionStateLoading<T> _$UnionStateLoadingFromJson<T>(
  Map<String, dynamic> json,
  T Function(Object? json) fromJsonT,
) => UnionStateLoading<T>($type: json['state'] as String?);

Map<String, dynamic> _$UnionStateLoadingToJson<T>(
  UnionStateLoading<T> instance,
  Object? Function(T value) toJsonT,
) => <String, dynamic>{'state': instance.$type};

UnionStateError<T> _$UnionStateErrorFromJson<T>(
  Map<String, dynamic> json,
  T Function(Object? json) fromJsonT,
) => UnionStateError<T>(
  code: json['code'] as String?,
  message: json['message'] as String?,
  count: (json['count'] as num?)?.toInt() ?? 0,
  $type: json['state'] as String?,
);

Map<String, dynamic> _$UnionStateErrorToJson<T>(
  UnionStateError<T> instance,
  Object? Function(T value) toJsonT,
) => <String, dynamic>{
  'code': instance.code,
  'message': instance.message,
  'count': instance.count,
  'state': instance.$type,
};

UnionStateData<T> _$UnionStateDataFromJson<T>(
  Map<String, dynamic> json,
  T Function(Object? json) fromJsonT,
) =>
    UnionStateData<T>(fromJsonT(json['data']), $type: json['state'] as String?);

Map<String, dynamic> _$UnionStateDataToJson<T>(
  UnionStateData<T> instance,
  Object? Function(T value) toJsonT,
) => <String, dynamic>{'data': toJsonT(instance.data), 'state': instance.$type};

UnionStateEmpty<T> _$UnionStateEmptyFromJson<T>(
  Map<String, dynamic> json,
  T Function(Object? json) fromJsonT,
) => UnionStateEmpty<T>($type: json['state'] as String?);

Map<String, dynamic> _$UnionStateEmptyToJson<T>(
  UnionStateEmpty<T> instance,
  Object? Function(T value) toJsonT,
) => <String, dynamic>{'state': instance.$type};
