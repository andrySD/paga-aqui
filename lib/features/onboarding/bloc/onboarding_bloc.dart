import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:paga_aqui/data/repositories/onboarding/onboarding_repository.dart';
import 'package:paga_aqui/features/onboarding/onboarding_animation_preloader.dart';

part 'onboarding_bloc.freezed.dart';
part 'onboarding_event.dart';
part 'onboarding_state.dart';

/// First-run carousel: page index and completion persistence.
class OnboardingBloc extends Bloc<OnboardingEvent, OnboardingState> {
  OnboardingBloc(
    this._repository, {
    OnboardingAnimationPreloader? animationPreloader,
  }) : _animationPreloader = animationPreloader,
       super(const OnboardingState()) {
    on<_OnboardingEventStarted>(_onStarted);
    on<_OnboardingEventPageChanged>(_onPageChanged);
    on<_OnboardingEventNextPressed>(_onNextPressed);
    on<_OnboardingEventBackPressed>(_onBackPressed);
    on<_OnboardingEventSkipPressed>(_onSkipPressed);
    on<_OnboardingEventGetStartedPressed>(_onGetStartedPressed);
  }

  static const int pageCount = 4;

  final OnboardingRepository _repository;
  final OnboardingAnimationPreloader? _animationPreloader;
  bool _completing = false;

  void _onStarted(
    _OnboardingEventStarted event,
    Emitter<OnboardingState> emit,
  ) {
    if (_repository.isCompleted) {
      emit(state.copyWith(completed: true));
      return;
    }
    unawaited(_preloadAnimations());
  }

  Future<void> _preloadAnimations() async {
    try {
      await _animationPreloader?.preload();
    } catch (_) {
      // Pages still load on demand if preload fails.
    }
  }

  void _onPageChanged(
    _OnboardingEventPageChanged event,
    Emitter<OnboardingState> emit,
  ) {
    if (event.index < 0 || event.index >= pageCount) return;
    if (event.index == state.pageIndex) return;
    emit(state.copyWith(pageIndex: event.index));
  }

  void _onNextPressed(
    _OnboardingEventNextPressed event,
    Emitter<OnboardingState> emit,
  ) {
    if (state.pageIndex >= pageCount - 1) return;
    emit(state.copyWith(pageIndex: state.pageIndex + 1));
  }

  void _onBackPressed(
    _OnboardingEventBackPressed event,
    Emitter<OnboardingState> emit,
  ) {
    if (state.pageIndex <= 0) return;
    emit(state.copyWith(pageIndex: state.pageIndex - 1));
  }

  Future<void> _onSkipPressed(
    _OnboardingEventSkipPressed event,
    Emitter<OnboardingState> emit,
  ) => _complete(emit);

  Future<void> _onGetStartedPressed(
    _OnboardingEventGetStartedPressed event,
    Emitter<OnboardingState> emit,
  ) => _complete(emit);

  Future<void> _complete(Emitter<OnboardingState> emit) async {
    if (state.completed || _completing) return;
    _completing = true;
    try {
      await _repository.markCompleted();
      emit(state.copyWith(completed: true));
    } catch (_) {
      // Stay on onboarding so the user can retry; do not navigate.
    } finally {
      _completing = false;
    }
  }
}
