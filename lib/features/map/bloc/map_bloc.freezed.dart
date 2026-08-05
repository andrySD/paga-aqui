// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'map_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MapEvent {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MapEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'MapEvent()';
}


}

/// @nodoc
class $MapEventCopyWith<$Res>  {
$MapEventCopyWith(MapEvent _, $Res Function(MapEvent) __);
}


/// Adds pattern-matching-related methods to [MapEvent].
extension MapEventPatterns on MapEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( _MapEventStarted value)?  started,TResult Function( _MapEventMapReady value)?  mapReady,TResult Function( _MapEventMapTapped value)?  mapTapped,TResult Function( _MapEventTileErrorReported value)?  tileErrorReported,TResult Function( _MapEventRetryPressed value)?  retryPressed,required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MapEventStarted() when started != null:
return started(_that);case _MapEventMapReady() when mapReady != null:
return mapReady(_that);case _MapEventMapTapped() when mapTapped != null:
return mapTapped(_that);case _MapEventTileErrorReported() when tileErrorReported != null:
return tileErrorReported(_that);case _MapEventRetryPressed() when retryPressed != null:
return retryPressed(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( _MapEventStarted value)  started,required TResult Function( _MapEventMapReady value)  mapReady,required TResult Function( _MapEventMapTapped value)  mapTapped,required TResult Function( _MapEventTileErrorReported value)  tileErrorReported,required TResult Function( _MapEventRetryPressed value)  retryPressed,}){
final _that = this;
switch (_that) {
case _MapEventStarted():
return started(_that);case _MapEventMapReady():
return mapReady(_that);case _MapEventMapTapped():
return mapTapped(_that);case _MapEventTileErrorReported():
return tileErrorReported(_that);case _MapEventRetryPressed():
return retryPressed(_that);case _:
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( _MapEventStarted value)?  started,TResult? Function( _MapEventMapReady value)?  mapReady,TResult? Function( _MapEventMapTapped value)?  mapTapped,TResult? Function( _MapEventTileErrorReported value)?  tileErrorReported,TResult? Function( _MapEventRetryPressed value)?  retryPressed,}){
final _that = this;
switch (_that) {
case _MapEventStarted() when started != null:
return started(_that);case _MapEventMapReady() when mapReady != null:
return mapReady(_that);case _MapEventMapTapped() when mapTapped != null:
return mapTapped(_that);case _MapEventTileErrorReported() when tileErrorReported != null:
return tileErrorReported(_that);case _MapEventRetryPressed() when retryPressed != null:
return retryPressed(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  started,TResult Function()?  mapReady,TResult Function( double lat,  double lng)?  mapTapped,TResult Function()?  tileErrorReported,TResult Function()?  retryPressed,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MapEventStarted() when started != null:
return started();case _MapEventMapReady() when mapReady != null:
return mapReady();case _MapEventMapTapped() when mapTapped != null:
return mapTapped(_that.lat,_that.lng);case _MapEventTileErrorReported() when tileErrorReported != null:
return tileErrorReported();case _MapEventRetryPressed() when retryPressed != null:
return retryPressed();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  started,required TResult Function()  mapReady,required TResult Function( double lat,  double lng)  mapTapped,required TResult Function()  tileErrorReported,required TResult Function()  retryPressed,}) {final _that = this;
switch (_that) {
case _MapEventStarted():
return started();case _MapEventMapReady():
return mapReady();case _MapEventMapTapped():
return mapTapped(_that.lat,_that.lng);case _MapEventTileErrorReported():
return tileErrorReported();case _MapEventRetryPressed():
return retryPressed();case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  started,TResult? Function()?  mapReady,TResult? Function( double lat,  double lng)?  mapTapped,TResult? Function()?  tileErrorReported,TResult? Function()?  retryPressed,}) {final _that = this;
switch (_that) {
case _MapEventStarted() when started != null:
return started();case _MapEventMapReady() when mapReady != null:
return mapReady();case _MapEventMapTapped() when mapTapped != null:
return mapTapped(_that.lat,_that.lng);case _MapEventTileErrorReported() when tileErrorReported != null:
return tileErrorReported();case _MapEventRetryPressed() when retryPressed != null:
return retryPressed();case _:
  return null;

}
}

}

