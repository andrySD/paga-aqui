import 'package:flutter/material.dart';
import 'package:paga_aqui/features/app/widgets/app_svg_icon.dart';
import 'package:paga_aqui/generated/assets.gen.dart';

/// Primary action button with optional loading spinner.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    required this.label,
    required this.onPressed,
    super.key,
    this.icon,
    this.iconKey,
    this.isLoading = false,
    this.isDisabled = false,
    this.infiniteWidth = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final SvgGenImage? icon;
  final Key? iconKey;
  final bool isLoading;
  final bool isDisabled;
  final bool infiniteWidth;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final materialColors = theme.colorScheme;
    final disabled = isDisabled || isLoading || onPressed == null;
    final iconColor = disabled
        ? materialColors.onSurface.withValues(alpha: 0.38)
        : materialColors.onPrimary;

    final labelChild = icon == null
        ? Text(label)
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppSvgIcon(
                key: iconKey,
                asset: icon!,
                color: iconColor,
                size: 20,
              ),
              const SizedBox(width: 8),
              Flexible(child: Text(label)),
            ],
          );

    return SizedBox(
      width: infiniteWidth ? double.infinity : null,
      height: 48,
      child: Stack(
        alignment: Alignment.center,
        children: [
          FilledButton(
            onPressed: disabled ? null : onPressed,
            style: FilledButton.styleFrom(
              minimumSize: Size(infiniteWidth ? double.infinity : 64, 48),
            ),
            child: Visibility(
              visible: !isLoading,
              maintainSize: true,
              maintainAnimation: true,
              maintainState: true,
              child: labelChild,
            ),
          ),
          if (isLoading)
            SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: materialColors.onPrimary,
              ),
            ),
        ],
      ),
    );
  }
}
