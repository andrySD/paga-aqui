import 'package:supabase_flutter/supabase_flutter.dart';

abstract class AuthProvider {
  Session? get currentSession;

  User? get currentUser;

  Stream<Session?> get onSessionChange;

  Future<AuthResponse> signInWithGoogle();

  Future<AuthResponse> signInWithEmail({
    required String email,
    required String password,
  });

  Future<AuthResponse> signUpWithEmail({
    required String email,
    required String password,
  });

  Future<void> signOut();
}
