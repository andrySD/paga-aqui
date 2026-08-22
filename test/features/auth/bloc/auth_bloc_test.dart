import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:paga_aqui/core/errors/app_error.dart';
import 'package:paga_aqui/core/union_state/union_state.dart';
import 'package:paga_aqui/data/models/place/place.dart';
import 'package:paga_aqui/data/models/place/places_change.dart';
import 'package:paga_aqui/data/repositories/auth/auth_repository.dart';
import 'package:paga_aqui/data/repositories/places/places_repository.dart';
import 'package:paga_aqui/features/auth/bloc/auth_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

class _FakeAuthRepository implements AuthRepository {
  _FakeAuthRepository({this.user});

  supabase.User? user;
  int deleteAccountCalls = 0;
  bool? lastHidePlaces;
  UnionState<bool> deleteAccountResult = const UnionState.data(true);
  Completer<UnionState<bool>>? deleteAccountDelay;
  UnionState<supabase.User> signInResult = const UnionState.error(
    code: 'unused',
    message: '',
  );

  @override
  supabase.Session? get currentSession => null;

  @override
  supabase.User? get currentUser => user;

  @override
  Stream<supabase.AuthState> get onAuthStateChange => const Stream.empty();

  @override
  Future<UnionState<supabase.User>> signInWithGoogle() async => signInResult;

  @override
  Future<UnionState<bool>> signOut() async => const UnionState.data(true);

  @override
  Future<UnionState<bool>> deleteAccount({required bool hidePlaces}) async {
    deleteAccountCalls++;
    lastHidePlaces = hidePlaces;
    if (deleteAccountDelay != null) return deleteAccountDelay!.future;
    return deleteAccountResult;
  }
}

class _FakePlacesRepository implements PlacesRepository {
  int hideOwnedInCacheCalls = 0;
  String? lastHideOwnedUserId;
  Object? hideOwnedError;
  int syncCalls = 0;
  bool? lastSyncForceFull;

  @override
  Stream<PlacesChange> get changes => const Stream.empty();

  @override
  Future<List<Place>> loadCached() async => const [];

  @override
  bool get isRefreshHintSeen => true;

  @override
  Future<void> markRefreshHintSeen() async {}

  @override
  Future<UnionState<List<Place>>> fetchAll() async => const UnionState.empty();

  @override
  Future<UnionState<List<Place>>> sync({bool forceFull = false}) async {
    syncCalls++;
    lastSyncForceFull = forceFull;
    return const UnionState.empty();
  }

  @override
  Future<UnionState<Place>> insert({
    required String title,
    required String description,
    required double lat,
    required double lng,
    List<PlaceType> types = const [],
  }) async => const UnionState.error(code: 'unused', message: '');

  @override
  Future<UnionState<Place>> update({
    required String id,
    required String title,
    required String description,
    required double lat,
    required double lng,
    List<PlaceType> types = const [],
  }) async => const UnionState.error(code: 'unused', message: '');

  @override
  Future<UnionState<Place>> hide(String id) async =>
      const UnionState.error(code: 'unused', message: '');

  @override
  Future<UnionState<Place>> report(String placeId) async =>
      const UnionState.error(code: 'unused', message: '');

  @override
  Future<void> hideOwnedInCache(String userId) async {
    hideOwnedInCacheCalls++;
    lastHideOwnedUserId = userId;
    final error = hideOwnedError;
    if (error != null) throw error;
  }
}

supabase.User _user({String id = 'u1'}) => supabase.User(
  id: id,
  appMetadata: const {},
  userMetadata: const {},
  aud: 'authenticated',
  createdAt: DateTime.utc(2026, 1, 1).toIso8601String(),
  email: 'user@example.com',
);

AuthBloc _bloc(_FakeAuthRepository auth, _FakePlacesRepository places) {
  return AuthBloc(auth, placesRepository: places)
    ..add(const AuthEvent.started());
}

