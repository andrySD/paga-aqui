// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'place.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Place {

 String get id; String get title; String get description; double get lat; double get lng;@JsonKey(name: 'created_at') DateTime get createdAt;@JsonKey(name: 'updated_at') DateTime? get updatedAt;@JsonKey(name: 'created_by') String? get createdBy;@JsonKey(name: 'is_hidden') bool get isHidden;@JsonKey(name: 'needs_review') bool get needsReview;@JsonKey(name: 'report_count') int get reportCount;@JsonKey(name: 'report_threshold_at') DateTime? get reportThresholdAt;@JsonKey(name: 'types', fromJson: placeTypesFromJson, toJson: placeTypesToJson) List<PlaceType> get types;
/// Create a copy of Place
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlaceCopyWith<Place> get copyWith => _$PlaceCopyWithImpl<Place>(this as Place, _$identity);

  /// Serializes this Place to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Place&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.lat, lat) || other.lat == lat)&&(identical(other.lng, lng) || other.lng == lng)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.createdBy, createdBy) || other.createdBy == createdBy)&&(identical(other.isHidden, isHidden) || other.isHidden == isHidden)&&(identical(other.needsReview, needsReview) || other.needsReview == needsReview)&&(identical(other.reportCount, reportCount) || other.reportCount == reportCount)&&(identical(other.reportThresholdAt, reportThresholdAt) || other.reportThresholdAt == reportThresholdAt)&&const DeepCollectionEquality().equals(other.types, types));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,title,description,lat,lng,createdAt,updatedAt,createdBy,isHidden,needsReview,reportCount,reportThresholdAt,const DeepCollectionEquality().hash(types));

@override
String toString() {
  return 'Place(id: $id, title: $title, description: $description, lat: $lat, lng: $lng, createdAt: $createdAt, updatedAt: $updatedAt, createdBy: $createdBy, isHidden: $isHidden, needsReview: $needsReview, reportCount: $reportCount, reportThresholdAt: $reportThresholdAt, types: $types)';
}


}

/// @nodoc
abstract mixin class $PlaceCopyWith<$Res>  {
  factory $PlaceCopyWith(Place value, $Res Function(Place) _then) = _$PlaceCopyWithImpl;
@useResult
$Res call({
 String id, String title, String description, double lat, double lng,@JsonKey(name: 'created_at') DateTime createdAt,@JsonKey(name: 'updated_at') DateTime? updatedAt,@JsonKey(name: 'created_by') String? createdBy,@JsonKey(name: 'is_hidden') bool isHidden,@JsonKey(name: 'needs_review') bool needsReview,@JsonKey(name: 'report_count') int reportCount,@JsonKey(name: 'report_threshold_at') DateTime? reportThresholdAt,@JsonKey(name: 'types', fromJson: placeTypesFromJson, toJson: placeTypesToJson) List<PlaceType> types
});




}
/// @nodoc
class _$PlaceCopyWithImpl<$Res>
    implements $PlaceCopyWith<$Res> {
  _$PlaceCopyWithImpl(this._self, this._then);

  final Place _self;
  final $Res Function(Place) _then;

/// Create a copy of Place
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? description = null,Object? lat = null,Object? lng = null,Object? createdAt = null,Object? updatedAt = freezed,Object? createdBy = freezed,Object? isHidden = null,Object? needsReview = null,Object? reportCount = null,Object? reportThresholdAt = freezed,Object? types = null,}) {
  return _then(Place(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,lat: null == lat ? _self.lat : lat // ignore: cast_nullable_to_non_nullable
as double,lng: null == lng ? _self.lng : lng // ignore: cast_nullable_to_non_nullable
as double,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdBy: freezed == createdBy ? _self.createdBy : createdBy // ignore: cast_nullable_to_non_nullable
as String?,isHidden: null == isHidden ? _self.isHidden : isHidden // ignore: cast_nullable_to_non_nullable
as bool,needsReview: null == needsReview ? _self.needsReview : needsReview // ignore: cast_nullable_to_non_nullable
as bool,reportCount: null == reportCount ? _self.reportCount : reportCount // ignore: cast_nullable_to_non_nullable
as int,reportThresholdAt: freezed == reportThresholdAt ? _self.reportThresholdAt : reportThresholdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,types: null == types ? _self.types : types // ignore: cast_nullable_to_non_nullable
as List<PlaceType>,
  ));
}

}


