// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'location_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$LocationEvent {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LocationEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'LocationEvent()';
}


}

/// @nodoc
class $LocationEventCopyWith<$Res>  {
$LocationEventCopyWith(LocationEvent _, $Res Function(LocationEvent) __);
}


/// Adds pattern-matching-related methods to [LocationEvent].
extension LocationEventPatterns on LocationEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( _LocationEventLocateRequested value)?  locateRequested,TResult Function( _LocationEventRationaleAccepted value)?  rationaleAccepted,TResult Function( _LocationEventRationaleDismissed value)?  rationaleDismissed,TResult Function( _LocationEventPromptHandled value)?  promptHandled,required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LocationEventLocateRequested() when locateRequested != null:
return locateRequested(_that);case _LocationEventRationaleAccepted() when rationaleAccepted != null:
return rationaleAccepted(_that);case _LocationEventRationaleDismissed() when rationaleDismissed != null:
return rationaleDismissed(_that);case _LocationEventPromptHandled() when promptHandled != null:
return promptHandled(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( _LocationEventLocateRequested value)  locateRequested,required TResult Function( _LocationEventRationaleAccepted value)  rationaleAccepted,required TResult Function( _LocationEventRationaleDismissed value)  rationaleDismissed,required TResult Function( _LocationEventPromptHandled value)  promptHandled,}){
final _that = this;
switch (_that) {
case _LocationEventLocateRequested():
return locateRequested(_that);case _LocationEventRationaleAccepted():
return rationaleAccepted(_that);case _LocationEventRationaleDismissed():
return rationaleDismissed(_that);case _LocationEventPromptHandled():
return promptHandled(_that);case _:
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( _LocationEventLocateRequested value)?  locateRequested,TResult? Function( _LocationEventRationaleAccepted value)?  rationaleAccepted,TResult? Function( _LocationEventRationaleDismissed value)?  rationaleDismissed,TResult? Function( _LocationEventPromptHandled value)?  promptHandled,}){
final _that = this;
switch (_that) {
case _LocationEventLocateRequested() when locateRequested != null:
return locateRequested(_that);case _LocationEventRationaleAccepted() when rationaleAccepted != null:
return rationaleAccepted(_that);case _LocationEventRationaleDismissed() when rationaleDismissed != null:
return rationaleDismissed(_that);case _LocationEventPromptHandled() when promptHandled != null:
return promptHandled(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  locateRequested,TResult Function()?  rationaleAccepted,TResult Function()?  rationaleDismissed,TResult Function()?  promptHandled,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LocationEventLocateRequested() when locateRequested != null:
return locateRequested();case _LocationEventRationaleAccepted() when rationaleAccepted != null:
return rationaleAccepted();case _LocationEventRationaleDismissed() when rationaleDismissed != null:
return rationaleDismissed();case _LocationEventPromptHandled() when promptHandled != null:
return promptHandled();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  locateRequested,required TResult Function()  rationaleAccepted,required TResult Function()  rationaleDismissed,required TResult Function()  promptHandled,}) {final _that = this;
switch (_that) {
case _LocationEventLocateRequested():
return locateRequested();case _LocationEventRationaleAccepted():
return rationaleAccepted();case _LocationEventRationaleDismissed():
return rationaleDismissed();case _LocationEventPromptHandled():
return promptHandled();case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  locateRequested,TResult? Function()?  rationaleAccepted,TResult? Function()?  rationaleDismissed,TResult? Function()?  promptHandled,}) {final _that = this;
switch (_that) {
case _LocationEventLocateRequested() when locateRequested != null:
return locateRequested();case _LocationEventRationaleAccepted() when rationaleAccepted != null:
return rationaleAccepted();case _LocationEventRationaleDismissed() when rationaleDismissed != null:
return rationaleDismissed();case _LocationEventPromptHandled() when promptHandled != null:
return promptHandled();case _:
  return null;

}
}

}

/// @nodoc


class _LocationEventLocateRequested implements LocationEvent {
  const _LocationEventLocateRequested();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LocationEventLocateRequested);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'LocationEvent.locateRequested()';
}


}




/// @nodoc


class _LocationEventRationaleAccepted implements LocationEvent {
  const _LocationEventRationaleAccepted();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LocationEventRationaleAccepted);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'LocationEvent.rationaleAccepted()';
}


}




/// @nodoc


class _LocationEventRationaleDismissed implements LocationEvent {
  const _LocationEventRationaleDismissed();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LocationEventRationaleDismissed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'LocationEvent.rationaleDismissed()';
}


}




/// @nodoc


class _LocationEventPromptHandled implements LocationEvent {
  const _LocationEventPromptHandled();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LocationEventPromptHandled);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'LocationEvent.promptHandled()';
}


}




