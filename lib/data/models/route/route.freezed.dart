// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'route.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RouteStep {

 double get distanceMeters; double get durationSeconds; String get name; String? get maneuverType; String? get maneuverModifier;
/// Create a copy of RouteStep
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RouteStepCopyWith<RouteStep> get copyWith => _$RouteStepCopyWithImpl<RouteStep>(this as RouteStep, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RouteStep&&(identical(other.distanceMeters, distanceMeters) || other.distanceMeters == distanceMeters)&&(identical(other.durationSeconds, durationSeconds) || other.durationSeconds == durationSeconds)&&(identical(other.name, name) || other.name == name)&&(identical(other.maneuverType, maneuverType) || other.maneuverType == maneuverType)&&(identical(other.maneuverModifier, maneuverModifier) || other.maneuverModifier == maneuverModifier));
}


@override
int get hashCode => Object.hash(runtimeType,distanceMeters,durationSeconds,name,maneuverType,maneuverModifier);

@override
String toString() {
  return 'RouteStep(distanceMeters: $distanceMeters, durationSeconds: $durationSeconds, name: $name, maneuverType: $maneuverType, maneuverModifier: $maneuverModifier)';
}


}

/// @nodoc
abstract mixin class $RouteStepCopyWith<$Res>  {
  factory $RouteStepCopyWith(RouteStep value, $Res Function(RouteStep) _then) = _$RouteStepCopyWithImpl;
@useResult
$Res call({
 double distanceMeters, double durationSeconds, String name, String? maneuverType, String? maneuverModifier
});




}
/// @nodoc
class _$RouteStepCopyWithImpl<$Res>
    implements $RouteStepCopyWith<$Res> {
  _$RouteStepCopyWithImpl(this._self, this._then);

  final RouteStep _self;
  final $Res Function(RouteStep) _then;

/// Create a copy of RouteStep
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? distanceMeters = null,Object? durationSeconds = null,Object? name = null,Object? maneuverType = freezed,Object? maneuverModifier = freezed,}) {
  return _then(RouteStep(
distanceMeters: null == distanceMeters ? _self.distanceMeters : distanceMeters // ignore: cast_nullable_to_non_nullable
as double,durationSeconds: null == durationSeconds ? _self.durationSeconds : durationSeconds // ignore: cast_nullable_to_non_nullable
as double,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,maneuverType: freezed == maneuverType ? _self.maneuverType : maneuverType // ignore: cast_nullable_to_non_nullable
as String?,maneuverModifier: freezed == maneuverModifier ? _self.maneuverModifier : maneuverModifier // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [RouteStep].
extension RouteStepPatterns on RouteStep {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RouteStep value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RouteStep() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RouteStep value)  $default,){
final _that = this;
switch (_that) {
case _RouteStep():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RouteStep value)?  $default,){
final _that = this;
switch (_that) {
case _RouteStep() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( double distanceMeters,  double durationSeconds,  String name,  String? maneuverType,  String? maneuverModifier)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RouteStep() when $default != null:
return $default(_that.distanceMeters,_that.durationSeconds,_that.name,_that.maneuverType,_that.maneuverModifier);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( double distanceMeters,  double durationSeconds,  String name,  String? maneuverType,  String? maneuverModifier)  $default,) {final _that = this;
switch (_that) {
case _RouteStep():
return $default(_that.distanceMeters,_that.durationSeconds,_that.name,_that.maneuverType,_that.maneuverModifier);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( double distanceMeters,  double durationSeconds,  String name,  String? maneuverType,  String? maneuverModifier)?  $default,) {final _that = this;
switch (_that) {
case _RouteStep() when $default != null:
return $default(_that.distanceMeters,_that.durationSeconds,_that.name,_that.maneuverType,_that.maneuverModifier);case _:
  return null;

}
}

}

/// @nodoc


class _RouteStep implements RouteStep {
  const _RouteStep({required this.distanceMeters, required this.durationSeconds, required this.name, this.maneuverType, this.maneuverModifier});
  

@override final  double distanceMeters;
@override final  double durationSeconds;
@override final  String name;
@override final  String? maneuverType;
@override final  String? maneuverModifier;

/// Create a copy of RouteStep
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RouteStepCopyWith<_RouteStep> get copyWith => __$RouteStepCopyWithImpl<_RouteStep>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RouteStep&&(identical(other.distanceMeters, distanceMeters) || other.distanceMeters == distanceMeters)&&(identical(other.durationSeconds, durationSeconds) || other.durationSeconds == durationSeconds)&&(identical(other.name, name) || other.name == name)&&(identical(other.maneuverType, maneuverType) || other.maneuverType == maneuverType)&&(identical(other.maneuverModifier, maneuverModifier) || other.maneuverModifier == maneuverModifier));
}


@override
int get hashCode => Object.hash(runtimeType,distanceMeters,durationSeconds,name,maneuverType,maneuverModifier);

@override
String toString() {
  return 'RouteStep(distanceMeters: $distanceMeters, durationSeconds: $durationSeconds, name: $name, maneuverType: $maneuverType, maneuverModifier: $maneuverModifier)';
}


}

/// @nodoc
abstract mixin class _$RouteStepCopyWith<$Res> implements $RouteStepCopyWith<$Res> {
  factory _$RouteStepCopyWith(_RouteStep value, $Res Function(_RouteStep) _then) = __$RouteStepCopyWithImpl;
@override @useResult
$Res call({
 double distanceMeters, double durationSeconds, String name, String? maneuverType, String? maneuverModifier
});




}
/// @nodoc
class __$RouteStepCopyWithImpl<$Res>
    implements _$RouteStepCopyWith<$Res> {
  __$RouteStepCopyWithImpl(this._self, this._then);

  final _RouteStep _self;
  final $Res Function(_RouteStep) _then;

/// Create a copy of RouteStep
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? distanceMeters = null,Object? durationSeconds = null,Object? name = null,Object? maneuverType = freezed,Object? maneuverModifier = freezed,}) {
  return _then(_RouteStep(
distanceMeters: null == distanceMeters ? _self.distanceMeters : distanceMeters // ignore: cast_nullable_to_non_nullable
as double,durationSeconds: null == durationSeconds ? _self.durationSeconds : durationSeconds // ignore: cast_nullable_to_non_nullable
as double,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,maneuverType: freezed == maneuverType ? _self.maneuverType : maneuverType // ignore: cast_nullable_to_non_nullable
as String?,maneuverModifier: freezed == maneuverModifier ? _self.maneuverModifier : maneuverModifier // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$RoutePlan {

 LatLng get origin; LatLng get destination; List<LatLng> get geometry; double get distanceMeters; double get durationSeconds; List<RouteStep> get steps;
/// Create a copy of RoutePlan
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RoutePlanCopyWith<RoutePlan> get copyWith => _$RoutePlanCopyWithImpl<RoutePlan>(this as RoutePlan, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RoutePlan&&(identical(other.origin, origin) || other.origin == origin)&&(identical(other.destination, destination) || other.destination == destination)&&const DeepCollectionEquality().equals(other.geometry, geometry)&&(identical(other.distanceMeters, distanceMeters) || other.distanceMeters == distanceMeters)&&(identical(other.durationSeconds, durationSeconds) || other.durationSeconds == durationSeconds)&&const DeepCollectionEquality().equals(other.steps, steps));
}


@override
int get hashCode => Object.hash(runtimeType,origin,destination,const DeepCollectionEquality().hash(geometry),distanceMeters,durationSeconds,const DeepCollectionEquality().hash(steps));

@override
String toString() {
  return 'RoutePlan(origin: $origin, destination: $destination, geometry: $geometry, distanceMeters: $distanceMeters, durationSeconds: $durationSeconds, steps: $steps)';
}


}

/// @nodoc
abstract mixin class $RoutePlanCopyWith<$Res>  {
  factory $RoutePlanCopyWith(RoutePlan value, $Res Function(RoutePlan) _then) = _$RoutePlanCopyWithImpl;
@useResult
$Res call({
 LatLng origin, LatLng destination, List<LatLng> geometry, double distanceMeters, double durationSeconds, List<RouteStep> steps
});




}
/// @nodoc
class _$RoutePlanCopyWithImpl<$Res>
    implements $RoutePlanCopyWith<$Res> {
  _$RoutePlanCopyWithImpl(this._self, this._then);

  final RoutePlan _self;
  final $Res Function(RoutePlan) _then;

/// Create a copy of RoutePlan
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? origin = null,Object? destination = null,Object? geometry = null,Object? distanceMeters = null,Object? durationSeconds = null,Object? steps = null,}) {
  return _then(RoutePlan(
origin: null == origin ? _self.origin : origin // ignore: cast_nullable_to_non_nullable
as LatLng,destination: null == destination ? _self.destination : destination // ignore: cast_nullable_to_non_nullable
as LatLng,geometry: null == geometry ? _self.geometry : geometry // ignore: cast_nullable_to_non_nullable
as List<LatLng>,distanceMeters: null == distanceMeters ? _self.distanceMeters : distanceMeters // ignore: cast_nullable_to_non_nullable
as double,durationSeconds: null == durationSeconds ? _self.durationSeconds : durationSeconds // ignore: cast_nullable_to_non_nullable
as double,steps: null == steps ? _self.steps : steps // ignore: cast_nullable_to_non_nullable
as List<RouteStep>,
  ));
}

}