/// Adds pattern-matching-related methods to [Place].
extension PlacePatterns on Place {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Place value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Place() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Place value)  $default,){
final _that = this;
switch (_that) {
case _Place():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Place value)?  $default,){
final _that = this;
switch (_that) {
case _Place() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  String description,  double lat,  double lng, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'updated_at')  DateTime? updatedAt, @JsonKey(name: 'created_by')  String? createdBy, @JsonKey(name: 'is_hidden')  bool isHidden, @JsonKey(name: 'needs_review')  bool needsReview, @JsonKey(name: 'report_count')  int reportCount, @JsonKey(name: 'report_threshold_at')  DateTime? reportThresholdAt, @JsonKey(name: 'types', fromJson: placeTypesFromJson, toJson: placeTypesToJson)  List<PlaceType> types)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Place() when $default != null:
return $default(_that.id,_that.title,_that.description,_that.lat,_that.lng,_that.createdAt,_that.updatedAt,_that.createdBy,_that.isHidden,_that.needsReview,_that.reportCount,_that.reportThresholdAt,_that.types);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  String description,  double lat,  double lng, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'updated_at')  DateTime? updatedAt, @JsonKey(name: 'created_by')  String? createdBy, @JsonKey(name: 'is_hidden')  bool isHidden, @JsonKey(name: 'needs_review')  bool needsReview, @JsonKey(name: 'report_count')  int reportCount, @JsonKey(name: 'report_threshold_at')  DateTime? reportThresholdAt, @JsonKey(name: 'types', fromJson: placeTypesFromJson, toJson: placeTypesToJson)  List<PlaceType> types)  $default,) {final _that = this;
switch (_that) {
case _Place():
return $default(_that.id,_that.title,_that.description,_that.lat,_that.lng,_that.createdAt,_that.updatedAt,_that.createdBy,_that.isHidden,_that.needsReview,_that.reportCount,_that.reportThresholdAt,_that.types);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  String description,  double lat,  double lng, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'updated_at')  DateTime? updatedAt, @JsonKey(name: 'created_by')  String? createdBy, @JsonKey(name: 'is_hidden')  bool isHidden, @JsonKey(name: 'needs_review')  bool needsReview, @JsonKey(name: 'report_count')  int reportCount, @JsonKey(name: 'report_threshold_at')  DateTime? reportThresholdAt, @JsonKey(name: 'types', fromJson: placeTypesFromJson, toJson: placeTypesToJson)  List<PlaceType> types)?  $default,) {final _that = this;
switch (_that) {
case _Place() when $default != null:
return $default(_that.id,_that.title,_that.description,_that.lat,_that.lng,_that.createdAt,_that.updatedAt,_that.createdBy,_that.isHidden,_that.needsReview,_that.reportCount,_that.reportThresholdAt,_that.types);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Place extends Place {
  const _Place({required this.id, required this.title, required this.description, required this.lat, required this.lng, @JsonKey(name: 'created_at') required this.createdAt, @JsonKey(name: 'updated_at') this.updatedAt, @JsonKey(name: 'created_by') this.createdBy, @JsonKey(name: 'is_hidden') this.isHidden = false, @JsonKey(name: 'needs_review') this.needsReview = false, @JsonKey(name: 'report_count') this.reportCount = 0, @JsonKey(name: 'report_threshold_at') this.reportThresholdAt, @JsonKey(name: 'types', fromJson: placeTypesFromJson, toJson: placeTypesToJson)  List<PlaceType> types = const []}): _types = types,super._();
  factory _Place.fromJson(Map<String, dynamic> json) => _$PlaceFromJson(json);

@override final  String id;
@override final  String title;
@override final  String description;
@override final  double lat;
@override final  double lng;
@override@JsonKey(name: 'created_at') final  DateTime createdAt;
@override@JsonKey(name: 'updated_at') final  DateTime? updatedAt;
@override@JsonKey(name: 'created_by') final  String? createdBy;
@override@JsonKey(name: 'is_hidden') final  bool isHidden;
@override@JsonKey(name: 'needs_review') final  bool needsReview;
@override@JsonKey(name: 'report_count') final  int reportCount;
@override@JsonKey(name: 'report_threshold_at') final  DateTime? reportThresholdAt;
 final  List<PlaceType> _types;
@override@JsonKey(name: 'types', fromJson: placeTypesFromJson, toJson: placeTypesToJson) List<PlaceType> get types {
  if (_types is EqualUnmodifiableListView) return _types;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_types);
}


/// Create a copy of Place
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlaceCopyWith<_Place> get copyWith => __$PlaceCopyWithImpl<_Place>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PlaceToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Place&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.lat, lat) || other.lat == lat)&&(identical(other.lng, lng) || other.lng == lng)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.createdBy, createdBy) || other.createdBy == createdBy)&&(identical(other.isHidden, isHidden) || other.isHidden == isHidden)&&(identical(other.needsReview, needsReview) || other.needsReview == needsReview)&&(identical(other.reportCount, reportCount) || other.reportCount == reportCount)&&(identical(other.reportThresholdAt, reportThresholdAt) || other.reportThresholdAt == reportThresholdAt)&&const DeepCollectionEquality().equals(other._types, _types));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,title,description,lat,lng,createdAt,updatedAt,createdBy,isHidden,needsReview,reportCount,reportThresholdAt,const DeepCollectionEquality().hash(_types));

