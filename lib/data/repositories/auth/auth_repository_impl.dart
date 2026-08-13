import 'dart:developer' as developer;

import 'package:paga_aqui/core/errors/app_error.dart';
import 'package:paga_aqui/core/errors/app_error_mapper.dart';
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
  Stream<AuthState> get onAuthStateChange => _provider.onAuthStateChange;

  @override
  Future<UnionState<User>> signInWithGoogle() => _mapAuthResponse(
    _provider.signInWithGoogle,
    actionName: 'signInWithGoogle',
  );

  @override
  Future<UnionState<bool>> signOut() async {
    try {
      await _provider.signOut();
      return const UnionState.data(true);
    } on AuthException catch (e, stackTrace) {
      return _authExceptionToError('signOut', e, stackTrace);
    } catch (e, stackTrace) {
      _logAuthError('signOut', e, stackTrace);
      return UnionState.error(code: AppError.unknown.code);
    }
  }

  @override
  Future<UnionState<bool>> deleteAccount({required bool hidePlaces}) async {
    try {
      await _provider.deleteAccount(hidePlaces: hidePlaces);
      return const UnionState.data(true);
    } on FunctionException catch (e, stackTrace) {
      _logAuthError('deleteAccount', e, stackTrace);
      final appError = appErrorFromObject(e);
      return UnionState.error(code: appError.code, message: e.toString());
    } on AuthException catch (e, stackTrace) {
      return _authExceptionToError('deleteAccount', e, stackTrace);
    } catch (e, stackTrace) {
      _logAuthError('deleteAccount', e, stackTrace);
      final appError = appErrorFromObject(e);
      return UnionState.error(code: appError.code);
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
        _logAuthError(
          actionName,
          AuthException(
            'Authentication succeeded but no user was returned.',
            code: AppError.unknown.code,
          ),
          StackTrace.current,
        );
        return UnionState.error(code: AppError.unknown.code);
      }
      return UnionState.data(user);
    } on AuthException catch (e, stackTrace) {
      return _authExceptionToError(actionName, e, stackTrace);
    } catch (e, stackTrace) {
      _logAuthError(actionName, e, stackTrace);
      return UnionState.error(code: AppError.unknown.code);
    }
  }

  UnionState<T> _authExceptionToError<T>(
    String actionName,
    AuthException e,
    StackTrace stackTrace,
  ) {
    _logAuthError(actionName, e, stackTrace);
    final code = AppError.fromCode(e.code ?? AppError.unknown.code).code;
    return UnionState.error(code: code, message: e.message);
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
