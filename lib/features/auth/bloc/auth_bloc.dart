import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:paga_aqui/core/union_state/union_state.dart';
import 'package:paga_aqui/data/repositories/auth/auth_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

part 'auth_bloc.freezed.dart';
part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc(this._repository) : super(const AuthState()) {
    on<_AuthEventStarted>(_onStarted);
    on<_AuthEventSessionChanged>(_onSessionChanged);
    on<_AuthEventGoogleSignInPressed>(_onGoogleSignInPressed);
    on<_AuthEventEmailSignInPressed>(_onEmailSignInPressed);
    on<_AuthEventEmailSignUpPressed>(_onEmailSignUpPressed);
    on<_AuthEventSignOutPressed>(_onSignOutPressed);
    on<_AuthEventSignUpModeToggled>(_onSignUpModeToggled);
    on<_AuthEventActionHandled>(_onActionHandled);
  }

  final AuthRepository _repository;
  StreamSubscription<Session?>? _sessionSubscription;

  Future<void> _onStarted(
    _AuthEventStarted event,
    Emitter<AuthState> emit,
  ) async {
    emit(
      state.copyWith(
        user: _repository.currentUser,
        action: const UnionState.initial(),
      ),
    );

    await _sessionSubscription?.cancel();
    _sessionSubscription = _repository.onSessionChange.listen(
      (session) => add(AuthEvent.sessionChanged(session)),
    );
  }

  void _onSessionChanged(
    _AuthEventSessionChanged event,
    Emitter<AuthState> emit,
  ) {
    emit(state.copyWith(user: event.session?.user));
  }

  Future<void> _onGoogleSignInPressed(
    _AuthEventGoogleSignInPressed event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(action: const UnionState.loading()));
    final result = await _repository.signInWithGoogle();
    if (result.isError) {
      emit(
        state.copyWith(
          action: UnionState.error(
            code: result.errorCode,
            message: result.errorMessage,
          ),
        ),
      );
      return;
    }
    if (result.isData) {
      emit(
        state.copyWith(
          user: result.data,
          action: const UnionState.data(true),
        ),
      );
    }
  }

  Future<void> _onEmailSignInPressed(
    _AuthEventEmailSignInPressed event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(action: const UnionState.loading()));
    final result = await _repository.signInWithEmail(
      email: event.email,
      password: event.password,
    );
    if (result.isError) {
      emit(
        state.copyWith(
          action: UnionState.error(
            code: result.errorCode,
            message: result.errorMessage,
          ),
        ),
      );
      return;
    }
    if (result.isData) {
      emit(
        state.copyWith(
          user: result.data,
          action: const UnionState.data(true),
        ),
      );
    }
  }

  Future<void> _onEmailSignUpPressed(
    _AuthEventEmailSignUpPressed event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(action: const UnionState.loading()));
    final result = await _repository.signUpWithEmail(
      email: event.email,
      password: event.password,
    );
    if (result.isError) {
      emit(
        state.copyWith(
          action: UnionState.error(
            code: result.errorCode,
            message: result.errorMessage,
          ),
        ),
      );
      return;
    }
    if (result.isData) {
      emit(
        state.copyWith(
          user: result.data,
          action: const UnionState.data(true),
          isSignUpMode: false,
        ),
      );
    }
  }

  Future<void> _onSignOutPressed(
    _AuthEventSignOutPressed event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(action: const UnionState.loading()));
    final result = await _repository.signOut();
    if (result.isError) {
      emit(state.copyWith(action: result));
      return;
    }
    emit(
      state.copyWith(
        user: null,
        action: const UnionState.initial(),
      ),
    );
  }

  void _onSignUpModeToggled(
    _AuthEventSignUpModeToggled event,
    Emitter<AuthState> emit,
  ) {
    emit(
      state.copyWith(
        isSignUpMode: !state.isSignUpMode,
        action: const UnionState.initial(),
      ),
    );
  }

  void _onActionHandled(
    _AuthEventActionHandled event,
    Emitter<AuthState> emit,
  ) {
    emit(state.copyWith(action: const UnionState.initial()));
  }

  @override
  Future<void> close() async {
    await _sessionSubscription?.cancel();
    return super.close();
  }
}
