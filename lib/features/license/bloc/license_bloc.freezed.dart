// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'license_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$LicenseEvent {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LicenseEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'LicenseEvent()';
}


}

/// @nodoc
class $LicenseEventCopyWith<$Res>  {
$LicenseEventCopyWith(LicenseEvent _, $Res Function(LicenseEvent) __);
}


/// Adds pattern-matching-related methods to [LicenseEvent].
extension LicenseEventPatterns on LicenseEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( _LicenseEventStarted value)?  started,TResult Function( _LicenseEventOnboardingCompleted value)?  onboardingCompleted,TResult Function( _LicenseEventRetryPressed value)?  retryPressed,TResult Function( _LicenseEventPurchasePressed value)?  purchasePressed,TResult Function( _LicenseEventOpenApklisPressed value)?  openApklisPressed,TResult Function( _LicenseEventAppResumed value)?  appResumed,required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LicenseEventStarted() when started != null:
return started(_that);case _LicenseEventOnboardingCompleted() when onboardingCompleted != null:
return onboardingCompleted(_that);case _LicenseEventRetryPressed() when retryPressed != null:
return retryPressed(_that);case _LicenseEventPurchasePressed() when purchasePressed != null:
return purchasePressed(_that);case _LicenseEventOpenApklisPressed() when openApklisPressed != null:
return openApklisPressed(_that);case _LicenseEventAppResumed() when appResumed != null:
return appResumed(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( _LicenseEventStarted value)  started,required TResult Function( _LicenseEventOnboardingCompleted value)  onboardingCompleted,required TResult Function( _LicenseEventRetryPressed value)  retryPressed,required TResult Function( _LicenseEventPurchasePressed value)  purchasePressed,required TResult Function( _LicenseEventOpenApklisPressed value)  openApklisPressed,required TResult Function( _LicenseEventAppResumed value)  appResumed,}){
final _that = this;
switch (_that) {
case _LicenseEventStarted():
return started(_that);case _LicenseEventOnboardingCompleted():
return onboardingCompleted(_that);case _LicenseEventRetryPressed():
return retryPressed(_that);case _LicenseEventPurchasePressed():
return purchasePressed(_that);case _LicenseEventOpenApklisPressed():
return openApklisPressed(_that);case _LicenseEventAppResumed():
return appResumed(_that);case _:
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( _LicenseEventStarted value)?  started,TResult? Function( _LicenseEventOnboardingCompleted value)?  onboardingCompleted,TResult? Function( _LicenseEventRetryPressed value)?  retryPressed,TResult? Function( _LicenseEventPurchasePressed value)?  purchasePressed,TResult? Function( _LicenseEventOpenApklisPressed value)?  openApklisPressed,TResult? Function( _LicenseEventAppResumed value)?  appResumed,}){
final _that = this;
switch (_that) {
case _LicenseEventStarted() when started != null:
return started(_that);case _LicenseEventOnboardingCompleted() when onboardingCompleted != null:
return onboardingCompleted(_that);case _LicenseEventRetryPressed() when retryPressed != null:
return retryPressed(_that);case _LicenseEventPurchasePressed() when purchasePressed != null:
return purchasePressed(_that);case _LicenseEventOpenApklisPressed() when openApklisPressed != null:
return openApklisPressed(_that);case _LicenseEventAppResumed() when appResumed != null:
return appResumed(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  started,TResult Function()?  onboardingCompleted,TResult Function()?  retryPressed,TResult Function()?  purchasePressed,TResult Function()?  openApklisPressed,TResult Function()?  appResumed,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LicenseEventStarted() when started != null:
return started();case _LicenseEventOnboardingCompleted() when onboardingCompleted != null:
return onboardingCompleted();case _LicenseEventRetryPressed() when retryPressed != null:
return retryPressed();case _LicenseEventPurchasePressed() when purchasePressed != null:
return purchasePressed();case _LicenseEventOpenApklisPressed() when openApklisPressed != null:
return openApklisPressed();case _LicenseEventAppResumed() when appResumed != null:
return appResumed();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  started,required TResult Function()  onboardingCompleted,required TResult Function()  retryPressed,required TResult Function()  purchasePressed,required TResult Function()  openApklisPressed,required TResult Function()  appResumed,}) {final _that = this;
switch (_that) {
case _LicenseEventStarted():
return started();case _LicenseEventOnboardingCompleted():
return onboardingCompleted();case _LicenseEventRetryPressed():
return retryPressed();case _LicenseEventPurchasePressed():
return purchasePressed();case _LicenseEventOpenApklisPressed():
return openApklisPressed();case _LicenseEventAppResumed():
return appResumed();case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  started,TResult? Function()?  onboardingCompleted,TResult? Function()?  retryPressed,TResult? Function()?  purchasePressed,TResult? Function()?  openApklisPressed,TResult? Function()?  appResumed,}) {final _that = this;
switch (_that) {
case _LicenseEventStarted() when started != null:
return started();case _LicenseEventOnboardingCompleted() when onboardingCompleted != null:
return onboardingCompleted();case _LicenseEventRetryPressed() when retryPressed != null:
return retryPressed();case _LicenseEventPurchasePressed() when purchasePressed != null:
return purchasePressed();case _LicenseEventOpenApklisPressed() when openApklisPressed != null:
return openApklisPressed();case _LicenseEventAppResumed() when appResumed != null:
return appResumed();case _:
  return null;

}
}

}