/// @nodoc


class _MapEventStarted implements MapEvent {
  const _MapEventStarted();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MapEventStarted);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'MapEvent.started()';
}


}




/// @nodoc


class _MapEventMapReady implements MapEvent {
  const _MapEventMapReady();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MapEventMapReady);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'MapEvent.mapReady()';
}


}




/// @nodoc


class _MapEventMapTapped implements MapEvent {
  const _MapEventMapTapped({required this.lat, required this.lng});
  

 final  double lat;
 final  double lng;

/// Create a copy of MapEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MapEventMapTappedCopyWith<_MapEventMapTapped> get copyWith => __$MapEventMapTappedCopyWithImpl<_MapEventMapTapped>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MapEventMapTapped&&(identical(other.lat, lat) || other.lat == lat)&&(identical(other.lng, lng) || other.lng == lng));
}


@override
int get hashCode => Object.hash(runtimeType,lat,lng);

@override
String toString() {
  return 'MapEvent.mapTapped(lat: $lat, lng: $lng)';
}


}

/// @nodoc
abstract mixin class _$MapEventMapTappedCopyWith<$Res> implements $MapEventCopyWith<$Res> {
  factory _$MapEventMapTappedCopyWith(_MapEventMapTapped value, $Res Function(_MapEventMapTapped) _then) = __$MapEventMapTappedCopyWithImpl;
@useResult
$Res call({
 double lat, double lng
});




}
/// @nodoc
class __$MapEventMapTappedCopyWithImpl<$Res>
    implements _$MapEventMapTappedCopyWith<$Res> {
  __$MapEventMapTappedCopyWithImpl(this._self, this._then);

  final _MapEventMapTapped _self;
  final $Res Function(_MapEventMapTapped) _then;

/// Create a copy of MapEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? lat = null,Object? lng = null,}) {
  return _then(_MapEventMapTapped(
lat: null == lat ? _self.lat : lat // ignore: cast_nullable_to_non_nullable
as double,lng: null == lng ? _self.lng : lng // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

/// @nodoc


class _MapEventTileErrorReported implements MapEvent {
  const _MapEventTileErrorReported();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MapEventTileErrorReported);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'MapEvent.tileErrorReported()';
}


}




/// @nodoc


class _MapEventRetryPressed implements MapEvent {
  const _MapEventRetryPressed();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MapEventRetryPressed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'MapEvent.retryPressed()';
}


}




/// @nodoc
mixin _$MapState {

 List<GeoPoint> get points; bool get isLoadingPoints; bool get isSavingPoint; bool get mapReady; bool get tileError; int get tileLayerKey; bool get loadError; bool get saveError;
/// Create a copy of MapState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MapStateCopyWith<MapState> get copyWith => _$MapStateCopyWithImpl<MapState>(this as MapState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MapState&&const DeepCollectionEquality().equals(other.points, points)&&(identical(other.isLoadingPoints, isLoadingPoints) || other.isLoadingPoints == isLoadingPoints)&&(identical(other.isSavingPoint, isSavingPoint) || other.isSavingPoint == isSavingPoint)&&(identical(other.mapReady, mapReady) || other.mapReady == mapReady)&&(identical(other.tileError, tileError) || other.tileError == tileError)&&(identical(other.tileLayerKey, tileLayerKey) || other.tileLayerKey == tileLayerKey)&&(identical(other.loadError, loadError) || other.loadError == loadError)&&(identical(other.saveError, saveError) || other.saveError == saveError));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(points),isLoadingPoints,isSavingPoint,mapReady,tileError,tileLayerKey,loadError,saveError);

@override
String toString() {
  return 'MapState(points: $points, isLoadingPoints: $isLoadingPoints, isSavingPoint: $isSavingPoint, mapReady: $mapReady, tileError: $tileError, tileLayerKey: $tileLayerKey, loadError: $loadError, saveError: $saveError)';
}


}

