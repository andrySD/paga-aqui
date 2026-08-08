// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'places_change.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PlacesChange {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlacesChange);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'PlacesChange()';
}


}

/// @nodoc
class $PlacesChangeCopyWith<$Res>  {
$PlacesChangeCopyWith(PlacesChange _, $Res Function(PlacesChange) __);
}


/// Adds pattern-matching-related methods to [PlacesChange].
extension PlacesChangePatterns on PlacesChange {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( PlacesChangeRemoved value)?  removed,TResult Function( PlacesChangeUpserted value)?  upserted,TResult Function( PlacesChangeReplaced value)?  replaced,required TResult orElse(),}){
final _that = this;
switch (_that) {
case PlacesChangeRemoved() when removed != null:
return removed(_that);case PlacesChangeUpserted() when upserted != null:
return upserted(_that);case PlacesChangeReplaced() when replaced != null:
return replaced(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( PlacesChangeRemoved value)  removed,required TResult Function( PlacesChangeUpserted value)  upserted,required TResult Function( PlacesChangeReplaced value)  replaced,}){
final _that = this;
switch (_that) {
case PlacesChangeRemoved():
return removed(_that);case PlacesChangeUpserted():
return upserted(_that);case PlacesChangeReplaced():
return replaced(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( PlacesChangeRemoved value)?  removed,TResult? Function( PlacesChangeUpserted value)?  upserted,TResult? Function( PlacesChangeReplaced value)?  replaced,}){
final _that = this;
switch (_that) {
case PlacesChangeRemoved() when removed != null:
return removed(_that);case PlacesChangeUpserted() when upserted != null:
return upserted(_that);case PlacesChangeReplaced() when replaced != null:
return replaced(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String placeId)?  removed,TResult Function( Place place)?  upserted,TResult Function( List<Place> places)?  replaced,required TResult orElse(),}) {final _that = this;
switch (_that) {
case PlacesChangeRemoved() when removed != null:
return removed(_that.placeId);case PlacesChangeUpserted() when upserted != null:
return upserted(_that.place);case PlacesChangeReplaced() when replaced != null:
return replaced(_that.places);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String placeId)  removed,required TResult Function( Place place)  upserted,required TResult Function( List<Place> places)  replaced,}) {final _that = this;
switch (_that) {
case PlacesChangeRemoved():
return removed(_that.placeId);case PlacesChangeUpserted():
return upserted(_that.place);case PlacesChangeReplaced():
return replaced(_that.places);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String placeId)?  removed,TResult? Function( Place place)?  upserted,TResult? Function( List<Place> places)?  replaced,}) {final _that = this;
switch (_that) {
case PlacesChangeRemoved() when removed != null:
return removed(_that.placeId);case PlacesChangeUpserted() when upserted != null:
return upserted(_that.place);case PlacesChangeReplaced() when replaced != null:
return replaced(_that.places);case _:
  return null;

}
}

}

/// @nodoc


class PlacesChangeRemoved implements PlacesChange {
  const PlacesChangeRemoved({required this.placeId});
  

 final  String placeId;

/// Create a copy of PlacesChange
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlacesChangeRemovedCopyWith<PlacesChangeRemoved> get copyWith => _$PlacesChangeRemovedCopyWithImpl<PlacesChangeRemoved>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlacesChangeRemoved&&(identical(other.placeId, placeId) || other.placeId == placeId));
}


@override
int get hashCode => Object.hash(runtimeType,placeId);

@override
String toString() {
  return 'PlacesChange.removed(placeId: $placeId)';
}


}

