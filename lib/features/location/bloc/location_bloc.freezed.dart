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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( _LocationEventLocateRequested value)?  locateRequested,TResult Function( _LocationEventRationaleAccepted value)?  rationaleAccepted,TResult Function( _LocationEventRationaleDismissed value)?  rationaleDismissed,TResult Function( _LocationEventTrackingStopped value)?  trackingStopped,TResult Function( _LocationEventPromptHandled value)?  promptHandled,TResult Function( _LocationEventPositionChanged value)?  positionChanged,TResult Function( _LocationEventTrackingFailed value)?  trackingFailed,required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LocationEventLocateRequested() when locateRequested != null:
return locateRequested(_that);case _LocationEventRationaleAccepted() when rationaleAccepted != null:
return rationaleAccepted(_that);case _LocationEventRationaleDismissed() when rationaleDismissed != null:
return rationaleDismissed(_that);case _LocationEventTrackingStopped() when trackingStopped != null:
return trackingStopped(_that);case _LocationEventPromptHandled() when promptHandled != null:
return promptHandled(_that);case _LocationEventPositionChanged() when positionChanged != null:
return positionChanged(_that);case _LocationEventTrackingFailed() when trackingFailed != null:
return trackingFailed(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( _LocationEventLocateRequested value)  locateRequested,required TResult Function( _LocationEventRationaleAccepted value)  rationaleAccepted,required TResult Function( _LocationEventRationaleDismissed value)  rationaleDismissed,required TResult Function( _LocationEventTrackingStopped value)  trackingStopped,required TResult Function( _LocationEventPromptHandled value)  promptHandled,required TResult Function( _LocationEventPositionChanged value)  positionChanged,required TResult Function( _LocationEventTrackingFailed value)  trackingFailed,}){
final _that = this;
switch (_that) {
case _LocationEventLocateRequested():
return locateRequested(_that);case _LocationEventRationaleAccepted():
return rationaleAccepted(_that);case _LocationEventRationaleDismissed():
return rationaleDismissed(_that);case _LocationEventTrackingStopped():
return trackingStopped(_that);case _LocationEventPromptHandled():
return promptHandled(_that);case _LocationEventPositionChanged():
return positionChanged(_that);case _LocationEventTrackingFailed():
return trackingFailed(_that);case _:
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( _LocationEventLocateRequested value)?  locateRequested,TResult? Function( _LocationEventRationaleAccepted value)?  rationaleAccepted,TResult? Function( _LocationEventRationaleDismissed value)?  rationaleDismissed,TResult? Function( _LocationEventTrackingStopped value)?  trackingStopped,TResult? Function( _LocationEventPromptHandled value)?  promptHandled,TResult? Function( _LocationEventPositionChanged value)?  positionChanged,TResult? Function( _LocationEventTrackingFailed value)?  trackingFailed,}){
final _that = this;
switch (_that) {
case _LocationEventLocateRequested() when locateRequested != null:
return locateRequested(_that);case _LocationEventRationaleAccepted() when rationaleAccepted != null:
return rationaleAccepted(_that);case _LocationEventRationaleDismissed() when rationaleDismissed != null:
return rationaleDismissed(_that);case _LocationEventTrackingStopped() when trackingStopped != null:
return trackingStopped(_that);case _LocationEventPromptHandled() when promptHandled != null:
return promptHandled(_that);case _LocationEventPositionChanged() when positionChanged != null:
return positionChanged(_that);case _LocationEventTrackingFailed() when trackingFailed != null:
return trackingFailed(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  locateRequested,TResult Function()?  rationaleAccepted,TResult Function()?  rationaleDismissed,TResult Function()?  trackingStopped,TResult Function()?  promptHandled,TResult Function( UserLocation location)?  positionChanged,TResult Function( String? code)?  trackingFailed,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LocationEventLocateRequested() when locateRequested != null:
return locateRequested();case _LocationEventRationaleAccepted() when rationaleAccepted != null:
return rationaleAccepted();case _LocationEventRationaleDismissed() when rationaleDismissed != null:
return rationaleDismissed();case _LocationEventTrackingStopped() when trackingStopped != null:
return trackingStopped();case _LocationEventPromptHandled() when promptHandled != null:
return promptHandled();case _LocationEventPositionChanged() when positionChanged != null:
return positionChanged(_that.location);case _LocationEventTrackingFailed() when trackingFailed != null:
return trackingFailed(_that.code);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  locateRequested,required TResult Function()  rationaleAccepted,required TResult Function()  rationaleDismissed,required TResult Function()  trackingStopped,required TResult Function()  promptHandled,required TResult Function( UserLocation location)  positionChanged,required TResult Function( String? code)  trackingFailed,}) {final _that = this;
switch (_that) {
case _LocationEventLocateRequested():
return locateRequested();case _LocationEventRationaleAccepted():
return rationaleAccepted();case _LocationEventRationaleDismissed():
return rationaleDismissed();case _LocationEventTrackingStopped():
return trackingStopped();case _LocationEventPromptHandled():
return promptHandled();case _LocationEventPositionChanged():
return positionChanged(_that.location);case _LocationEventTrackingFailed():
return trackingFailed(_that.code);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  locateRequested,TResult? Function()?  rationaleAccepted,TResult? Function()?  rationaleDismissed,TResult? Function()?  trackingStopped,TResult? Function()?  promptHandled,TResult? Function( UserLocation location)?  positionChanged,TResult? Function( String? code)?  trackingFailed,}) {final _that = this;
switch (_that) {
case _LocationEventLocateRequested() when locateRequested != null:
return locateRequested();case _LocationEventRationaleAccepted() when rationaleAccepted != null:
return rationaleAccepted();case _LocationEventRationaleDismissed() when rationaleDismissed != null:
return rationaleDismissed();case _LocationEventTrackingStopped() when trackingStopped != null:
return trackingStopped();case _LocationEventPromptHandled() when promptHandled != null:
return promptHandled();case _LocationEventPositionChanged() when positionChanged != null:
return positionChanged(_that.location);case _LocationEventTrackingFailed() when trackingFailed != null:
return trackingFailed(_that.code);case _:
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


class _LocationEventTrackingStopped implements LocationEvent {
  const _LocationEventTrackingStopped();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LocationEventTrackingStopped);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'LocationEvent.trackingStopped()';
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


class _LocationEventPositionChanged implements LocationEvent {
  const _LocationEventPositionChanged({required this.location});
  

 final  UserLocation location;

/// Create a copy of LocationEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LocationEventPositionChangedCopyWith<_LocationEventPositionChanged> get copyWith => __$LocationEventPositionChangedCopyWithImpl<_LocationEventPositionChanged>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LocationEventPositionChanged&&(identical(other.location, location) || other.location == location));
}


@override
int get hashCode => Object.hash(runtimeType,location);

@override
String toString() {
  return 'LocationEvent.positionChanged(location: $location)';
}


}

/// @nodoc
abstract mixin class _$LocationEventPositionChangedCopyWith<$Res> implements $LocationEventCopyWith<$Res> {
  factory _$LocationEventPositionChangedCopyWith(_LocationEventPositionChanged value, $Res Function(_LocationEventPositionChanged) _then) = __$LocationEventPositionChangedCopyWithImpl;
@useResult
$Res call({
 UserLocation location
});


$UserLocationCopyWith<$Res> get location;

}
/// @nodoc
class __$LocationEventPositionChangedCopyWithImpl<$Res>
    implements _$LocationEventPositionChangedCopyWith<$Res> {
  __$LocationEventPositionChangedCopyWithImpl(this._self, this._then);

  final _LocationEventPositionChanged _self;
  final $Res Function(_LocationEventPositionChanged) _then;

/// Create a copy of LocationEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? location = null,}) {
  return _then(_LocationEventPositionChanged(
location: null == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as UserLocation,
  ));
}

/// Create a copy of LocationEvent
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UserLocationCopyWith<$Res> get location {
  
  return $UserLocationCopyWith<$Res>(_self.location, (value) {
    return _then(_self.copyWith(location: value));
  });
}
}

/// @nodoc


class _LocationEventTrackingFailed implements LocationEvent {
  const _LocationEventTrackingFailed({this.code});
  

 final  String? code;

/// Create a copy of LocationEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LocationEventTrackingFailedCopyWith<_LocationEventTrackingFailed> get copyWith => __$LocationEventTrackingFailedCopyWithImpl<_LocationEventTrackingFailed>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LocationEventTrackingFailed&&(identical(other.code, code) || other.code == code));
}


@override
int get hashCode => Object.hash(runtimeType,code);

@override
String toString() {
  return 'LocationEvent.trackingFailed(code: $code)';
}


}

