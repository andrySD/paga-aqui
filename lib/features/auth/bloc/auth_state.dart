part of 'auth_bloc.dart';

@freezed
abstract class AuthState with _$AuthState {
  const AuthState._();

  const factory AuthState({
    /// Soft user: last known identity for local UI (map gate, favorites, profile).
    /// Cleared only on explicit sign-out, not on network refresh failures.
    User? user,

    /// False when token refresh failed (network) or session was rejected remotely
    /// while we still keep [user] for offline browsing.
    @Default(true) bool isSessionFresh,

    @Default(UnionState<bool>.initial()) UnionState<bool> action,
    @Default(false) bool isSignUpMode,
  }) = _AuthState;

  bool get isAuthenticated => user != null;

  bool get isActionLoading => action.isLoading;
}
