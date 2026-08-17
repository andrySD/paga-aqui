// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'my_places_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MyPlacesEvent {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MyPlacesEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'MyPlacesEvent()';
}


}

/// @nodoc
class $MyPlacesEventCopyWith<$Res>  {
$MyPlacesEventCopyWith(MyPlacesEvent _, $Res Function(MyPlacesEvent) __);
}


/// Adds pattern-matching-related methods to [MyPlacesEvent].
extension MyPlacesEventPatterns on MyPlacesEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( _MyPlacesEventStarted value)?  started,TResult Function( _MyPlacesEventRefreshRequested value)?  refreshRequested,TResult Function( _MyPlacesEventSearchQueryChanged value)?  searchQueryChanged,TResult Function( _MyPlacesEventUpdatePlaceRequested value)?  updatePlaceRequested,TResult Function( _MyPlacesEventUpdatePlaceHandled value)?  updatePlaceHandled,TResult Function( _MyPlacesEventHidePlaceRequested value)?  hidePlaceRequested,TResult Function( _MyPlacesEventHidePlaceHandled value)?  hidePlaceHandled,TResult Function( _MyPlacesEventPlacesChanged value)?  placesChanged,required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MyPlacesEventStarted() when started != null:
return started(_that);case _MyPlacesEventRefreshRequested() when refreshRequested != null:
return refreshRequested(_that);case _MyPlacesEventSearchQueryChanged() when searchQueryChanged != null:
return searchQueryChanged(_that);case _MyPlacesEventUpdatePlaceRequested() when updatePlaceRequested != null:
return updatePlaceRequested(_that);case _MyPlacesEventUpdatePlaceHandled() when updatePlaceHandled != null:
return updatePlaceHandled(_that);case _MyPlacesEventHidePlaceRequested() when hidePlaceRequested != null:
return hidePlaceRequested(_that);case _MyPlacesEventHidePlaceHandled() when hidePlaceHandled != null:
return hidePlaceHandled(_that);case _MyPlacesEventPlacesChanged() when placesChanged != null:
return placesChanged(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( _MyPlacesEventStarted value)  started,required TResult Function( _MyPlacesEventRefreshRequested value)  refreshRequested,required TResult Function( _MyPlacesEventSearchQueryChanged value)  searchQueryChanged,required TResult Function( _MyPlacesEventUpdatePlaceRequested value)  updatePlaceRequested,required TResult Function( _MyPlacesEventUpdatePlaceHandled value)  updatePlaceHandled,required TResult Function( _MyPlacesEventHidePlaceRequested value)  hidePlaceRequested,required TResult Function( _MyPlacesEventHidePlaceHandled value)  hidePlaceHandled,required TResult Function( _MyPlacesEventPlacesChanged value)  placesChanged,}){
final _that = this;
switch (_that) {
case _MyPlacesEventStarted():
return started(_that);case _MyPlacesEventRefreshRequested():
return refreshRequested(_that);case _MyPlacesEventSearchQueryChanged():
return searchQueryChanged(_that);case _MyPlacesEventUpdatePlaceRequested():
return updatePlaceRequested(_that);case _MyPlacesEventUpdatePlaceHandled():
return updatePlaceHandled(_that);case _MyPlacesEventHidePlaceRequested():
return hidePlaceRequested(_that);case _MyPlacesEventHidePlaceHandled():
return hidePlaceHandled(_that);case _MyPlacesEventPlacesChanged():
return placesChanged(_that);case _:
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( _MyPlacesEventStarted value)?  started,TResult? Function( _MyPlacesEventRefreshRequested value)?  refreshRequested,TResult? Function( _MyPlacesEventSearchQueryChanged value)?  searchQueryChanged,TResult? Function( _MyPlacesEventUpdatePlaceRequested value)?  updatePlaceRequested,TResult? Function( _MyPlacesEventUpdatePlaceHandled value)?  updatePlaceHandled,TResult? Function( _MyPlacesEventHidePlaceRequested value)?  hidePlaceRequested,TResult? Function( _MyPlacesEventHidePlaceHandled value)?  hidePlaceHandled,TResult? Function( _MyPlacesEventPlacesChanged value)?  placesChanged,}){
final _that = this;
switch (_that) {
case _MyPlacesEventStarted() when started != null:
return started(_that);case _MyPlacesEventRefreshRequested() when refreshRequested != null:
return refreshRequested(_that);case _MyPlacesEventSearchQueryChanged() when searchQueryChanged != null:
return searchQueryChanged(_that);case _MyPlacesEventUpdatePlaceRequested() when updatePlaceRequested != null:
return updatePlaceRequested(_that);case _MyPlacesEventUpdatePlaceHandled() when updatePlaceHandled != null:
return updatePlaceHandled(_that);case _MyPlacesEventHidePlaceRequested() when hidePlaceRequested != null:
return hidePlaceRequested(_that);case _MyPlacesEventHidePlaceHandled() when hidePlaceHandled != null:
return hidePlaceHandled(_that);case _MyPlacesEventPlacesChanged() when placesChanged != null:
return placesChanged(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  started,TResult Function()?  refreshRequested,TResult Function( String query)?  searchQueryChanged,TResult Function( String id,  String title,  String description,  double lat,  double lng,  List<PlaceType> types)?  updatePlaceRequested,TResult Function()?  updatePlaceHandled,TResult Function( String placeId)?  hidePlaceRequested,TResult Function()?  hidePlaceHandled,TResult Function( PlacesChange change)?  placesChanged,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MyPlacesEventStarted() when started != null:
return started();case _MyPlacesEventRefreshRequested() when refreshRequested != null:
return refreshRequested();case _MyPlacesEventSearchQueryChanged() when searchQueryChanged != null:
return searchQueryChanged(_that.query);case _MyPlacesEventUpdatePlaceRequested() when updatePlaceRequested != null:
return updatePlaceRequested(_that.id,_that.title,_that.description,_that.lat,_that.lng,_that.types);case _MyPlacesEventUpdatePlaceHandled() when updatePlaceHandled != null:
return updatePlaceHandled();case _MyPlacesEventHidePlaceRequested() when hidePlaceRequested != null:
return hidePlaceRequested(_that.placeId);case _MyPlacesEventHidePlaceHandled() when hidePlaceHandled != null:
return hidePlaceHandled();case _MyPlacesEventPlacesChanged() when placesChanged != null:
return placesChanged(_that.change);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  started,required TResult Function()  refreshRequested,required TResult Function( String query)  searchQueryChanged,required TResult Function( String id,  String title,  String description,  double lat,  double lng,  List<PlaceType> types)  updatePlaceRequested,required TResult Function()  updatePlaceHandled,required TResult Function( String placeId)  hidePlaceRequested,required TResult Function()  hidePlaceHandled,required TResult Function( PlacesChange change)  placesChanged,}) {final _that = this;
switch (_that) {
case _MyPlacesEventStarted():
return started();case _MyPlacesEventRefreshRequested():
return refreshRequested();case _MyPlacesEventSearchQueryChanged():
return searchQueryChanged(_that.query);case _MyPlacesEventUpdatePlaceRequested():
return updatePlaceRequested(_that.id,_that.title,_that.description,_that.lat,_that.lng,_that.types);case _MyPlacesEventUpdatePlaceHandled():
return updatePlaceHandled();case _MyPlacesEventHidePlaceRequested():
return hidePlaceRequested(_that.placeId);case _MyPlacesEventHidePlaceHandled():
return hidePlaceHandled();case _MyPlacesEventPlacesChanged():
return placesChanged(_that.change);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  started,TResult? Function()?  refreshRequested,TResult? Function( String query)?  searchQueryChanged,TResult? Function( String id,  String title,  String description,  double lat,  double lng,  List<PlaceType> types)?  updatePlaceRequested,TResult? Function()?  updatePlaceHandled,TResult? Function( String placeId)?  hidePlaceRequested,TResult? Function()?  hidePlaceHandled,TResult? Function( PlacesChange change)?  placesChanged,}) {final _that = this;
switch (_that) {
case _MyPlacesEventStarted() when started != null:
return started();case _MyPlacesEventRefreshRequested() when refreshRequested != null:
return refreshRequested();case _MyPlacesEventSearchQueryChanged() when searchQueryChanged != null:
return searchQueryChanged(_that.query);case _MyPlacesEventUpdatePlaceRequested() when updatePlaceRequested != null:
return updatePlaceRequested(_that.id,_that.title,_that.description,_that.lat,_that.lng,_that.types);case _MyPlacesEventUpdatePlaceHandled() when updatePlaceHandled != null:
return updatePlaceHandled();case _MyPlacesEventHidePlaceRequested() when hidePlaceRequested != null:
return hidePlaceRequested(_that.placeId);case _MyPlacesEventHidePlaceHandled() when hidePlaceHandled != null:
return hidePlaceHandled();case _MyPlacesEventPlacesChanged() when placesChanged != null:
return placesChanged(_that.change);case _:
  return null;

}
}

}

