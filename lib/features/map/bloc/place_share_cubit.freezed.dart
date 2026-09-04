// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'place_share_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PlaceShareState {

 bool get isSharing; bool get shareFailure;
/// Create a copy of PlaceShareState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlaceShareStateCopyWith<PlaceShareState> get copyWith => _$PlaceShareStateCopyWithImpl<PlaceShareState>(this as PlaceShareState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlaceShareState&&(identical(other.isSharing, isSharing) || other.isSharing == isSharing)&&(identical(other.shareFailure, shareFailure) || other.shareFailure == shareFailure));
}


@override
int get hashCode => Object.hash(runtimeType,isSharing,shareFailure);

@override
String toString() {
  return 'PlaceShareState(isSharing: $isSharing, shareFailure: $shareFailure)';
}


}

/// @nodoc
abstract mixin class $PlaceShareStateCopyWith<$Res>  {
  factory $PlaceShareStateCopyWith(PlaceShareState value, $Res Function(PlaceShareState) _then) = _$PlaceShareStateCopyWithImpl;
@useResult
$Res call({
 bool isSharing, bool shareFailure
});




}
/// @nodoc
class _$PlaceShareStateCopyWithImpl<$Res>
    implements $PlaceShareStateCopyWith<$Res> {
  _$PlaceShareStateCopyWithImpl(this._self, this._then);

  final PlaceShareState _self;
  final $Res Function(PlaceShareState) _then;

/// Create a copy of PlaceShareState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? isSharing = null,Object? shareFailure = null,}) {
  return _then(PlaceShareState(
isSharing: null == isSharing ? _self.isSharing : isSharing // ignore: cast_nullable_to_non_nullable
as bool,shareFailure: null == shareFailure ? _self.shareFailure : shareFailure // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [PlaceShareState].
extension PlaceShareStatePatterns on PlaceShareState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PlaceShareState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PlaceShareState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PlaceShareState value)  $default,){
final _that = this;
switch (_that) {
case _PlaceShareState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PlaceShareState value)?  $default,){
final _that = this;
switch (_that) {
case _PlaceShareState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool isSharing,  bool shareFailure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PlaceShareState() when $default != null:
return $default(_that.isSharing,_that.shareFailure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool isSharing,  bool shareFailure)  $default,) {final _that = this;
switch (_that) {
case _PlaceShareState():
return $default(_that.isSharing,_that.shareFailure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool isSharing,  bool shareFailure)?  $default,) {final _that = this;
switch (_that) {
case _PlaceShareState() when $default != null:
return $default(_that.isSharing,_that.shareFailure);case _:
  return null;

}
}

}

/// @nodoc


class _PlaceShareState implements PlaceShareState {
  const _PlaceShareState({this.isSharing = false, this.shareFailure = false});
  

@override@JsonKey() final  bool isSharing;
@override@JsonKey() final  bool shareFailure;

/// Create a copy of PlaceShareState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlaceShareStateCopyWith<_PlaceShareState> get copyWith => __$PlaceShareStateCopyWithImpl<_PlaceShareState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PlaceShareState&&(identical(other.isSharing, isSharing) || other.isSharing == isSharing)&&(identical(other.shareFailure, shareFailure) || other.shareFailure == shareFailure));
}


@override
int get hashCode => Object.hash(runtimeType,isSharing,shareFailure);

@override
String toString() {
  return 'PlaceShareState(isSharing: $isSharing, shareFailure: $shareFailure)';
}


}

/// @nodoc
abstract mixin class _$PlaceShareStateCopyWith<$Res> implements $PlaceShareStateCopyWith<$Res> {
  factory _$PlaceShareStateCopyWith(_PlaceShareState value, $Res Function(_PlaceShareState) _then) = __$PlaceShareStateCopyWithImpl;
@override @useResult
$Res call({
 bool isSharing, bool shareFailure
});




}
/// @nodoc
class __$PlaceShareStateCopyWithImpl<$Res>
    implements _$PlaceShareStateCopyWith<$Res> {
  __$PlaceShareStateCopyWithImpl(this._self, this._then);

  final _PlaceShareState _self;
  final $Res Function(_PlaceShareState) _then;

/// Create a copy of PlaceShareState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? isSharing = null,Object? shareFailure = null,}) {
  return _then(_PlaceShareState(
isSharing: null == isSharing ? _self.isSharing : isSharing // ignore: cast_nullable_to_non_nullable
as bool,shareFailure: null == shareFailure ? _self.shareFailure : shareFailure // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
