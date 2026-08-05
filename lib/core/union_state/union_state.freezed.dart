// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'union_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
UnionState<T> _$UnionStateFromJson<T>(
  Map<String, dynamic> json,T Function(Object?) fromJsonT
) {
        switch (json['state']) {
                  case 'initial':
          return UnionStateInitial<T>.fromJson(
            json,fromJsonT
          );
                case 'loading':
          return UnionStateLoading<T>.fromJson(
            json,fromJsonT
          );
                case 'error':
          return UnionStateError<T>.fromJson(
            json,fromJsonT
          );
                case 'data':
          return UnionStateData<T>.fromJson(
            json,fromJsonT
          );
                case 'empty':
          return UnionStateEmpty<T>.fromJson(
            json,fromJsonT
          );
        
          default:
            throw CheckedFromJsonException(
  json,
  'state',
  'UnionState',
  'Invalid union type "${json['state']}"!'
);
        }
      
}

/// @nodoc
mixin _$UnionState<T> {



  /// Serializes this UnionState to a JSON map.
  Map<String, dynamic> toJson(Object? Function(T) toJsonT);


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UnionState<T>);
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'UnionState<$T>()';
}


}

/// @nodoc
class $UnionStateCopyWith<T,$Res>  {
$UnionStateCopyWith(UnionState<T> _, $Res Function(UnionState<T>) __);
}


