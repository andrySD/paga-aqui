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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( _MapEventStarted value)?  started,TResult Function( _MapEventPlacesRefreshRequested value)?  placesRefreshRequested,TResult Function( _MapEventPlacesRefreshHintDismissed value)?  placesRefreshHintDismissed,TResult Function( _MapEventMapReady value)?  mapReady,TResult Function( _MapEventMapErrorReported value)?  mapErrorReported,TResult Function( _MapEventSavePlaceRequested value)?  savePlaceRequested,TResult Function( _MapEventTypeFilterToggled value)?  typeFilterToggled,TResult Function( _MapEventTypeFilterCleared value)?  typeFilterCleared,TResult Function( _MapEventSearchQueryChanged value)?  searchQueryChanged,TResult Function( _MapEventSavePlaceHandled value)?  savePlaceHandled,TResult Function( _MapEventPlacesChanged value)?  placesChanged,TResult Function( _MapEventMarkerSelected value)?  markerSelected,TResult Function( _MapEventMarkerSelectionCleared value)?  markerSelectionCleared,TResult Function( _MapEventFocusPlaceRequested value)?  focusPlaceRequested,TResult Function( _MapEventCreateDraftStarted value)?  createDraftStarted,TResult Function( _MapEventCreateDraftCleared value)?  createDraftCleared,TResult Function( _MapEventRetryPressed value)?  retryPressed,required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MapEventStarted() when started != null:
return started(_that);case _MapEventPlacesRefreshRequested() when placesRefreshRequested != null:
return placesRefreshRequested(_that);case _MapEventPlacesRefreshHintDismissed() when placesRefreshHintDismissed != null:
return placesRefreshHintDismissed(_that);case _MapEventMapReady() when mapReady != null:
return mapReady(_that);case _MapEventMapErrorReported() when mapErrorReported != null:
return mapErrorReported(_that);case _MapEventSavePlaceRequested() when savePlaceRequested != null:
return savePlaceRequested(_that);case _MapEventTypeFilterToggled() when typeFilterToggled != null:
return typeFilterToggled(_that);case _MapEventTypeFilterCleared() when typeFilterCleared != null:
return typeFilterCleared(_that);case _MapEventSearchQueryChanged() when searchQueryChanged != null:
return searchQueryChanged(_that);case _MapEventSavePlaceHandled() when savePlaceHandled != null:
return savePlaceHandled(_that);case _MapEventPlacesChanged() when placesChanged != null:
return placesChanged(_that);case _MapEventMarkerSelected() when markerSelected != null:
return markerSelected(_that);case _MapEventMarkerSelectionCleared() when markerSelectionCleared != null:
return markerSelectionCleared(_that);case _MapEventFocusPlaceRequested() when focusPlaceRequested != null:
return focusPlaceRequested(_that);case _MapEventCreateDraftStarted() when createDraftStarted != null:
return createDraftStarted(_that);case _MapEventCreateDraftCleared() when createDraftCleared != null:
return createDraftCleared(_that);case _MapEventRetryPressed() when retryPressed != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( _MapEventStarted value)  started,required TResult Function( _MapEventPlacesRefreshRequested value)  placesRefreshRequested,required TResult Function( _MapEventPlacesRefreshHintDismissed value)  placesRefreshHintDismissed,required TResult Function( _MapEventMapReady value)  mapReady,required TResult Function( _MapEventMapErrorReported value)  mapErrorReported,required TResult Function( _MapEventSavePlaceRequested value)  savePlaceRequested,required TResult Function( _MapEventTypeFilterToggled value)  typeFilterToggled,required TResult Function( _MapEventTypeFilterCleared value)  typeFilterCleared,required TResult Function( _MapEventSearchQueryChanged value)  searchQueryChanged,required TResult Function( _MapEventSavePlaceHandled value)  savePlaceHandled,required TResult Function( _MapEventPlacesChanged value)  placesChanged,required TResult Function( _MapEventMarkerSelected value)  markerSelected,required TResult Function( _MapEventMarkerSelectionCleared value)  markerSelectionCleared,required TResult Function( _MapEventFocusPlaceRequested value)  focusPlaceRequested,required TResult Function( _MapEventCreateDraftStarted value)  createDraftStarted,required TResult Function( _MapEventCreateDraftCleared value)  createDraftCleared,required TResult Function( _MapEventRetryPressed value)  retryPressed,}){
final _that = this;
switch (_that) {
case _MapEventStarted():
return started(_that);case _MapEventPlacesRefreshRequested():
return placesRefreshRequested(_that);case _MapEventPlacesRefreshHintDismissed():
return placesRefreshHintDismissed(_that);case _MapEventMapReady():
return mapReady(_that);case _MapEventMapErrorReported():
return mapErrorReported(_that);case _MapEventSavePlaceRequested():
return savePlaceRequested(_that);case _MapEventTypeFilterToggled():
return typeFilterToggled(_that);case _MapEventTypeFilterCleared():
return typeFilterCleared(_that);case _MapEventSearchQueryChanged():
return searchQueryChanged(_that);case _MapEventSavePlaceHandled():
return savePlaceHandled(_that);case _MapEventPlacesChanged():
return placesChanged(_that);case _MapEventMarkerSelected():
return markerSelected(_that);case _MapEventMarkerSelectionCleared():
return markerSelectionCleared(_that);case _MapEventFocusPlaceRequested():
return focusPlaceRequested(_that);case _MapEventCreateDraftStarted():
return createDraftStarted(_that);case _MapEventCreateDraftCleared():
return createDraftCleared(_that);case _MapEventRetryPressed():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( _MapEventStarted value)?  started,TResult? Function( _MapEventPlacesRefreshRequested value)?  placesRefreshRequested,TResult? Function( _MapEventPlacesRefreshHintDismissed value)?  placesRefreshHintDismissed,TResult? Function( _MapEventMapReady value)?  mapReady,TResult? Function( _MapEventMapErrorReported value)?  mapErrorReported,TResult? Function( _MapEventSavePlaceRequested value)?  savePlaceRequested,TResult? Function( _MapEventTypeFilterToggled value)?  typeFilterToggled,TResult? Function( _MapEventTypeFilterCleared value)?  typeFilterCleared,TResult? Function( _MapEventSearchQueryChanged value)?  searchQueryChanged,TResult? Function( _MapEventSavePlaceHandled value)?  savePlaceHandled,TResult? Function( _MapEventPlacesChanged value)?  placesChanged,TResult? Function( _MapEventMarkerSelected value)?  markerSelected,TResult? Function( _MapEventMarkerSelectionCleared value)?  markerSelectionCleared,TResult? Function( _MapEventFocusPlaceRequested value)?  focusPlaceRequested,TResult? Function( _MapEventCreateDraftStarted value)?  createDraftStarted,TResult? Function( _MapEventCreateDraftCleared value)?  createDraftCleared,TResult? Function( _MapEventRetryPressed value)?  retryPressed,}){
final _that = this;
switch (_that) {
case _MapEventStarted() when started != null:
return started(_that);case _MapEventPlacesRefreshRequested() when placesRefreshRequested != null:
return placesRefreshRequested(_that);case _MapEventPlacesRefreshHintDismissed() when placesRefreshHintDismissed != null:
return placesRefreshHintDismissed(_that);case _MapEventMapReady() when mapReady != null:
return mapReady(_that);case _MapEventMapErrorReported() when mapErrorReported != null:
return mapErrorReported(_that);case _MapEventSavePlaceRequested() when savePlaceRequested != null:
return savePlaceRequested(_that);case _MapEventTypeFilterToggled() when typeFilterToggled != null:
return typeFilterToggled(_that);case _MapEventTypeFilterCleared() when typeFilterCleared != null:
return typeFilterCleared(_that);case _MapEventSearchQueryChanged() when searchQueryChanged != null:
return searchQueryChanged(_that);case _MapEventSavePlaceHandled() when savePlaceHandled != null:
return savePlaceHandled(_that);case _MapEventPlacesChanged() when placesChanged != null:
return placesChanged(_that);case _MapEventMarkerSelected() when markerSelected != null:
return markerSelected(_that);case _MapEventMarkerSelectionCleared() when markerSelectionCleared != null:
return markerSelectionCleared(_that);case _MapEventFocusPlaceRequested() when focusPlaceRequested != null:
return focusPlaceRequested(_that);case _MapEventCreateDraftStarted() when createDraftStarted != null:
return createDraftStarted(_that);case _MapEventCreateDraftCleared() when createDraftCleared != null:
return createDraftCleared(_that);case _MapEventRetryPressed() when retryPressed != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  started,TResult Function()?  placesRefreshRequested,TResult Function()?  placesRefreshHintDismissed,TResult Function()?  mapReady,TResult Function( String code,  String message)?  mapErrorReported,TResult Function( String title,  String description,  double lat,  double lng,  List<PlaceType> types)?  savePlaceRequested,TResult Function( PlaceType type)?  typeFilterToggled,TResult Function()?  typeFilterCleared,TResult Function( String query)?  searchQueryChanged,TResult Function()?  savePlaceHandled,TResult Function( PlacesChange change)?  placesChanged,TResult Function( String placeId)?  markerSelected,TResult Function()?  markerSelectionCleared,TResult Function( String placeId)?  focusPlaceRequested,TResult Function( double lat,  double lng)?  createDraftStarted,TResult Function()?  createDraftCleared,TResult Function()?  retryPressed,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MapEventStarted() when started != null:
return started();case _MapEventPlacesRefreshRequested() when placesRefreshRequested != null:
return placesRefreshRequested();case _MapEventPlacesRefreshHintDismissed() when placesRefreshHintDismissed != null:
return placesRefreshHintDismissed();case _MapEventMapReady() when mapReady != null:
return mapReady();case _MapEventMapErrorReported() when mapErrorReported != null:
return mapErrorReported(_that.code,_that.message);case _MapEventSavePlaceRequested() when savePlaceRequested != null:
return savePlaceRequested(_that.title,_that.description,_that.lat,_that.lng,_that.types);case _MapEventTypeFilterToggled() when typeFilterToggled != null:
return typeFilterToggled(_that.type);case _MapEventTypeFilterCleared() when typeFilterCleared != null:
return typeFilterCleared();case _MapEventSearchQueryChanged() when searchQueryChanged != null:
return searchQueryChanged(_that.query);case _MapEventSavePlaceHandled() when savePlaceHandled != null:
return savePlaceHandled();case _MapEventPlacesChanged() when placesChanged != null:
return placesChanged(_that.change);case _MapEventMarkerSelected() when markerSelected != null:
return markerSelected(_that.placeId);case _MapEventMarkerSelectionCleared() when markerSelectionCleared != null:
return markerSelectionCleared();case _MapEventFocusPlaceRequested() when focusPlaceRequested != null:
return focusPlaceRequested(_that.placeId);case _MapEventCreateDraftStarted() when createDraftStarted != null:
return createDraftStarted(_that.lat,_that.lng);case _MapEventCreateDraftCleared() when createDraftCleared != null:
return createDraftCleared();case _MapEventRetryPressed() when retryPressed != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  started,required TResult Function()  placesRefreshRequested,required TResult Function()  placesRefreshHintDismissed,required TResult Function()  mapReady,required TResult Function( String code,  String message)  mapErrorReported,required TResult Function( String title,  String description,  double lat,  double lng,  List<PlaceType> types)  savePlaceRequested,required TResult Function( PlaceType type)  typeFilterToggled,required TResult Function()  typeFilterCleared,required TResult Function( String query)  searchQueryChanged,required TResult Function()  savePlaceHandled,required TResult Function( PlacesChange change)  placesChanged,required TResult Function( String placeId)  markerSelected,required TResult Function()  markerSelectionCleared,required TResult Function( String placeId)  focusPlaceRequested,required TResult Function( double lat,  double lng)  createDraftStarted,required TResult Function()  createDraftCleared,required TResult Function()  retryPressed,}) {final _that = this;
switch (_that) {
case _MapEventStarted():
return started();case _MapEventPlacesRefreshRequested():
return placesRefreshRequested();case _MapEventPlacesRefreshHintDismissed():
return placesRefreshHintDismissed();case _MapEventMapReady():
return mapReady();case _MapEventMapErrorReported():
return mapErrorReported(_that.code,_that.message);case _MapEventSavePlaceRequested():
return savePlaceRequested(_that.title,_that.description,_that.lat,_that.lng,_that.types);case _MapEventTypeFilterToggled():
return typeFilterToggled(_that.type);case _MapEventTypeFilterCleared():
return typeFilterCleared();case _MapEventSearchQueryChanged():
return searchQueryChanged(_that.query);case _MapEventSavePlaceHandled():
return savePlaceHandled();case _MapEventPlacesChanged():
return placesChanged(_that.change);case _MapEventMarkerSelected():
return markerSelected(_that.placeId);case _MapEventMarkerSelectionCleared():
return markerSelectionCleared();case _MapEventFocusPlaceRequested():
return focusPlaceRequested(_that.placeId);case _MapEventCreateDraftStarted():
return createDraftStarted(_that.lat,_that.lng);case _MapEventCreateDraftCleared():
return createDraftCleared();case _MapEventRetryPressed():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  started,TResult? Function()?  placesRefreshRequested,TResult? Function()?  placesRefreshHintDismissed,TResult? Function()?  mapReady,TResult? Function( String code,  String message)?  mapErrorReported,TResult? Function( String title,  String description,  double lat,  double lng,  List<PlaceType> types)?  savePlaceRequested,TResult? Function( PlaceType type)?  typeFilterToggled,TResult? Function()?  typeFilterCleared,TResult? Function( String query)?  searchQueryChanged,TResult? Function()?  savePlaceHandled,TResult? Function( PlacesChange change)?  placesChanged,TResult? Function( String placeId)?  markerSelected,TResult? Function()?  markerSelectionCleared,TResult? Function( String placeId)?  focusPlaceRequested,TResult? Function( double lat,  double lng)?  createDraftStarted,TResult? Function()?  createDraftCleared,TResult? Function()?  retryPressed,}) {final _that = this;
switch (_that) {
case _MapEventStarted() when started != null:
return started();case _MapEventPlacesRefreshRequested() when placesRefreshRequested != null:
return placesRefreshRequested();case _MapEventPlacesRefreshHintDismissed() when placesRefreshHintDismissed != null:
return placesRefreshHintDismissed();case _MapEventMapReady() when mapReady != null:
return mapReady();case _MapEventMapErrorReported() when mapErrorReported != null:
return mapErrorReported(_that.code,_that.message);case _MapEventSavePlaceRequested() when savePlaceRequested != null:
return savePlaceRequested(_that.title,_that.description,_that.lat,_that.lng,_that.types);case _MapEventTypeFilterToggled() when typeFilterToggled != null:
return typeFilterToggled(_that.type);case _MapEventTypeFilterCleared() when typeFilterCleared != null:
return typeFilterCleared();case _MapEventSearchQueryChanged() when searchQueryChanged != null:
return searchQueryChanged(_that.query);case _MapEventSavePlaceHandled() when savePlaceHandled != null:
return savePlaceHandled();case _MapEventPlacesChanged() when placesChanged != null:
return placesChanged(_that.change);case _MapEventMarkerSelected() when markerSelected != null:
return markerSelected(_that.placeId);case _MapEventMarkerSelectionCleared() when markerSelectionCleared != null:
return markerSelectionCleared();case _MapEventFocusPlaceRequested() when focusPlaceRequested != null:
return focusPlaceRequested(_that.placeId);case _MapEventCreateDraftStarted() when createDraftStarted != null:
return createDraftStarted(_that.lat,_that.lng);case _MapEventCreateDraftCleared() when createDraftCleared != null:
return createDraftCleared();case _MapEventRetryPressed() when retryPressed != null:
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


class _MapEventPlacesRefreshRequested implements MapEvent {
  const _MapEventPlacesRefreshRequested();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MapEventPlacesRefreshRequested);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'MapEvent.placesRefreshRequested()';
}


}




