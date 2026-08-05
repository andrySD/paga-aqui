import 'package:flutter/material.dart';
import 'package:paga_aqui/extensions/color_scheme_extension.dart';

extension SnackbarX on BuildContext {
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
