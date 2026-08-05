import 'package:flutter/material.dart';

/// Primary action button with optional loading spinner.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    required this.label,
    required this.onPressed,
    super.key,
    this.isLoading = false,
    this.isDisabled = false,
    this.infiniteWidth = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isDisabled;
  final bool infiniteWidth;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final materialColors = theme.colorScheme;
    final disabled = isDisabled || isLoading || onPressed == null;

    return SizedBox(
      width: infiniteWidth ? double.infinity : null,
      height: 48,
      child: Stack(
        alignment: Alignment.center,
        children: [
          FilledButton(
            onPressed: disabled ? null : onPressed,
            style: FilledButton.styleFrom(
              minimumSize: Size(
                infiniteWidth ? double.infinity : 64,
                48,
              ),
            ),
            child: Visibility(
              visible: !isLoading,
              maintainSize: true,
              maintainAnimation: true,
              maintainState: true,
              child: Text(label),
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