/// @nodoc


class _MapEventPlacesRefreshHintDismissed implements MapEvent {
  const _MapEventPlacesRefreshHintDismissed();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MapEventPlacesRefreshHintDismissed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'MapEvent.placesRefreshHintDismissed()';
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


class _MapEventMapErrorReported implements MapEvent {
  const _MapEventMapErrorReported({this.code = 'mapTileLoadError', this.message = ''});
  

@JsonKey() final  String code;
@JsonKey() final  String message;

/// Create a copy of MapEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MapEventMapErrorReportedCopyWith<_MapEventMapErrorReported> get copyWith => __$MapEventMapErrorReportedCopyWithImpl<_MapEventMapErrorReported>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MapEventMapErrorReported&&(identical(other.code, code) || other.code == code)&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,code,message);

@override
String toString() {
  return 'MapEvent.mapErrorReported(code: $code, message: $message)';
}


}

/// @nodoc
abstract mixin class _$MapEventMapErrorReportedCopyWith<$Res> implements $MapEventCopyWith<$Res> {
  factory _$MapEventMapErrorReportedCopyWith(_MapEventMapErrorReported value, $Res Function(_MapEventMapErrorReported) _then) = __$MapEventMapErrorReportedCopyWithImpl;
@useResult
$Res call({
 String code, String message
});




}
/// @nodoc
class __$MapEventMapErrorReportedCopyWithImpl<$Res>
    implements _$MapEventMapErrorReportedCopyWith<$Res> {
  __$MapEventMapErrorReportedCopyWithImpl(this._self, this._then);

  final _MapEventMapErrorReported _self;
  final $Res Function(_MapEventMapErrorReported) _then;

/// Create a copy of MapEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? code = null,Object? message = null,}) {
  return _then(_MapEventMapErrorReported(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class _MapEventSavePlaceRequested implements MapEvent {
  const _MapEventSavePlaceRequested({required this.title, required this.description, required this.lat, required this.lng,  List<PlaceType> types = const []}): _types = types;
  

 final  String title;
 final  String description;
 final  double lat;
 final  double lng;
 final  List<PlaceType> _types;
@JsonKey() List<PlaceType> get types {
  if (_types is EqualUnmodifiableListView) return _types;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_types);
}


/// Create a copy of MapEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MapEventSavePlaceRequestedCopyWith<_MapEventSavePlaceRequested> get copyWith => __$MapEventSavePlaceRequestedCopyWithImpl<_MapEventSavePlaceRequested>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MapEventSavePlaceRequested&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.lat, lat) || other.lat == lat)&&(identical(other.lng, lng) || other.lng == lng)&&const DeepCollectionEquality().equals(other._types, _types));
}


@override
int get hashCode => Object.hash(runtimeType,title,description,lat,lng,const DeepCollectionEquality().hash(_types));

@override
String toString() {
  return 'MapEvent.savePlaceRequested(title: $title, description: $description, lat: $lat, lng: $lng, types: $types)';
}


}

/// @nodoc
abstract mixin class _$MapEventSavePlaceRequestedCopyWith<$Res> implements $MapEventCopyWith<$Res> {
  factory _$MapEventSavePlaceRequestedCopyWith(_MapEventSavePlaceRequested value, $Res Function(_MapEventSavePlaceRequested) _then) = __$MapEventSavePlaceRequestedCopyWithImpl;
@useResult
$Res call({
 String title, String description, double lat, double lng, List<PlaceType> types
});




}
/// @nodoc
class __$MapEventSavePlaceRequestedCopyWithImpl<$Res>
    implements _$MapEventSavePlaceRequestedCopyWith<$Res> {
  __$MapEventSavePlaceRequestedCopyWithImpl(this._self, this._then);

  final _MapEventSavePlaceRequested _self;
  final $Res Function(_MapEventSavePlaceRequested) _then;

/// Create a copy of MapEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? title = null,Object? description = null,Object? lat = null,Object? lng = null,Object? types = null,}) {
  return _then(_MapEventSavePlaceRequested(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,lat: null == lat ? _self.lat : lat // ignore: cast_nullable_to_non_nullable
as double,lng: null == lng ? _self.lng : lng // ignore: cast_nullable_to_non_nullable
as double,types: null == types ? _self._types : types // ignore: cast_nullable_to_non_nullable
as List<PlaceType>,
  ));
}


}

/// @nodoc


class _MapEventTypeFilterToggled implements MapEvent {
  const _MapEventTypeFilterToggled({required this.type});
  

