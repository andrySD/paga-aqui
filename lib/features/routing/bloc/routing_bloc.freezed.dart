// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'routing_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RoutingEvent {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RoutingEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'RoutingEvent()';
}


}

/// @nodoc
class $RoutingEventCopyWith<$Res>  {
$RoutingEventCopyWith(RoutingEvent _, $Res Function(RoutingEvent) __);
}


/// Adds pattern-matching-related methods to [RoutingEvent].
extension RoutingEventPatterns on RoutingEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( _RoutingEventRouteRequested value)?  routeRequested,TResult Function( _RoutingEventRetryPressed value)?  retryPressed,TResult Function( _RoutingEventRationaleAccepted value)?  rationaleAccepted,TResult Function( _RoutingEventRationaleDismissed value)?  rationaleDismissed,TResult Function( _RoutingEventPromptHandled value)?  promptHandled,required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RoutingEventRouteRequested() when routeRequested != null:
return routeRequested(_that);case _RoutingEventRetryPressed() when retryPressed != null:
return retryPressed(_that);case _RoutingEventRationaleAccepted() when rationaleAccepted != null:
return rationaleAccepted(_that);case _RoutingEventRationaleDismissed() when rationaleDismissed != null:
return rationaleDismissed(_that);case _RoutingEventPromptHandled() when promptHandled != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( _RoutingEventRouteRequested value)  routeRequested,required TResult Function( _RoutingEventRetryPressed value)  retryPressed,required TResult Function( _RoutingEventRationaleAccepted value)  rationaleAccepted,required TResult Function( _RoutingEventRationaleDismissed value)  rationaleDismissed,required TResult Function( _RoutingEventPromptHandled value)  promptHandled,}){
final _that = this;
switch (_that) {
case _RoutingEventRouteRequested():
return routeRequested(_that);case _RoutingEventRetryPressed():
return retryPressed(_that);case _RoutingEventRationaleAccepted():
return rationaleAccepted(_that);case _RoutingEventRationaleDismissed():
return rationaleDismissed(_that);case _RoutingEventPromptHandled():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( _RoutingEventRouteRequested value)?  routeRequested,TResult? Function( _RoutingEventRetryPressed value)?  retryPressed,TResult? Function( _RoutingEventRationaleAccepted value)?  rationaleAccepted,TResult? Function( _RoutingEventRationaleDismissed value)?  rationaleDismissed,TResult? Function( _RoutingEventPromptHandled value)?  promptHandled,}){
final _that = this;
switch (_that) {
case _RoutingEventRouteRequested() when routeRequested != null:
return routeRequested(_that);case _RoutingEventRetryPressed() when retryPressed != null:
return retryPressed(_that);case _RoutingEventRationaleAccepted() when rationaleAccepted != null:
return rationaleAccepted(_that);case _RoutingEventRationaleDismissed() when rationaleDismissed != null:
return rationaleDismissed(_that);case _RoutingEventPromptHandled() when promptHandled != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( LatLng destination)?  routeRequested,TResult Function()?  retryPressed,TResult Function()?  rationaleAccepted,TResult Function()?  rationaleDismissed,TResult Function()?  promptHandled,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RoutingEventRouteRequested() when routeRequested != null:
return routeRequested(_that.destination);case _RoutingEventRetryPressed() when retryPressed != null:
return retryPressed();case _RoutingEventRationaleAccepted() when rationaleAccepted != null:
return rationaleAccepted();case _RoutingEventRationaleDismissed() when rationaleDismissed != null:
return rationaleDismissed();case _RoutingEventPromptHandled() when promptHandled != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( LatLng destination)  routeRequested,required TResult Function()  retryPressed,required TResult Function()  rationaleAccepted,required TResult Function()  rationaleDismissed,required TResult Function()  promptHandled,}) {final _that = this;
switch (_that) {
case _RoutingEventRouteRequested():
return routeRequested(_that.destination);case _RoutingEventRetryPressed():
return retryPressed();case _RoutingEventRationaleAccepted():
return rationaleAccepted();case _RoutingEventRationaleDismissed():
return rationaleDismissed();case _RoutingEventPromptHandled():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( LatLng destination)?  routeRequested,TResult? Function()?  retryPressed,TResult? Function()?  rationaleAccepted,TResult? Function()?  rationaleDismissed,TResult? Function()?  promptHandled,}) {final _that = this;
switch (_that) {
case _RoutingEventRouteRequested() when routeRequested != null:
return routeRequested(_that.destination);case _RoutingEventRetryPressed() when retryPressed != null:
return retryPressed();case _RoutingEventRationaleAccepted() when rationaleAccepted != null:
return rationaleAccepted();case _RoutingEventRationaleDismissed() when rationaleDismissed != null:
return rationaleDismissed();case _RoutingEventPromptHandled() when promptHandled != null:
return promptHandled();case _:
  return null;

}
}

}