@override
String toString() {
  return 'Place(id: $id, title: $title, description: $description, lat: $lat, lng: $lng, createdAt: $createdAt, updatedAt: $updatedAt, createdBy: $createdBy, isHidden: $isHidden, needsReview: $needsReview, reportCount: $reportCount, reportThresholdAt: $reportThresholdAt, types: $types)';
}


}

/// @nodoc
abstract mixin class _$PlaceCopyWith<$Res> implements $PlaceCopyWith<$Res> {
  factory _$PlaceCopyWith(_Place value, $Res Function(_Place) _then) = __$PlaceCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, String description, double lat, double lng,@JsonKey(name: 'created_at') DateTime createdAt,@JsonKey(name: 'updated_at') DateTime? updatedAt,@JsonKey(name: 'created_by') String? createdBy,@JsonKey(name: 'is_hidden') bool isHidden,@JsonKey(name: 'needs_review') bool needsReview,@JsonKey(name: 'report_count') int reportCount,@JsonKey(name: 'report_threshold_at') DateTime? reportThresholdAt,@JsonKey(name: 'types', fromJson: placeTypesFromJson, toJson: placeTypesToJson) List<PlaceType> types
});




}
/// @nodoc
class __$PlaceCopyWithImpl<$Res>
    implements _$PlaceCopyWith<$Res> {
  __$PlaceCopyWithImpl(this._self, this._then);

  final _Place _self;
  final $Res Function(_Place) _then;

/// Create a copy of Place
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? description = null,Object? lat = null,Object? lng = null,Object? createdAt = null,Object? updatedAt = freezed,Object? createdBy = freezed,Object? isHidden = null,Object? needsReview = null,Object? reportCount = null,Object? reportThresholdAt = freezed,Object? types = null,}) {
  return _then(_Place(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,lat: null == lat ? _self.lat : lat // ignore: cast_nullable_to_non_nullable
as double,lng: null == lng ? _self.lng : lng // ignore: cast_nullable_to_non_nullable
as double,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdBy: freezed == createdBy ? _self.createdBy : createdBy // ignore: cast_nullable_to_non_nullable
as String?,isHidden: null == isHidden ? _self.isHidden : isHidden // ignore: cast_nullable_to_non_nullable
as bool,needsReview: null == needsReview ? _self.needsReview : needsReview // ignore: cast_nullable_to_non_nullable
as bool,reportCount: null == reportCount ? _self.reportCount : reportCount // ignore: cast_nullable_to_non_nullable
as int,reportThresholdAt: freezed == reportThresholdAt ? _self.reportThresholdAt : reportThresholdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,types: null == types ? _self._types : types // ignore: cast_nullable_to_non_nullable
as List<PlaceType>,
  ));
}


}

// dart format on