 final  PlaceType type;

/// Create a copy of MapEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MapEventTypeFilterToggledCopyWith<_MapEventTypeFilterToggled> get copyWith => __$MapEventTypeFilterToggledCopyWithImpl<_MapEventTypeFilterToggled>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MapEventTypeFilterToggled&&(identical(other.type, type) || other.type == type));
}


@override
int get hashCode => Object.hash(runtimeType,type);

@override
String toString() {
  return 'MapEvent.typeFilterToggled(type: $type)';
}


}

/// @nodoc
abstract mixin class _$MapEventTypeFilterToggledCopyWith<$Res> implements $MapEventCopyWith<$Res> {
  factory _$MapEventTypeFilterToggledCopyWith(_MapEventTypeFilterToggled value, $Res Function(_MapEventTypeFilterToggled) _then) = __$MapEventTypeFilterToggledCopyWithImpl;
@useResult
$Res call({
 PlaceType type
});




}
/// @nodoc
class __$MapEventTypeFilterToggledCopyWithImpl<$Res>
    implements _$MapEventTypeFilterToggledCopyWith<$Res> {
  __$MapEventTypeFilterToggledCopyWithImpl(this._self, this._then);

  final _MapEventTypeFilterToggled _self;
  final $Res Function(_MapEventTypeFilterToggled) _then;

/// Create a copy of MapEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? type = null,}) {
  return _then(_MapEventTypeFilterToggled(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as PlaceType,
  ));
}


}

/// @nodoc


class _MapEventTypeFilterCleared implements MapEvent {
  const _MapEventTypeFilterCleared();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MapEventTypeFilterCleared);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'MapEvent.typeFilterCleared()';
}


}




/// @nodoc


class _MapEventSearchQueryChanged implements MapEvent {
  const _MapEventSearchQueryChanged({required this.query});
  

 final  String query;

/// Create a copy of MapEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MapEventSearchQueryChangedCopyWith<_MapEventSearchQueryChanged> get copyWith => __$MapEventSearchQueryChangedCopyWithImpl<_MapEventSearchQueryChanged>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MapEventSearchQueryChanged&&(identical(other.query, query) || other.query == query));
}


@override
int get hashCode => Object.hash(runtimeType,query);

@override
String toString() {
  return 'MapEvent.searchQueryChanged(query: $query)';
}


}

