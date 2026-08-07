// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'auth_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AuthEvent {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'AuthEvent()';
}


}

/// @nodoc
class $AuthEventCopyWith<$Res>  {
$AuthEventCopyWith(AuthEvent _, $Res Function(AuthEvent) __);
}


/// Adds pattern-matching-related methods to [AuthEvent].
extension AuthEventPatterns on AuthEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( _AuthEventStarted value)?  started,TResult Function( _AuthEventSessionChanged value)?  sessionChanged,TResult Function( _AuthEventGoogleSignInPressed value)?  googleSignInPressed,TResult Function( _AuthEventEmailSignInPressed value)?  emailSignInPressed,TResult Function( _AuthEventEmailSignUpPressed value)?  emailSignUpPressed,TResult Function( _AuthEventSignOutPressed value)?  signOutPressed,TResult Function( _AuthEventSignUpModeToggled value)?  signUpModeToggled,TResult Function( _AuthEventActionHandled value)?  actionHandled,required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AuthEventStarted() when started != null:
return started(_that);case _AuthEventSessionChanged() when sessionChanged != null:
return sessionChanged(_that);case _AuthEventGoogleSignInPressed() when googleSignInPressed != null:
return googleSignInPressed(_that);case _AuthEventEmailSignInPressed() when emailSignInPressed != null:
return emailSignInPressed(_that);case _AuthEventEmailSignUpPressed() when emailSignUpPressed != null:
return emailSignUpPressed(_that);case _AuthEventSignOutPressed() when signOutPressed != null:
return signOutPressed(_that);case _AuthEventSignUpModeToggled() when signUpModeToggled != null:
return signUpModeToggled(_that);case _AuthEventActionHandled() when actionHandled != null:
return actionHandled(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( _AuthEventStarted value)  started,required TResult Function( _AuthEventSessionChanged value)  sessionChanged,required TResult Function( _AuthEventGoogleSignInPressed value)  googleSignInPressed,required TResult Function( _AuthEventEmailSignInPressed value)  emailSignInPressed,required TResult Function( _AuthEventEmailSignUpPressed value)  emailSignUpPressed,required TResult Function( _AuthEventSignOutPressed value)  signOutPressed,required TResult Function( _AuthEventSignUpModeToggled value)  signUpModeToggled,required TResult Function( _AuthEventActionHandled value)  actionHandled,}){
final _that = this;
switch (_that) {
case _AuthEventStarted():
return started(_that);case _AuthEventSessionChanged():
return sessionChanged(_that);case _AuthEventGoogleSignInPressed():
return googleSignInPressed(_that);case _AuthEventEmailSignInPressed():
return emailSignInPressed(_that);case _AuthEventEmailSignUpPressed():
return emailSignUpPressed(_that);case _AuthEventSignOutPressed():
return signOutPressed(_that);case _AuthEventSignUpModeToggled():
return signUpModeToggled(_that);case _AuthEventActionHandled():
return actionHandled(_that);case _:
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( _AuthEventStarted value)?  started,TResult? Function( _AuthEventSessionChanged value)?  sessionChanged,TResult? Function( _AuthEventGoogleSignInPressed value)?  googleSignInPressed,TResult? Function( _AuthEventEmailSignInPressed value)?  emailSignInPressed,TResult? Function( _AuthEventEmailSignUpPressed value)?  emailSignUpPressed,TResult? Function( _AuthEventSignOutPressed value)?  signOutPressed,TResult? Function( _AuthEventSignUpModeToggled value)?  signUpModeToggled,TResult? Function( _AuthEventActionHandled value)?  actionHandled,}){
final _that = this;
switch (_that) {
case _AuthEventStarted() when started != null:
return started(_that);case _AuthEventSessionChanged() when sessionChanged != null:
return sessionChanged(_that);case _AuthEventGoogleSignInPressed() when googleSignInPressed != null:
return googleSignInPressed(_that);case _AuthEventEmailSignInPressed() when emailSignInPressed != null:
return emailSignInPressed(_that);case _AuthEventEmailSignUpPressed() when emailSignUpPressed != null:
return emailSignUpPressed(_that);case _AuthEventSignOutPressed() when signOutPressed != null:
return signOutPressed(_that);case _AuthEventSignUpModeToggled() when signUpModeToggled != null:
return signUpModeToggled(_that);case _AuthEventActionHandled() when actionHandled != null:
return actionHandled(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  started,TResult Function( Session? session)?  sessionChanged,TResult Function()?  googleSignInPressed,TResult Function( String email,  String password)?  emailSignInPressed,TResult Function( String email,  String password)?  emailSignUpPressed,TResult Function()?  signOutPressed,TResult Function()?  signUpModeToggled,TResult Function()?  actionHandled,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AuthEventStarted() when started != null:
return started();case _AuthEventSessionChanged() when sessionChanged != null:
return sessionChanged(_that.session);case _AuthEventGoogleSignInPressed() when googleSignInPressed != null:
return googleSignInPressed();case _AuthEventEmailSignInPressed() when emailSignInPressed != null:
return emailSignInPressed(_that.email,_that.password);case _AuthEventEmailSignUpPressed() when emailSignUpPressed != null:
return emailSignUpPressed(_that.email,_that.password);case _AuthEventSignOutPressed() when signOutPressed != null:
return signOutPressed();case _AuthEventSignUpModeToggled() when signUpModeToggled != null:
return signUpModeToggled();case _AuthEventActionHandled() when actionHandled != null:
return actionHandled();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  started,required TResult Function( Session? session)  sessionChanged,required TResult Function()  googleSignInPressed,required TResult Function( String email,  String password)  emailSignInPressed,required TResult Function( String email,  String password)  emailSignUpPressed,required TResult Function()  signOutPressed,required TResult Function()  signUpModeToggled,required TResult Function()  actionHandled,}) {final _that = this;
switch (_that) {
case _AuthEventStarted():
return started();case _AuthEventSessionChanged():
return sessionChanged(_that.session);case _AuthEventGoogleSignInPressed():
return googleSignInPressed();case _AuthEventEmailSignInPressed():
return emailSignInPressed(_that.email,_that.password);case _AuthEventEmailSignUpPressed():
return emailSignUpPressed(_that.email,_that.password);case _AuthEventSignOutPressed():
return signOutPressed();case _AuthEventSignUpModeToggled():
return signUpModeToggled();case _AuthEventActionHandled():
return actionHandled();case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  started,TResult? Function( Session? session)?  sessionChanged,TResult? Function()?  googleSignInPressed,TResult? Function( String email,  String password)?  emailSignInPressed,TResult? Function( String email,  String password)?  emailSignUpPressed,TResult? Function()?  signOutPressed,TResult? Function()?  signUpModeToggled,TResult? Function()?  actionHandled,}) {final _that = this;
switch (_that) {
case _AuthEventStarted() when started != null:
return started();case _AuthEventSessionChanged() when sessionChanged != null:
return sessionChanged(_that.session);case _AuthEventGoogleSignInPressed() when googleSignInPressed != null:
return googleSignInPressed();case _AuthEventEmailSignInPressed() when emailSignInPressed != null:
return emailSignInPressed(_that.email,_that.password);case _AuthEventEmailSignUpPressed() when emailSignUpPressed != null:
return emailSignUpPressed(_that.email,_that.password);case _AuthEventSignOutPressed() when signOutPressed != null:
return signOutPressed();case _AuthEventSignUpModeToggled() when signUpModeToggled != null:
return signUpModeToggled();case _AuthEventActionHandled() when actionHandled != null:
return actionHandled();case _:
  return null;

}
}

}

