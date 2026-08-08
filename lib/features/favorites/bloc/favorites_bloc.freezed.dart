// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'favorites_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$FavoritesEvent {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FavoritesEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'FavoritesEvent()';
}


}

/// @nodoc
class $FavoritesEventCopyWith<$Res>  {
$FavoritesEventCopyWith(FavoritesEvent _, $Res Function(FavoritesEvent) __);
}


/// Adds pattern-matching-related methods to [FavoritesEvent].
extension FavoritesEventPatterns on FavoritesEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( _FavoritesEventAuthChanged value)?  authChanged,TResult Function( _FavoritesEventSyncRequested value)?  syncRequested,TResult Function( _FavoritesEventRefreshRequested value)?  refreshRequested,TResult Function( _FavoritesEventToggleRequested value)?  toggleRequested,TResult Function( _FavoritesEventToggleHandled value)?  toggleHandled,TResult Function( _FavoritesEventPlacesCacheChanged value)?  placesCacheChanged,required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FavoritesEventAuthChanged() when authChanged != null:
return authChanged(_that);case _FavoritesEventSyncRequested() when syncRequested != null:
return syncRequested(_that);case _FavoritesEventRefreshRequested() when refreshRequested != null:
return refreshRequested(_that);case _FavoritesEventToggleRequested() when toggleRequested != null:
return toggleRequested(_that);case _FavoritesEventToggleHandled() when toggleHandled != null:
return toggleHandled(_that);case _FavoritesEventPlacesCacheChanged() when placesCacheChanged != null:
return placesCacheChanged(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( _FavoritesEventAuthChanged value)  authChanged,required TResult Function( _FavoritesEventSyncRequested value)  syncRequested,required TResult Function( _FavoritesEventRefreshRequested value)  refreshRequested,required TResult Function( _FavoritesEventToggleRequested value)  toggleRequested,required TResult Function( _FavoritesEventToggleHandled value)  toggleHandled,required TResult Function( _FavoritesEventPlacesCacheChanged value)  placesCacheChanged,}){
final _that = this;
switch (_that) {
case _FavoritesEventAuthChanged():
return authChanged(_that);case _FavoritesEventSyncRequested():
return syncRequested(_that);case _FavoritesEventRefreshRequested():
return refreshRequested(_that);case _FavoritesEventToggleRequested():
return toggleRequested(_that);case _FavoritesEventToggleHandled():
return toggleHandled(_that);case _FavoritesEventPlacesCacheChanged():
return placesCacheChanged(_that);case _:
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( _FavoritesEventAuthChanged value)?  authChanged,TResult? Function( _FavoritesEventSyncRequested value)?  syncRequested,TResult? Function( _FavoritesEventRefreshRequested value)?  refreshRequested,TResult? Function( _FavoritesEventToggleRequested value)?  toggleRequested,TResult? Function( _FavoritesEventToggleHandled value)?  toggleHandled,TResult? Function( _FavoritesEventPlacesCacheChanged value)?  placesCacheChanged,}){
final _that = this;
switch (_that) {
case _FavoritesEventAuthChanged() when authChanged != null:
return authChanged(_that);case _FavoritesEventSyncRequested() when syncRequested != null:
return syncRequested(_that);case _FavoritesEventRefreshRequested() when refreshRequested != null:
return refreshRequested(_that);case _FavoritesEventToggleRequested() when toggleRequested != null:
return toggleRequested(_that);case _FavoritesEventToggleHandled() when toggleHandled != null:
return toggleHandled(_that);case _FavoritesEventPlacesCacheChanged() when placesCacheChanged != null:
return placesCacheChanged(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String? userId)?  authChanged,TResult Function()?  syncRequested,TResult Function()?  refreshRequested,TResult Function( String placeId)?  toggleRequested,TResult Function()?  toggleHandled,TResult Function()?  placesCacheChanged,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FavoritesEventAuthChanged() when authChanged != null:
return authChanged(_that.userId);case _FavoritesEventSyncRequested() when syncRequested != null:
return syncRequested();case _FavoritesEventRefreshRequested() when refreshRequested != null:
return refreshRequested();case _FavoritesEventToggleRequested() when toggleRequested != null:
return toggleRequested(_that.placeId);case _FavoritesEventToggleHandled() when toggleHandled != null:
return toggleHandled();case _FavoritesEventPlacesCacheChanged() when placesCacheChanged != null:
return placesCacheChanged();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String? userId)  authChanged,required TResult Function()  syncRequested,required TResult Function()  refreshRequested,required TResult Function( String placeId)  toggleRequested,required TResult Function()  toggleHandled,required TResult Function()  placesCacheChanged,}) {final _that = this;
switch (_that) {
case _FavoritesEventAuthChanged():
return authChanged(_that.userId);case _FavoritesEventSyncRequested():
return syncRequested();case _FavoritesEventRefreshRequested():
return refreshRequested();case _FavoritesEventToggleRequested():
return toggleRequested(_that.placeId);case _FavoritesEventToggleHandled():
return toggleHandled();case _FavoritesEventPlacesCacheChanged():
return placesCacheChanged();case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String? userId)?  authChanged,TResult? Function()?  syncRequested,TResult? Function()?  refreshRequested,TResult? Function( String placeId)?  toggleRequested,TResult? Function()?  toggleHandled,TResult? Function()?  placesCacheChanged,}) {final _that = this;
switch (_that) {
case _FavoritesEventAuthChanged() when authChanged != null:
return authChanged(_that.userId);case _FavoritesEventSyncRequested() when syncRequested != null:
return syncRequested();case _FavoritesEventRefreshRequested() when refreshRequested != null:
return refreshRequested();case _FavoritesEventToggleRequested() when toggleRequested != null:
return toggleRequested(_that.placeId);case _FavoritesEventToggleHandled() when toggleHandled != null:
return toggleHandled();case _FavoritesEventPlacesCacheChanged() when placesCacheChanged != null:
return placesCacheChanged();case _:
  return null;

}
}

}