/// @nodoc


class _MyPlacesEventStarted implements MyPlacesEvent {
  const _MyPlacesEventStarted();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MyPlacesEventStarted);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'MyPlacesEvent.started()';
}


}




/// @nodoc


class _MyPlacesEventRefreshRequested implements MyPlacesEvent {
  const _MyPlacesEventRefreshRequested();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MyPlacesEventRefreshRequested);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'MyPlacesEvent.refreshRequested()';
}


}




/// @nodoc


class _MyPlacesEventSearchQueryChanged implements MyPlacesEvent {
  const _MyPlacesEventSearchQueryChanged({required this.query});
  

 final  String query;

/// Create a copy of MyPlacesEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MyPlacesEventSearchQueryChangedCopyWith<_MyPlacesEventSearchQueryChanged> get copyWith => __$MyPlacesEventSearchQueryChangedCopyWithImpl<_MyPlacesEventSearchQueryChanged>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MyPlacesEventSearchQueryChanged&&(identical(other.query, query) || other.query == query));
}


@override
int get hashCode => Object.hash(runtimeType,query);

@override
String toString() {
  return 'MyPlacesEvent.searchQueryChanged(query: $query)';
}


}

/// @nodoc
abstract mixin class _$MyPlacesEventSearchQueryChangedCopyWith<$Res> implements $MyPlacesEventCopyWith<$Res> {
  factory _$MyPlacesEventSearchQueryChangedCopyWith(_MyPlacesEventSearchQueryChanged value, $Res Function(_MyPlacesEventSearchQueryChanged) _then) = __$MyPlacesEventSearchQueryChangedCopyWithImpl;
@useResult
$Res call({
 String query
});




}
/// @nodoc
class __$MyPlacesEventSearchQueryChangedCopyWithImpl<$Res>
    implements _$MyPlacesEventSearchQueryChangedCopyWith<$Res> {
  __$MyPlacesEventSearchQueryChangedCopyWithImpl(this._self, this._then);

  final _MyPlacesEventSearchQueryChanged _self;
  final $Res Function(_MyPlacesEventSearchQueryChanged) _then;

/// Create a copy of MyPlacesEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? query = null,}) {
  return _then(_MyPlacesEventSearchQueryChanged(
query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class _MyPlacesEventUpdatePlaceRequested implements MyPlacesEvent {
  const _MyPlacesEventUpdatePlaceRequested({required this.id, required this.title, required this.description, required this.lat, required this.lng,  List<PlaceType> types = const []}): _types = types;
  

 final  String id;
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


/// Create a copy of MyPlacesEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MyPlacesEventUpdatePlaceRequestedCopyWith<_MyPlacesEventUpdatePlaceRequested> get copyWith => __$MyPlacesEventUpdatePlaceRequestedCopyWithImpl<_MyPlacesEventUpdatePlaceRequested>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MyPlacesEventUpdatePlaceRequested&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.lat, lat) || other.lat == lat)&&(identical(other.lng, lng) || other.lng == lng)&&const DeepCollectionEquality().equals(other._types, _types));
}


@override
int get hashCode => Object.hash(runtimeType,id,title,description,lat,lng,const DeepCollectionEquality().hash(_types));

@override
String toString() {
  return 'MyPlacesEvent.updatePlaceRequested(id: $id, title: $title, description: $description, lat: $lat, lng: $lng, types: $types)';
}


}

/// @nodoc
abstract mixin class _$MyPlacesEventUpdatePlaceRequestedCopyWith<$Res> implements $MyPlacesEventCopyWith<$Res> {
  factory _$MyPlacesEventUpdatePlaceRequestedCopyWith(_MyPlacesEventUpdatePlaceRequested value, $Res Function(_MyPlacesEventUpdatePlaceRequested) _then) = __$MyPlacesEventUpdatePlaceRequestedCopyWithImpl;
@useResult
$Res call({
 String id, String title, String description, double lat, double lng, List<PlaceType> types
});




}
/// @nodoc
class __$MyPlacesEventUpdatePlaceRequestedCopyWithImpl<$Res>
    implements _$MyPlacesEventUpdatePlaceRequestedCopyWith<$Res> {
  __$MyPlacesEventUpdatePlaceRequestedCopyWithImpl(this._self, this._then);

  final _MyPlacesEventUpdatePlaceRequested _self;
  final $Res Function(_MyPlacesEventUpdatePlaceRequested) _then;

/// Create a copy of MyPlacesEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? description = null,Object? lat = null,Object? lng = null,Object? types = null,}) {
  return _then(_MyPlacesEventUpdatePlaceRequested(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,lat: null == lat ? _self.lat : lat // ignore: cast_nullable_to_non_nullable
as double,lng: null == lng ? _self.lng : lng // ignore: cast_nullable_to_non_nullable
as double,types: null == types ? _self._types : types // ignore: cast_nullable_to_non_nullable
as List<PlaceType>,
  ));
}


}

/// @nodoc


class _MyPlacesEventUpdatePlaceHandled implements MyPlacesEvent {
  const _MyPlacesEventUpdatePlaceHandled();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MyPlacesEventUpdatePlaceHandled);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'MyPlacesEvent.updatePlaceHandled()';
}


}




