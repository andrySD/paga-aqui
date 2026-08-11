part of 'onboarding_bloc.dart';

@freezed
class OnboardingEvent with _$OnboardingEvent {
  const factory OnboardingEvent.started() = _OnboardingEventStarted;

  const factory OnboardingEvent.pageChanged({required int index}) =
      _OnboardingEventPageChanged;

  const factory OnboardingEvent.nextPressed() = _OnboardingEventNextPressed;

  const factory OnboardingEvent.backPressed() = _OnboardingEventBackPressed;

  const factory OnboardingEvent.skipPressed() = _OnboardingEventSkipPressed;

  const factory OnboardingEvent.getStartedPressed() =
      _OnboardingEventGetStartedPressed;
}
