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
  String get mapTileLoadError => 'Could not load the offline map.';

  @override
  String get mapAndroidOnly => 'The offline map is available on Android only.';

  @override
  String get mapOsmAttribution => '© OpenStreetMap contributors';

  @override
  String get retry => 'Retry';

  @override
  String get zoomInTooltip => 'Zoom in';

  @override
  String get zoomOutTooltip => 'Zoom out';

  @override
  String get refreshPlacesTooltip => 'Refresh places';

  @override
  String get mapPlacesLoadError => 'Could not load saved places.';

  @override
  String get mapPlacesRefreshSuccess => 'Places updated.';

  @override
  String get mapPlacesRefreshError =>
      'Could not update places. Showing places saved on this device.';

  @override
  String get mapPlacesRefreshHint => 'Tap to update places from the internet.';

  @override
  String get mapPlaceSaveError => 'Could not save the place.';

  @override
  String get mapPlaceSaveSuccess => 'Place saved.';

  @override
  String get myLocationTooltip => 'My location';

  @override
  String get locationRationaleTitle => 'Use your location';

  @override
  String get locationRationaleBody =>
      'We use your location to center the map on where you are and help you add a nearby place.';

  @override
  String get locationRationaleContinue => 'Continue';

  @override
  String get locationPermissionDenied =>
      'Without location permission we can\'t show your position.';

  @override
  String get locationPermissionPermanentlyDenied =>
      'Location permission is off. Enable it in Settings to see your position.';

  @override
  String get locationServicesDisabled =>
      'Device location is off. Turn it on to see your position.';

  @override
  String get locationUnavailable =>
      'Could not get your location. Please try again.';

  @override
  String get openSettings => 'Open settings';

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
  String get placeTypesLabel => 'Category';

  @override
  String get placeTypesSubtitle => 'Optional. Helps others find this place.';

  @override
  String get placeTypesSelect => 'Select categories';

  @override
  String get placeTypesEdit => 'Edit categories';

  @override
  String get placeTypesPickerTitle => 'Category';

  @override
  String get placeTypesPickerSubtitle => 'You can pick more than one.';

  @override
  String get placeTypesPickerDone => 'Done';

  @override
  String placeTypeRemoveSemantics(String type) {
    return 'Remove $type';
  }

  @override
  String get placeCategoryFood => '🍽️ Food';

  @override
  String get placeCategoryShopping => '🛒 Shopping';

  @override
  String get placeCategoryServices => '🛠️ Services';

  @override
  String get placeTypeRestaurant => 'Restaurant';

  @override
  String get placeTypeCafe => 'Café';

  @override
  String get placeTypeFastFood => 'Fast food';

  @override
  String get placeTypeBakery => 'Bakery and sweets';

  @override
  String get placeTypeIceCream => 'Ice cream shop';

  @override
  String get placeTypeBar => 'Bar';

  @override
  String get placeTypePreparedFood => 'Prepared food';

  @override
  String get placeTypeMarket => 'Market';

  @override
  String get placeTypeFoodStore => 'Food store';

  @override
  String get placeTypeButcher => 'Butcher';

  @override
  String get placeTypePersonalCare => 'Personal care';

  @override
  String get placeTypePharmacy => 'Pharmacy';

  @override
  String get placeTypeClothing => 'Clothing and footwear';

  @override
  String get placeTypeElectronics => 'Electronics';

  @override
  String get placeTypeHardware => 'Hardware store';

  @override
  String get placeTypeHomeGoods => 'Home goods';

  @override
  String get placeTypeGeneralStore => 'General store';

  @override
  String get placeTypeCrafts => 'Crafts';

  @override
  String get placeTypeBeauty => 'Beauty';

  @override
  String get placeTypeRepairs => 'Repairs';

  @override
  String get placeTypeTechServices => 'Tech services';

  @override
  String get placeTypeAutomotive => 'Automotive';

  @override
  String get placeTypeLaundry => 'Laundry';

  @override
  String get placeTypeTransport => 'Transport';

  @override
  String get placeTypeProfessionalServices => 'Professional services';

  @override
  String get placeTypeOtherServices => 'Other services';

  @override
  String get placeTypeLodging => 'Lodging';

  @override
  String get mapTypeFilterTooltip => 'Filter places by category';

  @override
  String get mapTypeFilterClear => 'Clear selection';

  @override
  String get mapTypeFilterActiveSemantics => 'Category filter active';

  @override
  String get mapTypeFilterSheetTitle => 'Filter map';

  @override
  String get mapTypeFilterSheetSubtitle =>
      'Pick one or more categories. Tap again to remove one.';

  @override
  String get mapSearchHint => 'Search places';

  @override
  String get mapSearchNoResults => 'No places found';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get close => 'Close';

  @override
  String get navMap => 'Map';

  @override
  String get navFavorites => 'Favorites';

  @override
  String get navProfile => 'Profile';

  @override
  String get authSignInTitle => 'Sign in';

  @override
  String get authPageTitle => 'Paga Aquí';

  @override
  String get authPageSubtitle =>
      'Sign in with Google to add places and save favorites.';

  @override
  String get authSignInWithGoogle => 'Continue with Google';

  @override
  String get authSignOut => 'Sign out';

  @override
  String get authSignOutConfirmTitle => 'Sign out?';

  @override
  String get authSignOutConfirmMessage =>
      'Your session will end. You\'ll return to the signed-out experience and need to sign in again to add places or manage your account.';

  @override
  String authSignedInAs(String email) {
    return 'Signed in as $email';
  }

  @override
  String get authWelcome => 'Welcome';

  @override
  String get authSignInSuccess => 'Signed in.';

  @override
  String get authRequiredToAddPlace => 'Sign in to add a place.';

  @override
  String get authBackTooltip => 'Back';

  @override
  String get favoritesSignInPrompt => 'Sign in to save and see your favorites.';

  @override
  String get favoritesEmpty => 'No favorites yet. Save places from the map.';

  @override
  String get refreshFavoritesTooltip => 'Refresh favorites';

  @override
  String get favoritesRefreshSuccess => 'Favorites updated.';

  @override
  String get favoritesRefreshError =>
      'Could not update favorites. Showing favorites saved on this device.';

  @override
  String get favoriteAddSuccess => 'Added to favorites.';

  @override
  String get favoriteRemoveSuccess => 'Removed from favorites.';

  @override
  String get favoriteToggleError => 'Could not update favorites.';

  @override
  String get favoriteTooltip => 'Add to favorites';

  @override
  String get unfavoriteTooltip => 'Remove from favorites';

  @override
  String get profileSignInPrompt => 'Sign in to manage your account.';

  @override
  String get profileMyPlaces => 'My places';

  @override
  String get profileContact => 'Contact us';

  @override
  String get profileContactEmail => 'Email';

  @override
  String get profileContactTelegram => 'Telegram';

  @override
  String get profileContactWhatsApp => 'WhatsApp';

  @override
  String get profileContactFacebook => 'Facebook';

  @override
  String get profileContactLaunchError =>
      'Could not open that link. Check that the app or browser is available.';

  @override
  String get contactMessageWriteToUs => 'Write to us';

  @override
  String get contactMessageSheetTitle => 'Write to us';

  @override
  String get contactMessageFollowUpHint =>
      'Leave a phone number or email so we can write back and help.';

  @override
  String get contactMessageLabel => 'Message';

  @override
  String get contactMessageHint =>
      'Describe a problem, a suggestion, or an opinion';

  @override
  String get contactMessagePhoneLabel => 'Phone (Optional)';

  @override
  String get contactMessagePhoneHint => '00000000';

  @override
  String get contactMessageEmailLabel => 'Email (Optional)';

  @override
  String get contactMessageEmailHint => 'email@example.com';

  @override
  String get contactMessageEmailInvalid => 'Enter a valid email.';

  @override
  String get contactMessagePhoneInvalid => 'Enter a valid phone number.';

  @override
  String get contactMessageSubmit => 'Send';

  @override
  String get contactMessageSuccess => 'Message sent. Thanks for writing to us.';

  @override
  String get profileChangeLanguage => 'Change to Spanish';

  @override
  String get profileChangeToLight => 'Change to light';

  @override
  String get profileChangeToDark => 'Change to dark';

  @override
  String get profileDeleteAccount => 'Delete account';

  @override
  String get profileDeleteAccountConfirmTitle => 'Delete account?';

  @override
  String get profileDeleteAccountConfirmMessage =>
      'This permanently deletes your account and ends your session. You will no longer own or manage your places.\n\nBy default your places stay on the map. Without an owner, if they get enough reports they may later disappear (after a 30-day grace period).';

  @override
  String get profileDeleteAccountAlsoRemovePlaces =>
      'Also remove my places from the map';

  @override
  String get profileDeleteAccountConfirmAction => 'Delete account';

  @override
  String get myPlacesTitle => 'My places';

  @override
  String get myPlacesSearchHint => 'Search by name or description';

  @override
  String get myPlacesEmpty => 'You have no places yet. Add them from the map.';

  @override
  String get myPlacesLoadError => 'Could not load your places.';

  @override
  String get editPlaceSheetTitle => 'Edit place';

  @override
  String get placeHideConfirmTitle => 'Remove this place?';

  @override
  String get placeHideConfirmMessage =>
      'It will no longer be visible to other users. You can keep using the app as usual.';

  @override
  String get placeHideConfirmAction => 'Remove';

  @override
  String get placeHideSuccess => 'Place removed.';

  @override
  String get placeHideError => 'Could not remove the place.';

  @override
  String get placeUpdateSuccess => 'Place updated.';

  @override
  String get placeUpdateError => 'Could not update the place.';

  @override
  String get reportPlace => 'Report';

  @override
  String get reportPlaceTooltip => 'Report a problem with this place';

  @override
  String get placeShareTooltip => 'Share this place';

  @override
  String get placeShareAttribution => 'Shared from the Paga Aquí app';

  @override
  String get placeShareError => 'Could not share the place.';

  @override
  String get placeDetailsDescriptionLabel => 'Description';

  @override
  String get reportConfirmTitle => 'Report this place?';

  @override
  String get reportConfirmMessage =>
      'Let us know if the information is wrong or the place no longer accepts transfers. We\'ll send your report to the creator.';

  @override
  String get reportConfirmAction => 'Report';

  @override
  String get placeReportedIndicator =>
      'Reports suggest this info may be outdated or this place may no longer accept transfers.';

  @override
  String get placeReportedInfoTitle => 'This place has reports';

  @override
  String get placeReportedInfoBody =>
      'Several users reported problems with this place. The information may be outdated or incorrect.';

  @override
  String get placeReportedInfoAction => 'Got it';

  @override
  String get reportSuccess => 'Thanks. We received your report.';

  @override
  String get reportSignInRequired => 'Sign in to report a place.';

  @override
  String get reportOwnPlace => 'You cannot report your own place.';

  @override
  String get reportAlreadyReported => 'You already reported this place.';

  @override
  String get reportError => 'Could not send the report.';

  @override
  String get myPlacesReportWarning =>
      'Several users reported problems with this place.';

  @override
  String get myPlacesReportInfoTitle => 'Reports on this place';

  @override
  String get myPlacesReportInfoBody =>
      'Several users reported problems with this place. Please remove it or verify and update the information. If you do not respond within 30 days, the place will be removed automatically.';

  @override
  String get myPlacesReportInfoAction => 'Got it';

  @override
  String get profileAttentionBadgeSemantics =>
      'Attention needed on your places';

  @override
  String get errorUnknown => 'An unexpected error occurred. Please try again.';

  @override
  String get errorContentBlockedTitle => 'Title not allowed.';

  @override
  String get errorContentBlockedDescription => 'Description not allowed.';

  @override
  String get errorUserBanned =>
      'Your account has been banned from our platform.';

  @override
  String get placeTitleTooLong => 'Title is too long (max 80 characters).';

  @override
  String get placeDescriptionTooLong =>
      'Description is too long (max 500 characters).';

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
  String get errorOverRequestRateLimit =>
      'Too many attempts. Please wait and try again.';

  @override
  String get errorSessionExpired =>
      'Your session expired or needs internet. Sign in again to continue.';

  @override
  String get errorDeleteAccountPlacesHidden =>
      'Your places were removed from the map, but the account could not be deleted. Please try again.';

  @override
  String get errorLicenseUnpaid => 'Your license is not activating yet.';

  @override
  String get errorLicenseNeedsApklisAuth => 'Sign in to Apklis and try again.';

  @override
  String get errorLicenseUnpublished => 'The license is not available yet.';

  @override
  String get errorLicensePurchaseTimeout => 'The payment timed out.';

  @override
  String get errorLicensePluginError => 'Could not check your license.';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get onboardingNext => 'Next';

  @override
  String get onboardingGetStarted => 'Get started';

  @override
  String get onboardingPage1Title => 'Find where to pay';

  @override
  String get onboardingPage1Subtitle =>
      'Places that accept transfers live on the map so you can find where to pay.';

  @override
  String get onboardingPage2Title => 'A collaborative map';

  @override
  String get onboardingPage2Subtitle =>
      'Anyone can see places and register new ones.';

  @override
  String get onboardingPage3Title => 'Tap the map to register';

  @override
  String get onboardingPage3Subtitle => 'Add a new place by tapping the map.';

  @override
  String get onboardingPage4Title => 'Browse and save favorites';

  @override
  String get onboardingPage4Subtitle =>
      'Explore hundreds of places and save your favorites.';

  @override
  String get licenseTitle => 'License';

  @override
  String get licenseChecking => 'Checking your license…';

  @override
  String get licenseVerificationTitle => 'Activate Paga Aquí';

  @override
  String get licenseVerificationSubtitle =>
      'Your purchase unlocks the app and helps maintain and improve a useful map for the whole community.';

  @override
  String get licensePurchase => 'Buy license';

  @override
  String get licensePurchaseSuccess => 'License purchased successfully.';

  @override
  String get licenseRetry => 'Already purchased? Verify license';

  @override
  String get licenseOpenApklis => 'Open Apklis';

  @override
  String get licensePaymentGuideLink =>
      'Having trouble paying? View the step-by-step guide';

  @override
  String get licensePaymentGuideLaunchError =>
      'Could not open that link. Check that the app or browser is available.';

  @override
  String get licenseContactHelpLabel => 'Need help?';

  @override
  String get licenseUnpaidTitle => 'License required';

  @override
  String get licenseUnpaidBody =>
      'You need Apklis installed and a signed-in session.';

  @override
  String get licenseNeedsAuthTitle => 'Sign in to Apklis';

  @override
  String get licenseNeedsAuthBody => 'Open Apklis, sign in, then check again.';

  @override
  String get licenseUnpublishedTitle => 'Licenses not published';

  @override
  String get licenseUnpublishedBody =>
      'The license group is not yet published in the Apklis console. Try again later.';

  @override
  String get licensePluginErrorTitle => 'Could not verify';

  @override
  String get licensePluginErrorBody =>
      'Check your connection and that Apklis is installed.';

  @override
  String get licensePurchaseTimeoutBody =>
      'The payment timed out. Please try again.';

  @override
  String get licenseTipsHelpLink =>
      'Having trouble paying or activating? View tips';

  @override
  String get licenseTipsGotIt => 'Got it';

  @override
  String get licenseTipsTitle =>
      'Verification failing? Transfermóvil may take time to notify Apklis.';

  @override
  String get licenseTipsWhy => 'A few useful tips:';

  @override
  String get licenseTipKeepApklisOpen =>
      'Keep Apklis open in the background with the account used for the purchase.';

  @override
  String get licenseTipRelogin =>
      'If it still does not appear as active, sign out of Apklis and sign in again.';

  @override
  String get licenseTipWaitHour =>
      'Activation can take a little while to complete. Wait an hour and try again.';

  @override
  String get licenseHeroSemantics => 'License';

  @override
  String get maintenanceTitle => 'We are under maintenance';

  @override
  String get maintenanceBody =>
      'We are making corrections in Paga Aquí. The app is temporarily unavailable.';

  @override
  String get maintenanceAnimationSemantics => 'Maintenance';

  @override
  String get connectionErrorTitle => 'No connection';

  @override
  String get connectionErrorAnimationSemantics => 'No internet connection';

  @override
  String get accessVerificationErrorTitle => 'We couldn\'t verify your access';

  @override
  String get accessVerificationErrorSubtitle =>
      'Something went wrong while confirming this device. Try again to continue.';

  @override
  String get accessVerificationErrorAnimationSemantics => 'Access not verified';

  @override
  String get trialIntroEyebrow => '3-DAY TRIAL';

  @override
  String get trialIntroTitle => 'Explore Paga Aquí without limits';

  @override
  String get trialIntroBody =>
      'Activate 72 hours of full map access to see places where you can pay by transfer across the country.';

  @override
  String get trialIntroDurationTitle => '72 hours';

  @override
  String get trialIntroDurationBody => 'From activation';

  @override
  String get trialIntroAccessTitle => 'Full map';

  @override
  String get trialIntroOnlineNote =>
      'An internet connection is required to validate the trial.';

  @override
  String get trialStart => 'Start trial';

  @override
  String get trialIntroHeroSemantics => 'Three-day trial';

  @override
  String get trialModeLabel => 'Trial period';

  @override
  String trialDaysRemaining(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days remaining',
      one: '1 day remaining',
    );
    return '$_temp0';
  }

  @override
  String get trialBuy => 'Buy';

  @override
  String get upgradeDialogTitle => 'Update Paga Aquí';

  @override
  String upgradeDialogBody(
    String appName,
    String storeVersion,
    String installedVersion,
  ) {
    return 'A new version of $appName is available. Version $storeVersion is available (you have $installedVersion).';
  }

  @override
  String get upgradeDialogPrompt => 'Would you like to update now?';

  @override
  String get upgradeDialogReleaseNotes => 'Release notes';

  @override
  String get upgradeDialogIgnore => 'Ignore';

  @override
  String get upgradeDialogLater => 'Later';

  @override
  String get upgradeDialogUpdate => 'Update now';
}