/// @nodoc


class _MyPlacesEventHidePlaceRequested implements MyPlacesEvent {
  const _MyPlacesEventHidePlaceRequested({required this.placeId});
  

 final  String placeId;

/// Create a copy of MyPlacesEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MyPlacesEventHidePlaceRequestedCopyWith<_MyPlacesEventHidePlaceRequested> get copyWith => __$MyPlacesEventHidePlaceRequestedCopyWithImpl<_MyPlacesEventHidePlaceRequested>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MyPlacesEventHidePlaceRequested&&(identical(other.placeId, placeId) || other.placeId == placeId));
}


@override
int get hashCode => Object.hash(runtimeType,placeId);

@override
String toString() {
  return 'MyPlacesEvent.hidePlaceRequested(placeId: $placeId)';
}


}

/// @nodoc
abstract mixin class _$MyPlacesEventHidePlaceRequestedCopyWith<$Res> implements $MyPlacesEventCopyWith<$Res> {
  factory _$MyPlacesEventHidePlaceRequestedCopyWith(_MyPlacesEventHidePlaceRequested value, $Res Function(_MyPlacesEventHidePlaceRequested) _then) = __$MyPlacesEventHidePlaceRequestedCopyWithImpl;
@useResult
$Res call({
 String placeId
});




}
/// @nodoc
class __$MyPlacesEventHidePlaceRequestedCopyWithImpl<$Res>
    implements _$MyPlacesEventHidePlaceRequestedCopyWith<$Res> {
  __$MyPlacesEventHidePlaceRequestedCopyWithImpl(this._self, this._then);

  final _MyPlacesEventHidePlaceRequested _self;
  final $Res Function(_MyPlacesEventHidePlaceRequested) _then;

/// Create a copy of MyPlacesEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? placeId = null,}) {
  return _then(_MyPlacesEventHidePlaceRequested(
placeId: null == placeId ? _self.placeId : placeId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class _MyPlacesEventHidePlaceHandled implements MyPlacesEvent {
  const _MyPlacesEventHidePlaceHandled();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MyPlacesEventHidePlaceHandled);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'MyPlacesEvent.hidePlaceHandled()';
}


}




/// @nodoc


class _MyPlacesEventPlacesChanged implements MyPlacesEvent {
  const _MyPlacesEventPlacesChanged({required this.change});
  

 final  PlacesChange change;

/// Create a copy of MyPlacesEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MyPlacesEventPlacesChangedCopyWith<_MyPlacesEventPlacesChanged> get copyWith => __$MyPlacesEventPlacesChangedCopyWithImpl<_MyPlacesEventPlacesChanged>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MyPlacesEventPlacesChanged&&(identical(other.change, change) || other.change == change));
}


@override
int get hashCode => Object.hash(runtimeType,change);

@override
String toString() {
  return 'MyPlacesEvent.placesChanged(change: $change)';
}


}

