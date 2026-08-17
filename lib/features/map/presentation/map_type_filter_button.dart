import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:paga_aqui/extensions/build_context_extension.dart';
import 'package:paga_aqui/features/app/widgets/app_svg_icon.dart';
import 'package:paga_aqui/features/app/widgets/attention_badge.dart';
import 'package:paga_aqui/features/map/bloc/map_bloc.dart';
import 'package:paga_aqui/features/map/presentation/map_type_filter_sheet.dart';
import 'package:paga_aqui/generated/assets.gen.dart';

/// Top-right map control: opens the type-filter sheet.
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
        return Stack(
          clipBehavior: Clip.none,
          children: [
            FloatingActionButton.small(
              heroTag: 'map_type_filter',
              tooltip: l10n.mapTypeFilterTooltip,
              onPressed: () => MapTypeFilterSheet.show(context),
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
    );
  }
}