/// @nodoc
abstract mixin class $MapStateCopyWith<$Res>  {
  factory $MapStateCopyWith(MapState value, $Res Function(MapState) _then) = _$MapStateCopyWithImpl;
@useResult
$Res call({
 List<GeoPoint> points, bool isLoadingPoints, bool isSavingPoint, bool mapReady, bool tileError, int tileLayerKey, bool loadError, bool saveError
});




}
/// @nodoc
class _$MapStateCopyWithImpl<$Res>
    implements $MapStateCopyWith<$Res> {
  _$MapStateCopyWithImpl(this._self, this._then);

  final MapState _self;
  final $Res Function(MapState) _then;

/// Create a copy of MapState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? points = null,Object? isLoadingPoints = null,Object? isSavingPoint = null,Object? mapReady = null,Object? tileError = null,Object? tileLayerKey = null,Object? loadError = null,Object? saveError = null,}) {
  return _then(MapState(
points: null == points ? _self.points : points // ignore: cast_nullable_to_non_nullable
as List<GeoPoint>,isLoadingPoints: null == isLoadingPoints ? _self.isLoadingPoints : isLoadingPoints // ignore: cast_nullable_to_non_nullable
as bool,isSavingPoint: null == isSavingPoint ? _self.isSavingPoint : isSavingPoint // ignore: cast_nullable_to_non_nullable
as bool,mapReady: null == mapReady ? _self.mapReady : mapReady // ignore: cast_nullable_to_non_nullable
as bool,tileError: null == tileError ? _self.tileError : tileError // ignore: cast_nullable_to_non_nullable
as bool,tileLayerKey: null == tileLayerKey ? _self.tileLayerKey : tileLayerKey // ignore: cast_nullable_to_non_nullable
as int,loadError: null == loadError ? _self.loadError : loadError // ignore: cast_nullable_to_non_nullable
as bool,saveError: null == saveError ? _self.saveError : saveError // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [MapState].
extension MapStatePatterns on MapState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MapState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MapState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MapState value)  $default,){
final _that = this;
switch (_that) {
case _MapState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MapState value)?  $default,){
final _that = this;
switch (_that) {
case _MapState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<GeoPoint> points,  bool isLoadingPoints,  bool isSavingPoint,  bool mapReady,  bool tileError,  int tileLayerKey,  bool loadError,  bool saveError)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MapState() when $default != null:
return $default(_that.points,_that.isLoadingPoints,_that.isSavingPoint,_that.mapReady,_that.tileError,_that.tileLayerKey,_that.loadError,_that.saveError);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<GeoPoint> points,  bool isLoadingPoints,  bool isSavingPoint,  bool mapReady,  bool tileError,  int tileLayerKey,  bool loadError,  bool saveError)  $default,) {final _that = this;
switch (_that) {
case _MapState():
return $default(_that.points,_that.isLoadingPoints,_that.isSavingPoint,_that.mapReady,_that.tileError,_that.tileLayerKey,_that.loadError,_that.saveError);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<GeoPoint> points,  bool isLoadingPoints,  bool isSavingPoint,  bool mapReady,  bool tileError,  int tileLayerKey,  bool loadError,  bool saveError)?  $default,) {final _that = this;
switch (_that) {
case _MapState() when $default != null:
return $default(_that.points,_that.isLoadingPoints,_that.isSavingPoint,_that.mapReady,_that.tileError,_that.tileLayerKey,_that.loadError,_that.saveError);case _:
  return null;

}
}

}

/// @nodoc


