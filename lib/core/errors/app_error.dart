/// Identifies errors that can occur across the app (wire codes for l10n).
enum AppError {
  unknown('unknown'),

  /* AUTH / GOOGLE (google_sign_in 7.x + Supabase) */

  /// User closed the Google account picker / consent UI.
  authPopupClose('popup-closed-by-user'),

  /// Sign-in interrupted for a reason other than intentional cancel.
  googleSignInInterrupted('google-sign-in-interrupted'),

  /// App OAuth / client configuration is wrong (clientId, SHA, package, etc.).
  googleSignInClientConfigurationError(
    'google-sign-in-client-configuration-error',
  ),

  /// Underlying Google auth SDK unavailable or misconfigured on the device.
  googleSignInProviderConfigurationError(
    'google-sign-in-provider-configuration-error',
  ),

  /// UI was required (account picker, etc.) but could not be shown.
  googleSignInUiUnavailable('google-sign-in-ui-unavailable'),

  /// Credential does not correspond to the expected user.
  userMismatch('user-mismatch'),

  /// Too many auth requests (Supabase).
  overRequestRateLimit('over_request_rate_limit'),

  /// Refresh token rejected or local session missing for a write.
  sessionExpired('session_expired'),

  /// Network / connectivity problem.
  networkFailed('network-request-failed'),

  /// User already reported this place (unique constraint).
  alreadyReported('already_reported'),

  /// Place title blocked by content moderation.
  contentBlockedTitle('content_blocked_title'),

  /// Place description blocked by content moderation.
  contentBlockedDescription('content_blocked_description'),

  /// Both title and description blocked by content moderation.
  contentBlockedBoth('content_blocked_both'),

  /// User permanently banned after repeated content_blocked rejects.
  userBanned('user_banned'),

  /// Owned places were soft-hidden but auth user delete failed.
  deleteAccountPlacesHidden('delete_account_places_hidden'),

  /* APKLIS LICENSE */

  /// License not paid (HTTP 402).
  licenseUnpaid('license_unpaid'),

  /// Apklis session missing or invalid (HTTP 403).
  licenseNeedsApklisAuth('license_needs_apklis_auth'),

  /// License group not published yet (HTTP 404).
  licenseUnpublished('license_unpublished'),

  /// Purchase / Transfermóvil confirmation timed out (HTTP 400).
  licensePurchaseTimeout('license_purchase_timeout'),

  /// Native Apklis plugin failed (channel error, missing app, etc.).
  licensePluginError('license_plugin_error');

  const AppError(this.code);

  final String code;

  static AppError fromCode(String code) {
    return AppError.values.firstWhere(
      (error) => error.code == code,
      orElse: () => AppError.unknown,
    );
  }
}
