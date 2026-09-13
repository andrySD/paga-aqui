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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( _LicenseEventStarted value)?  started,TResult Function( _LicenseEventOnboardingCompleted value)?  onboardingCompleted,TResult Function( _LicenseEventRetryPressed value)?  retryPressed,TResult Function( _LicenseEventStartTrialPressed value)?  startTrialPressed,TResult Function( _LicenseEventPurchasePressed value)?  purchasePressed,TResult Function( _LicenseEventOpenApklisPressed value)?  openApklisPressed,TResult Function( _LicenseEventAppResumed value)?  appResumed,TResult Function( _LicenseEventTrialDayElapsed value)?  trialDayElapsed,TResult Function( _LicenseEventTrialExpired value)?  trialExpired,required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LicenseEventStarted() when started != null:
return started(_that);case _LicenseEventOnboardingCompleted() when onboardingCompleted != null:
return onboardingCompleted(_that);case _LicenseEventRetryPressed() when retryPressed != null:
return retryPressed(_that);case _LicenseEventStartTrialPressed() when startTrialPressed != null:
return startTrialPressed(_that);case _LicenseEventPurchasePressed() when purchasePressed != null:
return purchasePressed(_that);case _LicenseEventOpenApklisPressed() when openApklisPressed != null:
return openApklisPressed(_that);case _LicenseEventAppResumed() when appResumed != null:
return appResumed(_that);case _LicenseEventTrialDayElapsed() when trialDayElapsed != null:
return trialDayElapsed(_that);case _LicenseEventTrialExpired() when trialExpired != null:
return trialExpired(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( _LicenseEventStarted value)  started,required TResult Function( _LicenseEventOnboardingCompleted value)  onboardingCompleted,required TResult Function( _LicenseEventRetryPressed value)  retryPressed,required TResult Function( _LicenseEventStartTrialPressed value)  startTrialPressed,required TResult Function( _LicenseEventPurchasePressed value)  purchasePressed,required TResult Function( _LicenseEventOpenApklisPressed value)  openApklisPressed,required TResult Function( _LicenseEventAppResumed value)  appResumed,required TResult Function( _LicenseEventTrialDayElapsed value)  trialDayElapsed,required TResult Function( _LicenseEventTrialExpired value)  trialExpired,}){
final _that = this;
switch (_that) {
case _LicenseEventStarted():
return started(_that);case _LicenseEventOnboardingCompleted():
return onboardingCompleted(_that);case _LicenseEventRetryPressed():
return retryPressed(_that);case _LicenseEventStartTrialPressed():
return startTrialPressed(_that);case _LicenseEventPurchasePressed():
return purchasePressed(_that);case _LicenseEventOpenApklisPressed():
return openApklisPressed(_that);case _LicenseEventAppResumed():
return appResumed(_that);case _LicenseEventTrialDayElapsed():
return trialDayElapsed(_that);case _LicenseEventTrialExpired():
return trialExpired(_that);case _:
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( _LicenseEventStarted value)?  started,TResult? Function( _LicenseEventOnboardingCompleted value)?  onboardingCompleted,TResult? Function( _LicenseEventRetryPressed value)?  retryPressed,TResult? Function( _LicenseEventStartTrialPressed value)?  startTrialPressed,TResult? Function( _LicenseEventPurchasePressed value)?  purchasePressed,TResult? Function( _LicenseEventOpenApklisPressed value)?  openApklisPressed,TResult? Function( _LicenseEventAppResumed value)?  appResumed,TResult? Function( _LicenseEventTrialDayElapsed value)?  trialDayElapsed,TResult? Function( _LicenseEventTrialExpired value)?  trialExpired,}){
final _that = this;
switch (_that) {
case _LicenseEventStarted() when started != null:
return started(_that);case _LicenseEventOnboardingCompleted() when onboardingCompleted != null:
return onboardingCompleted(_that);case _LicenseEventRetryPressed() when retryPressed != null:
return retryPressed(_that);case _LicenseEventStartTrialPressed() when startTrialPressed != null:
return startTrialPressed(_that);case _LicenseEventPurchasePressed() when purchasePressed != null:
return purchasePressed(_that);case _LicenseEventOpenApklisPressed() when openApklisPressed != null:
return openApklisPressed(_that);case _LicenseEventAppResumed() when appResumed != null:
return appResumed(_that);case _LicenseEventTrialDayElapsed() when trialDayElapsed != null:
return trialDayElapsed(_that);case _LicenseEventTrialExpired() when trialExpired != null:
return trialExpired(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  started,TResult Function()?  onboardingCompleted,TResult Function( bool enterGatePending,  Completer<void>? completion)?  retryPressed,TResult Function()?  startTrialPressed,TResult Function()?  purchasePressed,TResult Function()?  openApklisPressed,TResult Function()?  appResumed,TResult Function()?  trialDayElapsed,TResult Function()?  trialExpired,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LicenseEventStarted() when started != null:
return started();case _LicenseEventOnboardingCompleted() when onboardingCompleted != null:
return onboardingCompleted();case _LicenseEventRetryPressed() when retryPressed != null:
return retryPressed(_that.enterGatePending,_that.completion);case _LicenseEventStartTrialPressed() when startTrialPressed != null:
return startTrialPressed();case _LicenseEventPurchasePressed() when purchasePressed != null:
return purchasePressed();case _LicenseEventOpenApklisPressed() when openApklisPressed != null:
return openApklisPressed();case _LicenseEventAppResumed() when appResumed != null:
return appResumed();case _LicenseEventTrialDayElapsed() when trialDayElapsed != null:
return trialDayElapsed();case _LicenseEventTrialExpired() when trialExpired != null:
return trialExpired();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  started,required TResult Function()  onboardingCompleted,required TResult Function( bool enterGatePending,  Completer<void>? completion)  retryPressed,required TResult Function()  startTrialPressed,required TResult Function()  purchasePressed,required TResult Function()  openApklisPressed,required TResult Function()  appResumed,required TResult Function()  trialDayElapsed,required TResult Function()  trialExpired,}) {final _that = this;
switch (_that) {
case _LicenseEventStarted():
return started();case _LicenseEventOnboardingCompleted():
return onboardingCompleted();case _LicenseEventRetryPressed():
return retryPressed(_that.enterGatePending,_that.completion);case _LicenseEventStartTrialPressed():
return startTrialPressed();case _LicenseEventPurchasePressed():
return purchasePressed();case _LicenseEventOpenApklisPressed():
return openApklisPressed();case _LicenseEventAppResumed():
return appResumed();case _LicenseEventTrialDayElapsed():
return trialDayElapsed();case _LicenseEventTrialExpired():
return trialExpired();case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  started,TResult? Function()?  onboardingCompleted,TResult? Function( bool enterGatePending,  Completer<void>? completion)?  retryPressed,TResult? Function()?  startTrialPressed,TResult? Function()?  purchasePressed,TResult? Function()?  openApklisPressed,TResult? Function()?  appResumed,TResult? Function()?  trialDayElapsed,TResult? Function()?  trialExpired,}) {final _that = this;
switch (_that) {
case _LicenseEventStarted() when started != null:
return started();case _LicenseEventOnboardingCompleted() when onboardingCompleted != null:
return onboardingCompleted();case _LicenseEventRetryPressed() when retryPressed != null:
return retryPressed(_that.enterGatePending,_that.completion);case _LicenseEventStartTrialPressed() when startTrialPressed != null:
return startTrialPressed();case _LicenseEventPurchasePressed() when purchasePressed != null:
return purchasePressed();case _LicenseEventOpenApklisPressed() when openApklisPressed != null:
return openApklisPressed();case _LicenseEventAppResumed() when appResumed != null:
return appResumed();case _LicenseEventTrialDayElapsed() when trialDayElapsed != null:
return trialDayElapsed();case _LicenseEventTrialExpired() when trialExpired != null:
return trialExpired();case _:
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
  const _LicenseEventRetryPressed({this.enterGatePending = true, this.completion});
  

@JsonKey() final  bool enterGatePending;
 final  Completer<void>? completion;

/// Create a copy of LicenseEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LicenseEventRetryPressedCopyWith<_LicenseEventRetryPressed> get copyWith => __$LicenseEventRetryPressedCopyWithImpl<_LicenseEventRetryPressed>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LicenseEventRetryPressed&&(identical(other.enterGatePending, enterGatePending) || other.enterGatePending == enterGatePending)&&(identical(other.completion, completion) || other.completion == completion));
}


@override
int get hashCode => Object.hash(runtimeType,enterGatePending,completion);

@override
String toString() {
  return 'LicenseEvent.retryPressed(enterGatePending: $enterGatePending, completion: $completion)';
}


}

/// @nodoc
abstract mixin class _$LicenseEventRetryPressedCopyWith<$Res> implements $LicenseEventCopyWith<$Res> {
  factory _$LicenseEventRetryPressedCopyWith(_LicenseEventRetryPressed value, $Res Function(_LicenseEventRetryPressed) _then) = __$LicenseEventRetryPressedCopyWithImpl;
@useResult
$Res call({
 bool enterGatePending, Completer<void>? completion
});




}
/// @nodoc
class __$LicenseEventRetryPressedCopyWithImpl<$Res>
    implements _$LicenseEventRetryPressedCopyWith<$Res> {
  __$LicenseEventRetryPressedCopyWithImpl(this._self, this._then);

  final _LicenseEventRetryPressed _self;
  final $Res Function(_LicenseEventRetryPressed) _then;

/// Create a copy of LicenseEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? enterGatePending = null,Object? completion = freezed,}) {
  return _then(_LicenseEventRetryPressed(
enterGatePending: null == enterGatePending ? _self.enterGatePending : enterGatePending // ignore: cast_nullable_to_non_nullable
as bool,completion: freezed == completion ? _self.completion : completion // ignore: cast_nullable_to_non_nullable
as Completer<void>?,
  ));
}


}