/// @nodoc
abstract mixin class _$MapEventSearchQueryChangedCopyWith<$Res> implements $MapEventCopyWith<$Res> {
  factory _$MapEventSearchQueryChangedCopyWith(_MapEventSearchQueryChanged value, $Res Function(_MapEventSearchQueryChanged) _then) = __$MapEventSearchQueryChangedCopyWithImpl;
@useResult
$Res call({
 String query
});




}
/// @nodoc
class __$MapEventSearchQueryChangedCopyWithImpl<$Res>
    implements _$MapEventSearchQueryChangedCopyWith<$Res> {
  __$MapEventSearchQueryChangedCopyWithImpl(this._self, this._then);

  final _MapEventSearchQueryChanged _self;
  final $Res Function(_MapEventSearchQueryChanged) _then;

/// Create a copy of MapEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? query = null,}) {
  return _then(_MapEventSearchQueryChanged(
query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class _MapEventSavePlaceHandled implements MapEvent {
  const _MapEventSavePlaceHandled();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MapEventSavePlaceHandled);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'MapEvent.savePlaceHandled()';
}


}




/// @nodoc


class _MapEventPlacesChanged implements MapEvent {
  const _MapEventPlacesChanged({required this.change});
  

 final  PlacesChange change;

/// Create a copy of MapEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MapEventPlacesChangedCopyWith<_MapEventPlacesChanged> get copyWith => __$MapEventPlacesChangedCopyWithImpl<_MapEventPlacesChanged>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MapEventPlacesChanged&&(identical(other.change, change) || other.change == change));
}


@override
int get hashCode => Object.hash(runtimeType,change);

@override
String toString() {
  return 'MapEvent.placesChanged(change: $change)';
}


}

/// @nodoc
abstract mixin class _$MapEventPlacesChangedCopyWith<$Res> implements $MapEventCopyWith<$Res> {
  factory _$MapEventPlacesChangedCopyWith(_MapEventPlacesChanged value, $Res Function(_MapEventPlacesChanged) _then) = __$MapEventPlacesChangedCopyWithImpl;
@useResult
$Res call({
 PlacesChange change
});


$PlacesChangeCopyWith<$Res> get change;

}
/// @nodoc
class __$MapEventPlacesChangedCopyWithImpl<$Res>
    implements _$MapEventPlacesChangedCopyWith<$Res> {
  __$MapEventPlacesChangedCopyWithImpl(this._self, this._then);

  final _MapEventPlacesChanged _self;
  final $Res Function(_MapEventPlacesChanged) _then;

/// Create a copy of MapEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? change = null,}) {
  return _then(_MapEventPlacesChanged(
change: null == change ? _self.change : change // ignore: cast_nullable_to_non_nullable
as PlacesChange,
  ));
}

/// Create a copy of MapEvent
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PlacesChangeCopyWith<$Res> get change {
  
  return $PlacesChangeCopyWith<$Res>(_self.change, (value) {
    return _then(_self.copyWith(change: value));
  });
}
}

/// @nodoc


class _MapEventMarkerSelected implements MapEvent {
  const _MapEventMarkerSelected({required this.placeId});
  

 final  String placeId;

/// Create a copy of MapEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MapEventMarkerSelectedCopyWith<_MapEventMarkerSelected> get copyWith => __$MapEventMarkerSelectedCopyWithImpl<_MapEventMarkerSelected>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MapEventMarkerSelected&&(identical(other.placeId, placeId) || other.placeId == placeId));
}


@override
int get hashCode => Object.hash(runtimeType,placeId);

@override
String toString() {
  return 'MapEvent.markerSelected(placeId: $placeId)';
}


}

/// @nodoc
abstract mixin class _$MapEventMarkerSelectedCopyWith<$Res> implements $MapEventCopyWith<$Res> {
  factory _$MapEventMarkerSelectedCopyWith(_MapEventMarkerSelected value, $Res Function(_MapEventMarkerSelected) _then) = __$MapEventMarkerSelectedCopyWithImpl;
@useResult
$Res call({
 String placeId
});




}
/// @nodoc
class __$MapEventMarkerSelectedCopyWithImpl<$Res>
    implements _$MapEventMarkerSelectedCopyWith<$Res> {
  __$MapEventMarkerSelectedCopyWithImpl(this._self, this._then);

  final _MapEventMarkerSelected _self;
  final $Res Function(_MapEventMarkerSelected) _then;

/// Create a copy of MapEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? placeId = null,}) {
  return _then(_MapEventMarkerSelected(
placeId: null == placeId ? _self.placeId : placeId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class _MapEventMarkerSelectionCleared implements MapEvent {
  const _MapEventMarkerSelectionCleared();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MapEventMarkerSelectionCleared);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'MapEvent.markerSelectionCleared()';
}


}




/// @nodoc


class _MapEventFocusPlaceRequested implements MapEvent {
  const _MapEventFocusPlaceRequested({required this.placeId});
  

 final  String placeId;

/// Create a copy of MapEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MapEventFocusPlaceRequestedCopyWith<_MapEventFocusPlaceRequested> get copyWith => __$MapEventFocusPlaceRequestedCopyWithImpl<_MapEventFocusPlaceRequested>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MapEventFocusPlaceRequested&&(identical(other.placeId, placeId) || other.placeId == placeId));
}


@override
int get hashCode => Object.hash(runtimeType,placeId);

@override
String toString() {
  return 'MapEvent.focusPlaceRequested(placeId: $placeId)';
}


}