/// Adds pattern-matching-related methods to [RoutePlan].
extension RoutePlanPatterns on RoutePlan {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RoutePlan value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RoutePlan() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RoutePlan value)  $default,){
final _that = this;
switch (_that) {
case _RoutePlan():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RoutePlan value)?  $default,){
final _that = this;
switch (_that) {
case _RoutePlan() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( LatLng origin,  LatLng destination,  List<LatLng> geometry,  double distanceMeters,  double durationSeconds,  List<RouteStep> steps)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RoutePlan() when $default != null:
return $default(_that.origin,_that.destination,_that.geometry,_that.distanceMeters,_that.durationSeconds,_that.steps);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( LatLng origin,  LatLng destination,  List<LatLng> geometry,  double distanceMeters,  double durationSeconds,  List<RouteStep> steps)  $default,) {final _that = this;
switch (_that) {
case _RoutePlan():
return $default(_that.origin,_that.destination,_that.geometry,_that.distanceMeters,_that.durationSeconds,_that.steps);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( LatLng origin,  LatLng destination,  List<LatLng> geometry,  double distanceMeters,  double durationSeconds,  List<RouteStep> steps)?  $default,) {final _that = this;
switch (_that) {
case _RoutePlan() when $default != null:
return $default(_that.origin,_that.destination,_that.geometry,_that.distanceMeters,_that.durationSeconds,_that.steps);case _:
  return null;

}
}

}

/// @nodoc


class _RoutePlan extends RoutePlan {
  const _RoutePlan({required this.origin, required this.destination, required  List<LatLng> geometry, required this.distanceMeters, required this.durationSeconds,  List<RouteStep> steps = const <RouteStep>[]}): _geometry = geometry,_steps = steps,super._();
  

@override final  LatLng origin;
@override final  LatLng destination;
 final  List<LatLng> _geometry;
@override List<LatLng> get geometry {
  if (_geometry is EqualUnmodifiableListView) return _geometry;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_geometry);
}

@override final  double distanceMeters;
@override final  double durationSeconds;
 final  List<RouteStep> _steps;
@override@JsonKey() List<RouteStep> get steps {
  if (_steps is EqualUnmodifiableListView) return _steps;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_steps);
}


