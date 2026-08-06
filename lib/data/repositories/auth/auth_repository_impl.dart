import 'dart:developer' as developer;

import 'package:paga_aqui/core/union_state/union_state.dart';
import 'package:paga_aqui/data/providers/auth/auth_provider.dart';
import 'package:paga_aqui/data/repositories/auth/auth_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._provider);

  final AuthProvider _provider;

  @override
  Session? get currentSession => _provider.currentSession;

  @override
  User? get currentUser => _provider.currentUser;

  @override
  Stream<Session?> get onSessionChange => _provider.onSessionChange;

  @override
  Future<UnionState<User>> signInWithGoogle() => _mapAuthResponse(
        _provider.signInWithGoogle,
        actionName: 'signInWithGoogle',
      );

  @override
  Future<UnionState<User>> signInWithEmail({
    required String email,
    required String password,
  }) =>
      _mapAuthResponse(
        () => _provider.signInWithEmail(email: email, password: password),
        actionName: 'signInWithEmail',
      );

  @override
  Future<UnionState<User>> signUpWithEmail({
    required String email,
    required String password,
  }) =>
      _mapAuthResponse(
        () => _provider.signUpWithEmail(email: email, password: password),
        actionName: 'signUpWithEmail',
      );

  @override
  Future<UnionState<bool>> signOut() async {
    try {
      await _provider.signOut();
      return const UnionState.data(true);
    } on AuthException catch (e, stackTrace) {
      _logAuthError('signOut', e, stackTrace);
      return UnionState.error(code: e.code, message: e.message);
    } catch (e, stackTrace) {
      _logAuthError('signOut', e, stackTrace);
      return UnionState.error(message: e.toString());
    }
  }

  Future<UnionState<User>> _mapAuthResponse(
    Future<AuthResponse> Function() run, {
    required String actionName,
  }) async {
    try {
      final response = await run();
      final user = response.user ?? _provider.currentUser;
      if (user == null) {
        const message =
            'Authentication succeeded but no user was returned.';
        _logAuthError(actionName, StateError(message), StackTrace.current);
        return const UnionState.error(message: message);
      }
      return UnionState.data(user);
    } on AuthException catch (e, stackTrace) {
      _logAuthError(actionName, e, stackTrace);
      return UnionState.error(code: e.code, message: e.message);
    } catch (e, stackTrace) {
      _logAuthError(actionName, e, stackTrace);
      return UnionState.error(message: e.toString());
    }
  }

  void _logAuthError(String actionName, Object error, StackTrace stackTrace) {
    developer.log(
      'Auth $actionName failed: $error',
      name: 'AuthRepository',
      error: error,
      stackTrace: stackTrace,
    );
  }
}
