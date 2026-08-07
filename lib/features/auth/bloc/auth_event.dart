part of 'auth_bloc.dart';

@freezed
class AuthEvent with _$AuthEvent {
  const factory AuthEvent.started() = _AuthEventStarted;

  const factory AuthEvent.sessionChanged(Session? session) =
      _AuthEventSessionChanged;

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