/// Create a copy of RoutePlan
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RoutePlanCopyWith<_RoutePlan> get copyWith => __$RoutePlanCopyWithImpl<_RoutePlan>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RoutePlan&&(identical(other.origin, origin) || other.origin == origin)&&(identical(other.destination, destination) || other.destination == destination)&&const DeepCollectionEquality().equals(other._geometry, _geometry)&&(identical(other.distanceMeters, distanceMeters) || other.distanceMeters == distanceMeters)&&(identical(other.durationSeconds, durationSeconds) || other.durationSeconds == durationSeconds)&&const DeepCollectionEquality().equals(other._steps, _steps));
}


@override
int get hashCode => Object.hash(runtimeType,origin,destination,const DeepCollectionEquality().hash(_geometry),distanceMeters,durationSeconds,const DeepCollectionEquality().hash(_steps));

@override
String toString() {
  return 'RoutePlan(origin: $origin, destination: $destination, geometry: $geometry, distanceMeters: $distanceMeters, durationSeconds: $durationSeconds, steps: $steps)';
}


}

/// @nodoc
abstract mixin class _$RoutePlanCopyWith<$Res> implements $RoutePlanCopyWith<$Res> {
  factory _$RoutePlanCopyWith(_RoutePlan value, $Res Function(_RoutePlan) _then) = __$RoutePlanCopyWithImpl;
@override @useResult
$Res call({
 LatLng origin, LatLng destination, List<LatLng> geometry, double distanceMeters, double durationSeconds, List<RouteStep> steps
});




}
/// @nodoc
class __$RoutePlanCopyWithImpl<$Res>
    implements _$RoutePlanCopyWith<$Res> {
  __$RoutePlanCopyWithImpl(this._self, this._then);

  final _RoutePlan _self;
  final $Res Function(_RoutePlan) _then;

/// Create a copy of RoutePlan
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? origin = null,Object? destination = null,Object? geometry = null,Object? distanceMeters = null,Object? durationSeconds = null,Object? steps = null,}) {
  return _then(_RoutePlan(
origin: null == origin ? _self.origin : origin // ignore: cast_nullable_to_non_nullable
as LatLng,destination: null == destination ? _self.destination : destination // ignore: cast_nullable_to_non_nullable
as LatLng,geometry: null == geometry ? _self._geometry : geometry // ignore: cast_nullable_to_non_nullable
as List<LatLng>,distanceMeters: null == distanceMeters ? _self.distanceMeters : distanceMeters // ignore: cast_nullable_to_non_nullable
as double,durationSeconds: null == durationSeconds ? _self.durationSeconds : durationSeconds // ignore: cast_nullable_to_non_nullable
as double,steps: null == steps ? _self._steps : steps // ignore: cast_nullable_to_non_nullable
as List<RouteStep>,
  ));
}


}

// dart format on
