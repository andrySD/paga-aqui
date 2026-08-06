import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:paga_aqui/data/providers/auth/auth_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthSupabaseProvider implements AuthProvider {
  AuthSupabaseProvider({
    SupabaseClient? client,
    GoogleSignIn? googleSignIn,
  })  : _client = client ?? Supabase.instance.client,
        _googleSignIn = googleSignIn ?? GoogleSignIn.instance;

  final SupabaseClient _client;
  final GoogleSignIn _googleSignIn;
  bool _googleInitialized = false;

  @override
  Session? get currentSession => _client.auth.currentSession;

  @override
  User? get currentUser => _client.auth.currentUser;

  @override
  Stream<Session?> get onSessionChange =>
      _client.auth.onAuthStateChange.map((data) => data.session);

  Future<void> _ensureGoogleInitialized() async {
    if (_googleInitialized) return;

    final webClientId = dotenv.env['GOOGLE_WEB_CLIENT_ID']?.trim() ?? '';
    if (webClientId.isEmpty) {
      throw StateError(
        'Missing GOOGLE_WEB_CLIENT_ID in .env. See README.md.',
      );
    }
    if (!webClientId.endsWith('.apps.googleusercontent.com')) {
      throw StateError(
        'GOOGLE_WEB_CLIENT_ID must be the Web OAuth Client ID ending in '
        '.apps.googleusercontent.com (not the Android client, not the secret).',
      );
    }

    await _googleSignIn.initialize(serverClientId: webClientId);
    _googleInitialized = true;
  }

  @override
  Future<AuthResponse> signInWithGoogle() async {
    await _ensureGoogleInitialized();

    // Official Supabase Flutter mobile flow:
    // https://supabase.com/docs/guides/auth/social-login/auth-google
    const scopes = <String>['email', 'profile'];

    final googleAccount = await _googleSignIn.authenticate();

    final authorization = await googleAccount.authorizationClient
            .authorizationForScopes(scopes) ??
        await googleAccount.authorizationClient.authorizeScopes(scopes);

    final idToken = googleAccount.authentication.idToken;
    if (idToken == null) {
      throw AuthException('No ID Token found from Google Sign-In.');
    }

    return _client.auth.signInWithIdToken(
      provider: OAuthProvider.google,
      idToken: idToken,
      accessToken: authorization.accessToken,
    );
  }

  @override
  Future<AuthResponse> signInWithEmail({
    required String email,
    required String password,
  }) {
    return _client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  @override
  Future<AuthResponse> signUpWithEmail({
    required String email,
    required String password,
  }) {
    return _client.auth.signUp(
      email: email,
      password: password,
    );
  }

  @override
  Future<void> signOut() async {
    if (_googleInitialized) {
      await _googleSignIn.signOut();
    }
    await _client.auth.signOut();
  }
}