/// @nodoc
abstract mixin class _$MyPlacesEventPlacesChangedCopyWith<$Res> implements $MyPlacesEventCopyWith<$Res> {
  factory _$MyPlacesEventPlacesChangedCopyWith(_MyPlacesEventPlacesChanged value, $Res Function(_MyPlacesEventPlacesChanged) _then) = __$MyPlacesEventPlacesChangedCopyWithImpl;
@useResult
$Res call({
 PlacesChange change
});


$PlacesChangeCopyWith<$Res> get change;

}
/// @nodoc
class __$MyPlacesEventPlacesChangedCopyWithImpl<$Res>
    implements _$MyPlacesEventPlacesChangedCopyWith<$Res> {
  __$MyPlacesEventPlacesChangedCopyWithImpl(this._self, this._then);

  final _MyPlacesEventPlacesChanged _self;
  final $Res Function(_MyPlacesEventPlacesChanged) _then;

/// Create a copy of MyPlacesEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? change = null,}) {
  return _then(_MyPlacesEventPlacesChanged(
change: null == change ? _self.change : change // ignore: cast_nullable_to_non_nullable
as PlacesChange,
  ));
}

/// Create a copy of MyPlacesEvent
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
mixin _$MyPlacesState {

 List<Place> get places; List<Place> get filteredPlaces; String get query; UnionState<List<Place>> get load; UnionState<List<Place>> get refresh; UnionState<Place> get placeSave; UnionState<Place> get placeHide;
/// Create a copy of MyPlacesState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MyPlacesStateCopyWith<MyPlacesState> get copyWith => _$MyPlacesStateCopyWithImpl<MyPlacesState>(this as MyPlacesState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MyPlacesState&&const DeepCollectionEquality().equals(other.places, places)&&const DeepCollectionEquality().equals(other.filteredPlaces, filteredPlaces)&&(identical(other.query, query) || other.query == query)&&(identical(other.load, load) || other.load == load)&&(identical(other.refresh, refresh) || other.refresh == refresh)&&(identical(other.placeSave, placeSave) || other.placeSave == placeSave)&&(identical(other.placeHide, placeHide) || other.placeHide == placeHide));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(places),const DeepCollectionEquality().hash(filteredPlaces),query,load,refresh,placeSave,placeHide);

@override
String toString() {
  return 'MyPlacesState(places: $places, filteredPlaces: $filteredPlaces, query: $query, load: $load, refresh: $refresh, placeSave: $placeSave, placeHide: $placeHide)';
}


}