/// @nodoc


class _LicenseEventStarted implements LicenseEvent {
  const _LicenseEventStarted();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LicenseEventStarted);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'LicenseEvent.started()';
}


}




/// @nodoc


class _LicenseEventOnboardingCompleted implements LicenseEvent {
  const _LicenseEventOnboardingCompleted();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LicenseEventOnboardingCompleted);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'LicenseEvent.onboardingCompleted()';
}


}




/// @nodoc


class _LicenseEventRetryPressed implements LicenseEvent {
  const _LicenseEventRetryPressed();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LicenseEventRetryPressed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'LicenseEvent.retryPressed()';
}


}




/// @nodoc


class _LicenseEventPurchasePressed implements LicenseEvent {
  const _LicenseEventPurchasePressed();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LicenseEventPurchasePressed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'LicenseEvent.purchasePressed()';
}


}




/// @nodoc


class _LicenseEventOpenApklisPressed implements LicenseEvent {
  const _LicenseEventOpenApklisPressed();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LicenseEventOpenApklisPressed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'LicenseEvent.openApklisPressed()';
}


}




/// @nodoc


class _LicenseEventAppResumed implements LicenseEvent {
  const _LicenseEventAppResumed();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LicenseEventAppResumed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'LicenseEvent.appResumed()';
}


}




/// @nodoc
mixin _$LicenseState {

 bool get isUnlocked; bool get isChecking; bool get isPurchasing; bool get hasResolvedInitialDecision; LicensePaywallKind? get paywallKind;/// [AppError] wire code for localized UI — never raw Apklis payloads.
 String? get errorCode;
/// Create a copy of LicenseState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LicenseStateCopyWith<LicenseState> get copyWith => _$LicenseStateCopyWithImpl<LicenseState>(this as LicenseState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LicenseState&&(identical(other.isUnlocked, isUnlocked) || other.isUnlocked == isUnlocked)&&(identical(other.isChecking, isChecking) || other.isChecking == isChecking)&&(identical(other.isPurchasing, isPurchasing) || other.isPurchasing == isPurchasing)&&(identical(other.hasResolvedInitialDecision, hasResolvedInitialDecision) || other.hasResolvedInitialDecision == hasResolvedInitialDecision)&&(identical(other.paywallKind, paywallKind) || other.paywallKind == paywallKind)&&(identical(other.errorCode, errorCode) || other.errorCode == errorCode));
}


@override
int get hashCode => Object.hash(runtimeType,isUnlocked,isChecking,isPurchasing,hasResolvedInitialDecision,paywallKind,errorCode);

@override
String toString() {
  return 'LicenseState(isUnlocked: $isUnlocked, isChecking: $isChecking, isPurchasing: $isPurchasing, hasResolvedInitialDecision: $hasResolvedInitialDecision, paywallKind: $paywallKind, errorCode: $errorCode)';
}


}

/// @nodoc
abstract mixin class $LicenseStateCopyWith<$Res>  {
  factory $LicenseStateCopyWith(LicenseState value, $Res Function(LicenseState) _then) = _$LicenseStateCopyWithImpl;
@useResult
$Res call({
 bool isUnlocked, bool isChecking, bool isPurchasing, bool hasResolvedInitialDecision, LicensePaywallKind? paywallKind, String? errorCode
});




}
/// @nodoc
class _$LicenseStateCopyWithImpl<$Res>
    implements $LicenseStateCopyWith<$Res> {
  _$LicenseStateCopyWithImpl(this._self, this._then);

  final LicenseState _self;
  final $Res Function(LicenseState) _then;

/// Create a copy of LicenseState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? isUnlocked = null,Object? isChecking = null,Object? isPurchasing = null,Object? hasResolvedInitialDecision = null,Object? paywallKind = freezed,Object? errorCode = freezed,}) {
  return _then(LicenseState(
isUnlocked: null == isUnlocked ? _self.isUnlocked : isUnlocked // ignore: cast_nullable_to_non_nullable
as bool,isChecking: null == isChecking ? _self.isChecking : isChecking // ignore: cast_nullable_to_non_nullable
as bool,isPurchasing: null == isPurchasing ? _self.isPurchasing : isPurchasing // ignore: cast_nullable_to_non_nullable
as bool,hasResolvedInitialDecision: null == hasResolvedInitialDecision ? _self.hasResolvedInitialDecision : hasResolvedInitialDecision // ignore: cast_nullable_to_non_nullable
as bool,paywallKind: freezed == paywallKind ? _self.paywallKind : paywallKind // ignore: cast_nullable_to_non_nullable
as LicensePaywallKind?,errorCode: freezed == errorCode ? _self.errorCode : errorCode // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [LicenseState].
extension LicenseStatePatterns on LicenseState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LicenseState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LicenseState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LicenseState value)  $default,){
final _that = this;
switch (_that) {
case _LicenseState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LicenseState value)?  $default,){
final _that = this;
switch (_that) {
case _LicenseState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool isUnlocked,  bool isChecking,  bool isPurchasing,  bool hasResolvedInitialDecision,  LicensePaywallKind? paywallKind,  String? errorCode)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LicenseState() when $default != null:
return $default(_that.isUnlocked,_that.isChecking,_that.isPurchasing,_that.hasResolvedInitialDecision,_that.paywallKind,_that.errorCode);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool isUnlocked,  bool isChecking,  bool isPurchasing,  bool hasResolvedInitialDecision,  LicensePaywallKind? paywallKind,  String? errorCode)  $default,) {final _that = this;
switch (_that) {
case _LicenseState():
return $default(_that.isUnlocked,_that.isChecking,_that.isPurchasing,_that.hasResolvedInitialDecision,_that.paywallKind,_that.errorCode);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool isUnlocked,  bool isChecking,  bool isPurchasing,  bool hasResolvedInitialDecision,  LicensePaywallKind? paywallKind,  String? errorCode)?  $default,) {final _that = this;
switch (_that) {
case _LicenseState() when $default != null:
return $default(_that.isUnlocked,_that.isChecking,_that.isPurchasing,_that.hasResolvedInitialDecision,_that.paywallKind,_that.errorCode);case _:
  return null;

}
}

}