/// @nodoc


class _FavoritesEventAuthChanged implements FavoritesEvent {
  const _FavoritesEventAuthChanged({this.userId});
  

 final  String? userId;

/// Create a copy of FavoritesEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FavoritesEventAuthChangedCopyWith<_FavoritesEventAuthChanged> get copyWith => __$FavoritesEventAuthChangedCopyWithImpl<_FavoritesEventAuthChanged>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FavoritesEventAuthChanged&&(identical(other.userId, userId) || other.userId == userId));
}


@override
int get hashCode => Object.hash(runtimeType,userId);

@override
String toString() {
  return 'FavoritesEvent.authChanged(userId: $userId)';
}


}

/// @nodoc
abstract mixin class _$FavoritesEventAuthChangedCopyWith<$Res> implements $FavoritesEventCopyWith<$Res> {
  factory _$FavoritesEventAuthChangedCopyWith(_FavoritesEventAuthChanged value, $Res Function(_FavoritesEventAuthChanged) _then) = __$FavoritesEventAuthChangedCopyWithImpl;
@useResult
$Res call({
 String? userId
});




}
/// @nodoc
class __$FavoritesEventAuthChangedCopyWithImpl<$Res>
    implements _$FavoritesEventAuthChangedCopyWith<$Res> {
  __$FavoritesEventAuthChangedCopyWithImpl(this._self, this._then);

  final _FavoritesEventAuthChanged _self;
  final $Res Function(_FavoritesEventAuthChanged) _then;

/// Create a copy of FavoritesEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? userId = freezed,}) {
  return _then(_FavoritesEventAuthChanged(
userId: freezed == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class _FavoritesEventSyncRequested implements FavoritesEvent {
  const _FavoritesEventSyncRequested();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FavoritesEventSyncRequested);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'FavoritesEvent.syncRequested()';
}


}




/// @nodoc


class _FavoritesEventRefreshRequested implements FavoritesEvent {
  const _FavoritesEventRefreshRequested();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FavoritesEventRefreshRequested);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'FavoritesEvent.refreshRequested()';
}


}




/// @nodoc


class _FavoritesEventToggleRequested implements FavoritesEvent {
  const _FavoritesEventToggleRequested({required this.placeId});
  

 final  String placeId;

/// Create a copy of FavoritesEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FavoritesEventToggleRequestedCopyWith<_FavoritesEventToggleRequested> get copyWith => __$FavoritesEventToggleRequestedCopyWithImpl<_FavoritesEventToggleRequested>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FavoritesEventToggleRequested&&(identical(other.placeId, placeId) || other.placeId == placeId));
}


@override
int get hashCode => Object.hash(runtimeType,placeId);

@override
String toString() {
  return 'FavoritesEvent.toggleRequested(placeId: $placeId)';
}


}