class _MapState implements MapState {
  const _MapState({ List<GeoPoint> points = const [], this.isLoadingPoints = false, this.isSavingPoint = false, this.mapReady = false, this.tileError = false, this.tileLayerKey = 0, this.loadError = false, this.saveError = false}): _points = points;
  

 final  List<GeoPoint> _points;
@override@JsonKey() List<GeoPoint> get points {
  if (_points is EqualUnmodifiableListView) return _points;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_points);
}

@override@JsonKey() final  bool isLoadingPoints;
@override@JsonKey() final  bool isSavingPoint;
@override@JsonKey() final  bool mapReady;
@override@JsonKey() final  bool tileError;
@override@JsonKey() final  int tileLayerKey;
@override@JsonKey() final  bool loadError;
@override@JsonKey() final  bool saveError;

/// Create a copy of MapState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MapStateCopyWith<_MapState> get copyWith => __$MapStateCopyWithImpl<_MapState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MapState&&const DeepCollectionEquality().equals(other._points, _points)&&(identical(other.isLoadingPoints, isLoadingPoints) || other.isLoadingPoints == isLoadingPoints)&&(identical(other.isSavingPoint, isSavingPoint) || other.isSavingPoint == isSavingPoint)&&(identical(other.mapReady, mapReady) || other.mapReady == mapReady)&&(identical(other.tileError, tileError) || other.tileError == tileError)&&(identical(other.tileLayerKey, tileLayerKey) || other.tileLayerKey == tileLayerKey)&&(identical(other.loadError, loadError) || other.loadError == loadError)&&(identical(other.saveError, saveError) || other.saveError == saveError));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_points),isLoadingPoints,isSavingPoint,mapReady,tileError,tileLayerKey,loadError,saveError);

@override
String toString() {
  return 'MapState(points: $points, isLoadingPoints: $isLoadingPoints, isSavingPoint: $isSavingPoint, mapReady: $mapReady, tileError: $tileError, tileLayerKey: $tileLayerKey, loadError: $loadError, saveError: $saveError)';
}


}

/// @nodoc
abstract mixin class _$MapStateCopyWith<$Res> implements $MapStateCopyWith<$Res> {
  factory _$MapStateCopyWith(_MapState value, $Res Function(_MapState) _then) = __$MapStateCopyWithImpl;
@override @useResult
$Res call({
 List<GeoPoint> points, bool isLoadingPoints, bool isSavingPoint, bool mapReady, bool tileError, int tileLayerKey, bool loadError, bool saveError
});




}
/// @nodoc
class __$MapStateCopyWithImpl<$Res>
    implements _$MapStateCopyWith<$Res> {
  __$MapStateCopyWithImpl(this._self, this._then);

  final _MapState _self;
  final $Res Function(_MapState) _then;

/// Create a copy of MapState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? points = null,Object? isLoadingPoints = null,Object? isSavingPoint = null,Object? mapReady = null,Object? tileError = null,Object? tileLayerKey = null,Object? loadError = null,Object? saveError = null,}) {
  return _then(_MapState(
points: null == points ? _self._points : points // ignore: cast_nullable_to_non_nullable
as List<GeoPoint>,isLoadingPoints: null == isLoadingPoints ? _self.isLoadingPoints : isLoadingPoints // ignore: cast_nullable_to_non_nullable
as bool,isSavingPoint: null == isSavingPoint ? _self.isSavingPoint : isSavingPoint // ignore: cast_nullable_to_non_nullable
as bool,mapReady: null == mapReady ? _self.mapReady : mapReady // ignore: cast_nullable_to_non_nullable
as bool,tileError: null == tileError ? _self.tileError : tileError // ignore: cast_nullable_to_non_nullable
as bool,tileLayerKey: null == tileLayerKey ? _self.tileLayerKey : tileLayerKey // ignore: cast_nullable_to_non_nullable
as int,loadError: null == loadError ? _self.loadError : loadError // ignore: cast_nullable_to_non_nullable
as bool,saveError: null == saveError ? _self.saveError : saveError // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
