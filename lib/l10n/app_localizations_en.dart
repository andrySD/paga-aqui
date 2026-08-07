// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Paga Aquí';

  @override
  String get mapTileLoadError => 'Could not load map tiles.';

  @override
  String get retry => 'Retry';

  @override
  String get zoomInTooltip => 'Zoom in';

  @override
  String get zoomOutTooltip => 'Zoom out';

  @override
  String get mapPlacesLoadError => 'Could not load saved places.';

  @override
  String get mapPlaceSaveError => 'Could not save the place.';

  @override
  String get mapPlaceSaveSuccess => 'Place saved.';

  @override
  String get createPlaceSheetTitle => 'New place';

  @override
  String get placeTitleLabel => 'Title';

  @override
  String get placeTitleHint => 'e.g. Cafe La Habana';

  @override
  String get placeDescriptionLabel => 'Description';

  @override
  String get placeDescriptionHint => 'What they accept, hours, notes…';

  @override
  String get placeTitleRequired => 'Enter a title.';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get navMap => 'Map';

  @override
  String get navFavorites => 'Favorites';

  @override
  String get navProfile => 'Profile';

  @override
  String get authSignInTitle => 'Sign in';

  @override
  String get authSignUpTitle => 'Create account';

  @override
  String get authEmailLabel => 'Email';

  @override
  String get authEmailHint => 'you@example.com';

  @override
  String get authPasswordLabel => 'Password';

  @override
  String get authPasswordHint => 'At least 6 characters';

  @override
  String get authEmailRequired => 'Enter your email.';

  @override
  String get authEmailInvalid => 'Enter a valid email.';

  @override
  String get authPasswordRequired => 'Enter your password.';

  @override
  String get authPasswordTooShort => 'Use at least 6 characters.';

  @override
  String get authSignInWithGoogle => 'Continue with Google';

  @override
  String get authSignInWithEmail => 'Sign in with email';

  @override
  String get authSignUpWithEmail => 'Create account';

  @override
  String get authOrDivider => 'or';

  @override
  String get authSwitchToSignUp => 'Need an account? Sign up';

  @override
  String get authSwitchToSignIn => 'Already have an account? Sign in';

  @override
  String get authSignOut => 'Sign out';

  @override
  String authSignedInAs(String email) {
    return 'Signed in as $email';
  }

  @override
  String get authWelcome => 'Welcome';

  @override
  String get authSignInSuccess => 'Signed in.';

  @override
  String get authSignUpSuccess => 'Account created.';

  @override
  String get authRequiredToAddPlace => 'Sign in to add a place.';

  @override
  String get authBackTooltip => 'Back';

  @override
  String get favoritesSignInPrompt => 'Sign in to save and see your favorites.';

  @override
  String get profileSignInPrompt => 'Sign in to manage your account.';

  @override
  String get errorUnknown => 'An unexpected error occurred. Please try again.';

  @override
  String get errorNetworkFailed =>
      'Connection error. Please check your internet and try again.';

  @override
  String get errorAuthPopupClose =>
      'The Google Sign-In window was closed before completion.';

  @override
  String get errorGoogleSignInInterrupted =>
      'Google Sign-In was interrupted. Please try again.';

  @override
  String get errorGoogleSignInClientConfigurationError =>
      'Google Sign-In is not configured correctly.';

  @override
  String get errorGoogleSignInProviderConfigurationError =>
      'Google Sign-In is unavailable right now.';

  @override
  String get errorGoogleSignInUiUnavailable =>
      'Could not show the Google Sign-In screen.';

  @override
  String get errorUserMismatch =>
      'This Google account does not match the expected user.';

  @override
  String get errorInvalidCredentials => 'Incorrect email or password.';

  @override
  String get errorEmailExists => 'An account with this email already exists.';

  @override
  String get errorWeakPassword => 'Choose a stronger password.';

  @override
  String get errorOverRequestRateLimit =>
      'Too many attempts. Please wait and try again.';

  @override
  String get errorSessionExpired =>
      'Your session expired or needs internet. Sign in again to continue.';
}
