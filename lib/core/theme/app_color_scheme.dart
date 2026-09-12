import 'package:flutter/material.dart';

@immutable
class AppColorScheme extends ThemeExtension<AppColorScheme> {
  const AppColorScheme({
    required this.mapLoadingBackground,
    required this.tileErrorContainer,
    required this.onTileError,
    required this.markerColor,
    required this.markerOutline,
    required this.userLocation,
    required this.userLocationRing,
    required this.placeLabelBackground,
    required this.placeLabelForeground,
    required this.modalBarrier,
    required this.snackBarBackground,
    required this.snackBarForeground,
    required this.snackBarSuccessIcon,
    required this.snackBarErrorIcon,
    required this.attentionBadge,
    required this.navBarGlass,
    required this.navBarGlassEnd,
    required this.navBarBorder,
    required this.navBarHighlight,
    required this.navBarSelected,
    required this.navBarUnselected,
    required this.navBarShadow,
    required this.inputFill,
    required this.inputBorder,
    required this.inputFocusedBorder,
    required this.inputHint,
    required this.inputLabel,
    required this.trialBannerStart,
    required this.trialBannerEnd,
    required this.onTrialBanner,
    required this.trialBannerButton,
    required this.onTrialBannerButton,
    required this.trialIntroCard,
    required this.trialIntroAccent,
    required this.scrollbarThumb,
    required this.scrollbarTrack,
  });

  final Color mapLoadingBackground;
  final Color tileErrorContainer;
  final Color onTileError;
  final Color markerColor;
  final Color markerOutline;

  /// Filled "blue dot" for the user's current position.
  final Color userLocation;

  /// Outline ring around the user-location dot (keeps it visible on any tile).
  final Color userLocationRing;
  final Color placeLabelBackground;
  final Color placeLabelForeground;
  final Color modalBarrier;
  final Color snackBarBackground;
  final Color snackBarForeground;
  final Color snackBarSuccessIcon;
  final Color snackBarErrorIcon;
  final Color attentionBadge;
  final Color navBarGlass;
  final Color navBarGlassEnd;
  final Color navBarBorder;
  final Color navBarHighlight;
  final Color navBarSelected;
  final Color navBarUnselected;
  final Color navBarShadow;
  final Color inputFill;
  final Color inputBorder;
  final Color inputFocusedBorder;
  final Color inputHint;
  final Color inputLabel;
  final Color trialBannerStart;
  final Color trialBannerEnd;
  final Color onTrialBanner;
  final Color trialBannerButton;
  final Color onTrialBannerButton;
  final Color trialIntroCard;
  final Color trialIntroAccent;
  final Color scrollbarThumb;
  final Color scrollbarTrack;

  static const light = AppColorScheme(
    mapLoadingBackground: Color(0xFFE8EEF2),
    tileErrorContainer: Color(0xFFF9DEDC),
    onTileError: Color(0xFF410E0B),
    markerColor: Color(0xFF1E88E5),
    markerOutline: Color(0xFFFFFFFF),
    userLocation: Color(0xFF1A73E8),
    userLocationRing: Color(0xFFFFFFFF),
    placeLabelBackground: Color(0xFFFFFFFF),
    placeLabelForeground: Color(0xFF1C1B1F),
    modalBarrier: Color(0x8A000000),
    snackBarBackground: Color(0xFF322F35),
    snackBarForeground: Color(0xFFFFFFFF),
    snackBarSuccessIcon: Color(0xFF4CAF50),
    snackBarErrorIcon: Color(0xFFEF5350),
    attentionBadge: Color(0xFFE53935),
    navBarGlass: Color(0x66FFFFFF),
    navBarGlassEnd: Color(0x3DFFFFFF),
    navBarBorder: Color(0x66FFFFFF),
    navBarHighlight: Color(0xB3FFFFFF),
    navBarSelected: Color(0xFF1E88E5),
    navBarUnselected: Color(0xFF5F6368),
    navBarShadow: Color(0x28000000),
    inputFill: Color(0xFFF3F5F7),
    inputBorder: Color(0xFFE0E3E7),
    inputFocusedBorder: Color(0xFF1E88E5),
    inputHint: Color(0xFF8A9199),
    inputLabel: Color(0xFF3C4450),
    trialBannerStart: Color(0xFF0B3D6E),
    trialBannerEnd: Color(0xFF1565C0),
    onTrialBanner: Color(0xFFFFFFFF),
    trialBannerButton: Color(0xFFFFD166),
    onTrialBannerButton: Color(0xFF19324D),
    trialIntroCard: Color(0xFFEAF4FF),
    trialIntroAccent: Color(0xFF1565C0),
    scrollbarThumb: Color(0x991E88E5),
    scrollbarTrack: Color(0x33E0E3E7),
  );