/// @nodoc


class _LicenseEventStartTrialPressed implements LicenseEvent {
  const _LicenseEventStartTrialPressed();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LicenseEventStartTrialPressed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'LicenseEvent.startTrialPressed()';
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


class _LicenseEventTrialDayElapsed implements LicenseEvent {
  const _LicenseEventTrialDayElapsed();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LicenseEventTrialDayElapsed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'LicenseEvent.trialDayElapsed()';
}


}




/// @nodoc


class _LicenseEventTrialExpired implements LicenseEvent {
  const _LicenseEventTrialExpired();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LicenseEventTrialExpired);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'LicenseEvent.trialExpired()';
}


}




/// @nodoc
mixin _$LicenseState {

 LicenseAccessKind get accessKind; bool get isChecking; bool get isPurchasing; bool get isClaimingTrial; bool get hasResolvedInitialDecision; DeviceTrial? get trial; int get remainingTrialDays; LicensePaywallKind? get paywallKind;/// [AppError] wire code for localized UI — never raw Apklis payloads.
 String? get errorCode; LicensePaywallKind? get lastApklisPaywallKind; String? get lastApklisErrorCode;
/// Create a copy of LicenseState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LicenseStateCopyWith<LicenseState> get copyWith => _$LicenseStateCopyWithImpl<LicenseState>(this as LicenseState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LicenseState&&(identical(other.accessKind, accessKind) || other.accessKind == accessKind)&&(identical(other.isChecking, isChecking) || other.isChecking == isChecking)&&(identical(other.isPurchasing, isPurchasing) || other.isPurchasing == isPurchasing)&&(identical(other.isClaimingTrial, isClaimingTrial) || other.isClaimingTrial == isClaimingTrial)&&(identical(other.hasResolvedInitialDecision, hasResolvedInitialDecision) || other.hasResolvedInitialDecision == hasResolvedInitialDecision)&&(identical(other.trial, trial) || other.trial == trial)&&(identical(other.remainingTrialDays, remainingTrialDays) || other.remainingTrialDays == remainingTrialDays)&&(identical(other.paywallKind, paywallKind) || other.paywallKind == paywallKind)&&(identical(other.errorCode, errorCode) || other.errorCode == errorCode)&&(identical(other.lastApklisPaywallKind, lastApklisPaywallKind) || other.lastApklisPaywallKind == lastApklisPaywallKind)&&(identical(other.lastApklisErrorCode, lastApklisErrorCode) || other.lastApklisErrorCode == lastApklisErrorCode));
}


