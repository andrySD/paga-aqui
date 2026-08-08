// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'place_report_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PlaceReportState {

 UnionState<Place> get report;
/// Create a copy of PlaceReportState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlaceReportStateCopyWith<PlaceReportState> get copyWith => _$PlaceReportStateCopyWithImpl<PlaceReportState>(this as PlaceReportState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlaceReportState&&(identical(other.report, report) || other.report == report));
}


@override
int get hashCode => Object.hash(runtimeType,report);

@override
String toString() {
  return 'PlaceReportState(report: $report)';
}


}

/// @nodoc
abstract mixin class $PlaceReportStateCopyWith<$Res>  {
  factory $PlaceReportStateCopyWith(PlaceReportState value, $Res Function(PlaceReportState) _then) = _$PlaceReportStateCopyWithImpl;
@useResult
$Res call({
 UnionState<Place> report
});


$UnionStateCopyWith<Place, $Res> get report;

}
/// @nodoc
class _$PlaceReportStateCopyWithImpl<$Res>
    implements $PlaceReportStateCopyWith<$Res> {
  _$PlaceReportStateCopyWithImpl(this._self, this._then);

  final PlaceReportState _self;
  final $Res Function(PlaceReportState) _then;

/// Create a copy of PlaceReportState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? report = null,}) {
  return _then(PlaceReportState(
report: null == report ? _self.report : report // ignore: cast_nullable_to_non_nullable
as UnionState<Place>,
  ));
}
/// Create a copy of PlaceReportState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UnionStateCopyWith<Place, $Res> get report {
  
  return $UnionStateCopyWith<Place, $Res>(_self.report, (value) {
    return _then(_self.copyWith(report: value));
  });
}
}


/// Adds pattern-matching-related methods to [PlaceReportState].
extension PlaceReportStatePatterns on PlaceReportState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PlaceReportState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PlaceReportState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PlaceReportState value)  $default,){
final _that = this;
switch (_that) {
case _PlaceReportState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PlaceReportState value)?  $default,){
final _that = this;
switch (_that) {
case _PlaceReportState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( UnionState<Place> report)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PlaceReportState() when $default != null:
return $default(_that.report);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( UnionState<Place> report)  $default,) {final _that = this;
switch (_that) {
case _PlaceReportState():
return $default(_that.report);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( UnionState<Place> report)?  $default,) {final _that = this;
switch (_that) {
case _PlaceReportState() when $default != null:
return $default(_that.report);case _:
  return null;

}
}

}

/// @nodoc


class _PlaceReportState implements PlaceReportState {
  const _PlaceReportState({this.report = const UnionState<Place>.initial()});
  

@override@JsonKey() final  UnionState<Place> report;

/// Create a copy of PlaceReportState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlaceReportStateCopyWith<_PlaceReportState> get copyWith => __$PlaceReportStateCopyWithImpl<_PlaceReportState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PlaceReportState&&(identical(other.report, report) || other.report == report));
}


@override
int get hashCode => Object.hash(runtimeType,report);

@override
String toString() {
  return 'PlaceReportState(report: $report)';
}


}

/// @nodoc
abstract mixin class _$PlaceReportStateCopyWith<$Res> implements $PlaceReportStateCopyWith<$Res> {
  factory _$PlaceReportStateCopyWith(_PlaceReportState value, $Res Function(_PlaceReportState) _then) = __$PlaceReportStateCopyWithImpl;
@override @useResult
$Res call({
 UnionState<Place> report
});


@override $UnionStateCopyWith<Place, $Res> get report;

}
/// @nodoc
class __$PlaceReportStateCopyWithImpl<$Res>
    implements _$PlaceReportStateCopyWith<$Res> {
  __$PlaceReportStateCopyWithImpl(this._self, this._then);

  final _PlaceReportState _self;
  final $Res Function(_PlaceReportState) _then;

/// Create a copy of PlaceReportState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? report = null,}) {
  return _then(_PlaceReportState(
report: null == report ? _self.report : report // ignore: cast_nullable_to_non_nullable
as UnionState<Place>,
  ));
}

/// Create a copy of PlaceReportState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UnionStateCopyWith<Place, $Res> get report {
  
  return $UnionStateCopyWith<Place, $Res>(_self.report, (value) {
    return _then(_self.copyWith(report: value));
  });
}
}

// dart format on