/// @nodoc
abstract mixin class _$FavoritesEventToggleRequestedCopyWith<$Res> implements $FavoritesEventCopyWith<$Res> {
  factory _$FavoritesEventToggleRequestedCopyWith(_FavoritesEventToggleRequested value, $Res Function(_FavoritesEventToggleRequested) _then) = __$FavoritesEventToggleRequestedCopyWithImpl;
@useResult
$Res call({
 String placeId
});




}
/// @nodoc
class __$FavoritesEventToggleRequestedCopyWithImpl<$Res>
    implements _$FavoritesEventToggleRequestedCopyWith<$Res> {
  __$FavoritesEventToggleRequestedCopyWithImpl(this._self, this._then);

  final _FavoritesEventToggleRequested _self;
  final $Res Function(_FavoritesEventToggleRequested) _then;

/// Create a copy of FavoritesEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? placeId = null,}) {
  return _then(_FavoritesEventToggleRequested(
placeId: null == placeId ? _self.placeId : placeId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class _FavoritesEventToggleHandled implements FavoritesEvent {
  const _FavoritesEventToggleHandled();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FavoritesEventToggleHandled);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'FavoritesEvent.toggleHandled()';
}


}




/// @nodoc


class _FavoritesEventPlacesCacheChanged implements FavoritesEvent {
  const _FavoritesEventPlacesCacheChanged();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FavoritesEventPlacesCacheChanged);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'FavoritesEvent.placesCacheChanged()';
}


}




/// @nodoc
mixin _$FavoritesState {

 String? get userId; List<String> get favoritePlaceIds; List<Place> get places; UnionState<List<String>> get load; UnionState<List<String>> get refresh; UnionState<bool> get toggle; String? get togglingPlaceId; bool get toggleAdded;
/// Create a copy of FavoritesState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FavoritesStateCopyWith<FavoritesState> get copyWith => _$FavoritesStateCopyWithImpl<FavoritesState>(this as FavoritesState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FavoritesState&&(identical(other.userId, userId) || other.userId == userId)&&const DeepCollectionEquality().equals(other.favoritePlaceIds, favoritePlaceIds)&&const DeepCollectionEquality().equals(other.places, places)&&(identical(other.load, load) || other.load == load)&&(identical(other.refresh, refresh) || other.refresh == refresh)&&(identical(other.toggle, toggle) || other.toggle == toggle)&&(identical(other.togglingPlaceId, togglingPlaceId) || other.togglingPlaceId == togglingPlaceId)&&(identical(other.toggleAdded, toggleAdded) || other.toggleAdded == toggleAdded));
}


@override
int get hashCode => Object.hash(runtimeType,userId,const DeepCollectionEquality().hash(favoritePlaceIds),const DeepCollectionEquality().hash(places),load,refresh,toggle,togglingPlaceId,toggleAdded);

@override
String toString() {
  return 'FavoritesState(userId: $userId, favoritePlaceIds: $favoritePlaceIds, places: $places, load: $load, refresh: $refresh, toggle: $toggle, togglingPlaceId: $togglingPlaceId, toggleAdded: $toggleAdded)';
}


}