/// @nodoc
abstract mixin class _$MapEventFocusPlaceRequestedCopyWith<$Res> implements $MapEventCopyWith<$Res> {
  factory _$MapEventFocusPlaceRequestedCopyWith(_MapEventFocusPlaceRequested value, $Res Function(_MapEventFocusPlaceRequested) _then) = __$MapEventFocusPlaceRequestedCopyWithImpl;
@useResult
$Res call({
 String placeId
});




}
/// @nodoc
class __$MapEventFocusPlaceRequestedCopyWithImpl<$Res>
    implements _$MapEventFocusPlaceRequestedCopyWith<$Res> {
  __$MapEventFocusPlaceRequestedCopyWithImpl(this._self, this._then);

  final _MapEventFocusPlaceRequested _self;
  final $Res Function(_MapEventFocusPlaceRequested) _then;

/// Create a copy of MapEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? placeId = null,}) {
  return _then(_MapEventFocusPlaceRequested(
placeId: null == placeId ? _self.placeId : placeId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class _MapEventCreateDraftStarted implements MapEvent {
  const _MapEventCreateDraftStarted({required this.lat, required this.lng});
  

 final  double lat;
 final  double lng;

/// Create a copy of MapEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MapEventCreateDraftStartedCopyWith<_MapEventCreateDraftStarted> get copyWith => __$MapEventCreateDraftStartedCopyWithImpl<_MapEventCreateDraftStarted>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MapEventCreateDraftStarted&&(identical(other.lat, lat) || other.lat == lat)&&(identical(other.lng, lng) || other.lng == lng));
}


@override
int get hashCode => Object.hash(runtimeType,lat,lng);

@override
String toString() {
  return 'MapEvent.createDraftStarted(lat: $lat, lng: $lng)';
}


}

/// @nodoc
abstract mixin class _$MapEventCreateDraftStartedCopyWith<$Res> implements $MapEventCopyWith<$Res> {
  factory _$MapEventCreateDraftStartedCopyWith(_MapEventCreateDraftStarted value, $Res Function(_MapEventCreateDraftStarted) _then) = __$MapEventCreateDraftStartedCopyWithImpl;
@useResult
$Res call({
 double lat, double lng
});




}
/// @nodoc
class __$MapEventCreateDraftStartedCopyWithImpl<$Res>
    implements _$MapEventCreateDraftStartedCopyWith<$Res> {
  __$MapEventCreateDraftStartedCopyWithImpl(this._self, this._then);

  final _MapEventCreateDraftStarted _self;
  final $Res Function(_MapEventCreateDraftStarted) _then;

/// Create a copy of MapEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? lat = null,Object? lng = null,}) {
  return _then(_MapEventCreateDraftStarted(
lat: null == lat ? _self.lat : lat // ignore: cast_nullable_to_non_nullable
as double,lng: null == lng ? _self.lng : lng // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

/// @nodoc


class _MapEventCreateDraftCleared implements MapEvent {
  const _MapEventCreateDraftCleared();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MapEventCreateDraftCleared);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'MapEvent.createDraftCleared()';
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

 List<Place> get places; UnionState<List<Place>> get placesLoad; UnionState<List<Place>> get placesRefresh; UnionState<Place> get placeSave; bool get mapReady; bool get basemapLoading; bool get basemapError; String get basemapErrorCode; bool get showPlacesRefreshHint; String? get selectedPlaceId;/// When true, MapPage should center the camera on [selectedPlace] without
/// opening the details dialog (e.g. favorite → map navigation).
 bool get centerOnSelection; List<PlaceType> get typeFilter; String get searchQuery; PlaceMapPatch? get lastPatch;
/// Create a copy of MapState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MapStateCopyWith<MapState> get copyWith => _$MapStateCopyWithImpl<MapState>(this as MapState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MapState&&const DeepCollectionEquality().equals(other.places, places)&&(identical(other.placesLoad, placesLoad) || other.placesLoad == placesLoad)&&(identical(other.placesRefresh, placesRefresh) || other.placesRefresh == placesRefresh)&&(identical(other.placeSave, placeSave) || other.placeSave == placeSave)&&(identical(other.mapReady, mapReady) || other.mapReady == mapReady)&&(identical(other.basemapLoading, basemapLoading) || other.basemapLoading == basemapLoading)&&(identical(other.basemapError, basemapError) || other.basemapError == basemapError)&&(identical(other.basemapErrorCode, basemapErrorCode) || other.basemapErrorCode == basemapErrorCode)&&(identical(other.showPlacesRefreshHint, showPlacesRefreshHint) || other.showPlacesRefreshHint == showPlacesRefreshHint)&&(identical(other.selectedPlaceId, selectedPlaceId) || other.selectedPlaceId == selectedPlaceId)&&(identical(other.centerOnSelection, centerOnSelection) || other.centerOnSelection == centerOnSelection)&&const DeepCollectionEquality().equals(other.typeFilter, typeFilter)&&(identical(other.searchQuery, searchQuery) || other.searchQuery == searchQuery)&&(identical(other.lastPatch, lastPatch) || other.lastPatch == lastPatch));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(places),placesLoad,placesRefresh,placeSave,mapReady,basemapLoading,basemapError,basemapErrorCode,showPlacesRefreshHint,selectedPlaceId,centerOnSelection,const DeepCollectionEquality().hash(typeFilter),searchQuery,lastPatch);

@override
String toString() {
  return 'MapState(places: $places, placesLoad: $placesLoad, placesRefresh: $placesRefresh, placeSave: $placeSave, mapReady: $mapReady, basemapLoading: $basemapLoading, basemapError: $basemapError, basemapErrorCode: $basemapErrorCode, showPlacesRefreshHint: $showPlacesRefreshHint, selectedPlaceId: $selectedPlaceId, centerOnSelection: $centerOnSelection, typeFilter: $typeFilter, searchQuery: $searchQuery, lastPatch: $lastPatch)';
}


}

/// @nodoc
abstract mixin class $MapStateCopyWith<$Res>  {
  factory $MapStateCopyWith(MapState value, $Res Function(MapState) _then) = _$MapStateCopyWithImpl;
@useResult
$Res call({
 List<Place> places, UnionState<List<Place>> placesLoad, UnionState<List<Place>> placesRefresh, UnionState<Place> placeSave, bool mapReady, bool basemapLoading, bool basemapError, String basemapErrorCode, bool showPlacesRefreshHint, String? selectedPlaceId, bool centerOnSelection, List<PlaceType> typeFilter, String searchQuery, PlaceMapPatch? lastPatch
});


$UnionStateCopyWith<List<Place>, $Res> get placesLoad;$UnionStateCopyWith<List<Place>, $Res> get placesRefresh;$UnionStateCopyWith<Place, $Res> get placeSave;$PlaceMapPatchCopyWith<$Res>? get lastPatch;

}
/// @nodoc
class _$MapStateCopyWithImpl<$Res>
    implements $MapStateCopyWith<$Res> {
  _$MapStateCopyWithImpl(this._self, this._then);

  final MapState _self;
  final $Res Function(MapState) _then;

/// Create a copy of MapState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? places = null,Object? placesLoad = null,Object? placesRefresh = null,Object? placeSave = null,Object? mapReady = null,Object? basemapLoading = null,Object? basemapError = null,Object? basemapErrorCode = null,Object? showPlacesRefreshHint = null,Object? selectedPlaceId = freezed,Object? centerOnSelection = null,Object? typeFilter = null,Object? searchQuery = null,Object? lastPatch = freezed,}) {
  return _then(MapState(
places: null == places ? _self.places : places // ignore: cast_nullable_to_non_nullable
as List<Place>,placesLoad: null == placesLoad ? _self.placesLoad : placesLoad // ignore: cast_nullable_to_non_nullable
as UnionState<List<Place>>,placesRefresh: null == placesRefresh ? _self.placesRefresh : placesRefresh // ignore: cast_nullable_to_non_nullable
as UnionState<List<Place>>,placeSave: null == placeSave ? _self.placeSave : placeSave // ignore: cast_nullable_to_non_nullable
as UnionState<Place>,mapReady: null == mapReady ? _self.mapReady : mapReady // ignore: cast_nullable_to_non_nullable
as bool,basemapLoading: null == basemapLoading ? _self.basemapLoading : basemapLoading // ignore: cast_nullable_to_non_nullable
as bool,basemapError: null == basemapError ? _self.basemapError : basemapError // ignore: cast_nullable_to_non_nullable
as bool,basemapErrorCode: null == basemapErrorCode ? _self.basemapErrorCode : basemapErrorCode // ignore: cast_nullable_to_non_nullable
as String,showPlacesRefreshHint: null == showPlacesRefreshHint ? _self.showPlacesRefreshHint : showPlacesRefreshHint // ignore: cast_nullable_to_non_nullable
as bool,selectedPlaceId: freezed == selectedPlaceId ? _self.selectedPlaceId : selectedPlaceId // ignore: cast_nullable_to_non_nullable
as String?,centerOnSelection: null == centerOnSelection ? _self.centerOnSelection : centerOnSelection // ignore: cast_nullable_to_non_nullable
as bool,typeFilter: null == typeFilter ? _self.typeFilter : typeFilter // ignore: cast_nullable_to_non_nullable
as List<PlaceType>,searchQuery: null == searchQuery ? _self.searchQuery : searchQuery // ignore: cast_nullable_to_non_nullable
as String,lastPatch: freezed == lastPatch ? _self.lastPatch : lastPatch // ignore: cast_nullable_to_non_nullable
as PlaceMapPatch?,
  ));
}
/// Create a copy of MapState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UnionStateCopyWith<List<Place>, $Res> get placesLoad {
  
  return $UnionStateCopyWith<List<Place>, $Res>(_self.placesLoad, (value) {
    return _then(_self.copyWith(placesLoad: value));
  });
}/// Create a copy of MapState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UnionStateCopyWith<List<Place>, $Res> get placesRefresh {
  
  return $UnionStateCopyWith<List<Place>, $Res>(_self.placesRefresh, (value) {
    return _then(_self.copyWith(placesRefresh: value));
  });
}/// Create a copy of MapState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UnionStateCopyWith<Place, $Res> get placeSave {
  
  return $UnionStateCopyWith<Place, $Res>(_self.placeSave, (value) {
    return _then(_self.copyWith(placeSave: value));
  });
}/// Create a copy of MapState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PlaceMapPatchCopyWith<$Res>? get lastPatch {
    if (_self.lastPatch == null) {
    return null;
  }

  return $PlaceMapPatchCopyWith<$Res>(_self.lastPatch!, (value) {
    return _then(_self.copyWith(lastPatch: value));
  });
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<Place> places,  UnionState<List<Place>> placesLoad,  UnionState<List<Place>> placesRefresh,  UnionState<Place> placeSave,  bool mapReady,  bool basemapLoading,  bool basemapError,  String basemapErrorCode,  bool showPlacesRefreshHint,  String? selectedPlaceId,  bool centerOnSelection,  List<PlaceType> typeFilter,  String searchQuery,  PlaceMapPatch? lastPatch)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MapState() when $default != null:
return $default(_that.places,_that.placesLoad,_that.placesRefresh,_that.placeSave,_that.mapReady,_that.basemapLoading,_that.basemapError,_that.basemapErrorCode,_that.showPlacesRefreshHint,_that.selectedPlaceId,_that.centerOnSelection,_that.typeFilter,_that.searchQuery,_that.lastPatch);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<Place> places,  UnionState<List<Place>> placesLoad,  UnionState<List<Place>> placesRefresh,  UnionState<Place> placeSave,  bool mapReady,  bool basemapLoading,  bool basemapError,  String basemapErrorCode,  bool showPlacesRefreshHint,  String? selectedPlaceId,  bool centerOnSelection,  List<PlaceType> typeFilter,  String searchQuery,  PlaceMapPatch? lastPatch)  $default,) {final _that = this;
switch (_that) {
case _MapState():
return $default(_that.places,_that.placesLoad,_that.placesRefresh,_that.placeSave,_that.mapReady,_that.basemapLoading,_that.basemapError,_that.basemapErrorCode,_that.showPlacesRefreshHint,_that.selectedPlaceId,_that.centerOnSelection,_that.typeFilter,_that.searchQuery,_that.lastPatch);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<Place> places,  UnionState<List<Place>> placesLoad,  UnionState<List<Place>> placesRefresh,  UnionState<Place> placeSave,  bool mapReady,  bool basemapLoading,  bool basemapError,  String basemapErrorCode,  bool showPlacesRefreshHint,  String? selectedPlaceId,  bool centerOnSelection,  List<PlaceType> typeFilter,  String searchQuery,  PlaceMapPatch? lastPatch)?  $default,) {final _that = this;
switch (_that) {
case _MapState() when $default != null:
return $default(_that.places,_that.placesLoad,_that.placesRefresh,_that.placeSave,_that.mapReady,_that.basemapLoading,_that.basemapError,_that.basemapErrorCode,_that.showPlacesRefreshHint,_that.selectedPlaceId,_that.centerOnSelection,_that.typeFilter,_that.searchQuery,_that.lastPatch);case _:
  return null;

}
}

}

