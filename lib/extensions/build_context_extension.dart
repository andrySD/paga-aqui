import 'package:flutter/material.dart';
import 'package:paga_aqui/core/errors/app_error.dart';
import 'package:paga_aqui/core/theme/app_color_scheme.dart';
import 'package:paga_aqui/features/app/widgets/app_svg_icon.dart';
import 'package:paga_aqui/generated/assets.gen.dart';
import 'package:paga_aqui/l10n/app_localizations.dart';

extension BuildContextX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this)!;

  AppColorScheme get colorScheme => Theme.of(this).extension<AppColorScheme>()!;

  /// Maps an [AppError] wire [code] to a localized user-facing message.
  String localizeError({required String code}) {
    final error = AppError.fromCode(code);
    final strings = l10n;

    return switch (error) {
      AppError.authPopupClose => strings.errorAuthPopupClose,
      AppError.googleSignInInterrupted => strings.errorGoogleSignInInterrupted,
      AppError.googleSignInClientConfigurationError =>
        strings.errorGoogleSignInClientConfigurationError,
      AppError.googleSignInProviderConfigurationError =>
        strings.errorGoogleSignInProviderConfigurationError,
      AppError.googleSignInUiUnavailable =>
        strings.errorGoogleSignInUiUnavailable,
      AppError.userMismatch => strings.errorUserMismatch,
      AppError.overRequestRateLimit => strings.errorOverRequestRateLimit,
      AppError.sessionExpired => strings.errorSessionExpired,
      AppError.networkFailed => strings.errorNetworkFailed,
      AppError.alreadyReported => strings.reportAlreadyReported,
      AppError.contentBlockedTitle ||
      AppError.contentBlockedBoth => strings.errorContentBlockedTitle,
      AppError.contentBlockedDescription =>
        strings.errorContentBlockedDescription,
      AppError.userBanned => strings.errorUserBanned,
      AppError.deleteAccountPlacesHidden =>
        strings.errorDeleteAccountPlacesHidden,
      AppError.licenseUnpaid => strings.errorLicenseUnpaid,
      AppError.licenseNeedsApklisAuth => strings.errorLicenseNeedsApklisAuth,
      AppError.licenseUnpublished => strings.errorLicenseUnpublished,
      AppError.licensePurchaseTimeout => strings.errorLicensePurchaseTimeout,
      AppError.licensePluginError => strings.errorLicensePluginError,
      AppError.unknown => strings.errorUnknown,
    };
  }

  void showSnackbar(String text, {bool isError = false}) {
    ScaffoldMessenger.of(
      this,
    ).showAppSnackbar(text, isError: isError, colors: colorScheme);
  }
}

extension ScaffoldMessengerX on ScaffoldMessengerState {
  /// Shows the app snackbar without needing a [BuildContext] after a route pop.
  void showAppSnackbar(
    String text, {
    bool isError = false,
    AppColorScheme? colors,
  }) {
    final scheme = colors ?? AppColorScheme.light;

    hideCurrentSnackBar();
    showSnackBar(
      SnackBar(
        dismissDirection: DismissDirection.horizontal,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        backgroundColor: scheme.snackBarBackground,
        content: Row(
          children: [
            AppSvgIcon(
              asset: isError ? Assets.icons.close : Assets.icons.check,
              color: isError
                  ? scheme.snackBarErrorIcon
                  : scheme.snackBarSuccessIcon,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                text,
                style: TextStyle(color: scheme.snackBarForeground),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
