import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:paga_aqui/core/union_state/union_state.dart';
import 'package:paga_aqui/data/repositories/auth/auth_repository.dart';
import 'package:paga_aqui/data/repositories/places/places_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthState;

part 'auth_bloc.freezed.dart';
part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc(this._repository, {required PlacesRepository placesRepository})
    : _placesRepository = placesRepository,
      super(const AuthState()) {
    on<_AuthEventStarted>(_onStarted);
    on<_AuthEventAuthStateChanged>(_onAuthStateChanged);
    on<_AuthEventAuthSyncFailed>(_onAuthSyncFailed);
    on<_AuthEventGoogleSignInPressed>(_onGoogleSignInPressed);
    on<_AuthEventSignOutPressed>(_onSignOutPressed);
    on<_AuthEventBanned>(_onBanned);
    on<_AuthEventDeleteAccountPressed>(_onDeleteAccountPressed);
    on<_AuthEventActionHandled>(_onActionHandled);
  }

  final AuthRepository _repository;
  final PlacesRepository _placesRepository;
  StreamSubscription<dynamic>? _authSubscription;

  Future<void> _onStarted(
    _AuthEventStarted event,
    Emitter<AuthState> emit,
  ) async {
    final session = _repository.currentSession;
    emit(
      state.copyWith(
        user: _repository.currentUser,
        isSessionFresh: session != null && !session.isExpired,
        action: const UnionState.initial(),
      ),
    );

    await _authSubscription?.cancel();
    _authSubscription = _repository.onAuthStateChange.listen(
      (authState) => add(
        AuthEvent.authStateChanged(
          event: authState.event,
          session: authState.session,
          signOutReason: authState.signOutReason,
        ),
      ),
      onError: (_, _) => add(const AuthEvent.authSyncFailed()),
    );
  }

  void _onAuthStateChanged(
    _AuthEventAuthStateChanged event,
    Emitter<AuthState> emit,
  ) {
    switch (event.event) {
      case AuthChangeEvent.signedOut:
        // Explicit sign-out from Profile (or our local signOut call).
        if (event.signOutReason == SignOutReason.userInitiated) {
          emit(state.copyWith(user: null, isSessionFresh: true));
          return;
        }
        // Involuntary: refresh token rejected (sessionExpired) or stored
        // session unrecoverable (sessionMissing). Keep [user] so map /
        // favorites / profile stay usable offline; mark session stale so
        // writes can fail with a clear error until the user re-auths.
        emit(state.copyWith(isSessionFresh: false));
      case AuthChangeEvent.initialSession:
      case AuthChangeEvent.signedIn:
      case AuthChangeEvent.tokenRefreshed:
      case AuthChangeEvent.userUpdated:
        // Prefer session.user; fall back to soft user if session is briefly null.
        final nextUser = event.session?.user ?? state.user;
        emit(
          state.copyWith(user: nextUser, isSessionFresh: event.session != null),
        );
      case AuthChangeEvent.passwordRecovery:
      case AuthChangeEvent.mfaChallengeVerified:
        break;
      // ignore: deprecated_member_use
      case AuthChangeEvent.userDeleted:
        emit(state.copyWith(user: null, isSessionFresh: true));
    }
  }

  void _onAuthSyncFailed(
    _AuthEventAuthSyncFailed event,
    Emitter<AuthState> emit,
  ) {
    // Network / retryable refresh failure — stay "signed in" for browsing.
    emit(state.copyWith(isSessionFresh: false));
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
          isSessionFresh: true,
          action: const UnionState.data(true),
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
    // Always clear soft session so Profile can leave auth even offline.
    emit(
      state.copyWith(
        user: null,
        isSessionFresh: true,
        action: result.isError
            ? UnionState.error(
                code: result.errorCode,
                message: result.errorMessage,
              )
            : const UnionState.initial(),
      ),
    );
  }

  Future<void> _onBanned(
    _AuthEventBanned event,
    Emitter<AuthState> emit,
  ) async {
    final userId = state.user?.id;
    emit(state.copyWith(action: const UnionState.loading()));

    if (userId != null) {
      try {
        await _placesRepository.hideOwnedInCache(userId);
      } catch (_) {
        // Best-effort local cleanup; full sync below replaces cache from server.
      }
      // Full snapshot: soft-hidden places are absent remotely → dropped from
      // disk. Incremental sync can miss deleted_ids and leave stale markers.
      await _placesRepository.sync(forceFull: true);
    }

    final result = await _repository.signOut();
    emit(
      state.copyWith(
        user: null,
        isSessionFresh: true,
        action: result.isError
            ? UnionState.error(
                code: result.errorCode,
                message: result.errorMessage,
              )
            : const UnionState.initial(),
      ),
    );
  }

  Future<void> _onDeleteAccountPressed(
    _AuthEventDeleteAccountPressed event,
    Emitter<AuthState> emit,
  ) async {
    if (state.isActionLoading) return;
    final userId = state.user?.id;
    if (userId == null) return;

    emit(state.copyWith(action: const UnionState.loading()));
    final result = await _repository.deleteAccount(
      hidePlaces: event.hidePlaces,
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

    if (event.hidePlaces) {
      try {
        await _placesRepository.hideOwnedInCache(userId);
      } catch (_) {
        // Account is already gone; stale cache is repaired on the next sync.
      }
    }

    emit(
      state.copyWith(
        user: null,
        isSessionFresh: true,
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
    await _authSubscription?.cancel();
    return super.close();
  }
}
