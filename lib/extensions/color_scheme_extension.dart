import 'package:flutter/material.dart';
import 'package:paga_aqui/core/theme/app_color_scheme.dart';

extension AppColorSchemeX on BuildContext {
  AppColorScheme get colorScheme =>
      Theme.of(this).extension<AppColorScheme>()!;
}