/// @nodoc
abstract mixin class _$LocationEventTrackingFailedCopyWith<$Res> implements $LocationEventCopyWith<$Res> {
  factory _$LocationEventTrackingFailedCopyWith(_LocationEventTrackingFailed value, $Res Function(_LocationEventTrackingFailed) _then) = __$LocationEventTrackingFailedCopyWithImpl;
@useResult
$Res call({
 String? code
});




}
/// @nodoc
class __$LocationEventTrackingFailedCopyWithImpl<$Res>
    implements _$LocationEventTrackingFailedCopyWith<$Res> {
  __$LocationEventTrackingFailedCopyWithImpl(this._self, this._then);

  final _LocationEventTrackingFailed _self;
  final $Res Function(_LocationEventTrackingFailed) _then;

/// Create a copy of LocationEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? code = freezed,}) {
  return _then(_LocationEventTrackingFailed(
code: freezed == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$LocationState {

 UnionState<UserLocation> get locate; LocationPrompt get prompt;/// Whether the live position stream is active (following the user).
 bool get tracking;
/// Create a copy of LocationState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LocationStateCopyWith<LocationState> get copyWith => _$LocationStateCopyWithImpl<LocationState>(this as LocationState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LocationState&&(identical(other.locate, locate) || other.locate == locate)&&(identical(other.prompt, prompt) || other.prompt == prompt)&&(identical(other.tracking, tracking) || other.tracking == tracking));
}


@override
int get hashCode => Object.hash(runtimeType,locate,prompt,tracking);

@override
String toString() {
  return 'LocationState(locate: $locate, prompt: $prompt, tracking: $tracking)';
}


}

/// @nodoc
abstract mixin class $LocationStateCopyWith<$Res>  {
  factory $LocationStateCopyWith(LocationState value, $Res Function(LocationState) _then) = _$LocationStateCopyWithImpl;
@useResult
$Res call({
 UnionState<UserLocation> locate, LocationPrompt prompt, bool tracking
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
@pragma('vm:prefer-inline') @override $Res call({Object? locate = null,Object? prompt = null,Object? tracking = null,}) {
  return _then(LocationState(
locate: null == locate ? _self.locate : locate // ignore: cast_nullable_to_non_nullable
as UnionState<UserLocation>,prompt: null == prompt ? _self.prompt : prompt // ignore: cast_nullable_to_non_nullable
as LocationPrompt,tracking: null == tracking ? _self.tracking : tracking // ignore: cast_nullable_to_non_nullable
as bool,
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( UnionState<UserLocation> locate,  LocationPrompt prompt,  bool tracking)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LocationState() when $default != null:
return $default(_that.locate,_that.prompt,_that.tracking);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( UnionState<UserLocation> locate,  LocationPrompt prompt,  bool tracking)  $default,) {final _that = this;
switch (_that) {
case _LocationState():
return $default(_that.locate,_that.prompt,_that.tracking);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( UnionState<UserLocation> locate,  LocationPrompt prompt,  bool tracking)?  $default,) {final _that = this;
switch (_that) {
case _LocationState() when $default != null:
return $default(_that.locate,_that.prompt,_that.tracking);case _:
  return null;

}
}

}

/// @nodoc


class _LocationState extends LocationState {
  const _LocationState({this.locate = const UnionState<UserLocation>.initial(), this.prompt = LocationPrompt.none, this.tracking = false}): super._();
  

@override@JsonKey() final  UnionState<UserLocation> locate;
@override@JsonKey() final  LocationPrompt prompt;
/// Whether the live position stream is active (following the user).
@override@JsonKey() final  bool tracking;

/// Create a copy of LocationState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LocationStateCopyWith<_LocationState> get copyWith => __$LocationStateCopyWithImpl<_LocationState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LocationState&&(identical(other.locate, locate) || other.locate == locate)&&(identical(other.prompt, prompt) || other.prompt == prompt)&&(identical(other.tracking, tracking) || other.tracking == tracking));
}


@override
int get hashCode => Object.hash(runtimeType,locate,prompt,tracking);

@override
String toString() {
  return 'LocationState(locate: $locate, prompt: $prompt, tracking: $tracking)';
}


}

/// @nodoc
abstract mixin class _$LocationStateCopyWith<$Res> implements $LocationStateCopyWith<$Res> {
  factory _$LocationStateCopyWith(_LocationState value, $Res Function(_LocationState) _then) = __$LocationStateCopyWithImpl;
@override @useResult
$Res call({
 UnionState<UserLocation> locate, LocationPrompt prompt, bool tracking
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
@override @pragma('vm:prefer-inline') $Res call({Object? locate = null,Object? prompt = null,Object? tracking = null,}) {
  return _then(_LocationState(
locate: null == locate ? _self.locate : locate // ignore: cast_nullable_to_non_nullable
as UnionState<UserLocation>,prompt: null == prompt ? _self.prompt : prompt // ignore: cast_nullable_to_non_nullable
as LocationPrompt,tracking: null == tracking ? _self.tracking : tracking // ignore: cast_nullable_to_non_nullable
as bool,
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
