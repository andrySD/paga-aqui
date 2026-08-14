part of 'license_bloc.dart';

enum LicensePaywallKind {
  unpaid,
  needsApklisAuth,
  unpublished,
  pluginError,
  purchaseTimeout,
}

@freezed
abstract class LicenseState with _$LicenseState {
  const factory LicenseState({
    @Default(false) bool isUnlocked,
    @Default(false) bool isChecking,
    @Default(false) bool isPurchasing,
    LicensePaywallKind? paywallKind,
    String? remoteError,
  }) = _LicenseState;

  const LicenseState._();

  bool get isBusy => isChecking || isPurchasing;

  bool get showPaywall => !isUnlocked && paywallKind != null && !isBusy;
}
