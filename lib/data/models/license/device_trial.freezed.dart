// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'device_trial.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DeviceTrial {

 DeviceTrialStatus get status;@JsonKey(name: 'server_now') DateTime get serverNow;@JsonKey(name: 'started_at') DateTime? get startedAt;@JsonKey(name: 'expires_at') DateTime? get expiresAt;@JsonKey(name: 'consumed_at') DateTime? get consumedAt;@JsonKey(name: 'newly_claimed') bool get newlyClaimed;
/// Create a copy of DeviceTrial
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DeviceTrialCopyWith<DeviceTrial> get copyWith => _$DeviceTrialCopyWithImpl<DeviceTrial>(this as DeviceTrial, _$identity);

  /// Serializes this DeviceTrial to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DeviceTrial&&(identical(other.status, status) || other.status == status)&&(identical(other.serverNow, serverNow) || other.serverNow == serverNow)&&(identical(other.startedAt, startedAt) || other.startedAt == startedAt)&&(identical(other.expiresAt, expiresAt) || other.expiresAt == expiresAt)&&(identical(other.consumedAt, consumedAt) || other.consumedAt == consumedAt)&&(identical(other.newlyClaimed, newlyClaimed) || other.newlyClaimed == newlyClaimed));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,status,serverNow,startedAt,expiresAt,consumedAt,newlyClaimed);

@override
String toString() {
  return 'DeviceTrial(status: $status, serverNow: $serverNow, startedAt: $startedAt, expiresAt: $expiresAt, consumedAt: $consumedAt, newlyClaimed: $newlyClaimed)';
}


}