/// @nodoc


class _MapState extends MapState {
  const _MapState({ List<Place> places = const [], this.placesLoad = const UnionState<List<Place>>.initial(), this.placesRefresh = const UnionState<List<Place>>.initial(), this.placeSave = const UnionState<Place>.initial(), this.mapReady = false, this.basemapLoading = false, this.basemapError = false, this.basemapErrorCode = 'mapTileLoadError', this.showPlacesRefreshHint = false, this.selectedPlaceId, this.centerOnSelection = false,  List<PlaceType> typeFilter = const [], this.searchQuery = '', this.lastPatch}): _places = places,_typeFilter = typeFilter,super._();
  

 final  List<Place> _places;
@override@JsonKey() List<Place> get places {
  if (_places is EqualUnmodifiableListView) return _places;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_places);
}

@override@JsonKey() final  UnionState<List<Place>> placesLoad;
@override@JsonKey() final  UnionState<List<Place>> placesRefresh;
@override@JsonKey() final  UnionState<Place> placeSave;
@override@JsonKey() final  bool mapReady;
@override@JsonKey() final  bool basemapLoading;
@override@JsonKey() final  bool basemapError;
@override@JsonKey() final  String basemapErrorCode;
@override@JsonKey() final  bool showPlacesRefreshHint;
@override final  String? selectedPlaceId;
/// When true, MapPage should center the camera on [selectedPlace] without
/// opening the details dialog (e.g. favorite → map navigation).
@override@JsonKey() final  bool centerOnSelection;
 final  List<PlaceType> _typeFilter;
@override@JsonKey() List<PlaceType> get typeFilter {
  if (_typeFilter is EqualUnmodifiableListView) return _typeFilter;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_typeFilter);
}

@override@JsonKey() final  String searchQuery;
@override final  PlaceMapPatch? lastPatch;

/// Create a copy of MapState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MapStateCopyWith<_MapState> get copyWith => __$MapStateCopyWithImpl<_MapState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MapState&&const DeepCollectionEquality().equals(other._places, _places)&&(identical(other.placesLoad, placesLoad) || other.placesLoad == placesLoad)&&(identical(other.placesRefresh, placesRefresh) || other.placesRefresh == placesRefresh)&&(identical(other.placeSave, placeSave) || other.placeSave == placeSave)&&(identical(other.mapReady, mapReady) || other.mapReady == mapReady)&&(identical(other.basemapLoading, basemapLoading) || other.basemapLoading == basemapLoading)&&(identical(other.basemapError, basemapError) || other.basemapError == basemapError)&&(identical(other.basemapErrorCode, basemapErrorCode) || other.basemapErrorCode == basemapErrorCode)&&(identical(other.showPlacesRefreshHint, showPlacesRefreshHint) || other.showPlacesRefreshHint == showPlacesRefreshHint)&&(identical(other.selectedPlaceId, selectedPlaceId) || other.selectedPlaceId == selectedPlaceId)&&(identical(other.centerOnSelection, centerOnSelection) || other.centerOnSelection == centerOnSelection)&&const DeepCollectionEquality().equals(other._typeFilter, _typeFilter)&&(identical(other.searchQuery, searchQuery) || other.searchQuery == searchQuery)&&(identical(other.lastPatch, lastPatch) || other.lastPatch == lastPatch));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_places),placesLoad,placesRefresh,placeSave,mapReady,basemapLoading,basemapError,basemapErrorCode,showPlacesRefreshHint,selectedPlaceId,centerOnSelection,const DeepCollectionEquality().hash(_typeFilter),searchQuery,lastPatch);

@override
String toString() {
  return 'MapState(places: $places, placesLoad: $placesLoad, placesRefresh: $placesRefresh, placeSave: $placeSave, mapReady: $mapReady, basemapLoading: $basemapLoading, basemapError: $basemapError, basemapErrorCode: $basemapErrorCode, showPlacesRefreshHint: $showPlacesRefreshHint, selectedPlaceId: $selectedPlaceId, centerOnSelection: $centerOnSelection, typeFilter: $typeFilter, searchQuery: $searchQuery, lastPatch: $lastPatch)';
}


}

