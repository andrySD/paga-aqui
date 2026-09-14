// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'contact_message_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ContactMessageEvent {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ContactMessageEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'ContactMessageEvent()';
}


}

/// @nodoc
class $ContactMessageEventCopyWith<$Res>  {
$ContactMessageEventCopyWith(ContactMessageEvent _, $Res Function(ContactMessageEvent) __);
}


/// Adds pattern-matching-related methods to [ContactMessageEvent].
extension ContactMessageEventPatterns on ContactMessageEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( _ContactMessageEventMessageChanged value)?  messageChanged,TResult Function( _ContactMessageEventPhoneChanged value)?  phoneChanged,TResult Function( _ContactMessageEventEmailChanged value)?  emailChanged,TResult Function( _ContactMessageEventSubmitted value)?  submitted,TResult Function( _ContactMessageEventFailureHandled value)?  failureHandled,required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ContactMessageEventMessageChanged() when messageChanged != null:
return messageChanged(_that);case _ContactMessageEventPhoneChanged() when phoneChanged != null:
return phoneChanged(_that);case _ContactMessageEventEmailChanged() when emailChanged != null:
return emailChanged(_that);case _ContactMessageEventSubmitted() when submitted != null:
return submitted(_that);case _ContactMessageEventFailureHandled() when failureHandled != null:
return failureHandled(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( _ContactMessageEventMessageChanged value)  messageChanged,required TResult Function( _ContactMessageEventPhoneChanged value)  phoneChanged,required TResult Function( _ContactMessageEventEmailChanged value)  emailChanged,required TResult Function( _ContactMessageEventSubmitted value)  submitted,required TResult Function( _ContactMessageEventFailureHandled value)  failureHandled,}){
final _that = this;
switch (_that) {
case _ContactMessageEventMessageChanged():
return messageChanged(_that);case _ContactMessageEventPhoneChanged():
return phoneChanged(_that);case _ContactMessageEventEmailChanged():
return emailChanged(_that);case _ContactMessageEventSubmitted():
return submitted(_that);case _ContactMessageEventFailureHandled():
return failureHandled(_that);case _:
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( _ContactMessageEventMessageChanged value)?  messageChanged,TResult? Function( _ContactMessageEventPhoneChanged value)?  phoneChanged,TResult? Function( _ContactMessageEventEmailChanged value)?  emailChanged,TResult? Function( _ContactMessageEventSubmitted value)?  submitted,TResult? Function( _ContactMessageEventFailureHandled value)?  failureHandled,}){
final _that = this;
switch (_that) {
case _ContactMessageEventMessageChanged() when messageChanged != null:
return messageChanged(_that);case _ContactMessageEventPhoneChanged() when phoneChanged != null:
return phoneChanged(_that);case _ContactMessageEventEmailChanged() when emailChanged != null:
return emailChanged(_that);case _ContactMessageEventSubmitted() when submitted != null:
return submitted(_that);case _ContactMessageEventFailureHandled() when failureHandled != null:
return failureHandled(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String value)?  messageChanged,TResult Function( String value)?  phoneChanged,TResult Function( String value)?  emailChanged,TResult Function()?  submitted,TResult Function()?  failureHandled,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ContactMessageEventMessageChanged() when messageChanged != null:
return messageChanged(_that.value);case _ContactMessageEventPhoneChanged() when phoneChanged != null:
return phoneChanged(_that.value);case _ContactMessageEventEmailChanged() when emailChanged != null:
return emailChanged(_that.value);case _ContactMessageEventSubmitted() when submitted != null:
return submitted();case _ContactMessageEventFailureHandled() when failureHandled != null:
return failureHandled();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String value)  messageChanged,required TResult Function( String value)  phoneChanged,required TResult Function( String value)  emailChanged,required TResult Function()  submitted,required TResult Function()  failureHandled,}) {final _that = this;
switch (_that) {
case _ContactMessageEventMessageChanged():
return messageChanged(_that.value);case _ContactMessageEventPhoneChanged():
return phoneChanged(_that.value);case _ContactMessageEventEmailChanged():
return emailChanged(_that.value);case _ContactMessageEventSubmitted():
return submitted();case _ContactMessageEventFailureHandled():
return failureHandled();case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String value)?  messageChanged,TResult? Function( String value)?  phoneChanged,TResult? Function( String value)?  emailChanged,TResult? Function()?  submitted,TResult? Function()?  failureHandled,}) {final _that = this;
switch (_that) {
case _ContactMessageEventMessageChanged() when messageChanged != null:
return messageChanged(_that.value);case _ContactMessageEventPhoneChanged() when phoneChanged != null:
return phoneChanged(_that.value);case _ContactMessageEventEmailChanged() when emailChanged != null:
return emailChanged(_that.value);case _ContactMessageEventSubmitted() when submitted != null:
return submitted();case _ContactMessageEventFailureHandled() when failureHandled != null:
return failureHandled();case _:
  return null;

}
}

}

