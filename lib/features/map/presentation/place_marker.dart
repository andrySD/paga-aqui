import 'package:flutter/material.dart';
import 'package:paga_aqui/data/models/place/place.dart';
import 'package:paga_aqui/extensions/build_context_extension.dart';
import 'package:paga_aqui/features/app/widgets/app_svg_icon.dart';
import 'package:paga_aqui/features/map/presentation/place_details_dialog.dart';
import 'package:paga_aqui/generated/assets.gen.dart';

/// Compact map marker: title label above a pin; tap opens [PlaceDetailsDialog].
class PlaceMarker extends StatelessWidget {
  const PlaceMarker({
    required this.place,
    required this.markerColor,
    super.key,
  });

  final Place place;
  final Color markerColor;

  /// Size used by [Marker] so the pin tip aligns with [Alignment.bottomCenter].
  static const double markerWidth = 120;
  static const double markerHeight = 72;
  static const double _pinSize = 36;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => PlaceDetailsDialog.show(context, place: place),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: colors.placeLabelBackground,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: colors.placeLabelForeground.withValues(alpha: 0.16),
              ),
              boxShadow: [
                BoxShadow(
                  color: colors.navBarShadow,
                  blurRadius: 6,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              child: Text(
                place.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: textTheme.labelSmall?.copyWith(
                  color: colors.placeLabelForeground,
                  fontWeight: FontWeight.w600,
                  height: 1.2,
                ),
              ),
            ),
          ),
          const SizedBox(height: 2),
          AppSvgIcon(
            asset: Assets.icons.locationPin,
            color: markerColor,
            size: _pinSize,
          ),
        ],
      ),
    );
  }
}
