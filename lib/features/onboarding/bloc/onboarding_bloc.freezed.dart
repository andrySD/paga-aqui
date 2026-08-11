// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'onboarding_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$OnboardingEvent {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OnboardingEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'OnboardingEvent()';
}


}

/// @nodoc
class $OnboardingEventCopyWith<$Res>  {
$OnboardingEventCopyWith(OnboardingEvent _, $Res Function(OnboardingEvent) __);
}


/// Adds pattern-matching-related methods to [OnboardingEvent].
extension OnboardingEventPatterns on OnboardingEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( _OnboardingEventStarted value)?  started,TResult Function( _OnboardingEventPageChanged value)?  pageChanged,TResult Function( _OnboardingEventNextPressed value)?  nextPressed,TResult Function( _OnboardingEventBackPressed value)?  backPressed,TResult Function( _OnboardingEventSkipPressed value)?  skipPressed,TResult Function( _OnboardingEventGetStartedPressed value)?  getStartedPressed,required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OnboardingEventStarted() when started != null:
return started(_that);case _OnboardingEventPageChanged() when pageChanged != null:
return pageChanged(_that);case _OnboardingEventNextPressed() when nextPressed != null:
return nextPressed(_that);case _OnboardingEventBackPressed() when backPressed != null:
return backPressed(_that);case _OnboardingEventSkipPressed() when skipPressed != null:
return skipPressed(_that);case _OnboardingEventGetStartedPressed() when getStartedPressed != null:
return getStartedPressed(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( _OnboardingEventStarted value)  started,required TResult Function( _OnboardingEventPageChanged value)  pageChanged,required TResult Function( _OnboardingEventNextPressed value)  nextPressed,required TResult Function( _OnboardingEventBackPressed value)  backPressed,required TResult Function( _OnboardingEventSkipPressed value)  skipPressed,required TResult Function( _OnboardingEventGetStartedPressed value)  getStartedPressed,}){
final _that = this;
switch (_that) {
case _OnboardingEventStarted():
return started(_that);case _OnboardingEventPageChanged():
return pageChanged(_that);case _OnboardingEventNextPressed():
return nextPressed(_that);case _OnboardingEventBackPressed():
return backPressed(_that);case _OnboardingEventSkipPressed():
return skipPressed(_that);case _OnboardingEventGetStartedPressed():
return getStartedPressed(_that);case _:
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( _OnboardingEventStarted value)?  started,TResult? Function( _OnboardingEventPageChanged value)?  pageChanged,TResult? Function( _OnboardingEventNextPressed value)?  nextPressed,TResult? Function( _OnboardingEventBackPressed value)?  backPressed,TResult? Function( _OnboardingEventSkipPressed value)?  skipPressed,TResult? Function( _OnboardingEventGetStartedPressed value)?  getStartedPressed,}){
final _that = this;
switch (_that) {
case _OnboardingEventStarted() when started != null:
return started(_that);case _OnboardingEventPageChanged() when pageChanged != null:
return pageChanged(_that);case _OnboardingEventNextPressed() when nextPressed != null:
return nextPressed(_that);case _OnboardingEventBackPressed() when backPressed != null:
return backPressed(_that);case _OnboardingEventSkipPressed() when skipPressed != null:
return skipPressed(_that);case _OnboardingEventGetStartedPressed() when getStartedPressed != null:
return getStartedPressed(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  started,TResult Function( int index)?  pageChanged,TResult Function()?  nextPressed,TResult Function()?  backPressed,TResult Function()?  skipPressed,TResult Function()?  getStartedPressed,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OnboardingEventStarted() when started != null:
return started();case _OnboardingEventPageChanged() when pageChanged != null:
return pageChanged(_that.index);case _OnboardingEventNextPressed() when nextPressed != null:
return nextPressed();case _OnboardingEventBackPressed() when backPressed != null:
return backPressed();case _OnboardingEventSkipPressed() when skipPressed != null:
return skipPressed();case _OnboardingEventGetStartedPressed() when getStartedPressed != null:
return getStartedPressed();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  started,required TResult Function( int index)  pageChanged,required TResult Function()  nextPressed,required TResult Function()  backPressed,required TResult Function()  skipPressed,required TResult Function()  getStartedPressed,}) {final _that = this;
switch (_that) {
case _OnboardingEventStarted():
return started();case _OnboardingEventPageChanged():
return pageChanged(_that.index);case _OnboardingEventNextPressed():
return nextPressed();case _OnboardingEventBackPressed():
return backPressed();case _OnboardingEventSkipPressed():
return skipPressed();case _OnboardingEventGetStartedPressed():
return getStartedPressed();case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  started,TResult? Function( int index)?  pageChanged,TResult? Function()?  nextPressed,TResult? Function()?  backPressed,TResult? Function()?  skipPressed,TResult? Function()?  getStartedPressed,}) {final _that = this;
switch (_that) {
case _OnboardingEventStarted() when started != null:
return started();case _OnboardingEventPageChanged() when pageChanged != null:
return pageChanged(_that.index);case _OnboardingEventNextPressed() when nextPressed != null:
return nextPressed();case _OnboardingEventBackPressed() when backPressed != null:
return backPressed();case _OnboardingEventSkipPressed() when skipPressed != null:
return skipPressed();case _OnboardingEventGetStartedPressed() when getStartedPressed != null:
return getStartedPressed();case _:
  return null;

}
}

}