/// @nodoc
abstract mixin class _$MapStateCopyWith<$Res> implements $MapStateCopyWith<$Res> {
  factory _$MapStateCopyWith(_MapState value, $Res Function(_MapState) _then) = __$MapStateCopyWithImpl;
@override @useResult
$Res call({
 List<Place> places, UnionState<List<Place>> placesLoad, UnionState<List<Place>> placesRefresh, UnionState<Place> placeSave, bool mapReady, bool basemapLoading, bool basemapError, String basemapErrorCode, bool showPlacesRefreshHint, String? selectedPlaceId, bool centerOnSelection, List<PlaceType> typeFilter, String searchQuery, PlaceMapPatch? lastPatch
});


@override $UnionStateCopyWith<List<Place>, $Res> get placesLoad;@override $UnionStateCopyWith<List<Place>, $Res> get placesRefresh;@override $UnionStateCopyWith<Place, $Res> get placeSave;@override $PlaceMapPatchCopyWith<$Res>? get lastPatch;

}
/// @nodoc
class __$MapStateCopyWithImpl<$Res>
    implements _$MapStateCopyWith<$Res> {
  __$MapStateCopyWithImpl(this._self, this._then);

  final _MapState _self;
  final $Res Function(_MapState) _then;

/// Create a copy of MapState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? places = null,Object? placesLoad = null,Object? placesRefresh = null,Object? placeSave = null,Object? mapReady = null,Object? basemapLoading = null,Object? basemapError = null,Object? basemapErrorCode = null,Object? showPlacesRefreshHint = null,Object? selectedPlaceId = freezed,Object? centerOnSelection = null,Object? typeFilter = null,Object? searchQuery = null,Object? lastPatch = freezed,}) {
  return _then(_MapState(
places: null == places ? _self._places : places // ignore: cast_nullable_to_non_nullable
as List<Place>,placesLoad: null == placesLoad ? _self.placesLoad : placesLoad // ignore: cast_nullable_to_non_nullable
as UnionState<List<Place>>,placesRefresh: null == placesRefresh ? _self.placesRefresh : placesRefresh // ignore: cast_nullable_to_non_nullable
as UnionState<List<Place>>,placeSave: null == placeSave ? _self.placeSave : placeSave // ignore: cast_nullable_to_non_nullable
as UnionState<Place>,mapReady: null == mapReady ? _self.mapReady : mapReady // ignore: cast_nullable_to_non_nullable
as bool,basemapLoading: null == basemapLoading ? _self.basemapLoading : basemapLoading // ignore: cast_nullable_to_non_nullable
as bool,basemapError: null == basemapError ? _self.basemapError : basemapError // ignore: cast_nullable_to_non_nullable
as bool,basemapErrorCode: null == basemapErrorCode ? _self.basemapErrorCode : basemapErrorCode // ignore: cast_nullable_to_non_nullable
as String,showPlacesRefreshHint: null == showPlacesRefreshHint ? _self.showPlacesRefreshHint : showPlacesRefreshHint // ignore: cast_nullable_to_non_nullable
as bool,selectedPlaceId: freezed == selectedPlaceId ? _self.selectedPlaceId : selectedPlaceId // ignore: cast_nullable_to_non_nullable
as String?,centerOnSelection: null == centerOnSelection ? _self.centerOnSelection : centerOnSelection // ignore: cast_nullable_to_non_nullable
as bool,typeFilter: null == typeFilter ? _self._typeFilter : typeFilter // ignore: cast_nullable_to_non_nullable
as List<PlaceType>,searchQuery: null == searchQuery ? _self.searchQuery : searchQuery // ignore: cast_nullable_to_non_nullable
as String,lastPatch: freezed == lastPatch ? _self.lastPatch : lastPatch // ignore: cast_nullable_to_non_nullable
as PlaceMapPatch?,
  ));
}

/// Create a copy of MapState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UnionStateCopyWith<List<Place>, $Res> get placesLoad {
  
  return $UnionStateCopyWith<List<Place>, $Res>(_self.placesLoad, (value) {
    return _then(_self.copyWith(placesLoad: value));
  });
}/// Create a copy of MapState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UnionStateCopyWith<List<Place>, $Res> get placesRefresh {
  
  return $UnionStateCopyWith<List<Place>, $Res>(_self.placesRefresh, (value) {
    return _then(_self.copyWith(placesRefresh: value));
  });
}/// Create a copy of MapState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UnionStateCopyWith<Place, $Res> get placeSave {
  
  return $UnionStateCopyWith<Place, $Res>(_self.placeSave, (value) {
    return _then(_self.copyWith(placeSave: value));
  });
}/// Create a copy of MapState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PlaceMapPatchCopyWith<$Res>? get lastPatch {
    if (_self.lastPatch == null) {
    return null;
  }

  return $PlaceMapPatchCopyWith<$Res>(_self.lastPatch!, (value) {
    return _then(_self.copyWith(lastPatch: value));
  });
}
}

/// @nodoc
mixin _$PlaceMapPatch {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlaceMapPatch);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'PlaceMapPatch()';
}


}

/// @nodoc
class $PlaceMapPatchCopyWith<$Res>  {
$PlaceMapPatchCopyWith(PlaceMapPatch _, $Res Function(PlaceMapPatch) __);
}


/// Adds pattern-matching-related methods to [PlaceMapPatch].
extension PlaceMapPatchPatterns on PlaceMapPatch {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( PlaceMapPatchRemoved value)?  removed,TResult Function( PlaceMapPatchUpserted value)?  upserted,TResult Function( PlaceMapPatchReplaced value)?  replaced,TResult Function( PlaceMapPatchDraftCommitted value)?  draftCommitted,required TResult orElse(),}){
final _that = this;
switch (_that) {
case PlaceMapPatchRemoved() when removed != null:
return removed(_that);case PlaceMapPatchUpserted() when upserted != null:
return upserted(_that);case PlaceMapPatchReplaced() when replaced != null:
return replaced(_that);case PlaceMapPatchDraftCommitted() when draftCommitted != null:
return draftCommitted(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( PlaceMapPatchRemoved value)  removed,required TResult Function( PlaceMapPatchUpserted value)  upserted,required TResult Function( PlaceMapPatchReplaced value)  replaced,required TResult Function( PlaceMapPatchDraftCommitted value)  draftCommitted,}){
final _that = this;
switch (_that) {
case PlaceMapPatchRemoved():
return removed(_that);case PlaceMapPatchUpserted():
return upserted(_that);case PlaceMapPatchReplaced():
return replaced(_that);case PlaceMapPatchDraftCommitted():
return draftCommitted(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( PlaceMapPatchRemoved value)?  removed,TResult? Function( PlaceMapPatchUpserted value)?  upserted,TResult? Function( PlaceMapPatchReplaced value)?  replaced,TResult? Function( PlaceMapPatchDraftCommitted value)?  draftCommitted,}){
final _that = this;
switch (_that) {
case PlaceMapPatchRemoved() when removed != null:
return removed(_that);case PlaceMapPatchUpserted() when upserted != null:
return upserted(_that);case PlaceMapPatchReplaced() when replaced != null:
return replaced(_that);case PlaceMapPatchDraftCommitted() when draftCommitted != null:
return draftCommitted(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String placeId)?  removed,TResult Function( Place place)?  upserted,TResult Function( List<Place> places)?  replaced,TResult Function( String draftId,  Place place)?  draftCommitted,required TResult orElse(),}) {final _that = this;
switch (_that) {
case PlaceMapPatchRemoved() when removed != null:
return removed(_that.placeId);case PlaceMapPatchUpserted() when upserted != null:
return upserted(_that.place);case PlaceMapPatchReplaced() when replaced != null:
return replaced(_that.places);case PlaceMapPatchDraftCommitted() when draftCommitted != null:
return draftCommitted(_that.draftId,_that.place);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String placeId)  removed,required TResult Function( Place place)  upserted,required TResult Function( List<Place> places)  replaced,required TResult Function( String draftId,  Place place)  draftCommitted,}) {final _that = this;
switch (_that) {
case PlaceMapPatchRemoved():
return removed(_that.placeId);case PlaceMapPatchUpserted():
return upserted(_that.place);case PlaceMapPatchReplaced():
return replaced(_that.places);case PlaceMapPatchDraftCommitted():
return draftCommitted(_that.draftId,_that.place);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String placeId)?  removed,TResult? Function( Place place)?  upserted,TResult? Function( List<Place> places)?  replaced,TResult? Function( String draftId,  Place place)?  draftCommitted,}) {final _that = this;
switch (_that) {
case PlaceMapPatchRemoved() when removed != null:
return removed(_that.placeId);case PlaceMapPatchUpserted() when upserted != null:
return upserted(_that.place);case PlaceMapPatchReplaced() when replaced != null:
return replaced(_that.places);case PlaceMapPatchDraftCommitted() when draftCommitted != null:
return draftCommitted(_that.draftId,_that.place);case _:
  return null;

}
}

}

