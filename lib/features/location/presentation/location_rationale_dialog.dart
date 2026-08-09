import 'package:flutter/material.dart';
import 'package:paga_aqui/extensions/build_context_extension.dart';

/// Explains why location is needed BEFORE the OS permission prompt.
///
/// Returns `true` when the user chooses to continue, `false`/`null` otherwise.
class LocationRationaleDialog {
  const LocationRationaleDialog._();

  static Future<bool?> show(BuildContext context) {
    final l10n = context.l10n;
    return showDialog<bool>(
      context: context,
      barrierColor: context.colorScheme.modalBarrier,
      builder: (dialogContext) {
        return AlertDialog(
          icon: const Icon(Icons.my_location),
          title: Text(l10n.locationRationaleTitle),
          content: Text(l10n.locationRationaleBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(l10n.locationRationaleContinue),
            ),
          ],
        );
      },
    );
  }
}