/// @nodoc


class _OnboardingEventStarted implements OnboardingEvent {
  const _OnboardingEventStarted();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _OnboardingEventStarted);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'OnboardingEvent.started()';
}


}




/// @nodoc


class _OnboardingEventPageChanged implements OnboardingEvent {
  const _OnboardingEventPageChanged({required this.index});
  

 final  int index;

/// Create a copy of OnboardingEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OnboardingEventPageChangedCopyWith<_OnboardingEventPageChanged> get copyWith => __$OnboardingEventPageChangedCopyWithImpl<_OnboardingEventPageChanged>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _OnboardingEventPageChanged&&(identical(other.index, index) || other.index == index));
}


@override
int get hashCode => Object.hash(runtimeType,index);

@override
String toString() {
  return 'OnboardingEvent.pageChanged(index: $index)';
}


}

/// @nodoc
abstract mixin class _$OnboardingEventPageChangedCopyWith<$Res> implements $OnboardingEventCopyWith<$Res> {
  factory _$OnboardingEventPageChangedCopyWith(_OnboardingEventPageChanged value, $Res Function(_OnboardingEventPageChanged) _then) = __$OnboardingEventPageChangedCopyWithImpl;
@useResult
$Res call({
 int index
});




}
/// @nodoc
class __$OnboardingEventPageChangedCopyWithImpl<$Res>
    implements _$OnboardingEventPageChangedCopyWith<$Res> {
  __$OnboardingEventPageChangedCopyWithImpl(this._self, this._then);

  final _OnboardingEventPageChanged _self;
  final $Res Function(_OnboardingEventPageChanged) _then;

/// Create a copy of OnboardingEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? index = null,}) {
  return _then(_OnboardingEventPageChanged(
index: null == index ? _self.index : index // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class _OnboardingEventNextPressed implements OnboardingEvent {
  const _OnboardingEventNextPressed();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _OnboardingEventNextPressed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'OnboardingEvent.nextPressed()';
}


}




/// @nodoc


class _OnboardingEventBackPressed implements OnboardingEvent {
  const _OnboardingEventBackPressed();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _OnboardingEventBackPressed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'OnboardingEvent.backPressed()';
}


}




/// @nodoc


class _OnboardingEventSkipPressed implements OnboardingEvent {
  const _OnboardingEventSkipPressed();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _OnboardingEventSkipPressed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'OnboardingEvent.skipPressed()';
}


}




/// @nodoc


class _OnboardingEventGetStartedPressed implements OnboardingEvent {
  const _OnboardingEventGetStartedPressed();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _OnboardingEventGetStartedPressed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'OnboardingEvent.getStartedPressed()';
}


}