/// @nodoc
mixin _$LocationState {

 UnionState<UserLocation> get locate; LocationPrompt get prompt;
/// Create a copy of LocationState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LocationStateCopyWith<LocationState> get copyWith => _$LocationStateCopyWithImpl<LocationState>(this as LocationState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LocationState&&(identical(other.locate, locate) || other.locate == locate)&&(identical(other.prompt, prompt) || other.prompt == prompt));
}


@override
int get hashCode => Object.hash(runtimeType,locate,prompt);

@override
String toString() {
  return 'LocationState(locate: $locate, prompt: $prompt)';
}


}

/// @nodoc
abstract mixin class $LocationStateCopyWith<$Res>  {
  factory $LocationStateCopyWith(LocationState value, $Res Function(LocationState) _then) = _$LocationStateCopyWithImpl;
@useResult
$Res call({
 UnionState<UserLocation> locate, LocationPrompt prompt
});


$UnionStateCopyWith<UserLocation, $Res> get locate;

}
/// @nodoc
class _$LocationStateCopyWithImpl<$Res>
    implements $LocationStateCopyWith<$Res> {
  _$LocationStateCopyWithImpl(this._self, this._then);

  final LocationState _self;
  final $Res Function(LocationState) _then;

/// Create a copy of LocationState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? locate = null,Object? prompt = null,}) {
  return _then(LocationState(
locate: null == locate ? _self.locate : locate // ignore: cast_nullable_to_non_nullable
as UnionState<UserLocation>,prompt: null == prompt ? _self.prompt : prompt // ignore: cast_nullable_to_non_nullable
as LocationPrompt,
  ));
}
/// Create a copy of LocationState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UnionStateCopyWith<UserLocation, $Res> get locate {
  
  return $UnionStateCopyWith<UserLocation, $Res>(_self.locate, (value) {
    return _then(_self.copyWith(locate: value));
  });
}
}


/// Adds pattern-matching-related methods to [LocationState].
extension LocationStatePatterns on LocationState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LocationState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LocationState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LocationState value)  $default,){
final _that = this;
switch (_that) {
case _LocationState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LocationState value)?  $default,){
final _that = this;
switch (_that) {
case _LocationState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( UnionState<UserLocation> locate,  LocationPrompt prompt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LocationState() when $default != null:
return $default(_that.locate,_that.prompt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( UnionState<UserLocation> locate,  LocationPrompt prompt)  $default,) {final _that = this;
switch (_that) {
case _LocationState():
return $default(_that.locate,_that.prompt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( UnionState<UserLocation> locate,  LocationPrompt prompt)?  $default,) {final _that = this;
switch (_that) {
case _LocationState() when $default != null:
return $default(_that.locate,_that.prompt);case _:
  return null;

}
}

}

/// @nodoc


class _LocationState extends LocationState {
  const _LocationState({this.locate = const UnionState<UserLocation>.initial(), this.prompt = LocationPrompt.none}): super._();
  

@override@JsonKey() final  UnionState<UserLocation> locate;
@override@JsonKey() final  LocationPrompt prompt;

/// Create a copy of LocationState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LocationStateCopyWith<_LocationState> get copyWith => __$LocationStateCopyWithImpl<_LocationState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LocationState&&(identical(other.locate, locate) || other.locate == locate)&&(identical(other.prompt, prompt) || other.prompt == prompt));
}


@override
int get hashCode => Object.hash(runtimeType,locate,prompt);

@override
String toString() {
  return 'LocationState(locate: $locate, prompt: $prompt)';
}


}

/// @nodoc
abstract mixin class _$LocationStateCopyWith<$Res> implements $LocationStateCopyWith<$Res> {
  factory _$LocationStateCopyWith(_LocationState value, $Res Function(_LocationState) _then) = __$LocationStateCopyWithImpl;
@override @useResult
$Res call({
 UnionState<UserLocation> locate, LocationPrompt prompt
});


@override $UnionStateCopyWith<UserLocation, $Res> get locate;

}
/// @nodoc
class __$LocationStateCopyWithImpl<$Res>
    implements _$LocationStateCopyWith<$Res> {
  __$LocationStateCopyWithImpl(this._self, this._then);

  final _LocationState _self;
  final $Res Function(_LocationState) _then;

/// Create a copy of LocationState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? locate = null,Object? prompt = null,}) {
  return _then(_LocationState(
locate: null == locate ? _self.locate : locate // ignore: cast_nullable_to_non_nullable
as UnionState<UserLocation>,prompt: null == prompt ? _self.prompt : prompt // ignore: cast_nullable_to_non_nullable
as LocationPrompt,
  ));
}

/// Create a copy of LocationState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UnionStateCopyWith<UserLocation, $Res> get locate {
  
  return $UnionStateCopyWith<UserLocation, $Res>(_self.locate, (value) {
    return _then(_self.copyWith(locate: value));
  });
}
}

// dart format on