/// @nodoc


class _AuthEventStarted implements AuthEvent {
  const _AuthEventStarted();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AuthEventStarted);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'AuthEvent.started()';
}


}




/// @nodoc


class _AuthEventSessionChanged implements AuthEvent {
  const _AuthEventSessionChanged(this.session);
  

 final  Session? session;

/// Create a copy of AuthEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AuthEventSessionChangedCopyWith<_AuthEventSessionChanged> get copyWith => __$AuthEventSessionChangedCopyWithImpl<_AuthEventSessionChanged>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AuthEventSessionChanged&&(identical(other.session, session) || other.session == session));
}


@override
int get hashCode => Object.hash(runtimeType,session);

@override
String toString() {
  return 'AuthEvent.sessionChanged(session: $session)';
}


}

/// @nodoc
abstract mixin class _$AuthEventSessionChangedCopyWith<$Res> implements $AuthEventCopyWith<$Res> {
  factory _$AuthEventSessionChangedCopyWith(_AuthEventSessionChanged value, $Res Function(_AuthEventSessionChanged) _then) = __$AuthEventSessionChangedCopyWithImpl;
@useResult
$Res call({
 Session? session
});




}
/// @nodoc
class __$AuthEventSessionChangedCopyWithImpl<$Res>
    implements _$AuthEventSessionChangedCopyWith<$Res> {
  __$AuthEventSessionChangedCopyWithImpl(this._self, this._then);

  final _AuthEventSessionChanged _self;
  final $Res Function(_AuthEventSessionChanged) _then;

/// Create a copy of AuthEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? session = freezed,}) {
  return _then(_AuthEventSessionChanged(
freezed == session ? _self.session : session // ignore: cast_nullable_to_non_nullable
as Session?,
  ));
}


}

/// @nodoc


