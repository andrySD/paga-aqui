import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:paga_aqui/data/repositories/onboarding/onboarding_repository.dart';
import 'package:paga_aqui/features/onboarding/bloc/onboarding_bloc.dart';
import 'package:paga_aqui/features/onboarding/onboarding_animation_preloader.dart';

class _FakeOnboardingRepository implements OnboardingRepository {
  _FakeOnboardingRepository({
    this.isCompleted = false,
    this.markError,
    this.markDelay,
  });

  @override
  bool isCompleted;

  Object? markError;
  Completer<void>? markDelay;
  int markCalls = 0;

  @override
  Future<void> markCompleted() async {
    markCalls++;
    if (markDelay != null) {
      await markDelay!.future;
    }
    if (markError != null) {
      throw markError!;
    }
    isCompleted = true;
  }
}

class _FakeAnimationPreloader implements OnboardingAnimationPreloader {
  _FakeAnimationPreloader({this.preloadDelay, this.preloadError});

  Completer<void>? preloadDelay;
  Object? preloadError;
  int preloadCalls = 0;

  @override
  Future<void> preload() async {
    preloadCalls++;
    if (preloadDelay != null) {
      await preloadDelay!.future;
    }
    if (preloadError != null) {
      throw preloadError!;
    }
  }
}

