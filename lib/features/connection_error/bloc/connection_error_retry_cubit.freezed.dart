// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'connection_error_retry_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ConnectionErrorRetryState {

 bool get isBusy;
/// Create a copy of ConnectionErrorRetryState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ConnectionErrorRetryStateCopyWith<ConnectionErrorRetryState> get copyWith => _$ConnectionErrorRetryStateCopyWithImpl<ConnectionErrorRetryState>(this as ConnectionErrorRetryState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ConnectionErrorRetryState&&(identical(other.isBusy, isBusy) || other.isBusy == isBusy));
}


@override
int get hashCode => Object.hash(runtimeType,isBusy);

@override
String toString() {
  return 'ConnectionErrorRetryState(isBusy: $isBusy)';
}


}

/// @nodoc
abstract mixin class $ConnectionErrorRetryStateCopyWith<$Res>  {
  factory $ConnectionErrorRetryStateCopyWith(ConnectionErrorRetryState value, $Res Function(ConnectionErrorRetryState) _then) = _$ConnectionErrorRetryStateCopyWithImpl;
@useResult
$Res call({
 bool isBusy
});




}
/// @nodoc
class _$ConnectionErrorRetryStateCopyWithImpl<$Res>
    implements $ConnectionErrorRetryStateCopyWith<$Res> {
  _$ConnectionErrorRetryStateCopyWithImpl(this._self, this._then);

  final ConnectionErrorRetryState _self;
  final $Res Function(ConnectionErrorRetryState) _then;

/// Create a copy of ConnectionErrorRetryState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? isBusy = null,}) {
  return _then(ConnectionErrorRetryState(
isBusy: null == isBusy ? _self.isBusy : isBusy // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ConnectionErrorRetryState].
extension ConnectionErrorRetryStatePatterns on ConnectionErrorRetryState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ConnectionErrorRetryState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ConnectionErrorRetryState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ConnectionErrorRetryState value)  $default,){
final _that = this;
switch (_that) {
case _ConnectionErrorRetryState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ConnectionErrorRetryState value)?  $default,){
final _that = this;
switch (_that) {
case _ConnectionErrorRetryState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool isBusy)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ConnectionErrorRetryState() when $default != null:
return $default(_that.isBusy);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool isBusy)  $default,) {final _that = this;
switch (_that) {
case _ConnectionErrorRetryState():
return $default(_that.isBusy);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool isBusy)?  $default,) {final _that = this;
switch (_that) {
case _ConnectionErrorRetryState() when $default != null:
return $default(_that.isBusy);case _:
  return null;

}
}

}

/// @nodoc


class _ConnectionErrorRetryState implements ConnectionErrorRetryState {
  const _ConnectionErrorRetryState({this.isBusy = false});
  

@override@JsonKey() final  bool isBusy;

/// Create a copy of ConnectionErrorRetryState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ConnectionErrorRetryStateCopyWith<_ConnectionErrorRetryState> get copyWith => __$ConnectionErrorRetryStateCopyWithImpl<_ConnectionErrorRetryState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ConnectionErrorRetryState&&(identical(other.isBusy, isBusy) || other.isBusy == isBusy));
}


@override
int get hashCode => Object.hash(runtimeType,isBusy);

@override
String toString() {
  return 'ConnectionErrorRetryState(isBusy: $isBusy)';
}


}

/// @nodoc
abstract mixin class _$ConnectionErrorRetryStateCopyWith<$Res> implements $ConnectionErrorRetryStateCopyWith<$Res> {
  factory _$ConnectionErrorRetryStateCopyWith(_ConnectionErrorRetryState value, $Res Function(_ConnectionErrorRetryState) _then) = __$ConnectionErrorRetryStateCopyWithImpl;
@override @useResult
$Res call({
 bool isBusy
});




}
/// @nodoc
class __$ConnectionErrorRetryStateCopyWithImpl<$Res>
    implements _$ConnectionErrorRetryStateCopyWith<$Res> {
  __$ConnectionErrorRetryStateCopyWithImpl(this._self, this._then);

  final _ConnectionErrorRetryState _self;
  final $Res Function(_ConnectionErrorRetryState) _then;

/// Create a copy of ConnectionErrorRetryState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? isBusy = null,}) {
  return _then(_ConnectionErrorRetryState(
isBusy: null == isBusy ? _self.isBusy : isBusy // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