/// @nodoc
abstract mixin class $PlacesChangeRemovedCopyWith<$Res> implements $PlacesChangeCopyWith<$Res> {
  factory $PlacesChangeRemovedCopyWith(PlacesChangeRemoved value, $Res Function(PlacesChangeRemoved) _then) = _$PlacesChangeRemovedCopyWithImpl;
@useResult
$Res call({
 String placeId
});




}
/// @nodoc
class _$PlacesChangeRemovedCopyWithImpl<$Res>
    implements $PlacesChangeRemovedCopyWith<$Res> {
  _$PlacesChangeRemovedCopyWithImpl(this._self, this._then);

  final PlacesChangeRemoved _self;
  final $Res Function(PlacesChangeRemoved) _then;

/// Create a copy of PlacesChange
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? placeId = null,}) {
  return _then(PlacesChangeRemoved(
placeId: null == placeId ? _self.placeId : placeId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class PlacesChangeUpserted implements PlacesChange {
  const PlacesChangeUpserted({required this.place});
  

 final  Place place;

/// Create a copy of PlacesChange
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlacesChangeUpsertedCopyWith<PlacesChangeUpserted> get copyWith => _$PlacesChangeUpsertedCopyWithImpl<PlacesChangeUpserted>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlacesChangeUpserted&&(identical(other.place, place) || other.place == place));
}


@override
int get hashCode => Object.hash(runtimeType,place);

@override
String toString() {
  return 'PlacesChange.upserted(place: $place)';
}


}

/// @nodoc
abstract mixin class $PlacesChangeUpsertedCopyWith<$Res> implements $PlacesChangeCopyWith<$Res> {
  factory $PlacesChangeUpsertedCopyWith(PlacesChangeUpserted value, $Res Function(PlacesChangeUpserted) _then) = _$PlacesChangeUpsertedCopyWithImpl;
@useResult
$Res call({
 Place place
});


$PlaceCopyWith<$Res> get place;

}
/// @nodoc
class _$PlacesChangeUpsertedCopyWithImpl<$Res>
    implements $PlacesChangeUpsertedCopyWith<$Res> {
  _$PlacesChangeUpsertedCopyWithImpl(this._self, this._then);

  final PlacesChangeUpserted _self;
  final $Res Function(PlacesChangeUpserted) _then;

/// Create a copy of PlacesChange
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? place = null,}) {
  return _then(PlacesChangeUpserted(
place: null == place ? _self.place : place // ignore: cast_nullable_to_non_nullable
as Place,
  ));
}

/// Create a copy of PlacesChange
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


class PlacesChangeReplaced implements PlacesChange {
  const PlacesChangeReplaced({required  List<Place> places}): _places = places;
  

 final  List<Place> _places;
 List<Place> get places {
  if (_places is EqualUnmodifiableListView) return _places;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_places);
}


/// Create a copy of PlacesChange
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlacesChangeReplacedCopyWith<PlacesChangeReplaced> get copyWith => _$PlacesChangeReplacedCopyWithImpl<PlacesChangeReplaced>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlacesChangeReplaced&&const DeepCollectionEquality().equals(other._places, _places));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_places));

@override
String toString() {
  return 'PlacesChange.replaced(places: $places)';
}


}

/// @nodoc
abstract mixin class $PlacesChangeReplacedCopyWith<$Res> implements $PlacesChangeCopyWith<$Res> {
  factory $PlacesChangeReplacedCopyWith(PlacesChangeReplaced value, $Res Function(PlacesChangeReplaced) _then) = _$PlacesChangeReplacedCopyWithImpl;
@useResult
$Res call({
 List<Place> places
});




}
/// @nodoc
class _$PlacesChangeReplacedCopyWithImpl<$Res>
    implements $PlacesChangeReplacedCopyWith<$Res> {
  _$PlacesChangeReplacedCopyWithImpl(this._self, this._then);

  final PlacesChangeReplaced _self;
  final $Res Function(PlacesChangeReplaced) _then;

/// Create a copy of PlacesChange
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? places = null,}) {
  return _then(PlacesChangeReplaced(
places: null == places ? _self._places : places // ignore: cast_nullable_to_non_nullable
as List<Place>,
  ));
}


}

// dart format on