/// @nodoc


class _ContactMessageEventMessageChanged implements ContactMessageEvent {
  const _ContactMessageEventMessageChanged(this.value);
  

 final  String value;

/// Create a copy of ContactMessageEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ContactMessageEventMessageChangedCopyWith<_ContactMessageEventMessageChanged> get copyWith => __$ContactMessageEventMessageChangedCopyWithImpl<_ContactMessageEventMessageChanged>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ContactMessageEventMessageChanged&&(identical(other.value, value) || other.value == value));
}


@override
int get hashCode => Object.hash(runtimeType,value);

@override
String toString() {
  return 'ContactMessageEvent.messageChanged(value: $value)';
}


}

/// @nodoc
abstract mixin class _$ContactMessageEventMessageChangedCopyWith<$Res> implements $ContactMessageEventCopyWith<$Res> {
  factory _$ContactMessageEventMessageChangedCopyWith(_ContactMessageEventMessageChanged value, $Res Function(_ContactMessageEventMessageChanged) _then) = __$ContactMessageEventMessageChangedCopyWithImpl;
@useResult
$Res call({
 String value
});




}
/// @nodoc
class __$ContactMessageEventMessageChangedCopyWithImpl<$Res>
    implements _$ContactMessageEventMessageChangedCopyWith<$Res> {
  __$ContactMessageEventMessageChangedCopyWithImpl(this._self, this._then);

  final _ContactMessageEventMessageChanged _self;
  final $Res Function(_ContactMessageEventMessageChanged) _then;

/// Create a copy of ContactMessageEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? value = null,}) {
  return _then(_ContactMessageEventMessageChanged(
null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class _ContactMessageEventPhoneChanged implements ContactMessageEvent {
  const _ContactMessageEventPhoneChanged(this.value);
  

 final  String value;

/// Create a copy of ContactMessageEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ContactMessageEventPhoneChangedCopyWith<_ContactMessageEventPhoneChanged> get copyWith => __$ContactMessageEventPhoneChangedCopyWithImpl<_ContactMessageEventPhoneChanged>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ContactMessageEventPhoneChanged&&(identical(other.value, value) || other.value == value));
}


@override
int get hashCode => Object.hash(runtimeType,value);

@override
String toString() {
  return 'ContactMessageEvent.phoneChanged(value: $value)';
}


}

/// @nodoc
abstract mixin class _$ContactMessageEventPhoneChangedCopyWith<$Res> implements $ContactMessageEventCopyWith<$Res> {
  factory _$ContactMessageEventPhoneChangedCopyWith(_ContactMessageEventPhoneChanged value, $Res Function(_ContactMessageEventPhoneChanged) _then) = __$ContactMessageEventPhoneChangedCopyWithImpl;
@useResult
$Res call({
 String value
});




}
/// @nodoc
class __$ContactMessageEventPhoneChangedCopyWithImpl<$Res>
    implements _$ContactMessageEventPhoneChangedCopyWith<$Res> {
  __$ContactMessageEventPhoneChangedCopyWithImpl(this._self, this._then);

  final _ContactMessageEventPhoneChanged _self;
  final $Res Function(_ContactMessageEventPhoneChanged) _then;

/// Create a copy of ContactMessageEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? value = null,}) {
  return _then(_ContactMessageEventPhoneChanged(
null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class _ContactMessageEventEmailChanged implements ContactMessageEvent {
  const _ContactMessageEventEmailChanged(this.value);
  

 final  String value;

/// Create a copy of ContactMessageEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ContactMessageEventEmailChangedCopyWith<_ContactMessageEventEmailChanged> get copyWith => __$ContactMessageEventEmailChangedCopyWithImpl<_ContactMessageEventEmailChanged>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ContactMessageEventEmailChanged&&(identical(other.value, value) || other.value == value));
}


@override
int get hashCode => Object.hash(runtimeType,value);

@override
String toString() {
  return 'ContactMessageEvent.emailChanged(value: $value)';
}


}

/// @nodoc
abstract mixin class _$ContactMessageEventEmailChangedCopyWith<$Res> implements $ContactMessageEventCopyWith<$Res> {
  factory _$ContactMessageEventEmailChangedCopyWith(_ContactMessageEventEmailChanged value, $Res Function(_ContactMessageEventEmailChanged) _then) = __$ContactMessageEventEmailChangedCopyWithImpl;
@useResult
$Res call({
 String value
});




}
/// @nodoc
class __$ContactMessageEventEmailChangedCopyWithImpl<$Res>
    implements _$ContactMessageEventEmailChangedCopyWith<$Res> {
  __$ContactMessageEventEmailChangedCopyWithImpl(this._self, this._then);

  final _ContactMessageEventEmailChanged _self;
  final $Res Function(_ContactMessageEventEmailChanged) _then;

/// Create a copy of ContactMessageEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? value = null,}) {
  return _then(_ContactMessageEventEmailChanged(
null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class _ContactMessageEventSubmitted implements ContactMessageEvent {
  const _ContactMessageEventSubmitted();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ContactMessageEventSubmitted);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'ContactMessageEvent.submitted()';
}


}




/// @nodoc


class _ContactMessageEventFailureHandled implements ContactMessageEvent {
  const _ContactMessageEventFailureHandled();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ContactMessageEventFailureHandled);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'ContactMessageEvent.failureHandled()';
}


}




/// @nodoc
mixin _$ContactMessageState {

 String get message; String get phone; String get email; bool get isSubmitting; bool get emailInvalid; bool get phoneInvalid; String? get errorCode; bool get didSucceed;
/// Create a copy of ContactMessageState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ContactMessageStateCopyWith<ContactMessageState> get copyWith => _$ContactMessageStateCopyWithImpl<ContactMessageState>(this as ContactMessageState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ContactMessageState&&(identical(other.message, message) || other.message == message)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.email, email) || other.email == email)&&(identical(other.isSubmitting, isSubmitting) || other.isSubmitting == isSubmitting)&&(identical(other.emailInvalid, emailInvalid) || other.emailInvalid == emailInvalid)&&(identical(other.phoneInvalid, phoneInvalid) || other.phoneInvalid == phoneInvalid)&&(identical(other.errorCode, errorCode) || other.errorCode == errorCode)&&(identical(other.didSucceed, didSucceed) || other.didSucceed == didSucceed));
}


@override
int get hashCode => Object.hash(runtimeType,message,phone,email,isSubmitting,emailInvalid,phoneInvalid,errorCode,didSucceed);

@override
String toString() {
  return 'ContactMessageState(message: $message, phone: $phone, email: $email, isSubmitting: $isSubmitting, emailInvalid: $emailInvalid, phoneInvalid: $phoneInvalid, errorCode: $errorCode, didSucceed: $didSucceed)';
}


}

/// @nodoc
abstract mixin class $ContactMessageStateCopyWith<$Res>  {
  factory $ContactMessageStateCopyWith(ContactMessageState value, $Res Function(ContactMessageState) _then) = _$ContactMessageStateCopyWithImpl;
@useResult
$Res call({
 String message, String phone, String email, bool isSubmitting, bool emailInvalid, bool phoneInvalid, String? errorCode, bool didSucceed
});




}
/// @nodoc
class _$ContactMessageStateCopyWithImpl<$Res>
    implements $ContactMessageStateCopyWith<$Res> {
  _$ContactMessageStateCopyWithImpl(this._self, this._then);

  final ContactMessageState _self;
  final $Res Function(ContactMessageState) _then;

/// Create a copy of ContactMessageState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? message = null,Object? phone = null,Object? email = null,Object? isSubmitting = null,Object? emailInvalid = null,Object? phoneInvalid = null,Object? errorCode = freezed,Object? didSucceed = null,}) {
  return _then(ContactMessageState(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,isSubmitting: null == isSubmitting ? _self.isSubmitting : isSubmitting // ignore: cast_nullable_to_non_nullable
as bool,emailInvalid: null == emailInvalid ? _self.emailInvalid : emailInvalid // ignore: cast_nullable_to_non_nullable
as bool,phoneInvalid: null == phoneInvalid ? _self.phoneInvalid : phoneInvalid // ignore: cast_nullable_to_non_nullable
as bool,errorCode: freezed == errorCode ? _self.errorCode : errorCode // ignore: cast_nullable_to_non_nullable
as String?,didSucceed: null == didSucceed ? _self.didSucceed : didSucceed // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ContactMessageState].
extension ContactMessageStatePatterns on ContactMessageState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ContactMessageState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ContactMessageState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ContactMessageState value)  $default,){
final _that = this;
switch (_that) {
case _ContactMessageState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ContactMessageState value)?  $default,){
final _that = this;
switch (_that) {
case _ContactMessageState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String message,  String phone,  String email,  bool isSubmitting,  bool emailInvalid,  bool phoneInvalid,  String? errorCode,  bool didSucceed)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ContactMessageState() when $default != null:
return $default(_that.message,_that.phone,_that.email,_that.isSubmitting,_that.emailInvalid,_that.phoneInvalid,_that.errorCode,_that.didSucceed);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String message,  String phone,  String email,  bool isSubmitting,  bool emailInvalid,  bool phoneInvalid,  String? errorCode,  bool didSucceed)  $default,) {final _that = this;
switch (_that) {
case _ContactMessageState():
return $default(_that.message,_that.phone,_that.email,_that.isSubmitting,_that.emailInvalid,_that.phoneInvalid,_that.errorCode,_that.didSucceed);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String message,  String phone,  String email,  bool isSubmitting,  bool emailInvalid,  bool phoneInvalid,  String? errorCode,  bool didSucceed)?  $default,) {final _that = this;
switch (_that) {
case _ContactMessageState() when $default != null:
return $default(_that.message,_that.phone,_that.email,_that.isSubmitting,_that.emailInvalid,_that.phoneInvalid,_that.errorCode,_that.didSucceed);case _:
  return null;

}
}

}

/// @nodoc


class _ContactMessageState extends ContactMessageState {
  const _ContactMessageState({this.message = '', this.phone = '', this.email = '', this.isSubmitting = false, this.emailInvalid = false, this.phoneInvalid = false, this.errorCode, this.didSucceed = false}): super._();
  

@override@JsonKey() final  String message;
@override@JsonKey() final  String phone;
@override@JsonKey() final  String email;
@override@JsonKey() final  bool isSubmitting;
@override@JsonKey() final  bool emailInvalid;
@override@JsonKey() final  bool phoneInvalid;
@override final  String? errorCode;
@override@JsonKey() final  bool didSucceed;

/// Create a copy of ContactMessageState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ContactMessageStateCopyWith<_ContactMessageState> get copyWith => __$ContactMessageStateCopyWithImpl<_ContactMessageState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ContactMessageState&&(identical(other.message, message) || other.message == message)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.email, email) || other.email == email)&&(identical(other.isSubmitting, isSubmitting) || other.isSubmitting == isSubmitting)&&(identical(other.emailInvalid, emailInvalid) || other.emailInvalid == emailInvalid)&&(identical(other.phoneInvalid, phoneInvalid) || other.phoneInvalid == phoneInvalid)&&(identical(other.errorCode, errorCode) || other.errorCode == errorCode)&&(identical(other.didSucceed, didSucceed) || other.didSucceed == didSucceed));
}


@override
int get hashCode => Object.hash(runtimeType,message,phone,email,isSubmitting,emailInvalid,phoneInvalid,errorCode,didSucceed);

@override
String toString() {
  return 'ContactMessageState(message: $message, phone: $phone, email: $email, isSubmitting: $isSubmitting, emailInvalid: $emailInvalid, phoneInvalid: $phoneInvalid, errorCode: $errorCode, didSucceed: $didSucceed)';
}


}

