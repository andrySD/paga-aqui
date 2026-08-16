part of 'license_bloc.dart';

@freezed
abstract class LicenseEvent with _$LicenseEvent {
  const factory LicenseEvent.started() = _LicenseEventStarted;

  const factory LicenseEvent.onboardingCompleted() =
      _LicenseEventOnboardingCompleted;

  const factory LicenseEvent.retryPressed() = _LicenseEventRetryPressed;

  const factory LicenseEvent.purchasePressed() = _LicenseEventPurchasePressed;

  const factory LicenseEvent.openApklisPressed() = _LicenseEventOpenApklisPressed;

  const factory LicenseEvent.appResumed() = _LicenseEventAppResumed;
}
