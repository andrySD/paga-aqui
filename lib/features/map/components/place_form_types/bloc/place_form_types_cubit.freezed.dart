// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'place_form_types_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PlaceFormTypesState {

 List<PlaceType> get types; PlaceTypeCategory get category;
/// Create a copy of PlaceFormTypesState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlaceFormTypesStateCopyWith<PlaceFormTypesState> get copyWith => _$PlaceFormTypesStateCopyWithImpl<PlaceFormTypesState>(this as PlaceFormTypesState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlaceFormTypesState&&const DeepCollectionEquality().equals(other.types, types)&&(identical(other.category, category) || other.category == category));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(types),category);

@override
String toString() {
  return 'PlaceFormTypesState(types: $types, category: $category)';
}


}

/// @nodoc
abstract mixin class $PlaceFormTypesStateCopyWith<$Res>  {
  factory $PlaceFormTypesStateCopyWith(PlaceFormTypesState value, $Res Function(PlaceFormTypesState) _then) = _$PlaceFormTypesStateCopyWithImpl;
@useResult
$Res call({
 List<PlaceType> types, PlaceTypeCategory category
});




}
/// @nodoc
class _$PlaceFormTypesStateCopyWithImpl<$Res>
    implements $PlaceFormTypesStateCopyWith<$Res> {
  _$PlaceFormTypesStateCopyWithImpl(this._self, this._then);

  final PlaceFormTypesState _self;
  final $Res Function(PlaceFormTypesState) _then;

/// Create a copy of PlaceFormTypesState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? types = null,Object? category = null,}) {
  return _then(PlaceFormTypesState(
types: null == types ? _self.types : types // ignore: cast_nullable_to_non_nullable
as List<PlaceType>,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as PlaceTypeCategory,
  ));
}

}


/// Adds pattern-matching-related methods to [PlaceFormTypesState].
extension PlaceFormTypesStatePatterns on PlaceFormTypesState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PlaceFormTypesState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PlaceFormTypesState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PlaceFormTypesState value)  $default,){
final _that = this;
switch (_that) {
case _PlaceFormTypesState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PlaceFormTypesState value)?  $default,){
final _that = this;
switch (_that) {
case _PlaceFormTypesState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<PlaceType> types,  PlaceTypeCategory category)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PlaceFormTypesState() when $default != null:
return $default(_that.types,_that.category);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<PlaceType> types,  PlaceTypeCategory category)  $default,) {final _that = this;
switch (_that) {
case _PlaceFormTypesState():
return $default(_that.types,_that.category);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<PlaceType> types,  PlaceTypeCategory category)?  $default,) {final _that = this;
switch (_that) {
case _PlaceFormTypesState() when $default != null:
return $default(_that.types,_that.category);case _:
  return null;

}
}

}

/// @nodoc


class _PlaceFormTypesState extends PlaceFormTypesState {
  const _PlaceFormTypesState({ List<PlaceType> types = const [], this.category = PlaceTypeCategory.food}): _types = types,super._();
  

 final  List<PlaceType> _types;
@override@JsonKey() List<PlaceType> get types {
  if (_types is EqualUnmodifiableListView) return _types;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_types);
}

@override@JsonKey() final  PlaceTypeCategory category;

/// Create a copy of PlaceFormTypesState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlaceFormTypesStateCopyWith<_PlaceFormTypesState> get copyWith => __$PlaceFormTypesStateCopyWithImpl<_PlaceFormTypesState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PlaceFormTypesState&&const DeepCollectionEquality().equals(other._types, _types)&&(identical(other.category, category) || other.category == category));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_types),category);

@override
String toString() {
  return 'PlaceFormTypesState(types: $types, category: $category)';
}


}

/// @nodoc
abstract mixin class _$PlaceFormTypesStateCopyWith<$Res> implements $PlaceFormTypesStateCopyWith<$Res> {
  factory _$PlaceFormTypesStateCopyWith(_PlaceFormTypesState value, $Res Function(_PlaceFormTypesState) _then) = __$PlaceFormTypesStateCopyWithImpl;
@override @useResult
$Res call({
 List<PlaceType> types, PlaceTypeCategory category
});




}
/// @nodoc
class __$PlaceFormTypesStateCopyWithImpl<$Res>
    implements _$PlaceFormTypesStateCopyWith<$Res> {
  __$PlaceFormTypesStateCopyWithImpl(this._self, this._then);

  final _PlaceFormTypesState _self;
  final $Res Function(_PlaceFormTypesState) _then;

/// Create a copy of PlaceFormTypesState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? types = null,Object? category = null,}) {
  return _then(_PlaceFormTypesState(
types: null == types ? _self._types : types // ignore: cast_nullable_to_non_nullable
as List<PlaceType>,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as PlaceTypeCategory,
  ));
}


}

// dart format on