/// @nodoc


class _LicenseState extends LicenseState {
  const _LicenseState({this.isUnlocked = false, this.isChecking = false, this.isPurchasing = false, this.hasResolvedInitialDecision = false, this.paywallKind, this.errorCode}): super._();
  

@override@JsonKey() final  bool isUnlocked;
@override@JsonKey() final  bool isChecking;
@override@JsonKey() final  bool isPurchasing;
@override@JsonKey() final  bool hasResolvedInitialDecision;
@override final  LicensePaywallKind? paywallKind;
/// [AppError] wire code for localized UI — never raw Apklis payloads.
@override final  String? errorCode;

/// Create a copy of LicenseState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LicenseStateCopyWith<_LicenseState> get copyWith => __$LicenseStateCopyWithImpl<_LicenseState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LicenseState&&(identical(other.isUnlocked, isUnlocked) || other.isUnlocked == isUnlocked)&&(identical(other.isChecking, isChecking) || other.isChecking == isChecking)&&(identical(other.isPurchasing, isPurchasing) || other.isPurchasing == isPurchasing)&&(identical(other.hasResolvedInitialDecision, hasResolvedInitialDecision) || other.hasResolvedInitialDecision == hasResolvedInitialDecision)&&(identical(other.paywallKind, paywallKind) || other.paywallKind == paywallKind)&&(identical(other.errorCode, errorCode) || other.errorCode == errorCode));
}


@override
int get hashCode => Object.hash(runtimeType,isUnlocked,isChecking,isPurchasing,hasResolvedInitialDecision,paywallKind,errorCode);

@override
String toString() {
  return 'LicenseState(isUnlocked: $isUnlocked, isChecking: $isChecking, isPurchasing: $isPurchasing, hasResolvedInitialDecision: $hasResolvedInitialDecision, paywallKind: $paywallKind, errorCode: $errorCode)';
}


}

/// @nodoc
abstract mixin class _$LicenseStateCopyWith<$Res> implements $LicenseStateCopyWith<$Res> {
  factory _$LicenseStateCopyWith(_LicenseState value, $Res Function(_LicenseState) _then) = __$LicenseStateCopyWithImpl;
@override @useResult
$Res call({
 bool isUnlocked, bool isChecking, bool isPurchasing, bool hasResolvedInitialDecision, LicensePaywallKind? paywallKind, String? errorCode
});




}
/// @nodoc
class __$LicenseStateCopyWithImpl<$Res>
    implements _$LicenseStateCopyWith<$Res> {
  __$LicenseStateCopyWithImpl(this._self, this._then);

  final _LicenseState _self;
  final $Res Function(_LicenseState) _then;

/// Create a copy of LicenseState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? isUnlocked = null,Object? isChecking = null,Object? isPurchasing = null,Object? hasResolvedInitialDecision = null,Object? paywallKind = freezed,Object? errorCode = freezed,}) {
  return _then(_LicenseState(
isUnlocked: null == isUnlocked ? _self.isUnlocked : isUnlocked // ignore: cast_nullable_to_non_nullable
as bool,isChecking: null == isChecking ? _self.isChecking : isChecking // ignore: cast_nullable_to_non_nullable
as bool,isPurchasing: null == isPurchasing ? _self.isPurchasing : isPurchasing // ignore: cast_nullable_to_non_nullable
as bool,hasResolvedInitialDecision: null == hasResolvedInitialDecision ? _self.hasResolvedInitialDecision : hasResolvedInitialDecision // ignore: cast_nullable_to_non_nullable
as bool,paywallKind: freezed == paywallKind ? _self.paywallKind : paywallKind // ignore: cast_nullable_to_non_nullable
as LicensePaywallKind?,errorCode: freezed == errorCode ? _self.errorCode : errorCode // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
