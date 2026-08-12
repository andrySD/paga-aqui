// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'places_sync_result.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PlacesSyncResult {

@JsonKey(fromJson: _placesFromJson) List<Place> get upserts;@JsonKey(name: 'deleted_ids', fromJson: _deletedIdsFromJson) List<String> get deletedIds;@JsonKey(name: 'server_time') DateTime get serverTime;
/// Create a copy of PlacesSyncResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlacesSyncResultCopyWith<PlacesSyncResult> get copyWith => _$PlacesSyncResultCopyWithImpl<PlacesSyncResult>(this as PlacesSyncResult, _$identity);

  /// Serializes this PlacesSyncResult to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlacesSyncResult&&const DeepCollectionEquality().equals(other.upserts, upserts)&&const DeepCollectionEquality().equals(other.deletedIds, deletedIds)&&(identical(other.serverTime, serverTime) || other.serverTime == serverTime));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(upserts),const DeepCollectionEquality().hash(deletedIds),serverTime);

@override
String toString() {
  return 'PlacesSyncResult(upserts: $upserts, deletedIds: $deletedIds, serverTime: $serverTime)';
}


}

/// @nodoc
abstract mixin class $PlacesSyncResultCopyWith<$Res>  {
  factory $PlacesSyncResultCopyWith(PlacesSyncResult value, $Res Function(PlacesSyncResult) _then) = _$PlacesSyncResultCopyWithImpl;
@useResult
$Res call({
@JsonKey(fromJson: _placesFromJson) List<Place> upserts,@JsonKey(name: 'deleted_ids', fromJson: _deletedIdsFromJson) List<String> deletedIds,@JsonKey(name: 'server_time') DateTime serverTime
});




}
/// @nodoc
class _$PlacesSyncResultCopyWithImpl<$Res>
    implements $PlacesSyncResultCopyWith<$Res> {
  _$PlacesSyncResultCopyWithImpl(this._self, this._then);

  final PlacesSyncResult _self;
  final $Res Function(PlacesSyncResult) _then;

/// Create a copy of PlacesSyncResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? upserts = null,Object? deletedIds = null,Object? serverTime = null,}) {
  return _then(PlacesSyncResult(
upserts: null == upserts ? _self.upserts : upserts // ignore: cast_nullable_to_non_nullable
as List<Place>,deletedIds: null == deletedIds ? _self.deletedIds : deletedIds // ignore: cast_nullable_to_non_nullable
as List<String>,serverTime: null == serverTime ? _self.serverTime : serverTime // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [PlacesSyncResult].
extension PlacesSyncResultPatterns on PlacesSyncResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PlacesSyncResult value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PlacesSyncResult() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PlacesSyncResult value)  $default,){
final _that = this;
switch (_that) {
case _PlacesSyncResult():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PlacesSyncResult value)?  $default,){
final _that = this;
switch (_that) {
case _PlacesSyncResult() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(fromJson: _placesFromJson)  List<Place> upserts, @JsonKey(name: 'deleted_ids', fromJson: _deletedIdsFromJson)  List<String> deletedIds, @JsonKey(name: 'server_time')  DateTime serverTime)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PlacesSyncResult() when $default != null:
return $default(_that.upserts,_that.deletedIds,_that.serverTime);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(fromJson: _placesFromJson)  List<Place> upserts, @JsonKey(name: 'deleted_ids', fromJson: _deletedIdsFromJson)  List<String> deletedIds, @JsonKey(name: 'server_time')  DateTime serverTime)  $default,) {final _that = this;
switch (_that) {
case _PlacesSyncResult():
return $default(_that.upserts,_that.deletedIds,_that.serverTime);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(fromJson: _placesFromJson)  List<Place> upserts, @JsonKey(name: 'deleted_ids', fromJson: _deletedIdsFromJson)  List<String> deletedIds, @JsonKey(name: 'server_time')  DateTime serverTime)?  $default,) {final _that = this;
switch (_that) {
case _PlacesSyncResult() when $default != null:
return $default(_that.upserts,_that.deletedIds,_that.serverTime);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PlacesSyncResult implements PlacesSyncResult {
  const _PlacesSyncResult({@JsonKey(fromJson: _placesFromJson) required  List<Place> upserts, @JsonKey(name: 'deleted_ids', fromJson: _deletedIdsFromJson) required  List<String> deletedIds, @JsonKey(name: 'server_time') required this.serverTime}): _upserts = upserts,_deletedIds = deletedIds;
  factory _PlacesSyncResult.fromJson(Map<String, dynamic> json) => _$PlacesSyncResultFromJson(json);

 final  List<Place> _upserts;
@override@JsonKey(fromJson: _placesFromJson) List<Place> get upserts {
  if (_upserts is EqualUnmodifiableListView) return _upserts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_upserts);
}

 final  List<String> _deletedIds;
@override@JsonKey(name: 'deleted_ids', fromJson: _deletedIdsFromJson) List<String> get deletedIds {
  if (_deletedIds is EqualUnmodifiableListView) return _deletedIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_deletedIds);
}

@override@JsonKey(name: 'server_time') final  DateTime serverTime;

/// Create a copy of PlacesSyncResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlacesSyncResultCopyWith<_PlacesSyncResult> get copyWith => __$PlacesSyncResultCopyWithImpl<_PlacesSyncResult>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PlacesSyncResultToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PlacesSyncResult&&const DeepCollectionEquality().equals(other._upserts, _upserts)&&const DeepCollectionEquality().equals(other._deletedIds, _deletedIds)&&(identical(other.serverTime, serverTime) || other.serverTime == serverTime));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_upserts),const DeepCollectionEquality().hash(_deletedIds),serverTime);

@override
String toString() {
  return 'PlacesSyncResult(upserts: $upserts, deletedIds: $deletedIds, serverTime: $serverTime)';
}


}

/// @nodoc
abstract mixin class _$PlacesSyncResultCopyWith<$Res> implements $PlacesSyncResultCopyWith<$Res> {
  factory _$PlacesSyncResultCopyWith(_PlacesSyncResult value, $Res Function(_PlacesSyncResult) _then) = __$PlacesSyncResultCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(fromJson: _placesFromJson) List<Place> upserts,@JsonKey(name: 'deleted_ids', fromJson: _deletedIdsFromJson) List<String> deletedIds,@JsonKey(name: 'server_time') DateTime serverTime
});




}
/// @nodoc
class __$PlacesSyncResultCopyWithImpl<$Res>
    implements _$PlacesSyncResultCopyWith<$Res> {
  __$PlacesSyncResultCopyWithImpl(this._self, this._then);

  final _PlacesSyncResult _self;
  final $Res Function(_PlacesSyncResult) _then;

/// Create a copy of PlacesSyncResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? upserts = null,Object? deletedIds = null,Object? serverTime = null,}) {
  return _then(_PlacesSyncResult(
upserts: null == upserts ? _self._upserts : upserts // ignore: cast_nullable_to_non_nullable
as List<Place>,deletedIds: null == deletedIds ? _self._deletedIds : deletedIds // ignore: cast_nullable_to_non_nullable
as List<String>,serverTime: null == serverTime ? _self.serverTime : serverTime // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