void main() {
  test('starts on page 0 incomplete', () {
    final bloc = OnboardingBloc(_FakeOnboardingRepository());
    expect(bloc.state.pageIndex, 0);
    expect(bloc.state.completed, isFalse);
    expect(bloc.state.isLastPage, isFalse);
    bloc.close();
  });

  test('cold start after incomplete session begins on page 0', () async {
    final bloc = OnboardingBloc(_FakeOnboardingRepository());
    bloc.add(const OnboardingEvent.started());
    await Future<void>.delayed(Duration.zero);
    expect(bloc.state.pageIndex, 0);
    expect(bloc.state.completed, isFalse);
    await bloc.close();
  });

  test('started hydrates already-completed without writing again', () async {
    final repo = _FakeOnboardingRepository(isCompleted: true);
    final bloc = OnboardingBloc(repo);

    bloc.add(const OnboardingEvent.started());
    await bloc.stream.firstWhere((s) => s.completed);

    expect(repo.markCalls, 0);
    expect(bloc.state.pageIndex, 0);
    await bloc.close();
  });

  test('next advances until last page and does not overflow', () async {
    final bloc = OnboardingBloc(_FakeOnboardingRepository());

    bloc.add(const OnboardingEvent.nextPressed());
    await bloc.stream.firstWhere((s) => s.pageIndex == 1);

    bloc.add(const OnboardingEvent.nextPressed());
    await bloc.stream.firstWhere((s) => s.pageIndex == 2);

    bloc.add(const OnboardingEvent.nextPressed());
    await bloc.stream.firstWhere((s) => s.pageIndex == 3);
    expect(bloc.state.isLastPage, isTrue);

    bloc.add(const OnboardingEvent.nextPressed());
    await Future<void>.delayed(Duration.zero);
    expect(bloc.state.pageIndex, 3);
    expect(bloc.state.completed, isFalse);
    await bloc.close();
  });

  test('back from page 0 is a no-op', () async {
    final bloc = OnboardingBloc(_FakeOnboardingRepository());
    bloc.add(const OnboardingEvent.backPressed());
    await Future<void>.delayed(Duration.zero);
    expect(bloc.state.pageIndex, 0);
    await bloc.close();
  });

  test('back from a later page returns to the previous page', () async {
    final bloc = OnboardingBloc(_FakeOnboardingRepository());
    bloc.add(const OnboardingEvent.pageChanged(index: 2));
    await bloc.stream.firstWhere((s) => s.pageIndex == 2);

    bloc.add(const OnboardingEvent.backPressed());
    await bloc.stream.firstWhere((s) => s.pageIndex == 1);
    await bloc.close();
  });

  test('pageChanged ignores out-of-range indexes', () async {
    final bloc = OnboardingBloc(_FakeOnboardingRepository());
    bloc.add(const OnboardingEvent.pageChanged(index: -1));
    bloc.add(const OnboardingEvent.pageChanged(index: 99));
    await Future<void>.delayed(Duration.zero);
    expect(bloc.state.pageIndex, 0);
    await bloc.close();
  });

  test('skip persists and emits completed from any page', () async {
    final repo = _FakeOnboardingRepository();
    final bloc = OnboardingBloc(repo);
    bloc.add(const OnboardingEvent.pageChanged(index: 1));
    await bloc.stream.firstWhere((s) => s.pageIndex == 1);

    bloc.add(const OnboardingEvent.skipPressed());
    await bloc.stream.firstWhere((s) => s.completed);

    expect(repo.markCalls, 1);
    expect(repo.isCompleted, isTrue);
    expect(bloc.state.pageIndex, 1);
    await bloc.close();
  });

  test('getStarted persists and emits completed', () async {
    final repo = _FakeOnboardingRepository();
    final bloc = OnboardingBloc(repo);
    bloc.add(const OnboardingEvent.pageChanged(index: 3));
    await bloc.stream.firstWhere((s) => s.isLastPage);

    bloc.add(const OnboardingEvent.getStartedPressed());
    await bloc.stream.firstWhere((s) => s.completed);

    expect(repo.markCalls, 1);
    expect(repo.isCompleted, isTrue);
    await bloc.close();
  });

  test('write failure does not emit completed', () async {
    final repo = _FakeOnboardingRepository(markError: Exception('disk'));
    final bloc = OnboardingBloc(repo);

    bloc.add(const OnboardingEvent.skipPressed());
    await Future<void>.delayed(Duration.zero);

    expect(repo.markCalls, 1);
    expect(bloc.state.completed, isFalse);
    expect(repo.isCompleted, isFalse);
    await bloc.close();
  });

  test('in-flight skip ignores a second skip', () async {
    final delay = Completer<void>();
    final repo = _FakeOnboardingRepository(markDelay: delay);
    final bloc = OnboardingBloc(repo);

    bloc.add(const OnboardingEvent.skipPressed());
    await Future<void>.delayed(Duration.zero);
    bloc.add(const OnboardingEvent.skipPressed());
    await Future<void>.delayed(Duration.zero);

    expect(repo.markCalls, 1);
    expect(bloc.state.completed, isFalse);

    delay.complete();
    await bloc.stream.firstWhere((s) => s.completed);
    expect(repo.markCalls, 1);
    await bloc.close();
  });

  test('started preloads animations when onboarding is incomplete', () async {
    final preloader = _FakeAnimationPreloader();
    final bloc = OnboardingBloc(
      _FakeOnboardingRepository(),
      animationPreloader: preloader,
    );

    bloc.add(const OnboardingEvent.started());
    await Future<void>.delayed(Duration.zero);

    expect(preloader.preloadCalls, 1);
    expect(bloc.state.completed, isFalse);
    await bloc.close();
  });

  test('already completed does not preload animations', () async {
    final preloader = _FakeAnimationPreloader();
    final bloc = OnboardingBloc(
      _FakeOnboardingRepository(isCompleted: true),
      animationPreloader: preloader,
    );

    bloc.add(const OnboardingEvent.started());
    await bloc.stream.firstWhere((s) => s.completed);

    expect(preloader.preloadCalls, 0);
    await bloc.close();
  });

  test('in-flight preload does not block skip', () async {
    final delay = Completer<void>();
    final preloader = _FakeAnimationPreloader(preloadDelay: delay);
    final repo = _FakeOnboardingRepository();
    final bloc = OnboardingBloc(repo, animationPreloader: preloader);

    bloc.add(const OnboardingEvent.started());
    await Future<void>.delayed(Duration.zero);
    expect(preloader.preloadCalls, 1);

    bloc.add(const OnboardingEvent.skipPressed());
    await bloc.stream.firstWhere((s) => s.completed);
    expect(repo.markCalls, 1);

    delay.complete();
    await bloc.close();
  });

  test('preload failure does not block skip', () async {
    final preloader = _FakeAnimationPreloader(
      preloadError: Exception('decode'),
    );
    final repo = _FakeOnboardingRepository();
    final bloc = OnboardingBloc(repo, animationPreloader: preloader);

    bloc.add(const OnboardingEvent.started());
    await Future<void>.delayed(Duration.zero);

    bloc.add(const OnboardingEvent.skipPressed());
    await bloc.stream.firstWhere((s) => s.completed);
    expect(repo.markCalls, 1);
    await bloc.close();
  });

  test('skip after already completed does not write again', () async {
    final repo = _FakeOnboardingRepository(isCompleted: true);
    final bloc = OnboardingBloc(repo);
    bloc.add(const OnboardingEvent.started());
    await bloc.stream.firstWhere((s) => s.completed);

    bloc.add(const OnboardingEvent.skipPressed());
    await Future<void>.delayed(Duration.zero);

    expect(repo.markCalls, 0);
    await bloc.close();
  });
}