/// @nodoc


class _RoutingEventRouteRequested implements RoutingEvent {
  const _RoutingEventRouteRequested({required this.destination});
  

 final  LatLng destination;

/// Create a copy of RoutingEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RoutingEventRouteRequestedCopyWith<_RoutingEventRouteRequested> get copyWith => __$RoutingEventRouteRequestedCopyWithImpl<_RoutingEventRouteRequested>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RoutingEventRouteRequested&&(identical(other.destination, destination) || other.destination == destination));
}


@override
int get hashCode => Object.hash(runtimeType,destination);

@override
String toString() {
  return 'RoutingEvent.routeRequested(destination: $destination)';
}


}

/// @nodoc
abstract mixin class _$RoutingEventRouteRequestedCopyWith<$Res> implements $RoutingEventCopyWith<$Res> {
  factory _$RoutingEventRouteRequestedCopyWith(_RoutingEventRouteRequested value, $Res Function(_RoutingEventRouteRequested) _then) = __$RoutingEventRouteRequestedCopyWithImpl;
@useResult
$Res call({
 LatLng destination
});




}
/// @nodoc
class __$RoutingEventRouteRequestedCopyWithImpl<$Res>
    implements _$RoutingEventRouteRequestedCopyWith<$Res> {
  __$RoutingEventRouteRequestedCopyWithImpl(this._self, this._then);

  final _RoutingEventRouteRequested _self;
  final $Res Function(_RoutingEventRouteRequested) _then;

/// Create a copy of RoutingEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? destination = null,}) {
  return _then(_RoutingEventRouteRequested(
destination: null == destination ? _self.destination : destination // ignore: cast_nullable_to_non_nullable
as LatLng,
  ));
}


}

/// @nodoc


class _RoutingEventRetryPressed implements RoutingEvent {
  const _RoutingEventRetryPressed();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RoutingEventRetryPressed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'RoutingEvent.retryPressed()';
}


}




/// @nodoc


class _RoutingEventRationaleAccepted implements RoutingEvent {
  const _RoutingEventRationaleAccepted();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RoutingEventRationaleAccepted);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'RoutingEvent.rationaleAccepted()';
}


}




/// @nodoc


class _RoutingEventRationaleDismissed implements RoutingEvent {
  const _RoutingEventRationaleDismissed();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RoutingEventRationaleDismissed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'RoutingEvent.rationaleDismissed()';
}


}




/// @nodoc


class _RoutingEventPromptHandled implements RoutingEvent {
  const _RoutingEventPromptHandled();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RoutingEventPromptHandled);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'RoutingEvent.promptHandled()';
}


}




/// @nodoc
mixin _$RoutingState {

 UnionState<RoutePlan> get route; LatLng? get destination; RoutingPrompt get prompt;
/// Create a copy of RoutingState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RoutingStateCopyWith<RoutingState> get copyWith => _$RoutingStateCopyWithImpl<RoutingState>(this as RoutingState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RoutingState&&(identical(other.route, route) || other.route == route)&&(identical(other.destination, destination) || other.destination == destination)&&(identical(other.prompt, prompt) || other.prompt == prompt));
}


@override
int get hashCode => Object.hash(runtimeType,route,destination,prompt);

@override
String toString() {
  return 'RoutingState(route: $route, destination: $destination, prompt: $prompt)';
}


}