/// @nodoc
abstract mixin class $FavoritesStateCopyWith<$Res>  {
  factory $FavoritesStateCopyWith(FavoritesState value, $Res Function(FavoritesState) _then) = _$FavoritesStateCopyWithImpl;
@useResult
$Res call({
 String? userId, List<String> favoritePlaceIds, List<Place> places, UnionState<List<String>> load, UnionState<List<String>> refresh, UnionState<bool> toggle, String? togglingPlaceId, bool toggleAdded
});


$UnionStateCopyWith<List<String>, $Res> get load;$UnionStateCopyWith<List<String>, $Res> get refresh;$UnionStateCopyWith<bool, $Res> get toggle;

}
/// @nodoc
class _$FavoritesStateCopyWithImpl<$Res>
    implements $FavoritesStateCopyWith<$Res> {
  _$FavoritesStateCopyWithImpl(this._self, this._then);

  final FavoritesState _self;
  final $Res Function(FavoritesState) _then;

/// Create a copy of FavoritesState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? userId = freezed,Object? favoritePlaceIds = null,Object? places = null,Object? load = null,Object? refresh = null,Object? toggle = null,Object? togglingPlaceId = freezed,Object? toggleAdded = null,}) {
  return _then(FavoritesState(
userId: freezed == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String?,favoritePlaceIds: null == favoritePlaceIds ? _self.favoritePlaceIds : favoritePlaceIds // ignore: cast_nullable_to_non_nullable
as List<String>,places: null == places ? _self.places : places // ignore: cast_nullable_to_non_nullable
as List<Place>,load: null == load ? _self.load : load // ignore: cast_nullable_to_non_nullable
as UnionState<List<String>>,refresh: null == refresh ? _self.refresh : refresh // ignore: cast_nullable_to_non_nullable
as UnionState<List<String>>,toggle: null == toggle ? _self.toggle : toggle // ignore: cast_nullable_to_non_nullable
as UnionState<bool>,togglingPlaceId: freezed == togglingPlaceId ? _self.togglingPlaceId : togglingPlaceId // ignore: cast_nullable_to_non_nullable
as String?,toggleAdded: null == toggleAdded ? _self.toggleAdded : toggleAdded // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of FavoritesState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UnionStateCopyWith<List<String>, $Res> get load {
  
  return $UnionStateCopyWith<List<String>, $Res>(_self.load, (value) {
    return _then(_self.copyWith(load: value));
  });
}/// Create a copy of FavoritesState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UnionStateCopyWith<List<String>, $Res> get refresh {
  
  return $UnionStateCopyWith<List<String>, $Res>(_self.refresh, (value) {
    return _then(_self.copyWith(refresh: value));
  });
}/// Create a copy of FavoritesState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UnionStateCopyWith<bool, $Res> get toggle {
  
  return $UnionStateCopyWith<bool, $Res>(_self.toggle, (value) {
    return _then(_self.copyWith(toggle: value));
  });
}
}


/// Adds pattern-matching-related methods to [FavoritesState].
extension FavoritesStatePatterns on FavoritesState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FavoritesState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FavoritesState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FavoritesState value)  $default,){
final _that = this;
switch (_that) {
case _FavoritesState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FavoritesState value)?  $default,){
final _that = this;
switch (_that) {
case _FavoritesState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? userId,  List<String> favoritePlaceIds,  List<Place> places,  UnionState<List<String>> load,  UnionState<List<String>> refresh,  UnionState<bool> toggle,  String? togglingPlaceId,  bool toggleAdded)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FavoritesState() when $default != null:
return $default(_that.userId,_that.favoritePlaceIds,_that.places,_that.load,_that.refresh,_that.toggle,_that.togglingPlaceId,_that.toggleAdded);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? userId,  List<String> favoritePlaceIds,  List<Place> places,  UnionState<List<String>> load,  UnionState<List<String>> refresh,  UnionState<bool> toggle,  String? togglingPlaceId,  bool toggleAdded)  $default,) {final _that = this;
switch (_that) {
case _FavoritesState():
return $default(_that.userId,_that.favoritePlaceIds,_that.places,_that.load,_that.refresh,_that.toggle,_that.togglingPlaceId,_that.toggleAdded);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? userId,  List<String> favoritePlaceIds,  List<Place> places,  UnionState<List<String>> load,  UnionState<List<String>> refresh,  UnionState<bool> toggle,  String? togglingPlaceId,  bool toggleAdded)?  $default,) {final _that = this;
switch (_that) {
case _FavoritesState() when $default != null:
return $default(_that.userId,_that.favoritePlaceIds,_that.places,_that.load,_that.refresh,_that.toggle,_that.togglingPlaceId,_that.toggleAdded);case _:
  return null;

}
}

}

/// @nodoc


class _FavoritesState extends FavoritesState {
  const _FavoritesState({this.userId,  List<String> favoritePlaceIds = const [],  List<Place> places = const [], this.load = const UnionState<List<String>>.initial(), this.refresh = const UnionState<List<String>>.initial(), this.toggle = const UnionState<bool>.initial(), this.togglingPlaceId, this.toggleAdded = false}): _favoritePlaceIds = favoritePlaceIds,_places = places,super._();
  

@override final  String? userId;
 final  List<String> _favoritePlaceIds;
@override@JsonKey() List<String> get favoritePlaceIds {
  if (_favoritePlaceIds is EqualUnmodifiableListView) return _favoritePlaceIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_favoritePlaceIds);
}

 final  List<Place> _places;
@override@JsonKey() List<Place> get places {
  if (_places is EqualUnmodifiableListView) return _places;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_places);
}

@override@JsonKey() final  UnionState<List<String>> load;
@override@JsonKey() final  UnionState<List<String>> refresh;
@override@JsonKey() final  UnionState<bool> toggle;
@override final  String? togglingPlaceId;
@override@JsonKey() final  bool toggleAdded;

