import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:paga_aqui/extensions/build_context_extension.dart';
import 'package:paga_aqui/features/app/widgets/app_svg_icon.dart';
import 'package:paga_aqui/generated/assets.gen.dart';

/// Floating frosted (liquid-glass style) bottom navigation bar.
class FloatingNavBar extends StatelessWidget {
  const FloatingNavBar({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.showProfileBadge = false,
  });

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final bool showProfileBadge;

  static const double height = 64;
  static const double horizontalInset = 16;
  static const double bottomInset = 12;
  static const double borderRadius = 28;
  static const double blurSigma = 48;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    final l10n = context.l10n;
    final radius = BorderRadius.circular(borderRadius);

    final destinations = [
      (
        icon: Assets.icons.navMap,
        selectedIcon: Assets.icons.navMapFilled,
        label: l10n.navMap,
      ),
      (
        icon: Assets.icons.navFavorite,
        selectedIcon: Assets.icons.navFavoriteFilled,
        label: l10n.navFavorites,
      ),
      (
        icon: Assets.icons.profilePerson,
        selectedIcon: Assets.icons.navPersonFilled,
        label: l10n.navProfile,
      ),
    ];

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: colors.navBarShadow,
            blurRadius: 32,
            spreadRadius: -4,
            offset: const Offset(0, 12),
          ),
          BoxShadow(
            color: colors.navBarShadow.withValues(alpha: 0.12),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: radius,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [colors.navBarGlass, colors.navBarGlassEnd],
              ),
              border: Border.all(color: colors.navBarBorder, width: 1),
            ),
            child: Stack(
              children: [
                // Specular top rim — liquid-glass highlight.
                Positioned(
                  left: 12,
                  right: 12,
                  top: 0,
                  height: 1.5,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(1),
                      gradient: LinearGradient(
                        colors: [
                          colors.navBarHighlight.withValues(alpha: 0),
                          colors.navBarHighlight,
                          colors.navBarHighlight.withValues(alpha: 0),
                        ],
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  height: height,
                  child: Row(
                    children: [
                      for (var i = 0; i < destinations.length; i++)
                        Expanded(
                          child: _NavItem(
                            icon: destinations[i].icon,
                            selectedIcon: destinations[i].selectedIcon,
                            label: destinations[i].label,
                            selected: selectedIndex == i,
                            showBadge: i == 2 && showProfileBadge,
                            onTap: () => onDestinationSelected(i),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.showBadge = false,
  });

  final SvgGenImage icon;
  final SvgGenImage selectedIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool showBadge;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    final color = selected ? colors.navBarSelected : colors.navBarUnselected;

    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(FloatingNavBar.borderRadius),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedScale(
              scale: selected ? 1.08 : 1,
              duration: const Duration(milliseconds: 280),
              curve: Curves.easeOutCubic,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  AppSvgIcon(
                    asset: selected ? selectedIcon : icon,
                    color: color,
                  ),
                  if (showBadge)
                    Positioned(
                      right: -2,
                      top: -1,
                      child: Semantics(
                        label: context.l10n.profileAttentionBadgeSemantics,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: colors.attentionBadge,
                            shape: BoxShape.circle,
                          ),
                          child: const SizedBox(width: 8, height: 8),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 2),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 280),
              curve: Curves.easeOutCubic,
              style:
                  (Theme.of(context).textTheme.labelSmall ?? const TextStyle())
                      .copyWith(
                        color: color,
                        fontWeight: selected
                            ? FontWeight.w600
                            : FontWeight.w500,
                      ),
              child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
          ],
        ),
      ),
    );
  }
}