/// @nodoc
mixin _$OnboardingState {

 int get pageIndex; bool get completed;
/// Create a copy of OnboardingState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OnboardingStateCopyWith<OnboardingState> get copyWith => _$OnboardingStateCopyWithImpl<OnboardingState>(this as OnboardingState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OnboardingState&&(identical(other.pageIndex, pageIndex) || other.pageIndex == pageIndex)&&(identical(other.completed, completed) || other.completed == completed));
}


@override
int get hashCode => Object.hash(runtimeType,pageIndex,completed);

@override
String toString() {
  return 'OnboardingState(pageIndex: $pageIndex, completed: $completed)';
}


}

/// @nodoc
abstract mixin class $OnboardingStateCopyWith<$Res>  {
  factory $OnboardingStateCopyWith(OnboardingState value, $Res Function(OnboardingState) _then) = _$OnboardingStateCopyWithImpl;
@useResult
$Res call({
 int pageIndex, bool completed
});




}
/// @nodoc
class _$OnboardingStateCopyWithImpl<$Res>
    implements $OnboardingStateCopyWith<$Res> {
  _$OnboardingStateCopyWithImpl(this._self, this._then);

  final OnboardingState _self;
  final $Res Function(OnboardingState) _then;

/// Create a copy of OnboardingState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? pageIndex = null,Object? completed = null,}) {
  return _then(OnboardingState(
pageIndex: null == pageIndex ? _self.pageIndex : pageIndex // ignore: cast_nullable_to_non_nullable
as int,completed: null == completed ? _self.completed : completed // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [OnboardingState].
extension OnboardingStatePatterns on OnboardingState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OnboardingState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OnboardingState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OnboardingState value)  $default,){
final _that = this;
switch (_that) {
case _OnboardingState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OnboardingState value)?  $default,){
final _that = this;
switch (_that) {
case _OnboardingState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int pageIndex,  bool completed)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OnboardingState() when $default != null:
return $default(_that.pageIndex,_that.completed);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int pageIndex,  bool completed)  $default,) {final _that = this;
switch (_that) {
case _OnboardingState():
return $default(_that.pageIndex,_that.completed);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int pageIndex,  bool completed)?  $default,) {final _that = this;
switch (_that) {
case _OnboardingState() when $default != null:
return $default(_that.pageIndex,_that.completed);case _:
  return null;

}
}

}

/// @nodoc


class _OnboardingState extends OnboardingState {
  const _OnboardingState({this.pageIndex = 0, this.completed = false}): super._();
  

@override@JsonKey() final  int pageIndex;
@override@JsonKey() final  bool completed;

/// Create a copy of OnboardingState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OnboardingStateCopyWith<_OnboardingState> get copyWith => __$OnboardingStateCopyWithImpl<_OnboardingState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _OnboardingState&&(identical(other.pageIndex, pageIndex) || other.pageIndex == pageIndex)&&(identical(other.completed, completed) || other.completed == completed));
}


@override
int get hashCode => Object.hash(runtimeType,pageIndex,completed);

@override
String toString() {
  return 'OnboardingState(pageIndex: $pageIndex, completed: $completed)';
}


}

/// @nodoc
abstract mixin class _$OnboardingStateCopyWith<$Res> implements $OnboardingStateCopyWith<$Res> {
  factory _$OnboardingStateCopyWith(_OnboardingState value, $Res Function(_OnboardingState) _then) = __$OnboardingStateCopyWithImpl;
@override @useResult
$Res call({
 int pageIndex, bool completed
});




}
/// @nodoc
class __$OnboardingStateCopyWithImpl<$Res>
    implements _$OnboardingStateCopyWith<$Res> {
  __$OnboardingStateCopyWithImpl(this._self, this._then);

  final _OnboardingState _self;
  final $Res Function(_OnboardingState) _then;

/// Create a copy of OnboardingState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? pageIndex = null,Object? completed = null,}) {
  return _then(_OnboardingState(
pageIndex: null == pageIndex ? _self.pageIndex : pageIndex // ignore: cast_nullable_to_non_nullable
as int,completed: null == completed ? _self.completed : completed // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
