// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'delete_account_dialog_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DeleteAccountDialogState {

 bool get hidePlaces;
/// Create a copy of DeleteAccountDialogState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DeleteAccountDialogStateCopyWith<DeleteAccountDialogState> get copyWith => _$DeleteAccountDialogStateCopyWithImpl<DeleteAccountDialogState>(this as DeleteAccountDialogState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DeleteAccountDialogState&&(identical(other.hidePlaces, hidePlaces) || other.hidePlaces == hidePlaces));
}


@override
int get hashCode => Object.hash(runtimeType,hidePlaces);

@override
String toString() {
  return 'DeleteAccountDialogState(hidePlaces: $hidePlaces)';
}


}

/// @nodoc
abstract mixin class $DeleteAccountDialogStateCopyWith<$Res>  {
  factory $DeleteAccountDialogStateCopyWith(DeleteAccountDialogState value, $Res Function(DeleteAccountDialogState) _then) = _$DeleteAccountDialogStateCopyWithImpl;
@useResult
$Res call({
 bool hidePlaces
});




}
/// @nodoc
class _$DeleteAccountDialogStateCopyWithImpl<$Res>
    implements $DeleteAccountDialogStateCopyWith<$Res> {
  _$DeleteAccountDialogStateCopyWithImpl(this._self, this._then);

  final DeleteAccountDialogState _self;
  final $Res Function(DeleteAccountDialogState) _then;

/// Create a copy of DeleteAccountDialogState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? hidePlaces = null,}) {
  return _then(DeleteAccountDialogState(
hidePlaces: null == hidePlaces ? _self.hidePlaces : hidePlaces // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [DeleteAccountDialogState].
extension DeleteAccountDialogStatePatterns on DeleteAccountDialogState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DeleteAccountDialogState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DeleteAccountDialogState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DeleteAccountDialogState value)  $default,){
final _that = this;
switch (_that) {
case _DeleteAccountDialogState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DeleteAccountDialogState value)?  $default,){
final _that = this;
switch (_that) {
case _DeleteAccountDialogState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool hidePlaces)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DeleteAccountDialogState() when $default != null:
return $default(_that.hidePlaces);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool hidePlaces)  $default,) {final _that = this;
switch (_that) {
case _DeleteAccountDialogState():
return $default(_that.hidePlaces);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool hidePlaces)?  $default,) {final _that = this;
switch (_that) {
case _DeleteAccountDialogState() when $default != null:
return $default(_that.hidePlaces);case _:
  return null;

}
}

}

/// @nodoc


class _DeleteAccountDialogState implements DeleteAccountDialogState {
  const _DeleteAccountDialogState({this.hidePlaces = false});
  

@override@JsonKey() final  bool hidePlaces;

/// Create a copy of DeleteAccountDialogState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DeleteAccountDialogStateCopyWith<_DeleteAccountDialogState> get copyWith => __$DeleteAccountDialogStateCopyWithImpl<_DeleteAccountDialogState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _DeleteAccountDialogState&&(identical(other.hidePlaces, hidePlaces) || other.hidePlaces == hidePlaces));
}


@override
int get hashCode => Object.hash(runtimeType,hidePlaces);

@override
String toString() {
  return 'DeleteAccountDialogState(hidePlaces: $hidePlaces)';
}


}

/// @nodoc
abstract mixin class _$DeleteAccountDialogStateCopyWith<$Res> implements $DeleteAccountDialogStateCopyWith<$Res> {
  factory _$DeleteAccountDialogStateCopyWith(_DeleteAccountDialogState value, $Res Function(_DeleteAccountDialogState) _then) = __$DeleteAccountDialogStateCopyWithImpl;
@override @useResult
$Res call({
 bool hidePlaces
});




}
/// @nodoc
class __$DeleteAccountDialogStateCopyWithImpl<$Res>
    implements _$DeleteAccountDialogStateCopyWith<$Res> {
  __$DeleteAccountDialogStateCopyWithImpl(this._self, this._then);

  final _DeleteAccountDialogState _self;
  final $Res Function(_DeleteAccountDialogState) _then;

/// Create a copy of DeleteAccountDialogState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? hidePlaces = null,}) {
  return _then(_DeleteAccountDialogState(
hidePlaces: null == hidePlaces ? _self.hidePlaces : hidePlaces // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