/// @nodoc
abstract mixin class $MyPlacesStateCopyWith<$Res>  {
  factory $MyPlacesStateCopyWith(MyPlacesState value, $Res Function(MyPlacesState) _then) = _$MyPlacesStateCopyWithImpl;
@useResult
$Res call({
 List<Place> places, List<Place> filteredPlaces, String query, UnionState<List<Place>> load, UnionState<List<Place>> refresh, UnionState<Place> placeSave, UnionState<Place> placeHide
});


$UnionStateCopyWith<List<Place>, $Res> get load;$UnionStateCopyWith<List<Place>, $Res> get refresh;$UnionStateCopyWith<Place, $Res> get placeSave;$UnionStateCopyWith<Place, $Res> get placeHide;

}
/// @nodoc
class _$MyPlacesStateCopyWithImpl<$Res>
    implements $MyPlacesStateCopyWith<$Res> {
  _$MyPlacesStateCopyWithImpl(this._self, this._then);

  final MyPlacesState _self;
  final $Res Function(MyPlacesState) _then;

/// Create a copy of MyPlacesState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? places = null,Object? filteredPlaces = null,Object? query = null,Object? load = null,Object? refresh = null,Object? placeSave = null,Object? placeHide = null,}) {
  return _then(MyPlacesState(
places: null == places ? _self.places : places // ignore: cast_nullable_to_non_nullable
as List<Place>,filteredPlaces: null == filteredPlaces ? _self.filteredPlaces : filteredPlaces // ignore: cast_nullable_to_non_nullable
as List<Place>,query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,load: null == load ? _self.load : load // ignore: cast_nullable_to_non_nullable
as UnionState<List<Place>>,refresh: null == refresh ? _self.refresh : refresh // ignore: cast_nullable_to_non_nullable
as UnionState<List<Place>>,placeSave: null == placeSave ? _self.placeSave : placeSave // ignore: cast_nullable_to_non_nullable
as UnionState<Place>,placeHide: null == placeHide ? _self.placeHide : placeHide // ignore: cast_nullable_to_non_nullable
as UnionState<Place>,
  ));
}
/// Create a copy of MyPlacesState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UnionStateCopyWith<List<Place>, $Res> get load {
  
  return $UnionStateCopyWith<List<Place>, $Res>(_self.load, (value) {
    return _then(_self.copyWith(load: value));
  });
}/// Create a copy of MyPlacesState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UnionStateCopyWith<List<Place>, $Res> get refresh {
  
  return $UnionStateCopyWith<List<Place>, $Res>(_self.refresh, (value) {
    return _then(_self.copyWith(refresh: value));
  });
}/// Create a copy of MyPlacesState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UnionStateCopyWith<Place, $Res> get placeSave {
  
  return $UnionStateCopyWith<Place, $Res>(_self.placeSave, (value) {
    return _then(_self.copyWith(placeSave: value));
  });
}/// Create a copy of MyPlacesState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UnionStateCopyWith<Place, $Res> get placeHide {
  
  return $UnionStateCopyWith<Place, $Res>(_self.placeHide, (value) {
    return _then(_self.copyWith(placeHide: value));
  });
}
}


