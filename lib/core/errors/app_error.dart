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

  /// Wrong email/password (Supabase).
  invalidCredentials('invalid_credentials'),

  /// Email already registered (Supabase signup).
  emailExists('email_exists'),

  /// User already registered (Supabase).
  userAlreadyExists('user_already_exists'),

  /// Password too weak (Supabase).
  weakPassword('weak_password'),

  /// Too many auth requests (Supabase).
  overRequestRateLimit('over_request_rate_limit'),

  /// Refresh token rejected or local session missing for a write.
  sessionExpired('session_expired'),

  /// Network / connectivity problem.
  networkFailed('network-request-failed');

  const AppError(this.code);

  final String code;

  static AppError fromCode(String code) {
    return AppError.values.firstWhere(
      (error) => error.code == code,
      orElse: () => AppError.unknown,
    );
  }
}
