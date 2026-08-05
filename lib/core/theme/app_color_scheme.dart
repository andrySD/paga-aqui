import 'package:flutter/material.dart';

@immutable
class AppColorScheme extends ThemeExtension<AppColorScheme> {
  const AppColorScheme({
    required this.mapLoadingBackground,
    required this.tileErrorContainer,
    required this.onTileError,
    required this.markerColor,
    required this.snackBarBackground,
    required this.snackBarForeground,
    required this.snackBarErrorBackground,
    required this.snackBarErrorForeground,
  });

  final Color mapLoadingBackground;
  final Color tileErrorContainer;
  final Color onTileError;
  final Color markerColor;
  final Color snackBarBackground;
  final Color snackBarForeground;
  final Color snackBarErrorBackground;
  final Color snackBarErrorForeground;

  static const light = AppColorScheme(
    mapLoadingBackground: Color(0xFFE8EEF2),
    tileErrorContainer: Color(0xFFF9DEDC),
    onTileError: Color(0xFF410E0B),
    markerColor: Color(0xFF1565C0),
    snackBarBackground: Color(0xFF322F35),
    snackBarForeground: Color(0xFFF5EFF7),
    snackBarErrorBackground: Color(0xFFF9DEDC),
    snackBarErrorForeground: Color(0xFF410E0B),
  );

  static const dark = AppColorScheme(
    mapLoadingBackground: Color(0xFF1C1B1F),
    tileErrorContainer: Color(0xFF8C1D18),
    onTileError: Color(0xFFF9DEDC),
    markerColor: Color(0xFF90CAF9),
    snackBarBackground: Color(0xFFE6E1E5),
    snackBarForeground: Color(0xFF1C1B1F),
    snackBarErrorBackground: Color(0xFF8C1D18),
    snackBarErrorForeground: Color(0xFFF9DEDC),
  );

  @override
  AppColorScheme copyWith({
    Color? mapLoadingBackground,
    Color? tileErrorContainer,
    Color? onTileError,
    Color? markerColor,
    Color? snackBarBackground,
    Color? snackBarForeground,
    Color? snackBarErrorBackground,
    Color? snackBarErrorForeground,
  }) {
    return AppColorScheme(
      mapLoadingBackground: mapLoadingBackground ?? this.mapLoadingBackground,
      tileErrorContainer: tileErrorContainer ?? this.tileErrorContainer,
      onTileError: onTileError ?? this.onTileError,
      markerColor: markerColor ?? this.markerColor,
      snackBarBackground: snackBarBackground ?? this.snackBarBackground,
      snackBarForeground: snackBarForeground ?? this.snackBarForeground,
      snackBarErrorBackground:
          snackBarErrorBackground ?? this.snackBarErrorBackground,
      snackBarErrorForeground:
          snackBarErrorForeground ?? this.snackBarErrorForeground,
    );
  }

  @override
  AppColorScheme lerp(ThemeExtension<AppColorScheme>? other, double t) {
    if (other is! AppColorScheme) return this;
    return AppColorScheme(
      mapLoadingBackground:
          Color.lerp(mapLoadingBackground, other.mapLoadingBackground, t)!,
      tileErrorContainer:
          Color.lerp(tileErrorContainer, other.tileErrorContainer, t)!,
      onTileError: Color.lerp(onTileError, other.onTileError, t)!,
      markerColor: Color.lerp(markerColor, other.markerColor, t)!,
      snackBarBackground:
          Color.lerp(snackBarBackground, other.snackBarBackground, t)!,
      snackBarForeground:
          Color.lerp(snackBarForeground, other.snackBarForeground, t)!,
      snackBarErrorBackground: Color.lerp(
        snackBarErrorBackground,
        other.snackBarErrorBackground,
        t,
      )!,
      snackBarErrorForeground: Color.lerp(
        snackBarErrorForeground,
        other.snackBarErrorForeground,
        t,
      )!,
    );
  }
}