/// Adds pattern-matching-related methods to [MyPlacesState].
extension MyPlacesStatePatterns on MyPlacesState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MyPlacesState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MyPlacesState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MyPlacesState value)  $default,){
final _that = this;
switch (_that) {
case _MyPlacesState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MyPlacesState value)?  $default,){
final _that = this;
switch (_that) {
case _MyPlacesState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<Place> places,  List<Place> filteredPlaces,  String query,  UnionState<List<Place>> load,  UnionState<List<Place>> refresh,  UnionState<Place> placeSave,  UnionState<Place> placeHide)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MyPlacesState() when $default != null:
return $default(_that.places,_that.filteredPlaces,_that.query,_that.load,_that.refresh,_that.placeSave,_that.placeHide);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<Place> places,  List<Place> filteredPlaces,  String query,  UnionState<List<Place>> load,  UnionState<List<Place>> refresh,  UnionState<Place> placeSave,  UnionState<Place> placeHide)  $default,) {final _that = this;
switch (_that) {
case _MyPlacesState():
return $default(_that.places,_that.filteredPlaces,_that.query,_that.load,_that.refresh,_that.placeSave,_that.placeHide);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<Place> places,  List<Place> filteredPlaces,  String query,  UnionState<List<Place>> load,  UnionState<List<Place>> refresh,  UnionState<Place> placeSave,  UnionState<Place> placeHide)?  $default,) {final _that = this;
switch (_that) {
case _MyPlacesState() when $default != null:
return $default(_that.places,_that.filteredPlaces,_that.query,_that.load,_that.refresh,_that.placeSave,_that.placeHide);case _:
  return null;

}
}

}

/// @nodoc


class _MyPlacesState implements MyPlacesState {
  const _MyPlacesState({ List<Place> places = const [],  List<Place> filteredPlaces = const [], this.query = '', this.load = const UnionState<List<Place>>.initial(), this.refresh = const UnionState<List<Place>>.initial(), this.placeSave = const UnionState<Place>.initial(), this.placeHide = const UnionState<Place>.initial()}): _places = places,_filteredPlaces = filteredPlaces;
  

 final  List<Place> _places;
@override@JsonKey() List<Place> get places {
  if (_places is EqualUnmodifiableListView) return _places;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_places);
}

 final  List<Place> _filteredPlaces;
@override@JsonKey() List<Place> get filteredPlaces {
  if (_filteredPlaces is EqualUnmodifiableListView) return _filteredPlaces;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_filteredPlaces);
}

@override@JsonKey() final  String query;
@override@JsonKey() final  UnionState<List<Place>> load;
@override@JsonKey() final  UnionState<List<Place>> refresh;
@override@JsonKey() final  UnionState<Place> placeSave;
@override@JsonKey() final  UnionState<Place> placeHide;

