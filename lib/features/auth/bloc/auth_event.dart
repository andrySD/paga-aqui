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

  const factory AuthEvent.googleSignInPressed() = _AuthEventGoogleSignInPressed;

  const factory AuthEvent.signOutPressed() = _AuthEventSignOutPressed;

  /// Moderation ban: drop owned places from local cache, sync map, then sign out.
  const factory AuthEvent.banned() = _AuthEventBanned;

  const factory AuthEvent.deleteAccountPressed({required bool hidePlaces}) =
      _AuthEventDeleteAccountPressed;

  const factory AuthEvent.actionHandled() = _AuthEventActionHandled;
}