  static const dark = AppColorScheme(
    mapLoadingBackground: Color(0xFF1C1B1F),
    tileErrorContainer: Color(0xFF8C1D18),
    onTileError: Color(0xFFF9DEDC),
    markerColor: Color(0xFF90CAF9),
    markerOutline: Color(0xFFFFFFFF),
    userLocation: Color(0xFF8AB4F8),
    userLocationRing: Color(0xFFFFFFFF),
    placeLabelBackground: Color(0xFF121316),
    placeLabelForeground: Color(0xFFE3E5E8),
    modalBarrier: Color(0x8A000000),
    snackBarBackground: Color(0xFF322F35),
    snackBarForeground: Color(0xFFFFFFFF),
    snackBarSuccessIcon: Color(0xFF4CAF50),
    snackBarErrorIcon: Color(0xFFEF5350),
    attentionBadge: Color(0xFFEF5350),
    navBarGlass: Color(0x592B2D31),
    navBarGlassEnd: Color(0x332B2D31),
    navBarBorder: Color(0x40FFFFFF),
    navBarHighlight: Color(0x59FFFFFF),
    navBarSelected: Color(0xFF90CAF9),
    navBarUnselected: Color(0xFFB0B3B8),
    navBarShadow: Color(0x59000000),
    inputFill: Color(0xFF2B2D31),
    inputBorder: Color(0xFF3F4349),
    inputFocusedBorder: Color(0xFF90CAF9),
    inputHint: Color(0xFF9AA0A6),
    inputLabel: Color(0xFFE3E5E8),
    trialBannerStart: Color(0xFF102A43),
    trialBannerEnd: Color(0xFF1E4F7A),
    onTrialBanner: Color(0xFFF4F8FC),
    trialBannerButton: Color(0xFFFFD166),
    onTrialBannerButton: Color(0xFF1B2430),
    trialIntroCard: Color(0xFF17283A),
    trialIntroAccent: Color(0xFF90CAF9),
    scrollbarThumb: Color(0x9990CAF9),
    scrollbarTrack: Color(0x333F4349),
  );

  @override
  AppColorScheme copyWith({
    Color? mapLoadingBackground,
    Color? tileErrorContainer,
    Color? onTileError,
    Color? markerColor,
    Color? markerOutline,
    Color? userLocation,
    Color? userLocationRing,
    Color? placeLabelBackground,
    Color? placeLabelForeground,
    Color? modalBarrier,
    Color? snackBarBackground,
    Color? snackBarForeground,
    Color? snackBarSuccessIcon,
    Color? snackBarErrorIcon,
    Color? attentionBadge,
    Color? navBarGlass,
    Color? navBarGlassEnd,
    Color? navBarBorder,
    Color? navBarHighlight,
    Color? navBarSelected,
    Color? navBarUnselected,
    Color? navBarShadow,
    Color? inputFill,
    Color? inputBorder,
    Color? inputFocusedBorder,
    Color? inputHint,
    Color? inputLabel,
    Color? trialBannerStart,
    Color? trialBannerEnd,
    Color? onTrialBanner,
    Color? trialBannerButton,
    Color? onTrialBannerButton,
    Color? trialIntroCard,
    Color? trialIntroAccent,
    Color? scrollbarThumb,
    Color? scrollbarTrack,
  }) {
    return AppColorScheme(
      mapLoadingBackground: mapLoadingBackground ?? this.mapLoadingBackground,
      tileErrorContainer: tileErrorContainer ?? this.tileErrorContainer,
      onTileError: onTileError ?? this.onTileError,
      markerColor: markerColor ?? this.markerColor,
      markerOutline: markerOutline ?? this.markerOutline,
      userLocation: userLocation ?? this.userLocation,
      userLocationRing: userLocationRing ?? this.userLocationRing,
      placeLabelBackground: placeLabelBackground ?? this.placeLabelBackground,
      placeLabelForeground: placeLabelForeground ?? this.placeLabelForeground,
      modalBarrier: modalBarrier ?? this.modalBarrier,
      snackBarBackground: snackBarBackground ?? this.snackBarBackground,
      snackBarForeground: snackBarForeground ?? this.snackBarForeground,
      snackBarSuccessIcon: snackBarSuccessIcon ?? this.snackBarSuccessIcon,
      snackBarErrorIcon: snackBarErrorIcon ?? this.snackBarErrorIcon,
      attentionBadge: attentionBadge ?? this.attentionBadge,
      navBarGlass: navBarGlass ?? this.navBarGlass,
      navBarGlassEnd: navBarGlassEnd ?? this.navBarGlassEnd,
      navBarBorder: navBarBorder ?? this.navBarBorder,
      navBarHighlight: navBarHighlight ?? this.navBarHighlight,
      navBarSelected: navBarSelected ?? this.navBarSelected,
      navBarUnselected: navBarUnselected ?? this.navBarUnselected,
      navBarShadow: navBarShadow ?? this.navBarShadow,
      inputFill: inputFill ?? this.inputFill,
      inputBorder: inputBorder ?? this.inputBorder,
      inputFocusedBorder: inputFocusedBorder ?? this.inputFocusedBorder,
      inputHint: inputHint ?? this.inputHint,
      inputLabel: inputLabel ?? this.inputLabel,
      trialBannerStart: trialBannerStart ?? this.trialBannerStart,
      trialBannerEnd: trialBannerEnd ?? this.trialBannerEnd,
      onTrialBanner: onTrialBanner ?? this.onTrialBanner,
      trialBannerButton: trialBannerButton ?? this.trialBannerButton,
      onTrialBannerButton: onTrialBannerButton ?? this.onTrialBannerButton,
      trialIntroCard: trialIntroCard ?? this.trialIntroCard,
      trialIntroAccent: trialIntroAccent ?? this.trialIntroAccent,
      scrollbarThumb: scrollbarThumb ?? this.scrollbarThumb,
      scrollbarTrack: scrollbarTrack ?? this.scrollbarTrack,
    );
  }

