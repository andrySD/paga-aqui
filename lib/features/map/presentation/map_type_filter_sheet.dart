import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:paga_aqui/data/models/place/place_type.dart';
import 'package:paga_aqui/extensions/build_context_extension.dart';
import 'package:paga_aqui/features/app/widgets/primary_button.dart';
import 'package:paga_aqui/features/map/bloc/map_bloc.dart';
import 'package:paga_aqui/features/map/presentation/place_type_chip.dart';
import 'package:paga_aqui/features/map/presentation/place_type_l10n.dart';

/// Grouped catalog to toggle map type filters one by one.
class MapTypeFilterSheet extends StatelessWidget {
  const MapTypeFilterSheet({super.key});

  static const _radius = 20.0;

  @visibleForTesting
  static const doneButtonKey = Key('mapTypeFilterDone');

  @visibleForTesting
  static const clearButtonKey = Key('mapTypeFilterClear');

  @visibleForTesting
  static const footerKey = Key('mapTypeFilterFooter');

  static Future<void> show(BuildContext context) {
    final bloc = context.read<MapBloc>();
    final colors = context.colorScheme;

    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      useRootNavigator: true,
      elevation: 8,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(_radius)),
      ),
      builder: (sheetContext) {
        return BlocProvider.value(
          value: bloc,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Theme.of(sheetContext).colorScheme.surface,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(_radius),
              ),
              boxShadow: [
                BoxShadow(
                  color: colors.navBarShadow,
                  blurRadius: 16,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: const MapTypeFilterSheet(),
          ),
        );
      },
    );
  }

  void _toggle(BuildContext context, PlaceType type) {
    context.read<MapBloc>().add(MapEvent.typeFilterToggled(type: type));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final materialColors = Theme.of(context).colorScheme;
    final media = MediaQuery.of(context);
    final availableHeight = media.size.height - media.viewInsets.bottom;
    final sheetHeight = (availableHeight * 0.9).clamp(200.0, availableHeight);

    return SizedBox(
      height: sheetHeight,
      child: Padding(
        padding: EdgeInsets.fromLTRB(28, 12, 16, 24 + media.viewInsets.bottom),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: colors.inputHint.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Text(
              l10n.mapTypeFilterSheetTitle,
              style: textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.mapTypeFilterSheetSubtitle,
              style: textTheme.bodySmall?.copyWith(color: colors.inputHint),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: BlocBuilder<MapBloc, MapState>(
                buildWhen: (previous, current) =>
                    previous.typeFilter != current.typeFilter,
                builder: (context, state) {
                  final selected = state.typeFilter;
                  return SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final category in PlaceTypeCategory.values) ...[
                          Text(
                            placeCategoryLabel(l10n, category),
                            style: textTheme.titleSmall?.copyWith(
                              color: colors.inputLabel,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Padding(
                            padding: const EdgeInsets.all(
                              PlaceTypeChip.shadowBleed,
                            ),
                            child: Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                for (final type in PlaceType.inCategory(
                                  category,
                                ))
                                  PlaceTypeChip(
                                    key: ValueKey(
                                      'map-filter-type-${type.wireValue}',
                                    ),
                                    label: placeTypeLabel(l10n, type),
                                    selected: selected.contains(type),
                                    onPressed: () => _toggle(context, type),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                        ],
                      ],
                    ),
                  );
                },
              ),
            ),
            ColoredBox(
              key: footerKey,
              color: materialColors.surface,
              child: Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    PrimaryButton(
                      key: doneButtonKey,
                      label: l10n.placeTypesPickerDone,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    const SizedBox(height: 8),
                    BlocBuilder<MapBloc, MapState>(
                      buildWhen: (previous, current) =>
                          previous.isTypeFilterActive !=
                          current.isTypeFilterActive,
                      builder: (context, state) {
                        return TextButton(
                          key: clearButtonKey,
                          onPressed: state.isTypeFilterActive
                              ? () => context.read<MapBloc>().add(
                                  const MapEvent.typeFilterCleared(),
                                )
                              : null,
                          child: Text(l10n.mapTypeFilterClear),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