/// @nodoc
abstract mixin class _$ContactMessageStateCopyWith<$Res> implements $ContactMessageStateCopyWith<$Res> {
  factory _$ContactMessageStateCopyWith(_ContactMessageState value, $Res Function(_ContactMessageState) _then) = __$ContactMessageStateCopyWithImpl;
@override @useResult
$Res call({
 String message, String phone, String email, bool isSubmitting, bool emailInvalid, bool phoneInvalid, String? errorCode, bool didSucceed
});




}
/// @nodoc
class __$ContactMessageStateCopyWithImpl<$Res>
    implements _$ContactMessageStateCopyWith<$Res> {
  __$ContactMessageStateCopyWithImpl(this._self, this._then);

  final _ContactMessageState _self;
  final $Res Function(_ContactMessageState) _then;

/// Create a copy of ContactMessageState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? message = null,Object? phone = null,Object? email = null,Object? isSubmitting = null,Object? emailInvalid = null,Object? phoneInvalid = null,Object? errorCode = freezed,Object? didSucceed = null,}) {
  return _then(_ContactMessageState(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,isSubmitting: null == isSubmitting ? _self.isSubmitting : isSubmitting // ignore: cast_nullable_to_non_nullable
as bool,emailInvalid: null == emailInvalid ? _self.emailInvalid : emailInvalid // ignore: cast_nullable_to_non_nullable
as bool,phoneInvalid: null == phoneInvalid ? _self.phoneInvalid : phoneInvalid // ignore: cast_nullable_to_non_nullable
as bool,errorCode: freezed == errorCode ? _self.errorCode : errorCode // ignore: cast_nullable_to_non_nullable
as String?,didSucceed: null == didSucceed ? _self.didSucceed : didSucceed // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
