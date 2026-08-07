import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:paga_aqui/core/errors/app_error.dart';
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

  static const _scopes = <String>['email', 'profile'];

  @override
  Session? get currentSession => _client.auth.currentSession;

  @override
  User? get currentUser => _client.auth.currentUser;

  @override
  Stream<AuthState> get onAuthStateChange => _client.auth.onAuthStateChange;

  Future<void> _ensureGoogleInitialized() async {
    if (_googleInitialized) return;

    await _googleSignIn.initialize(
      serverClientId: dotenv.env['GOOGLE_WEB_CLIENT_ID']?.trim(),
    );
    _googleInitialized = true;
  }

  Never _throwAppError(AppError error, [String? message]) {
    throw AuthException(
      message ?? error.code,
      code: error.code,
    );
  }

  @override
  Future<AuthResponse> signInWithGoogle() async {
    await _ensureGoogleInitialized();

    try {
      // Official Supabase Flutter mobile flow:
      // https://supabase.com/docs/guides/auth/social-login/auth-google
      final googleAccount = await _googleSignIn.authenticate(
        scopeHint: _scopes,
      );

      final authorization = await googleAccount.authorizationClient
              .authorizationForScopes(_scopes) ??
          await googleAccount.authorizationClient.authorizeScopes(_scopes);

      final idToken = googleAccount.authentication.idToken;
      if (idToken == null) {
        _throwAppError(AppError.unknown, 'No ID Token found from Google Sign-In.');
      }

      return await _client.auth.signInWithIdToken(
        provider: OAuthProvider.google,
        idToken: idToken,
        accessToken: authorization.accessToken,
      );
    } on GoogleSignInException catch (e) {
      final appError = switch (e.code) {
        GoogleSignInExceptionCode.canceled => AppError.authPopupClose,
        GoogleSignInExceptionCode.interrupted =>
          AppError.googleSignInInterrupted,
        GoogleSignInExceptionCode.clientConfigurationError =>
          AppError.googleSignInClientConfigurationError,
        GoogleSignInExceptionCode.providerConfigurationError =>
          AppError.googleSignInProviderConfigurationError,
        GoogleSignInExceptionCode.uiUnavailable =>
          AppError.googleSignInUiUnavailable,
        GoogleSignInExceptionCode.userMismatch => AppError.userMismatch,
        GoogleSignInExceptionCode.unknownError => AppError.unknown,
      };
      _throwAppError(appError, e.description ?? e.toString());
    }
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
      try {
        await _googleSignIn.signOut();
      } catch (_) {
        // Ignore Google sign-out failures (offline / already signed out).
      }
    }
    // Local scope so Profile can sign out without network.
    await _client.auth.signOut(scope: SignOutScope.local);
  }
}
