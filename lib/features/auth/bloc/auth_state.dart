part of 'auth_bloc.dart';

@freezed
abstract class AuthState with _$AuthState {
  const AuthState._();

  const factory AuthState({
    User? user,
    @Default(UnionState<bool>.initial()) UnionState<bool> action,
    @Default(false) bool isSignUpMode,
  }) = _AuthState;

  bool get isAuthenticated => user != null;

  bool get isActionLoading => action.isLoading;
}