class _AuthEventGoogleSignInPressed implements AuthEvent {
  const _AuthEventGoogleSignInPressed();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AuthEventGoogleSignInPressed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'AuthEvent.googleSignInPressed()';
}


}




/// @nodoc


class _AuthEventEmailSignInPressed implements AuthEvent {
  const _AuthEventEmailSignInPressed({required this.email, required this.password});
  

 final  String email;
 final  String password;

/// Create a copy of AuthEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AuthEventEmailSignInPressedCopyWith<_AuthEventEmailSignInPressed> get copyWith => __$AuthEventEmailSignInPressedCopyWithImpl<_AuthEventEmailSignInPressed>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AuthEventEmailSignInPressed&&(identical(other.email, email) || other.email == email)&&(identical(other.password, password) || other.password == password));
}


@override
int get hashCode => Object.hash(runtimeType,email,password);

@override
String toString() {
  return 'AuthEvent.emailSignInPressed(email: $email, password: $password)';
}


}

/// @nodoc
abstract mixin class _$AuthEventEmailSignInPressedCopyWith<$Res> implements $AuthEventCopyWith<$Res> {
  factory _$AuthEventEmailSignInPressedCopyWith(_AuthEventEmailSignInPressed value, $Res Function(_AuthEventEmailSignInPressed) _then) = __$AuthEventEmailSignInPressedCopyWithImpl;
@useResult
$Res call({
 String email, String password
});




}
/// @nodoc
class __$AuthEventEmailSignInPressedCopyWithImpl<$Res>
    implements _$AuthEventEmailSignInPressedCopyWith<$Res> {
  __$AuthEventEmailSignInPressedCopyWithImpl(this._self, this._then);

  final _AuthEventEmailSignInPressed _self;
  final $Res Function(_AuthEventEmailSignInPressed) _then;

/// Create a copy of AuthEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? email = null,Object? password = null,}) {
  return _then(_AuthEventEmailSignInPressed(
email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,password: null == password ? _self.password : password // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class _AuthEventEmailSignUpPressed implements AuthEvent {
  const _AuthEventEmailSignUpPressed({required this.email, required this.password});
  

 final  String email;
 final  String password;

/// Create a copy of AuthEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AuthEventEmailSignUpPressedCopyWith<_AuthEventEmailSignUpPressed> get copyWith => __$AuthEventEmailSignUpPressedCopyWithImpl<_AuthEventEmailSignUpPressed>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AuthEventEmailSignUpPressed&&(identical(other.email, email) || other.email == email)&&(identical(other.password, password) || other.password == password));
}


@override
int get hashCode => Object.hash(runtimeType,email,password);

@override
String toString() {
  return 'AuthEvent.emailSignUpPressed(email: $email, password: $password)';
}


}

/// @nodoc
abstract mixin class _$AuthEventEmailSignUpPressedCopyWith<$Res> implements $AuthEventCopyWith<$Res> {
  factory _$AuthEventEmailSignUpPressedCopyWith(_AuthEventEmailSignUpPressed value, $Res Function(_AuthEventEmailSignUpPressed) _then) = __$AuthEventEmailSignUpPressedCopyWithImpl;
@useResult
$Res call({
 String email, String password
});




}
/// @nodoc
class __$AuthEventEmailSignUpPressedCopyWithImpl<$Res>
    implements _$AuthEventEmailSignUpPressedCopyWith<$Res> {
  __$AuthEventEmailSignUpPressedCopyWithImpl(this._self, this._then);

  final _AuthEventEmailSignUpPressed _self;
  final $Res Function(_AuthEventEmailSignUpPressed) _then;

/// Create a copy of AuthEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? email = null,Object? password = null,}) {
  return _then(_AuthEventEmailSignUpPressed(
email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,password: null == password ? _self.password : password // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class _AuthEventSignOutPressed implements AuthEvent {
  const _AuthEventSignOutPressed();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AuthEventSignOutPressed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'AuthEvent.signOutPressed()';
}


}




/// @nodoc


class _AuthEventSignUpModeToggled implements AuthEvent {
  const _AuthEventSignUpModeToggled();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AuthEventSignUpModeToggled);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'AuthEvent.signUpModeToggled()';
}


}




/// @nodoc


class _AuthEventActionHandled implements AuthEvent {
  const _AuthEventActionHandled();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AuthEventActionHandled);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'AuthEvent.actionHandled()';
}


}




/// @nodoc
mixin _$AuthState {

 User? get user; UnionState<bool> get action; bool get isSignUpMode;
/// Create a copy of AuthState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthStateCopyWith<AuthState> get copyWith => _$AuthStateCopyWithImpl<AuthState>(this as AuthState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthState&&(identical(other.user, user) || other.user == user)&&(identical(other.action, action) || other.action == action)&&(identical(other.isSignUpMode, isSignUpMode) || other.isSignUpMode == isSignUpMode));
}