void main() {
  test(
    'deleteAccount while signed out does not invoke the repository',
    () async {
      final auth = _FakeAuthRepository();
      final places = _FakePlacesRepository();
      final bloc = _bloc(auth, places);
      await bloc.stream.firstWhere((state) => !state.isAuthenticated);

      bloc.add(const AuthEvent.deleteAccountPressed(hidePlaces: true));
      await Future<void>.delayed(Duration.zero);

      expect(auth.deleteAccountCalls, 0);
      expect(places.hideOwnedInCacheCalls, 0);
      expect(bloc.state.isAuthenticated, isFalse);
      await bloc.close();
    },
  );

  test('deleteAccount network failure keeps the signed-in user', () async {
    final auth = _FakeAuthRepository(user: _user())
      ..deleteAccountResult = const UnionState.error(
        code: 'network-request-failed',
      );
    final places = _FakePlacesRepository();
    final bloc = _bloc(auth, places);
    await bloc.stream.firstWhere((state) => state.isAuthenticated);

    bloc.add(const AuthEvent.deleteAccountPressed(hidePlaces: true));
    await bloc.stream.firstWhere((state) => state.action.isError);

    expect(auth.deleteAccountCalls, 1);
    expect(auth.lastHidePlaces, isTrue);
    expect(places.hideOwnedInCacheCalls, 0);
    expect(bloc.state.user?.id, 'u1');
    expect(bloc.state.action.errorCode, 'network-request-failed');
    await bloc.close();
  });

  test(
    'hide ok and auth delete fail keeps session and surfaces places-hidden code',
    () async {
      final auth = _FakeAuthRepository(user: _user())
        ..deleteAccountResult = const UnionState.error(
          code: 'delete_account_places_hidden',
        );
      final places = _FakePlacesRepository();
      final bloc = _bloc(auth, places);
      await bloc.stream.firstWhere((state) => state.isAuthenticated);

      bloc.add(const AuthEvent.deleteAccountPressed(hidePlaces: true));
      await bloc.stream.firstWhere((state) => state.action.isError);

      expect(bloc.state.user?.id, 'u1');
      expect(places.hideOwnedInCacheCalls, 0);
      expect(bloc.state.action.errorCode, 'delete_account_places_hidden');
      await bloc.close();
    },
  );

  test('delete without hidePlaces does not touch the places cache', () async {
    final auth = _FakeAuthRepository(user: _user());
    final places = _FakePlacesRepository();
    final bloc = _bloc(auth, places);
    await bloc.stream.firstWhere((state) => state.isAuthenticated);

    bloc.add(const AuthEvent.deleteAccountPressed(hidePlaces: false));
    await bloc.stream.firstWhere((state) => !state.isAuthenticated);

    expect(auth.deleteAccountCalls, 1);
    expect(auth.lastHidePlaces, isFalse);
    expect(places.hideOwnedInCacheCalls, 0);
    expect(bloc.state.user, isNull);
    await bloc.close();
  });

  test(
    'delete with hidePlaces updates local cache then clears the user',
    () async {
      final auth = _FakeAuthRepository(user: _user());
      final places = _FakePlacesRepository();
      final bloc = _bloc(auth, places);
      await bloc.stream.firstWhere((state) => state.isAuthenticated);

      bloc.add(const AuthEvent.deleteAccountPressed(hidePlaces: true));
      await bloc.stream.firstWhere((state) => !state.isAuthenticated);

      expect(auth.deleteAccountCalls, 1);
      expect(auth.lastHidePlaces, isTrue);
      expect(places.hideOwnedInCacheCalls, 1);
      expect(places.lastHideOwnedUserId, 'u1');
      expect(bloc.state.user, isNull);
      await bloc.close();
    },
  );

  test(
    'cache hide failure after successful delete still signs the user out',
    () async {
      final auth = _FakeAuthRepository(user: _user());
      final places = _FakePlacesRepository()
        ..hideOwnedError = Exception('disk');
      final bloc = _bloc(auth, places);
      await bloc.stream.firstWhere((state) => state.isAuthenticated);

      bloc.add(const AuthEvent.deleteAccountPressed(hidePlaces: true));
      await bloc.stream.firstWhere((state) => !state.isAuthenticated);

      expect(auth.deleteAccountCalls, 1);
      expect(places.hideOwnedInCacheCalls, 1);
      expect(bloc.state.user, isNull);
      expect(bloc.state.action.isError, isFalse);
      await bloc.close();
    },
  );

  test('in-flight delete ignores a second deleteAccountPressed', () async {
    final delay = Completer<UnionState<bool>>();
    final auth = _FakeAuthRepository(user: _user())..deleteAccountDelay = delay;
    final places = _FakePlacesRepository();
    final bloc = _bloc(auth, places);
    await bloc.stream.firstWhere((state) => state.isAuthenticated);

    bloc.add(const AuthEvent.deleteAccountPressed(hidePlaces: false));
    await bloc.stream.firstWhere((state) => state.isActionLoading);
    bloc.add(const AuthEvent.deleteAccountPressed(hidePlaces: true));
    await Future<void>.delayed(Duration.zero);

    expect(auth.deleteAccountCalls, 1);
    expect(auth.lastHidePlaces, isFalse);

    delay.complete(const UnionState.data(true));
    await bloc.stream.firstWhere((state) => !state.isAuthenticated);
    expect(auth.deleteAccountCalls, 1);
    await bloc.close();
  });

  test('google sign-in banned keeps user null with user_banned action', () async {
    final auth = _FakeAuthRepository()
      ..signInResult = UnionState.error(code: AppError.userBanned.code);
    final places = _FakePlacesRepository();
    final bloc = _bloc(auth, places);
    await bloc.stream.firstWhere((state) => !state.isAuthenticated);

    bloc.add(const AuthEvent.googleSignInPressed());
    await bloc.stream.firstWhere((state) => state.action.isError);

    expect(bloc.state.isAuthenticated, isFalse);
    expect(bloc.state.action.errorCode, AppError.userBanned.code);
    await bloc.close();
  });

  test('banned hides owned cache, syncs, then signs out', () async {
    final auth = _FakeAuthRepository(user: _user(id: 'banned-1'));
    final places = _FakePlacesRepository();
    final bloc = _bloc(auth, places);
    await bloc.stream.firstWhere((state) => state.isAuthenticated);

    bloc.add(const AuthEvent.banned());
    await bloc.stream.firstWhere((state) => !state.isAuthenticated);

    expect(places.hideOwnedInCacheCalls, 1);
    expect(places.lastHideOwnedUserId, 'banned-1');
    expect(places.syncCalls, 1);
    expect(places.lastSyncForceFull, isTrue);
    expect(bloc.state.isAuthenticated, isFalse);
    await bloc.close();
  });
}
