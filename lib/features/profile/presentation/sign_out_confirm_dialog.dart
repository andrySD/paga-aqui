import 'package:flutter/material.dart';
import 'package:paga_aqui/extensions/build_context_extension.dart';
import 'package:paga_aqui/features/app/dialogs/show_app_dialog.dart';

/// Confirms that the user intends to end the session before sign-out runs.
///
/// Returns `true` when confirmed, `false`/`null` when cancelled or dismissed.
class SignOutConfirmDialog {
  const SignOutConfirmDialog._();

  static Future<bool?> show(BuildContext context) {
    final l10n = context.l10n;
    return showAppDialog<bool>(
      context: context,
      useRootNavigator: true,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            l10n.authSignOutConfirmTitle,
            textAlign: TextAlign.center,
          ),
          content: Text(l10n.authSignOutConfirmMessage),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(l10n.authSignOut),
            ),
          ],
        );
      },
    );
  }
}