@override
int get hashCode => Object.hash(runtimeType,user,action,isSignUpMode);

@override
String toString() {
  return 'AuthState(user: $user, action: $action, isSignUpMode: $isSignUpMode)';
}


}

/// @nodoc
abstract mixin class $AuthStateCopyWith<$Res>  {
  factory $AuthStateCopyWith(AuthState value, $Res Function(AuthState) _then) = _$AuthStateCopyWithImpl;
@useResult
$Res call({
 User? user, UnionState<bool> action, bool isSignUpMode
});


$UnionStateCopyWith<bool, $Res> get action;

}
/// @nodoc
class _$AuthStateCopyWithImpl<$Res>
    implements $AuthStateCopyWith<$Res> {
  _$AuthStateCopyWithImpl(this._self, this._then);

  final AuthState _self;
  final $Res Function(AuthState) _then;

/// Create a copy of AuthState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? user = freezed,Object? action = null,Object? isSignUpMode = null,}) {
  return _then(AuthState(
user: freezed == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as User?,action: null == action ? _self.action : action // ignore: cast_nullable_to_non_nullable
as UnionState<bool>,isSignUpMode: null == isSignUpMode ? _self.isSignUpMode : isSignUpMode // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of AuthState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UnionStateCopyWith<bool, $Res> get action {
  
  return $UnionStateCopyWith<bool, $Res>(_self.action, (value) {
    return _then(_self.copyWith(action: value));
  });
}
}


/// Adds pattern-matching-related methods to [AuthState].
extension AuthStatePatterns on AuthState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AuthState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AuthState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AuthState value)  $default,){
final _that = this;
switch (_that) {
case _AuthState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AuthState value)?  $default,){
final _that = this;
switch (_that) {
case _AuthState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( User? user,  UnionState<bool> action,  bool isSignUpMode)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AuthState() when $default != null:
return $default(_that.user,_that.action,_that.isSignUpMode);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( User? user,  UnionState<bool> action,  bool isSignUpMode)  $default,) {final _that = this;
switch (_that) {
case _AuthState():
return $default(_that.user,_that.action,_that.isSignUpMode);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( User? user,  UnionState<bool> action,  bool isSignUpMode)?  $default,) {final _that = this;
switch (_that) {
case _AuthState() when $default != null:
return $default(_that.user,_that.action,_that.isSignUpMode);case _:
  return null;

}
}

}

/// @nodoc


class _AuthState extends AuthState {
  const _AuthState({this.user, this.action = const UnionState<bool>.initial(), this.isSignUpMode = false}): super._();
  

@override final  User? user;
@override@JsonKey() final  UnionState<bool> action;
@override@JsonKey() final  bool isSignUpMode;

/// Create a copy of AuthState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AuthStateCopyWith<_AuthState> get copyWith => __$AuthStateCopyWithImpl<_AuthState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AuthState&&(identical(other.user, user) || other.user == user)&&(identical(other.action, action) || other.action == action)&&(identical(other.isSignUpMode, isSignUpMode) || other.isSignUpMode == isSignUpMode));
}


@override
int get hashCode => Object.hash(runtimeType,user,action,isSignUpMode);

@override
String toString() {
  return 'AuthState(user: $user, action: $action, isSignUpMode: $isSignUpMode)';
}


}

/// @nodoc
abstract mixin class _$AuthStateCopyWith<$Res> implements $AuthStateCopyWith<$Res> {
  factory _$AuthStateCopyWith(_AuthState value, $Res Function(_AuthState) _then) = __$AuthStateCopyWithImpl;
@override @useResult
$Res call({
 User? user, UnionState<bool> action, bool isSignUpMode
});


@override $UnionStateCopyWith<bool, $Res> get action;

}
/// @nodoc
class __$AuthStateCopyWithImpl<$Res>
    implements _$AuthStateCopyWith<$Res> {
  __$AuthStateCopyWithImpl(this._self, this._then);

  final _AuthState _self;
  final $Res Function(_AuthState) _then;

/// Create a copy of AuthState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? user = freezed,Object? action = null,Object? isSignUpMode = null,}) {
  return _then(_AuthState(
user: freezed == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as User?,action: null == action ? _self.action : action // ignore: cast_nullable_to_non_nullable
as UnionState<bool>,isSignUpMode: null == isSignUpMode ? _self.isSignUpMode : isSignUpMode // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of AuthState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UnionStateCopyWith<bool, $Res> get action {
  
  return $UnionStateCopyWith<bool, $Res>(_self.action, (value) {
    return _then(_self.copyWith(action: value));
  });
}
}

// dart format on