/// Create a copy of FavoritesState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FavoritesStateCopyWith<_FavoritesState> get copyWith => __$FavoritesStateCopyWithImpl<_FavoritesState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FavoritesState&&(identical(other.userId, userId) || other.userId == userId)&&const DeepCollectionEquality().equals(other._favoritePlaceIds, _favoritePlaceIds)&&const DeepCollectionEquality().equals(other._places, _places)&&(identical(other.load, load) || other.load == load)&&(identical(other.refresh, refresh) || other.refresh == refresh)&&(identical(other.toggle, toggle) || other.toggle == toggle)&&(identical(other.togglingPlaceId, togglingPlaceId) || other.togglingPlaceId == togglingPlaceId)&&(identical(other.toggleAdded, toggleAdded) || other.toggleAdded == toggleAdded));
}


@override
int get hashCode => Object.hash(runtimeType,userId,const DeepCollectionEquality().hash(_favoritePlaceIds),const DeepCollectionEquality().hash(_places),load,refresh,toggle,togglingPlaceId,toggleAdded);

@override
String toString() {
  return 'FavoritesState(userId: $userId, favoritePlaceIds: $favoritePlaceIds, places: $places, load: $load, refresh: $refresh, toggle: $toggle, togglingPlaceId: $togglingPlaceId, toggleAdded: $toggleAdded)';
}


}

/// @nodoc
abstract mixin class _$FavoritesStateCopyWith<$Res> implements $FavoritesStateCopyWith<$Res> {
  factory _$FavoritesStateCopyWith(_FavoritesState value, $Res Function(_FavoritesState) _then) = __$FavoritesStateCopyWithImpl;
@override @useResult
$Res call({
 String? userId, List<String> favoritePlaceIds, List<Place> places, UnionState<List<String>> load, UnionState<List<String>> refresh, UnionState<bool> toggle, String? togglingPlaceId, bool toggleAdded
});


@override $UnionStateCopyWith<List<String>, $Res> get load;@override $UnionStateCopyWith<List<String>, $Res> get refresh;@override $UnionStateCopyWith<bool, $Res> get toggle;

}
/// @nodoc
class __$FavoritesStateCopyWithImpl<$Res>
    implements _$FavoritesStateCopyWith<$Res> {
  __$FavoritesStateCopyWithImpl(this._self, this._then);

  final _FavoritesState _self;
  final $Res Function(_FavoritesState) _then;

/// Create a copy of FavoritesState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? userId = freezed,Object? favoritePlaceIds = null,Object? places = null,Object? load = null,Object? refresh = null,Object? toggle = null,Object? togglingPlaceId = freezed,Object? toggleAdded = null,}) {
  return _then(_FavoritesState(
userId: freezed == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String?,favoritePlaceIds: null == favoritePlaceIds ? _self._favoritePlaceIds : favoritePlaceIds // ignore: cast_nullable_to_non_nullable
as List<String>,places: null == places ? _self._places : places // ignore: cast_nullable_to_non_nullable
as List<Place>,load: null == load ? _self.load : load // ignore: cast_nullable_to_non_nullable
as UnionState<List<String>>,refresh: null == refresh ? _self.refresh : refresh // ignore: cast_nullable_to_non_nullable
as UnionState<List<String>>,toggle: null == toggle ? _self.toggle : toggle // ignore: cast_nullable_to_non_nullable
as UnionState<bool>,togglingPlaceId: freezed == togglingPlaceId ? _self.togglingPlaceId : togglingPlaceId // ignore: cast_nullable_to_non_nullable
as String?,toggleAdded: null == toggleAdded ? _self.toggleAdded : toggleAdded // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of FavoritesState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UnionStateCopyWith<List<String>, $Res> get load {
  
  return $UnionStateCopyWith<List<String>, $Res>(_self.load, (value) {
    return _then(_self.copyWith(load: value));
  });
}/// Create a copy of FavoritesState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UnionStateCopyWith<List<String>, $Res> get refresh {
  
  return $UnionStateCopyWith<List<String>, $Res>(_self.refresh, (value) {
    return _then(_self.copyWith(refresh: value));
  });
}/// Create a copy of FavoritesState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UnionStateCopyWith<bool, $Res> get toggle {
  
  return $UnionStateCopyWith<bool, $Res>(_self.toggle, (value) {
    return _then(_self.copyWith(toggle: value));
  });
}
}

// dart format on
