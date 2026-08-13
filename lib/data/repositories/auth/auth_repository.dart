import 'package:paga_aqui/core/union_state/union_state.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract class AuthRepository {
  Session? get currentSession;

  User? get currentUser;

  Stream<AuthState> get onAuthStateChange;

  Future<UnionState<User>> signInWithGoogle();

  Future<UnionState<bool>> signOut();

  Future<UnionState<bool>> deleteAccount({required bool hidePlaces});
}
