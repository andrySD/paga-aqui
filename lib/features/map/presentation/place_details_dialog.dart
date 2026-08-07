import 'package:flutter/material.dart';
import 'package:paga_aqui/data/models/place/place.dart';
import 'package:paga_aqui/extensions/build_context_extension.dart';
import 'package:paga_aqui/features/app/widgets/primary_button.dart';

/// Animated dialog showing place title and description.
class PlaceDetailsDialog extends StatelessWidget {
  const PlaceDetailsDialog({required this.place, super.key});

  final Place place;

  static const _radius = 20.0;
  static const _animationDuration = Duration(milliseconds: 220);

  static Future<void> show(BuildContext context, {required Place place}) {
    final barrierColor = context.colorScheme.modalBarrier;

    return showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: barrierColor,
      transitionDuration: _animationDuration,
      pageBuilder: (dialogContext, animation, secondaryAnimation) {
        return PlaceDetailsDialog(place: place);
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.92, end: 1).animate(curved),
            child: child,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final materialColors = Theme.of(context).colorScheme;
    final description = place.description.trim();

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: Material(
          color: materialColors.surface,
          elevation: 8,
          shadowColor: colors.navBarShadow,
          borderRadius: BorderRadius.circular(_radius),
          clipBehavior: Clip.antiAlias,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  place.title,
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (description.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    description,
                    style: textTheme.bodyLarge?.copyWith(
                      color: colors.inputLabel,
                    ),
                  ),
                ],
                const SizedBox(height: 28),
                PrimaryButton(
                  label: l10n.close,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