/// Adds pattern-matching-related methods to [UnionState].
extension UnionStatePatterns<T> on UnionState<T> {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( UnionStateInitial<T> value)?  initial,TResult Function( UnionStateLoading<T> value)?  loading,TResult Function( UnionStateError<T> value)?  error,TResult Function( UnionStateData<T> value)?  data,TResult Function( UnionStateEmpty<T> value)?  empty,required TResult orElse(),}){
final _that = this;
switch (_that) {
case UnionStateInitial() when initial != null:
return initial(_that);case UnionStateLoading() when loading != null:
return loading(_that);case UnionStateError() when error != null:
return error(_that);case UnionStateData() when data != null:
return data(_that);case UnionStateEmpty() when empty != null:
return empty(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( UnionStateInitial<T> value)  initial,required TResult Function( UnionStateLoading<T> value)  loading,required TResult Function( UnionStateError<T> value)  error,required TResult Function( UnionStateData<T> value)  data,required TResult Function( UnionStateEmpty<T> value)  empty,}){
final _that = this;
switch (_that) {
case UnionStateInitial():
return initial(_that);case UnionStateLoading():
return loading(_that);case UnionStateError():
return error(_that);case UnionStateData():
return data(_that);case UnionStateEmpty():
return empty(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( UnionStateInitial<T> value)?  initial,TResult? Function( UnionStateLoading<T> value)?  loading,TResult? Function( UnionStateError<T> value)?  error,TResult? Function( UnionStateData<T> value)?  data,TResult? Function( UnionStateEmpty<T> value)?  empty,}){
final _that = this;
switch (_that) {
case UnionStateInitial() when initial != null:
return initial(_that);case UnionStateLoading() when loading != null:
return loading(_that);case UnionStateError() when error != null:
return error(_that);case UnionStateData() when data != null:
return data(_that);case UnionStateEmpty() when empty != null:
return empty(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  loading,TResult Function( String? code,  String? message,  int count)?  error,TResult Function( T data)?  data,TResult Function()?  empty,required TResult orElse(),}) {final _that = this;
switch (_that) {
case UnionStateInitial() when initial != null:
return initial();case UnionStateLoading() when loading != null:
return loading();case UnionStateError() when error != null:
return error(_that.code,_that.message,_that.count);case UnionStateData() when data != null:
return data(_that.data);case UnionStateEmpty() when empty != null:
return empty();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  loading,required TResult Function( String? code,  String? message,  int count)  error,required TResult Function( T data)  data,required TResult Function()  empty,}) {final _that = this;
switch (_that) {
case UnionStateInitial():
return initial();case UnionStateLoading():
return loading();case UnionStateError():
return error(_that.code,_that.message,_that.count);case UnionStateData():
return data(_that.data);case UnionStateEmpty():
return empty();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  loading,TResult? Function( String? code,  String? message,  int count)?  error,TResult? Function( T data)?  data,TResult? Function()?  empty,}) {final _that = this;
switch (_that) {
case UnionStateInitial() when initial != null:
return initial();case UnionStateLoading() when loading != null:
return loading();case UnionStateError() when error != null:
return error(_that.code,_that.message,_that.count);case UnionStateData() when data != null:
return data(_that.data);case UnionStateEmpty() when empty != null:
return empty();case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(genericArgumentFactories: true)

class UnionStateInitial<T> extends UnionState<T> {
  const UnionStateInitial({ String? $type}): $type = $type ?? 'initial',super._();
  factory UnionStateInitial.fromJson(Map<String, dynamic> json,T Function(Object?) fromJsonT) => _$UnionStateInitialFromJson(json,fromJsonT);



@JsonKey(name: 'state')
final String $type;



@override
Map<String, dynamic> toJson(Object? Function(T) toJsonT) {
  return _$UnionStateInitialToJson<T>(this, toJsonT);
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UnionStateInitial<T>);
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'UnionState<$T>.initial()';
}


}




/// @nodoc
@JsonSerializable(genericArgumentFactories: true)

class UnionStateLoading<T> extends UnionState<T> {
  const UnionStateLoading({ String? $type}): $type = $type ?? 'loading',super._();
  factory UnionStateLoading.fromJson(Map<String, dynamic> json,T Function(Object?) fromJsonT) => _$UnionStateLoadingFromJson(json,fromJsonT);



@JsonKey(name: 'state')
final String $type;



@override
Map<String, dynamic> toJson(Object? Function(T) toJsonT) {
  return _$UnionStateLoadingToJson<T>(this, toJsonT);
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UnionStateLoading<T>);
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'UnionState<$T>.loading()';
}


}




/// @nodoc
@JsonSerializable(genericArgumentFactories: true)

class UnionStateError<T> extends UnionState<T> {
  const UnionStateError({this.code, this.message, this.count = 0,  String? $type}): $type = $type ?? 'error',super._();
  factory UnionStateError.fromJson(Map<String, dynamic> json,T Function(Object?) fromJsonT) => _$UnionStateErrorFromJson(json,fromJsonT);

 final  String? code;
 final  String? message;
@JsonKey() final  int count;

@JsonKey(name: 'state')
final String $type;


/// Create a copy of UnionState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UnionStateErrorCopyWith<T, UnionStateError<T>> get copyWith => _$UnionStateErrorCopyWithImpl<T, UnionStateError<T>>(this, _$identity);

@override
Map<String, dynamic> toJson(Object? Function(T) toJsonT) {
  return _$UnionStateErrorToJson<T>(this, toJsonT);
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UnionStateError<T>&&(identical(other.code, code) || other.code == code)&&(identical(other.message, message) || other.message == message)&&(identical(other.count, count) || other.count == count));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,code,message,count);

@override
String toString() {
  return 'UnionState<$T>.error(code: $code, message: $message, count: $count)';
}


}

/// @nodoc
abstract mixin class $UnionStateErrorCopyWith<T,$Res> implements $UnionStateCopyWith<T, $Res> {
  factory $UnionStateErrorCopyWith(UnionStateError<T> value, $Res Function(UnionStateError<T>) _then) = _$UnionStateErrorCopyWithImpl;
@useResult
$Res call({
 String? code, String? message, int count
});




}
/// @nodoc
class _$UnionStateErrorCopyWithImpl<T,$Res>
    implements $UnionStateErrorCopyWith<T, $Res> {
  _$UnionStateErrorCopyWithImpl(this._self, this._then);

  final UnionStateError<T> _self;
  final $Res Function(UnionStateError<T>) _then;

/// Create a copy of UnionState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? code = freezed,Object? message = freezed,Object? count = null,}) {
  return _then(UnionStateError<T>(
code: freezed == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
@JsonSerializable(genericArgumentFactories: true)

class UnionStateData<T> extends UnionState<T> {
  const UnionStateData(this.data, { String? $type}): $type = $type ?? 'data',super._();
  factory UnionStateData.fromJson(Map<String, dynamic> json,T Function(Object?) fromJsonT) => _$UnionStateDataFromJson(json,fromJsonT);

 final  T data;

@JsonKey(name: 'state')
final String $type;


/// Create a copy of UnionState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UnionStateDataCopyWith<T, UnionStateData<T>> get copyWith => _$UnionStateDataCopyWithImpl<T, UnionStateData<T>>(this, _$identity);

@override
Map<String, dynamic> toJson(Object? Function(T) toJsonT) {
  return _$UnionStateDataToJson<T>(this, toJsonT);
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UnionStateData<T>&&const DeepCollectionEquality().equals(other.data, data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(data));

@override
String toString() {
  return 'UnionState<$T>.data(data: $data)';
}


}

/// @nodoc
abstract mixin class $UnionStateDataCopyWith<T,$Res> implements $UnionStateCopyWith<T, $Res> {
  factory $UnionStateDataCopyWith(UnionStateData<T> value, $Res Function(UnionStateData<T>) _then) = _$UnionStateDataCopyWithImpl;
@useResult
$Res call({
 T data
});




}
/// @nodoc
class _$UnionStateDataCopyWithImpl<T,$Res>
    implements $UnionStateDataCopyWith<T, $Res> {
  _$UnionStateDataCopyWithImpl(this._self, this._then);

  final UnionStateData<T> _self;
  final $Res Function(UnionStateData<T>) _then;

/// Create a copy of UnionState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? data = freezed,}) {
  return _then(UnionStateData<T>(
freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as T,
  ));
}


}

/// @nodoc
@JsonSerializable(genericArgumentFactories: true)

class UnionStateEmpty<T> extends UnionState<T> {
  const UnionStateEmpty({ String? $type}): $type = $type ?? 'empty',super._();
  factory UnionStateEmpty.fromJson(Map<String, dynamic> json,T Function(Object?) fromJsonT) => _$UnionStateEmptyFromJson(json,fromJsonT);



@JsonKey(name: 'state')
final String $type;



@override
Map<String, dynamic> toJson(Object? Function(T) toJsonT) {
  return _$UnionStateEmptyToJson<T>(this, toJsonT);
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UnionStateEmpty<T>);
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'UnionState<$T>.empty()';
}


}




// dart format on
