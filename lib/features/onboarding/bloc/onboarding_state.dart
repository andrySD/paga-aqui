part of 'onboarding_bloc.dart';

@freezed
abstract class OnboardingState with _$OnboardingState {
  const factory OnboardingState({
    @Default(0) int pageIndex,
    @Default(false) bool completed,
  }) = _OnboardingState;

  const OnboardingState._();

  bool get isLastPage => pageIndex >= OnboardingBloc.pageCount - 1;
}
