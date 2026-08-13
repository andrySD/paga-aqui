import 'package:supabase_flutter/supabase_flutter.dart';

abstract class AuthProvider {
  Session? get currentSession;

  User? get currentUser;

  /// Full auth stream (includes [AuthChangeEvent] + [SignOutReason]).
  /// Retryable refresh failures arrive as stream errors — do not treat as logout.
  Stream<AuthState> get onAuthStateChange;

  Future<AuthResponse> signInWithGoogle();

  /// Clears the local session (works offline). Prefer local scope for Cuba UX.
  Future<void> signOut();

  /// Deletes the auth user via the privileged Edge Function, then local sign-out.
  Future<void> deleteAccount({required bool hidePlaces});
}