/// Create a copy of MyPlacesState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MyPlacesStateCopyWith<_MyPlacesState> get copyWith => __$MyPlacesStateCopyWithImpl<_MyPlacesState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MyPlacesState&&const DeepCollectionEquality().equals(other._places, _places)&&const DeepCollectionEquality().equals(other._filteredPlaces, _filteredPlaces)&&(identical(other.query, query) || other.query == query)&&(identical(other.load, load) || other.load == load)&&(identical(other.refresh, refresh) || other.refresh == refresh)&&(identical(other.placeSave, placeSave) || other.placeSave == placeSave)&&(identical(other.placeHide, placeHide) || other.placeHide == placeHide));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_places),const DeepCollectionEquality().hash(_filteredPlaces),query,load,refresh,placeSave,placeHide);

@override
String toString() {
  return 'MyPlacesState(places: $places, filteredPlaces: $filteredPlaces, query: $query, load: $load, refresh: $refresh, placeSave: $placeSave, placeHide: $placeHide)';
}


}

/// @nodoc
abstract mixin class _$MyPlacesStateCopyWith<$Res> implements $MyPlacesStateCopyWith<$Res> {
  factory _$MyPlacesStateCopyWith(_MyPlacesState value, $Res Function(_MyPlacesState) _then) = __$MyPlacesStateCopyWithImpl;
@override @useResult
$Res call({
 List<Place> places, List<Place> filteredPlaces, String query, UnionState<List<Place>> load, UnionState<List<Place>> refresh, UnionState<Place> placeSave, UnionState<Place> placeHide
});


@override $UnionStateCopyWith<List<Place>, $Res> get load;@override $UnionStateCopyWith<List<Place>, $Res> get refresh;@override $UnionStateCopyWith<Place, $Res> get placeSave;@override $UnionStateCopyWith<Place, $Res> get placeHide;

}
/// @nodoc
class __$MyPlacesStateCopyWithImpl<$Res>
    implements _$MyPlacesStateCopyWith<$Res> {
  __$MyPlacesStateCopyWithImpl(this._self, this._then);

  final _MyPlacesState _self;
  final $Res Function(_MyPlacesState) _then;

/// Create a copy of MyPlacesState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? places = null,Object? filteredPlaces = null,Object? query = null,Object? load = null,Object? refresh = null,Object? placeSave = null,Object? placeHide = null,}) {
  return _then(_MyPlacesState(
places: null == places ? _self._places : places // ignore: cast_nullable_to_non_nullable
as List<Place>,filteredPlaces: null == filteredPlaces ? _self._filteredPlaces : filteredPlaces // ignore: cast_nullable_to_non_nullable
as List<Place>,query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,load: null == load ? _self.load : load // ignore: cast_nullable_to_non_nullable
as UnionState<List<Place>>,refresh: null == refresh ? _self.refresh : refresh // ignore: cast_nullable_to_non_nullable
as UnionState<List<Place>>,placeSave: null == placeSave ? _self.placeSave : placeSave // ignore: cast_nullable_to_non_nullable
as UnionState<Place>,placeHide: null == placeHide ? _self.placeHide : placeHide // ignore: cast_nullable_to_non_nullable
as UnionState<Place>,
  ));
}

/// Create a copy of MyPlacesState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UnionStateCopyWith<List<Place>, $Res> get load {
  
  return $UnionStateCopyWith<List<Place>, $Res>(_self.load, (value) {
    return _then(_self.copyWith(load: value));
  });
}/// Create a copy of MyPlacesState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UnionStateCopyWith<List<Place>, $Res> get refresh {
  
  return $UnionStateCopyWith<List<Place>, $Res>(_self.refresh, (value) {
    return _then(_self.copyWith(refresh: value));
  });
}/// Create a copy of MyPlacesState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UnionStateCopyWith<Place, $Res> get placeSave {
  
  return $UnionStateCopyWith<Place, $Res>(_self.placeSave, (value) {
    return _then(_self.copyWith(placeSave: value));
  });
}/// Create a copy of MyPlacesState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UnionStateCopyWith<Place, $Res> get placeHide {
  
  return $UnionStateCopyWith<Place, $Res>(_self.placeHide, (value) {
    return _then(_self.copyWith(placeHide: value));
  });
}
}

// dart format on