/// @nodoc


class PlaceMapPatchRemoved implements PlaceMapPatch {
  const PlaceMapPatchRemoved({required this.placeId});
  

 final  String placeId;

/// Create a copy of PlaceMapPatch
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlaceMapPatchRemovedCopyWith<PlaceMapPatchRemoved> get copyWith => _$PlaceMapPatchRemovedCopyWithImpl<PlaceMapPatchRemoved>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlaceMapPatchRemoved&&(identical(other.placeId, placeId) || other.placeId == placeId));
}


@override
int get hashCode => Object.hash(runtimeType,placeId);

@override
String toString() {
  return 'PlaceMapPatch.removed(placeId: $placeId)';
}


}

/// @nodoc
abstract mixin class $PlaceMapPatchRemovedCopyWith<$Res> implements $PlaceMapPatchCopyWith<$Res> {
  factory $PlaceMapPatchRemovedCopyWith(PlaceMapPatchRemoved value, $Res Function(PlaceMapPatchRemoved) _then) = _$PlaceMapPatchRemovedCopyWithImpl;
@useResult
$Res call({
 String placeId
});




}
/// @nodoc
class _$PlaceMapPatchRemovedCopyWithImpl<$Res>
    implements $PlaceMapPatchRemovedCopyWith<$Res> {
  _$PlaceMapPatchRemovedCopyWithImpl(this._self, this._then);

  final PlaceMapPatchRemoved _self;
  final $Res Function(PlaceMapPatchRemoved) _then;

/// Create a copy of PlaceMapPatch
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? placeId = null,}) {
  return _then(PlaceMapPatchRemoved(
placeId: null == placeId ? _self.placeId : placeId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class PlaceMapPatchUpserted implements PlaceMapPatch {
  const PlaceMapPatchUpserted({required this.place});
  

 final  Place place;

/// Create a copy of PlaceMapPatch
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlaceMapPatchUpsertedCopyWith<PlaceMapPatchUpserted> get copyWith => _$PlaceMapPatchUpsertedCopyWithImpl<PlaceMapPatchUpserted>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlaceMapPatchUpserted&&(identical(other.place, place) || other.place == place));
}


@override
int get hashCode => Object.hash(runtimeType,place);

@override
String toString() {
  return 'PlaceMapPatch.upserted(place: $place)';
}


}

/// @nodoc
abstract mixin class $PlaceMapPatchUpsertedCopyWith<$Res> implements $PlaceMapPatchCopyWith<$Res> {
  factory $PlaceMapPatchUpsertedCopyWith(PlaceMapPatchUpserted value, $Res Function(PlaceMapPatchUpserted) _then) = _$PlaceMapPatchUpsertedCopyWithImpl;
@useResult
$Res call({
 Place place
});


$PlaceCopyWith<$Res> get place;

}
/// @nodoc
class _$PlaceMapPatchUpsertedCopyWithImpl<$Res>
    implements $PlaceMapPatchUpsertedCopyWith<$Res> {
  _$PlaceMapPatchUpsertedCopyWithImpl(this._self, this._then);

  final PlaceMapPatchUpserted _self;
  final $Res Function(PlaceMapPatchUpserted) _then;

/// Create a copy of PlaceMapPatch
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? place = null,}) {
  return _then(PlaceMapPatchUpserted(
place: null == place ? _self.place : place // ignore: cast_nullable_to_non_nullable
as Place,
  ));
}

/// Create a copy of PlaceMapPatch
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PlaceCopyWith<$Res> get place {
  
  return $PlaceCopyWith<$Res>(_self.place, (value) {
    return _then(_self.copyWith(place: value));
  });
}
}

/// @nodoc


class PlaceMapPatchReplaced implements PlaceMapPatch {
  const PlaceMapPatchReplaced({required  List<Place> places}): _places = places;
  

 final  List<Place> _places;
 List<Place> get places {
  if (_places is EqualUnmodifiableListView) return _places;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_places);
}


/// Create a copy of PlaceMapPatch
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlaceMapPatchReplacedCopyWith<PlaceMapPatchReplaced> get copyWith => _$PlaceMapPatchReplacedCopyWithImpl<PlaceMapPatchReplaced>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlaceMapPatchReplaced&&const DeepCollectionEquality().equals(other._places, _places));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_places));

@override
String toString() {
  return 'PlaceMapPatch.replaced(places: $places)';
}


}

/// @nodoc
abstract mixin class $PlaceMapPatchReplacedCopyWith<$Res> implements $PlaceMapPatchCopyWith<$Res> {
  factory $PlaceMapPatchReplacedCopyWith(PlaceMapPatchReplaced value, $Res Function(PlaceMapPatchReplaced) _then) = _$PlaceMapPatchReplacedCopyWithImpl;
@useResult
$Res call({
 List<Place> places
});




}
/// @nodoc
class _$PlaceMapPatchReplacedCopyWithImpl<$Res>
    implements $PlaceMapPatchReplacedCopyWith<$Res> {
  _$PlaceMapPatchReplacedCopyWithImpl(this._self, this._then);

  final PlaceMapPatchReplaced _self;
  final $Res Function(PlaceMapPatchReplaced) _then;

/// Create a copy of PlaceMapPatch
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? places = null,}) {
  return _then(PlaceMapPatchReplaced(
places: null == places ? _self._places : places // ignore: cast_nullable_to_non_nullable
as List<Place>,
  ));
}


}

/// @nodoc


class PlaceMapPatchDraftCommitted implements PlaceMapPatch {
  const PlaceMapPatchDraftCommitted({required this.draftId, required this.place});
  

 final  String draftId;
 final  Place place;

/// Create a copy of PlaceMapPatch
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlaceMapPatchDraftCommittedCopyWith<PlaceMapPatchDraftCommitted> get copyWith => _$PlaceMapPatchDraftCommittedCopyWithImpl<PlaceMapPatchDraftCommitted>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlaceMapPatchDraftCommitted&&(identical(other.draftId, draftId) || other.draftId == draftId)&&(identical(other.place, place) || other.place == place));
}


@override
int get hashCode => Object.hash(runtimeType,draftId,place);

@override
String toString() {
  return 'PlaceMapPatch.draftCommitted(draftId: $draftId, place: $place)';
}


}

/// @nodoc
abstract mixin class $PlaceMapPatchDraftCommittedCopyWith<$Res> implements $PlaceMapPatchCopyWith<$Res> {
  factory $PlaceMapPatchDraftCommittedCopyWith(PlaceMapPatchDraftCommitted value, $Res Function(PlaceMapPatchDraftCommitted) _then) = _$PlaceMapPatchDraftCommittedCopyWithImpl;
@useResult
$Res call({
 String draftId, Place place
});


$PlaceCopyWith<$Res> get place;

}
/// @nodoc
class _$PlaceMapPatchDraftCommittedCopyWithImpl<$Res>
    implements $PlaceMapPatchDraftCommittedCopyWith<$Res> {
  _$PlaceMapPatchDraftCommittedCopyWithImpl(this._self, this._then);

  final PlaceMapPatchDraftCommitted _self;
  final $Res Function(PlaceMapPatchDraftCommitted) _then;

/// Create a copy of PlaceMapPatch
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? draftId = null,Object? place = null,}) {
  return _then(PlaceMapPatchDraftCommitted(
draftId: null == draftId ? _self.draftId : draftId // ignore: cast_nullable_to_non_nullable
as String,place: null == place ? _self.place : place // ignore: cast_nullable_to_non_nullable
as Place,
  ));
}

/// Create a copy of PlaceMapPatch
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PlaceCopyWith<$Res> get place {
  
  return $PlaceCopyWith<$Res>(_self.place, (value) {
    return _then(_self.copyWith(place: value));
  });
}
}

// dart format on
