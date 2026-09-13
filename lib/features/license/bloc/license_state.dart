part of 'license_bloc.dart';

enum LicenseAccessKind {
  unknown,
  trialAvailable,
  trialActive,
  paid,
  locked,
  bypassed,
}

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
    @Default(LicenseAccessKind.unknown) LicenseAccessKind accessKind,
    @Default(false) bool isChecking,
    @Default(false) bool isPurchasing,
    @Default(false) bool isClaimingTrial,
    @Default(false) bool hasResolvedInitialDecision,
    DeviceTrial? trial,
    @Default(0) int remainingTrialDays,
    LicensePaywallKind? paywallKind,

    /// [AppError] wire code for localized UI — never raw Apklis payloads.
    String? errorCode,
    LicensePaywallKind? lastApklisPaywallKind,
    String? lastApklisErrorCode,
  }) = _LicenseState;

  const LicenseState._();

  bool get isUnlocked =>
      accessKind == LicenseAccessKind.trialActive ||
      accessKind == LicenseAccessKind.paid ||
      accessKind == LicenseAccessKind.bypassed;

  bool get isTrialActive => accessKind == LicenseAccessKind.trialActive;

  bool get isPaid => accessKind == LicenseAccessKind.paid;

  bool get isBusy => isChecking || isPurchasing || isClaimingTrial;

  bool get showPaywall =>
      accessKind == LicenseAccessKind.locked && paywallKind != null && !isBusy;
}