  @override
  AppColorScheme lerp(ThemeExtension<AppColorScheme>? other, double t) {
    if (other is! AppColorScheme) return this;
    return AppColorScheme(
      mapLoadingBackground: Color.lerp(
        mapLoadingBackground,
        other.mapLoadingBackground,
        t,
      )!,
      tileErrorContainer: Color.lerp(
        tileErrorContainer,
        other.tileErrorContainer,
        t,
      )!,
      onTileError: Color.lerp(onTileError, other.onTileError, t)!,
      markerColor: Color.lerp(markerColor, other.markerColor, t)!,
      markerOutline: Color.lerp(markerOutline, other.markerOutline, t)!,
      userLocation: Color.lerp(userLocation, other.userLocation, t)!,
      userLocationRing: Color.lerp(
        userLocationRing,
        other.userLocationRing,
        t,
      )!,
      placeLabelBackground: Color.lerp(
        placeLabelBackground,
        other.placeLabelBackground,
        t,
      )!,
      placeLabelForeground: Color.lerp(
        placeLabelForeground,
        other.placeLabelForeground,
        t,
      )!,
      modalBarrier: Color.lerp(modalBarrier, other.modalBarrier, t)!,
      snackBarBackground: Color.lerp(
        snackBarBackground,
        other.snackBarBackground,
        t,
      )!,
      snackBarForeground: Color.lerp(
        snackBarForeground,
        other.snackBarForeground,
        t,
      )!,
      snackBarSuccessIcon: Color.lerp(
        snackBarSuccessIcon,
        other.snackBarSuccessIcon,
        t,
      )!,
      snackBarErrorIcon: Color.lerp(
        snackBarErrorIcon,
        other.snackBarErrorIcon,
        t,
      )!,
      attentionBadge: Color.lerp(attentionBadge, other.attentionBadge, t)!,
      navBarGlass: Color.lerp(navBarGlass, other.navBarGlass, t)!,
      navBarGlassEnd: Color.lerp(navBarGlassEnd, other.navBarGlassEnd, t)!,
      navBarBorder: Color.lerp(navBarBorder, other.navBarBorder, t)!,
      navBarHighlight: Color.lerp(navBarHighlight, other.navBarHighlight, t)!,
      navBarSelected: Color.lerp(navBarSelected, other.navBarSelected, t)!,
      navBarUnselected: Color.lerp(
        navBarUnselected,
        other.navBarUnselected,
        t,
      )!,
      navBarShadow: Color.lerp(navBarShadow, other.navBarShadow, t)!,
      inputFill: Color.lerp(inputFill, other.inputFill, t)!,
      inputBorder: Color.lerp(inputBorder, other.inputBorder, t)!,
      inputFocusedBorder: Color.lerp(
        inputFocusedBorder,
        other.inputFocusedBorder,
        t,
      )!,
      inputHint: Color.lerp(inputHint, other.inputHint, t)!,
      inputLabel: Color.lerp(inputLabel, other.inputLabel, t)!,
      trialBannerStart: Color.lerp(
        trialBannerStart,
        other.trialBannerStart,
        t,
      )!,
      trialBannerEnd: Color.lerp(trialBannerEnd, other.trialBannerEnd, t)!,
      onTrialBanner: Color.lerp(onTrialBanner, other.onTrialBanner, t)!,
      trialBannerButton: Color.lerp(
        trialBannerButton,
        other.trialBannerButton,
        t,
      )!,
      onTrialBannerButton: Color.lerp(
        onTrialBannerButton,
        other.onTrialBannerButton,
        t,
      )!,
      trialIntroCard: Color.lerp(trialIntroCard, other.trialIntroCard, t)!,
      trialIntroAccent: Color.lerp(
        trialIntroAccent,
        other.trialIntroAccent,
        t,
      )!,
      scrollbarThumb: Color.lerp(scrollbarThumb, other.scrollbarThumb, t)!,
      scrollbarTrack: Color.lerp(scrollbarTrack, other.scrollbarTrack, t)!,
    );
  }

  /// Shared [ScrollbarThemeData] for light/dark [ThemeData].
  ScrollbarThemeData get scrollbarTheme => ScrollbarThemeData(
    thumbColor: WidgetStatePropertyAll(scrollbarThumb),
    trackColor: WidgetStatePropertyAll(scrollbarTrack),
    trackBorderColor: const WidgetStatePropertyAll(Color(0x00000000)),
    thickness: const WidgetStatePropertyAll(4),
    radius: const Radius.circular(8),
    crossAxisMargin: 6,
    mainAxisMargin: 8,
    minThumbLength: 32,
  );
}
