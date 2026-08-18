import 'package:google_sign_in/google_sign_in.dart';
import 'package:paga_aqui/core/errors/app_error.dart';
import 'package:paga_aqui/data/providers/auth/auth_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthSupabaseProvider implements AuthProvider {
  AuthSupabaseProvider({
    SupabaseClient? client,
    GoogleSignIn? googleSignIn,
    String googleWebClientId = '',
  }) : _client = client ?? Supabase.instance.client,
       _googleSignIn = googleSignIn ?? GoogleSignIn.instance,
       _googleWebClientId = googleWebClientId;

  final SupabaseClient _client;
  final GoogleSignIn _googleSignIn;
  final String _googleWebClientId;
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
      serverClientId: _googleWebClientId.isEmpty ? null : _googleWebClientId,
    );
    _googleInitialized = true;
  }

  Never _throwAppError(AppError error, [String? message]) {
    throw AuthException(message ?? error.code, code: error.code);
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

      final authorization =
          await googleAccount.authorizationClient.authorizationForScopes(
            _scopes,
          ) ??
          await googleAccount.authorizationClient.authorizeScopes(_scopes);

      final idToken = googleAccount.authentication.idToken;
      if (idToken == null) {
        _throwAppError(
          AppError.unknown,
          'No ID Token found from Google Sign-In.',
        );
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

  @override
  Future<void> deleteAccount({required bool hidePlaces}) async {
    final response = await _client.functions.invoke(
      'delete-account',
      body: {'hide_places': hidePlaces},
    );
    if (response.status < 200 || response.status >= 300) {
      throw FunctionException(status: response.status, details: response.data);
    }
    await signOut();
  }
}
