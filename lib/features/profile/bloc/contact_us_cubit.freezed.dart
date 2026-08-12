// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'contact_us_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ContactUsState {

 bool get isExpanded; bool get isLaunching; ContactUsChannel? get launchFailure;
/// Create a copy of ContactUsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ContactUsStateCopyWith<ContactUsState> get copyWith => _$ContactUsStateCopyWithImpl<ContactUsState>(this as ContactUsState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ContactUsState&&(identical(other.isExpanded, isExpanded) || other.isExpanded == isExpanded)&&(identical(other.isLaunching, isLaunching) || other.isLaunching == isLaunching)&&(identical(other.launchFailure, launchFailure) || other.launchFailure == launchFailure));
}


@override
int get hashCode => Object.hash(runtimeType,isExpanded,isLaunching,launchFailure);

@override
String toString() {
  return 'ContactUsState(isExpanded: $isExpanded, isLaunching: $isLaunching, launchFailure: $launchFailure)';
}


}

/// @nodoc
abstract mixin class $ContactUsStateCopyWith<$Res>  {
  factory $ContactUsStateCopyWith(ContactUsState value, $Res Function(ContactUsState) _then) = _$ContactUsStateCopyWithImpl;
@useResult
$Res call({
 bool isExpanded, bool isLaunching, ContactUsChannel? launchFailure
});




}
/// @nodoc
class _$ContactUsStateCopyWithImpl<$Res>
    implements $ContactUsStateCopyWith<$Res> {
  _$ContactUsStateCopyWithImpl(this._self, this._then);

  final ContactUsState _self;
  final $Res Function(ContactUsState) _then;

/// Create a copy of ContactUsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? isExpanded = null,Object? isLaunching = null,Object? launchFailure = freezed,}) {
  return _then(ContactUsState(
isExpanded: null == isExpanded ? _self.isExpanded : isExpanded // ignore: cast_nullable_to_non_nullable
as bool,isLaunching: null == isLaunching ? _self.isLaunching : isLaunching // ignore: cast_nullable_to_non_nullable
as bool,launchFailure: freezed == launchFailure ? _self.launchFailure : launchFailure // ignore: cast_nullable_to_non_nullable
as ContactUsChannel?,
  ));
}

}


/// Adds pattern-matching-related methods to [ContactUsState].
extension ContactUsStatePatterns on ContactUsState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ContactUsState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ContactUsState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ContactUsState value)  $default,){
final _that = this;
switch (_that) {
case _ContactUsState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ContactUsState value)?  $default,){
final _that = this;
switch (_that) {
case _ContactUsState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool isExpanded,  bool isLaunching,  ContactUsChannel? launchFailure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ContactUsState() when $default != null:
return $default(_that.isExpanded,_that.isLaunching,_that.launchFailure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool isExpanded,  bool isLaunching,  ContactUsChannel? launchFailure)  $default,) {final _that = this;
switch (_that) {
case _ContactUsState():
return $default(_that.isExpanded,_that.isLaunching,_that.launchFailure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool isExpanded,  bool isLaunching,  ContactUsChannel? launchFailure)?  $default,) {final _that = this;
switch (_that) {
case _ContactUsState() when $default != null:
return $default(_that.isExpanded,_that.isLaunching,_that.launchFailure);case _:
  return null;

}
}

}

/// @nodoc


class _ContactUsState implements ContactUsState {
  const _ContactUsState({this.isExpanded = false, this.isLaunching = false, this.launchFailure});
  

@override@JsonKey() final  bool isExpanded;
@override@JsonKey() final  bool isLaunching;
@override final  ContactUsChannel? launchFailure;

/// Create a copy of ContactUsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ContactUsStateCopyWith<_ContactUsState> get copyWith => __$ContactUsStateCopyWithImpl<_ContactUsState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ContactUsState&&(identical(other.isExpanded, isExpanded) || other.isExpanded == isExpanded)&&(identical(other.isLaunching, isLaunching) || other.isLaunching == isLaunching)&&(identical(other.launchFailure, launchFailure) || other.launchFailure == launchFailure));
}


@override
int get hashCode => Object.hash(runtimeType,isExpanded,isLaunching,launchFailure);

@override
String toString() {
  return 'ContactUsState(isExpanded: $isExpanded, isLaunching: $isLaunching, launchFailure: $launchFailure)';
}


}

/// @nodoc
abstract mixin class _$ContactUsStateCopyWith<$Res> implements $ContactUsStateCopyWith<$Res> {
  factory _$ContactUsStateCopyWith(_ContactUsState value, $Res Function(_ContactUsState) _then) = __$ContactUsStateCopyWithImpl;
@override @useResult
$Res call({
 bool isExpanded, bool isLaunching, ContactUsChannel? launchFailure
});




}
/// @nodoc
class __$ContactUsStateCopyWithImpl<$Res>
    implements _$ContactUsStateCopyWith<$Res> {
  __$ContactUsStateCopyWithImpl(this._self, this._then);

  final _ContactUsState _self;
  final $Res Function(_ContactUsState) _then;

/// Create a copy of ContactUsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? isExpanded = null,Object? isLaunching = null,Object? launchFailure = freezed,}) {
  return _then(_ContactUsState(
isExpanded: null == isExpanded ? _self.isExpanded : isExpanded // ignore: cast_nullable_to_non_nullable
as bool,isLaunching: null == isLaunching ? _self.isLaunching : isLaunching // ignore: cast_nullable_to_non_nullable
as bool,launchFailure: freezed == launchFailure ? _self.launchFailure : launchFailure // ignore: cast_nullable_to_non_nullable
as ContactUsChannel?,
  ));
}


}

// dart format on