@override
int get hashCode => Object.hash(runtimeType,accessKind,isChecking,isPurchasing,isClaimingTrial,hasResolvedInitialDecision,trial,remainingTrialDays,paywallKind,errorCode,lastApklisPaywallKind,lastApklisErrorCode);

@override
String toString() {
  return 'LicenseState(accessKind: $accessKind, isChecking: $isChecking, isPurchasing: $isPurchasing, isClaimingTrial: $isClaimingTrial, hasResolvedInitialDecision: $hasResolvedInitialDecision, trial: $trial, remainingTrialDays: $remainingTrialDays, paywallKind: $paywallKind, errorCode: $errorCode, lastApklisPaywallKind: $lastApklisPaywallKind, lastApklisErrorCode: $lastApklisErrorCode)';
}


}

/// @nodoc
abstract mixin class $LicenseStateCopyWith<$Res>  {
  factory $LicenseStateCopyWith(LicenseState value, $Res Function(LicenseState) _then) = _$LicenseStateCopyWithImpl;
@useResult
$Res call({
 LicenseAccessKind accessKind, bool isChecking, bool isPurchasing, bool isClaimingTrial, bool hasResolvedInitialDecision, DeviceTrial? trial, int remainingTrialDays, LicensePaywallKind? paywallKind, String? errorCode, LicensePaywallKind? lastApklisPaywallKind, String? lastApklisErrorCode
});


$DeviceTrialCopyWith<$Res>? get trial;

}
/// @nodoc
class _$LicenseStateCopyWithImpl<$Res>
    implements $LicenseStateCopyWith<$Res> {
  _$LicenseStateCopyWithImpl(this._self, this._then);

  final LicenseState _self;
  final $Res Function(LicenseState) _then;

/// Create a copy of LicenseState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? accessKind = null,Object? isChecking = null,Object? isPurchasing = null,Object? isClaimingTrial = null,Object? hasResolvedInitialDecision = null,Object? trial = freezed,Object? remainingTrialDays = null,Object? paywallKind = freezed,Object? errorCode = freezed,Object? lastApklisPaywallKind = freezed,Object? lastApklisErrorCode = freezed,}) {
  return _then(LicenseState(
accessKind: null == accessKind ? _self.accessKind : accessKind // ignore: cast_nullable_to_non_nullable
as LicenseAccessKind,isChecking: null == isChecking ? _self.isChecking : isChecking // ignore: cast_nullable_to_non_nullable
as bool,isPurchasing: null == isPurchasing ? _self.isPurchasing : isPurchasing // ignore: cast_nullable_to_non_nullable
as bool,isClaimingTrial: null == isClaimingTrial ? _self.isClaimingTrial : isClaimingTrial // ignore: cast_nullable_to_non_nullable
as bool,hasResolvedInitialDecision: null == hasResolvedInitialDecision ? _self.hasResolvedInitialDecision : hasResolvedInitialDecision // ignore: cast_nullable_to_non_nullable
as bool,trial: freezed == trial ? _self.trial : trial // ignore: cast_nullable_to_non_nullable
as DeviceTrial?,remainingTrialDays: null == remainingTrialDays ? _self.remainingTrialDays : remainingTrialDays // ignore: cast_nullable_to_non_nullable
as int,paywallKind: freezed == paywallKind ? _self.paywallKind : paywallKind // ignore: cast_nullable_to_non_nullable
as LicensePaywallKind?,errorCode: freezed == errorCode ? _self.errorCode : errorCode // ignore: cast_nullable_to_non_nullable
as String?,lastApklisPaywallKind: freezed == lastApklisPaywallKind ? _self.lastApklisPaywallKind : lastApklisPaywallKind // ignore: cast_nullable_to_non_nullable
as LicensePaywallKind?,lastApklisErrorCode: freezed == lastApklisErrorCode ? _self.lastApklisErrorCode : lastApklisErrorCode // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of LicenseState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DeviceTrialCopyWith<$Res>? get trial {
    if (_self.trial == null) {
    return null;
  }

  return $DeviceTrialCopyWith<$Res>(_self.trial!, (value) {
    return _then(_self.copyWith(trial: value));
  });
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( LicenseAccessKind accessKind,  bool isChecking,  bool isPurchasing,  bool isClaimingTrial,  bool hasResolvedInitialDecision,  DeviceTrial? trial,  int remainingTrialDays,  LicensePaywallKind? paywallKind,  String? errorCode,  LicensePaywallKind? lastApklisPaywallKind,  String? lastApklisErrorCode)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LicenseState() when $default != null:
return $default(_that.accessKind,_that.isChecking,_that.isPurchasing,_that.isClaimingTrial,_that.hasResolvedInitialDecision,_that.trial,_that.remainingTrialDays,_that.paywallKind,_that.errorCode,_that.lastApklisPaywallKind,_that.lastApklisErrorCode);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( LicenseAccessKind accessKind,  bool isChecking,  bool isPurchasing,  bool isClaimingTrial,  bool hasResolvedInitialDecision,  DeviceTrial? trial,  int remainingTrialDays,  LicensePaywallKind? paywallKind,  String? errorCode,  LicensePaywallKind? lastApklisPaywallKind,  String? lastApklisErrorCode)  $default,) {final _that = this;
switch (_that) {
case _LicenseState():
return $default(_that.accessKind,_that.isChecking,_that.isPurchasing,_that.isClaimingTrial,_that.hasResolvedInitialDecision,_that.trial,_that.remainingTrialDays,_that.paywallKind,_that.errorCode,_that.lastApklisPaywallKind,_that.lastApklisErrorCode);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( LicenseAccessKind accessKind,  bool isChecking,  bool isPurchasing,  bool isClaimingTrial,  bool hasResolvedInitialDecision,  DeviceTrial? trial,  int remainingTrialDays,  LicensePaywallKind? paywallKind,  String? errorCode,  LicensePaywallKind? lastApklisPaywallKind,  String? lastApklisErrorCode)?  $default,) {final _that = this;
switch (_that) {
case _LicenseState() when $default != null:
return $default(_that.accessKind,_that.isChecking,_that.isPurchasing,_that.isClaimingTrial,_that.hasResolvedInitialDecision,_that.trial,_that.remainingTrialDays,_that.paywallKind,_that.errorCode,_that.lastApklisPaywallKind,_that.lastApklisErrorCode);case _:
  return null;

}
}

}

/// @nodoc


class _LicenseState extends LicenseState {
  const _LicenseState({this.accessKind = LicenseAccessKind.unknown, this.isChecking = false, this.isPurchasing = false, this.isClaimingTrial = false, this.hasResolvedInitialDecision = false, this.trial, this.remainingTrialDays = 0, this.paywallKind, this.errorCode, this.lastApklisPaywallKind, this.lastApklisErrorCode}): super._();
  

@override@JsonKey() final  LicenseAccessKind accessKind;
@override@JsonKey() final  bool isChecking;
@override@JsonKey() final  bool isPurchasing;
@override@JsonKey() final  bool isClaimingTrial;
@override@JsonKey() final  bool hasResolvedInitialDecision;
@override final  DeviceTrial? trial;
@override@JsonKey() final  int remainingTrialDays;
@override final  LicensePaywallKind? paywallKind;
/// [AppError] wire code for localized UI — never raw Apklis payloads.
@override final  String? errorCode;
@override final  LicensePaywallKind? lastApklisPaywallKind;
@override final  String? lastApklisErrorCode;

/// Create a copy of LicenseState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LicenseStateCopyWith<_LicenseState> get copyWith => __$LicenseStateCopyWithImpl<_LicenseState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LicenseState&&(identical(other.accessKind, accessKind) || other.accessKind == accessKind)&&(identical(other.isChecking, isChecking) || other.isChecking == isChecking)&&(identical(other.isPurchasing, isPurchasing) || other.isPurchasing == isPurchasing)&&(identical(other.isClaimingTrial, isClaimingTrial) || other.isClaimingTrial == isClaimingTrial)&&(identical(other.hasResolvedInitialDecision, hasResolvedInitialDecision) || other.hasResolvedInitialDecision == hasResolvedInitialDecision)&&(identical(other.trial, trial) || other.trial == trial)&&(identical(other.remainingTrialDays, remainingTrialDays) || other.remainingTrialDays == remainingTrialDays)&&(identical(other.paywallKind, paywallKind) || other.paywallKind == paywallKind)&&(identical(other.errorCode, errorCode) || other.errorCode == errorCode)&&(identical(other.lastApklisPaywallKind, lastApklisPaywallKind) || other.lastApklisPaywallKind == lastApklisPaywallKind)&&(identical(other.lastApklisErrorCode, lastApklisErrorCode) || other.lastApklisErrorCode == lastApklisErrorCode));
}


@override
int get hashCode => Object.hash(runtimeType,accessKind,isChecking,isPurchasing,isClaimingTrial,hasResolvedInitialDecision,trial,remainingTrialDays,paywallKind,errorCode,lastApklisPaywallKind,lastApklisErrorCode);

@override
String toString() {
  return 'LicenseState(accessKind: $accessKind, isChecking: $isChecking, isPurchasing: $isPurchasing, isClaimingTrial: $isClaimingTrial, hasResolvedInitialDecision: $hasResolvedInitialDecision, trial: $trial, remainingTrialDays: $remainingTrialDays, paywallKind: $paywallKind, errorCode: $errorCode, lastApklisPaywallKind: $lastApklisPaywallKind, lastApklisErrorCode: $lastApklisErrorCode)';
}


}

/// @nodoc
abstract mixin class _$LicenseStateCopyWith<$Res> implements $LicenseStateCopyWith<$Res> {
  factory _$LicenseStateCopyWith(_LicenseState value, $Res Function(_LicenseState) _then) = __$LicenseStateCopyWithImpl;
@override @useResult
$Res call({
 LicenseAccessKind accessKind, bool isChecking, bool isPurchasing, bool isClaimingTrial, bool hasResolvedInitialDecision, DeviceTrial? trial, int remainingTrialDays, LicensePaywallKind? paywallKind, String? errorCode, LicensePaywallKind? lastApklisPaywallKind, String? lastApklisErrorCode
});


@override $DeviceTrialCopyWith<$Res>? get trial;

}
/// @nodoc
class __$LicenseStateCopyWithImpl<$Res>
    implements _$LicenseStateCopyWith<$Res> {
  __$LicenseStateCopyWithImpl(this._self, this._then);

  final _LicenseState _self;
  final $Res Function(_LicenseState) _then;

/// Create a copy of LicenseState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? accessKind = null,Object? isChecking = null,Object? isPurchasing = null,Object? isClaimingTrial = null,Object? hasResolvedInitialDecision = null,Object? trial = freezed,Object? remainingTrialDays = null,Object? paywallKind = freezed,Object? errorCode = freezed,Object? lastApklisPaywallKind = freezed,Object? lastApklisErrorCode = freezed,}) {
  return _then(_LicenseState(
accessKind: null == accessKind ? _self.accessKind : accessKind // ignore: cast_nullable_to_non_nullable
as LicenseAccessKind,isChecking: null == isChecking ? _self.isChecking : isChecking // ignore: cast_nullable_to_non_nullable
as bool,isPurchasing: null == isPurchasing ? _self.isPurchasing : isPurchasing // ignore: cast_nullable_to_non_nullable
as bool,isClaimingTrial: null == isClaimingTrial ? _self.isClaimingTrial : isClaimingTrial // ignore: cast_nullable_to_non_nullable
as bool,hasResolvedInitialDecision: null == hasResolvedInitialDecision ? _self.hasResolvedInitialDecision : hasResolvedInitialDecision // ignore: cast_nullable_to_non_nullable
as bool,trial: freezed == trial ? _self.trial : trial // ignore: cast_nullable_to_non_nullable
as DeviceTrial?,remainingTrialDays: null == remainingTrialDays ? _self.remainingTrialDays : remainingTrialDays // ignore: cast_nullable_to_non_nullable
as int,paywallKind: freezed == paywallKind ? _self.paywallKind : paywallKind // ignore: cast_nullable_to_non_nullable
as LicensePaywallKind?,errorCode: freezed == errorCode ? _self.errorCode : errorCode // ignore: cast_nullable_to_non_nullable
as String?,lastApklisPaywallKind: freezed == lastApklisPaywallKind ? _self.lastApklisPaywallKind : lastApklisPaywallKind // ignore: cast_nullable_to_non_nullable
as LicensePaywallKind?,lastApklisErrorCode: freezed == lastApklisErrorCode ? _self.lastApklisErrorCode : lastApklisErrorCode // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of LicenseState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DeviceTrialCopyWith<$Res>? get trial {
    if (_self.trial == null) {
    return null;
  }

  return $DeviceTrialCopyWith<$Res>(_self.trial!, (value) {
    return _then(_self.copyWith(trial: value));
  });
}
}

// dart format on
