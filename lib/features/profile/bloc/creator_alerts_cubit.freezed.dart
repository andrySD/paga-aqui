// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'creator_alerts_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CreatorAlertsState {

 String? get userId; bool get hasAttention;
/// Create a copy of CreatorAlertsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CreatorAlertsStateCopyWith<CreatorAlertsState> get copyWith => _$CreatorAlertsStateCopyWithImpl<CreatorAlertsState>(this as CreatorAlertsState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CreatorAlertsState&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.hasAttention, hasAttention) || other.hasAttention == hasAttention));
}


@override
int get hashCode => Object.hash(runtimeType,userId,hasAttention);

@override
String toString() {
  return 'CreatorAlertsState(userId: $userId, hasAttention: $hasAttention)';
}


}

/// @nodoc
abstract mixin class $CreatorAlertsStateCopyWith<$Res>  {
  factory $CreatorAlertsStateCopyWith(CreatorAlertsState value, $Res Function(CreatorAlertsState) _then) = _$CreatorAlertsStateCopyWithImpl;
@useResult
$Res call({
 String? userId, bool hasAttention
});




}
/// @nodoc
class _$CreatorAlertsStateCopyWithImpl<$Res>
    implements $CreatorAlertsStateCopyWith<$Res> {
  _$CreatorAlertsStateCopyWithImpl(this._self, this._then);

  final CreatorAlertsState _self;
  final $Res Function(CreatorAlertsState) _then;

/// Create a copy of CreatorAlertsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? userId = freezed,Object? hasAttention = null,}) {
  return _then(CreatorAlertsState(
userId: freezed == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String?,hasAttention: null == hasAttention ? _self.hasAttention : hasAttention // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [CreatorAlertsState].
extension CreatorAlertsStatePatterns on CreatorAlertsState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CreatorAlertsState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CreatorAlertsState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CreatorAlertsState value)  $default,){
final _that = this;
switch (_that) {
case _CreatorAlertsState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CreatorAlertsState value)?  $default,){
final _that = this;
switch (_that) {
case _CreatorAlertsState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? userId,  bool hasAttention)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CreatorAlertsState() when $default != null:
return $default(_that.userId,_that.hasAttention);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? userId,  bool hasAttention)  $default,) {final _that = this;
switch (_that) {
case _CreatorAlertsState():
return $default(_that.userId,_that.hasAttention);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? userId,  bool hasAttention)?  $default,) {final _that = this;
switch (_that) {
case _CreatorAlertsState() when $default != null:
return $default(_that.userId,_that.hasAttention);case _:
  return null;

}
}

}

/// @nodoc


class _CreatorAlertsState implements CreatorAlertsState {
  const _CreatorAlertsState({this.userId, this.hasAttention = false});
  

@override final  String? userId;
@override@JsonKey() final  bool hasAttention;

/// Create a copy of CreatorAlertsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CreatorAlertsStateCopyWith<_CreatorAlertsState> get copyWith => __$CreatorAlertsStateCopyWithImpl<_CreatorAlertsState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CreatorAlertsState&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.hasAttention, hasAttention) || other.hasAttention == hasAttention));
}


@override
int get hashCode => Object.hash(runtimeType,userId,hasAttention);

@override
String toString() {
  return 'CreatorAlertsState(userId: $userId, hasAttention: $hasAttention)';
}


}

/// @nodoc
abstract mixin class _$CreatorAlertsStateCopyWith<$Res> implements $CreatorAlertsStateCopyWith<$Res> {
  factory _$CreatorAlertsStateCopyWith(_CreatorAlertsState value, $Res Function(_CreatorAlertsState) _then) = __$CreatorAlertsStateCopyWithImpl;
@override @useResult
$Res call({
 String? userId, bool hasAttention
});




}
/// @nodoc
class __$CreatorAlertsStateCopyWithImpl<$Res>
    implements _$CreatorAlertsStateCopyWith<$Res> {
  __$CreatorAlertsStateCopyWithImpl(this._self, this._then);

  final _CreatorAlertsState _self;
  final $Res Function(_CreatorAlertsState) _then;

/// Create a copy of CreatorAlertsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? userId = freezed,Object? hasAttention = null,}) {
  return _then(_CreatorAlertsState(
userId: freezed == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String?,hasAttention: null == hasAttention ? _self.hasAttention : hasAttention // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
