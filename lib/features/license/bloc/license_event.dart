part of 'license_bloc.dart';

@freezed
abstract class LicenseEvent with _$LicenseEvent {
  const factory LicenseEvent.started() = _LicenseEventStarted;

  const factory LicenseEvent.onboardingCompleted() =
      _LicenseEventOnboardingCompleted;

  const factory LicenseEvent.retryPressed({
    @Default(true) bool enterGatePending,
    Completer<void>? completion,
  }) = _LicenseEventRetryPressed;

  const factory LicenseEvent.startTrialPressed() =
      _LicenseEventStartTrialPressed;

  const factory LicenseEvent.purchasePressed() = _LicenseEventPurchasePressed;

  const factory LicenseEvent.openApklisPressed() =
      _LicenseEventOpenApklisPressed;

  const factory LicenseEvent.appResumed() = _LicenseEventAppResumed;

  const factory LicenseEvent.trialDayElapsed() = _LicenseEventTrialDayElapsed;

  const factory LicenseEvent.trialExpired() = _LicenseEventTrialExpired;
}
