import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:paga_aqui/data/models/place/place_type.dart';
import 'package:paga_aqui/extensions/build_context_extension.dart';
import 'package:paga_aqui/features/app/widgets/app_svg_icon.dart';
import 'package:paga_aqui/features/app/widgets/attention_badge.dart';
import 'package:paga_aqui/features/map/bloc/map_bloc.dart';
import 'package:paga_aqui/features/map/presentation/place_type_l10n.dart';
import 'package:paga_aqui/generated/assets.gen.dart';

/// Top-right map control: pick a single type filter or show all markers.
class MapTypeFilterButton extends StatelessWidget {
  const MapTypeFilterButton({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MapBloc, MapState>(
      buildWhen: (previous, current) =>
          previous.typeFilter != current.typeFilter,
      builder: (context, state) {
        final l10n = context.l10n;
        final iconColor = Theme.of(context).colorScheme.onPrimaryContainer;
        final checkColor = Theme.of(context).colorScheme.primary;
        return MenuAnchor(
          builder: (context, controller, _) {
            return Stack(
              clipBehavior: Clip.none,
              children: [
                FloatingActionButton.small(
                  heroTag: 'map_type_filter',
                  tooltip: l10n.mapTypeFilterTooltip,
                  onPressed: () {
                    if (controller.isOpen) {
                      controller.close();
                    } else {
                      controller.open();
                    }
                  },
                  child: AppSvgIcon(
                    asset: Assets.icons.mapFilter,
                    color: iconColor,
                  ),
                ),
                if (state.isTypeFilterActive)
                  Positioned(
                    top: 0,
                    right: 0,
                    child: AttentionBadge(
                      semanticsLabel: l10n.mapTypeFilterActiveSemantics,
                    ),
                  ),
              ],
            );
          },
          menuChildren: [
            MenuItemButton(
              onPressed: () => context.read<MapBloc>().add(
                const MapEvent.typeFilterChanged(),
              ),
              trailingIcon: state.typeFilter == null
                  ? AppSvgIcon(
                      asset: Assets.icons.check,
                      color: checkColor,
                      size: 18,
                    )
                  : null,
              child: Text(l10n.mapTypeFilterAll),
            ),
            for (final category in PlaceTypeCategory.values)
              SubmenuButton(
                menuChildren: [
                  for (final type in PlaceType.inCategory(category))
                    MenuItemButton(
                      onPressed: () => context.read<MapBloc>().add(
                        MapEvent.typeFilterChanged(type: type),
                      ),
                      trailingIcon: state.typeFilter == type
                          ? AppSvgIcon(
                              asset: Assets.icons.check,
                              color: checkColor,
                              size: 18,
                            )
                          : null,
                      child: Text(placeTypeLabel(l10n, type)),
                    ),
                ],
                child: Text(placeCategoryLabel(l10n, category)),
              ),
          ],
        );
      },
    );
  }
}
