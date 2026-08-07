part of 'auth_bloc.dart';

@freezed
class AuthEvent with _$AuthEvent {
  const factory AuthEvent.started() = _AuthEventStarted;

  const factory AuthEvent.authStateChanged({
    required AuthChangeEvent event,
    Session? session,
    SignOutReason? signOutReason,
  }) = _AuthEventAuthStateChanged;

  /// GoTrue emits stream errors for retryable refresh failures (e.g. network).
  /// Keep soft session; do not clear [AuthState.user].
  const factory AuthEvent.authSyncFailed() = _AuthEventAuthSyncFailed;

  const factory AuthEvent.googleSignInPressed() =
      _AuthEventGoogleSignInPressed;

  const factory AuthEvent.emailSignInPressed({
    required String email,
    required String password,
  }) = _AuthEventEmailSignInPressed;

  const factory AuthEvent.emailSignUpPressed({
    required String email,
    required String password,
  }) = _AuthEventEmailSignUpPressed;

  const factory AuthEvent.signOutPressed() = _AuthEventSignOutPressed;

  const factory AuthEvent.signUpModeToggled() = _AuthEventSignUpModeToggled;

  const factory AuthEvent.actionHandled() = _AuthEventActionHandled;
}
