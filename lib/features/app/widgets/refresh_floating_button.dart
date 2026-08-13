import 'package:flutter/material.dart';
import 'package:paga_aqui/extensions/build_context_extension.dart';
import 'package:paga_aqui/features/app/widgets/app_svg_icon.dart';
import 'package:paga_aqui/generated/assets.gen.dart';

/// Small refresh FAB with loading spinner (shared by Map and Favorites).
class RefreshFloatingButton extends StatelessWidget {
  const RefreshFloatingButton({
    required this.heroTag,
    required this.tooltip,
    required this.isLoading,
    required this.onPressed,
    super.key,
  });

  final Object heroTag;
  final String tooltip;
  final bool isLoading;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;

    return Tooltip(
      message: tooltip,
      preferBelow: false,
      child: FloatingActionButton.small(
        heroTag: heroTag,
        onPressed: isLoading ? null : onPressed,
        child: isLoading
            ? SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: colors.markerColor,
                ),
              )
            : AppSvgIcon(
                asset: Assets.icons.refresh,
                color: Theme.of(context).colorScheme.onPrimaryContainer,
              ),
      ),
    );
  }
}