/// @nodoc
abstract mixin class $DeviceTrialCopyWith<$Res>  {
  factory $DeviceTrialCopyWith(DeviceTrial value, $Res Function(DeviceTrial) _then) = _$DeviceTrialCopyWithImpl;
@useResult
$Res call({
 DeviceTrialStatus status,@JsonKey(name: 'server_now') DateTime serverNow,@JsonKey(name: 'started_at') DateTime? startedAt,@JsonKey(name: 'expires_at') DateTime? expiresAt,@JsonKey(name: 'consumed_at') DateTime? consumedAt,@JsonKey(name: 'newly_claimed') bool newlyClaimed
});




}
/// @nodoc
class _$DeviceTrialCopyWithImpl<$Res>
    implements $DeviceTrialCopyWith<$Res> {
  _$DeviceTrialCopyWithImpl(this._self, this._then);

  final DeviceTrial _self;
  final $Res Function(DeviceTrial) _then;

/// Create a copy of DeviceTrial
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? serverNow = null,Object? startedAt = freezed,Object? expiresAt = freezed,Object? consumedAt = freezed,Object? newlyClaimed = null,}) {
  return _then(DeviceTrial(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as DeviceTrialStatus,serverNow: null == serverNow ? _self.serverNow : serverNow // ignore: cast_nullable_to_non_nullable
as DateTime,startedAt: freezed == startedAt ? _self.startedAt : startedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,expiresAt: freezed == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime?,consumedAt: freezed == consumedAt ? _self.consumedAt : consumedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,newlyClaimed: null == newlyClaimed ? _self.newlyClaimed : newlyClaimed // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [DeviceTrial].
extension DeviceTrialPatterns on DeviceTrial {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DeviceTrial value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DeviceTrial() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DeviceTrial value)  $default,){
final _that = this;
switch (_that) {
case _DeviceTrial():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DeviceTrial value)?  $default,){
final _that = this;
switch (_that) {
case _DeviceTrial() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DeviceTrialStatus status, @JsonKey(name: 'server_now')  DateTime serverNow, @JsonKey(name: 'started_at')  DateTime? startedAt, @JsonKey(name: 'expires_at')  DateTime? expiresAt, @JsonKey(name: 'consumed_at')  DateTime? consumedAt, @JsonKey(name: 'newly_claimed')  bool newlyClaimed)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DeviceTrial() when $default != null:
return $default(_that.status,_that.serverNow,_that.startedAt,_that.expiresAt,_that.consumedAt,_that.newlyClaimed);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DeviceTrialStatus status, @JsonKey(name: 'server_now')  DateTime serverNow, @JsonKey(name: 'started_at')  DateTime? startedAt, @JsonKey(name: 'expires_at')  DateTime? expiresAt, @JsonKey(name: 'consumed_at')  DateTime? consumedAt, @JsonKey(name: 'newly_claimed')  bool newlyClaimed)  $default,) {final _that = this;
switch (_that) {
case _DeviceTrial():
return $default(_that.status,_that.serverNow,_that.startedAt,_that.expiresAt,_that.consumedAt,_that.newlyClaimed);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DeviceTrialStatus status, @JsonKey(name: 'server_now')  DateTime serverNow, @JsonKey(name: 'started_at')  DateTime? startedAt, @JsonKey(name: 'expires_at')  DateTime? expiresAt, @JsonKey(name: 'consumed_at')  DateTime? consumedAt, @JsonKey(name: 'newly_claimed')  bool newlyClaimed)?  $default,) {final _that = this;
switch (_that) {
case _DeviceTrial() when $default != null:
return $default(_that.status,_that.serverNow,_that.startedAt,_that.expiresAt,_that.consumedAt,_that.newlyClaimed);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DeviceTrial extends DeviceTrial {
  const _DeviceTrial({required this.status, @JsonKey(name: 'server_now') required this.serverNow, @JsonKey(name: 'started_at') this.startedAt, @JsonKey(name: 'expires_at') this.expiresAt, @JsonKey(name: 'consumed_at') this.consumedAt, @JsonKey(name: 'newly_claimed') this.newlyClaimed = false}): super._();
  factory _DeviceTrial.fromJson(Map<String, dynamic> json) => _$DeviceTrialFromJson(json);

@override final  DeviceTrialStatus status;
@override@JsonKey(name: 'server_now') final  DateTime serverNow;
@override@JsonKey(name: 'started_at') final  DateTime? startedAt;
@override@JsonKey(name: 'expires_at') final  DateTime? expiresAt;
@override@JsonKey(name: 'consumed_at') final  DateTime? consumedAt;
@override@JsonKey(name: 'newly_claimed') final  bool newlyClaimed;

/// Create a copy of DeviceTrial
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DeviceTrialCopyWith<_DeviceTrial> get copyWith => __$DeviceTrialCopyWithImpl<_DeviceTrial>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DeviceTrialToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _DeviceTrial&&(identical(other.status, status) || other.status == status)&&(identical(other.serverNow, serverNow) || other.serverNow == serverNow)&&(identical(other.startedAt, startedAt) || other.startedAt == startedAt)&&(identical(other.expiresAt, expiresAt) || other.expiresAt == expiresAt)&&(identical(other.consumedAt, consumedAt) || other.consumedAt == consumedAt)&&(identical(other.newlyClaimed, newlyClaimed) || other.newlyClaimed == newlyClaimed));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,status,serverNow,startedAt,expiresAt,consumedAt,newlyClaimed);

@override
String toString() {
  return 'DeviceTrial(status: $status, serverNow: $serverNow, startedAt: $startedAt, expiresAt: $expiresAt, consumedAt: $consumedAt, newlyClaimed: $newlyClaimed)';
}


}

/// @nodoc
abstract mixin class _$DeviceTrialCopyWith<$Res> implements $DeviceTrialCopyWith<$Res> {
  factory _$DeviceTrialCopyWith(_DeviceTrial value, $Res Function(_DeviceTrial) _then) = __$DeviceTrialCopyWithImpl;
@override @useResult
$Res call({
 DeviceTrialStatus status,@JsonKey(name: 'server_now') DateTime serverNow,@JsonKey(name: 'started_at') DateTime? startedAt,@JsonKey(name: 'expires_at') DateTime? expiresAt,@JsonKey(name: 'consumed_at') DateTime? consumedAt,@JsonKey(name: 'newly_claimed') bool newlyClaimed
});




}
/// @nodoc
class __$DeviceTrialCopyWithImpl<$Res>
    implements _$DeviceTrialCopyWith<$Res> {
  __$DeviceTrialCopyWithImpl(this._self, this._then);

  final _DeviceTrial _self;
  final $Res Function(_DeviceTrial) _then;

/// Create a copy of DeviceTrial
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? serverNow = null,Object? startedAt = freezed,Object? expiresAt = freezed,Object? consumedAt = freezed,Object? newlyClaimed = null,}) {
  return _then(_DeviceTrial(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as DeviceTrialStatus,serverNow: null == serverNow ? _self.serverNow : serverNow // ignore: cast_nullable_to_non_nullable
as DateTime,startedAt: freezed == startedAt ? _self.startedAt : startedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,expiresAt: freezed == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime?,consumedAt: freezed == consumedAt ? _self.consumedAt : consumedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,newlyClaimed: null == newlyClaimed ? _self.newlyClaimed : newlyClaimed // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