/// @nodoc
abstract mixin class $RoutingStateCopyWith<$Res>  {
  factory $RoutingStateCopyWith(RoutingState value, $Res Function(RoutingState) _then) = _$RoutingStateCopyWithImpl;
@useResult
$Res call({
 UnionState<RoutePlan> route, LatLng? destination, RoutingPrompt prompt
});


$UnionStateCopyWith<RoutePlan, $Res> get route;

}
/// @nodoc
class _$RoutingStateCopyWithImpl<$Res>
    implements $RoutingStateCopyWith<$Res> {
  _$RoutingStateCopyWithImpl(this._self, this._then);

  final RoutingState _self;
  final $Res Function(RoutingState) _then;

/// Create a copy of RoutingState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? route = null,Object? destination = freezed,Object? prompt = null,}) {
  return _then(RoutingState(
route: null == route ? _self.route : route // ignore: cast_nullable_to_non_nullable
as UnionState<RoutePlan>,destination: freezed == destination ? _self.destination : destination // ignore: cast_nullable_to_non_nullable
as LatLng?,prompt: null == prompt ? _self.prompt : prompt // ignore: cast_nullable_to_non_nullable
as RoutingPrompt,
  ));
}
/// Create a copy of RoutingState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UnionStateCopyWith<RoutePlan, $Res> get route {
  
  return $UnionStateCopyWith<RoutePlan, $Res>(_self.route, (value) {
    return _then(_self.copyWith(route: value));
  });
}
}


/// Adds pattern-matching-related methods to [RoutingState].
extension RoutingStatePatterns on RoutingState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RoutingState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RoutingState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RoutingState value)  $default,){
final _that = this;
switch (_that) {
case _RoutingState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RoutingState value)?  $default,){
final _that = this;
switch (_that) {
case _RoutingState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( UnionState<RoutePlan> route,  LatLng? destination,  RoutingPrompt prompt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RoutingState() when $default != null:
return $default(_that.route,_that.destination,_that.prompt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( UnionState<RoutePlan> route,  LatLng? destination,  RoutingPrompt prompt)  $default,) {final _that = this;
switch (_that) {
case _RoutingState():
return $default(_that.route,_that.destination,_that.prompt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( UnionState<RoutePlan> route,  LatLng? destination,  RoutingPrompt prompt)?  $default,) {final _that = this;
switch (_that) {
case _RoutingState() when $default != null:
return $default(_that.route,_that.destination,_that.prompt);case _:
  return null;

}
}

}

/// @nodoc


class _RoutingState implements RoutingState {
  const _RoutingState({this.route = const UnionState<RoutePlan>.initial(), this.destination, this.prompt = RoutingPrompt.none});
  

@override@JsonKey() final  UnionState<RoutePlan> route;
@override final  LatLng? destination;
@override@JsonKey() final  RoutingPrompt prompt;

/// Create a copy of RoutingState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RoutingStateCopyWith<_RoutingState> get copyWith => __$RoutingStateCopyWithImpl<_RoutingState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RoutingState&&(identical(other.route, route) || other.route == route)&&(identical(other.destination, destination) || other.destination == destination)&&(identical(other.prompt, prompt) || other.prompt == prompt));
}


@override
int get hashCode => Object.hash(runtimeType,route,destination,prompt);

@override
String toString() {
  return 'RoutingState(route: $route, destination: $destination, prompt: $prompt)';
}


}

/// @nodoc
abstract mixin class _$RoutingStateCopyWith<$Res> implements $RoutingStateCopyWith<$Res> {
  factory _$RoutingStateCopyWith(_RoutingState value, $Res Function(_RoutingState) _then) = __$RoutingStateCopyWithImpl;
@override @useResult
$Res call({
 UnionState<RoutePlan> route, LatLng? destination, RoutingPrompt prompt
});


@override $UnionStateCopyWith<RoutePlan, $Res> get route;

}
/// @nodoc
class __$RoutingStateCopyWithImpl<$Res>
    implements _$RoutingStateCopyWith<$Res> {
  __$RoutingStateCopyWithImpl(this._self, this._then);

  final _RoutingState _self;
  final $Res Function(_RoutingState) _then;

/// Create a copy of RoutingState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? route = null,Object? destination = freezed,Object? prompt = null,}) {
  return _then(_RoutingState(
route: null == route ? _self.route : route // ignore: cast_nullable_to_non_nullable
as UnionState<RoutePlan>,destination: freezed == destination ? _self.destination : destination // ignore: cast_nullable_to_non_nullable
as LatLng?,prompt: null == prompt ? _self.prompt : prompt // ignore: cast_nullable_to_non_nullable
as RoutingPrompt,
  ));
}

/// Create a copy of RoutingState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UnionStateCopyWith<RoutePlan, $Res> get route {
  
  return $UnionStateCopyWith<RoutePlan, $Res>(_self.route, (value) {
    return _then(_self.copyWith(route: value));
  });
}
}

// dart format on
