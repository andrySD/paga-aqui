import 'package:flutter/material.dart';
import 'package:paga_aqui/core/errors/app_error.dart';
import 'package:paga_aqui/core/theme/app_color_scheme.dart';
import 'package:paga_aqui/extensions/string_extension.dart';
import 'package:paga_aqui/l10n/app_localizations.dart';

extension BuildContextX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this)!;

  AppColorScheme get colorScheme =>
      Theme.of(this).extension<AppColorScheme>()!;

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
      AppError.invalidCredentials => strings.errorInvalidCredentials,
      AppError.emailExists || AppError.userAlreadyExists =>
        strings.errorEmailExists,
      AppError.weakPassword => strings.errorWeakPassword,
      AppError.overRequestRateLimit => strings.errorOverRequestRateLimit,
      AppError.sessionExpired => strings.errorSessionExpired,
      AppError.networkFailed => strings.errorNetworkFailed,
      AppError.unknown => strings.errorUnknown,
    };
  }

  /// Returns a localized email validation error, or `null` when valid.
  String? validateEmail(String? email, {bool isRequired = false}) {
    final value = email?.trim();
    if (isRequired) {
      if (value == null || value.isEmpty) {
        return l10n.authEmailRequired;
      }
      if (!value.isValidEmail()) {
        return l10n.authEmailInvalid;
      }
      return null;
    }

    if (value != null && value.isNotEmpty && !value.isValidEmail()) {
      return l10n.authEmailInvalid;
    }
    return null;
  }

  void showSnackbar(String text, {bool isError = false}) {
    final colors = colorScheme;
    final background =
        isError ? colors.snackBarErrorBackground : colors.snackBarBackground;
    final foreground =
        isError ? colors.snackBarErrorForeground : colors.snackBarForeground;

    ScaffoldMessenger.of(this)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            text,
            style: TextStyle(color: foreground),
          ),
          backgroundColor: background,
        ),
      );
  }
}
