import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:paga_aqui/data/models/place/place_type.dart';
import 'package:paga_aqui/extensions/build_context_extension.dart';
import 'package:paga_aqui/features/app/widgets/primary_button.dart';
import 'package:paga_aqui/features/map/components/place_form_types/bloc/place_form_types_cubit.dart';
import 'package:paga_aqui/features/map/presentation/place_type_chip.dart';
import 'package:paga_aqui/features/map/presentation/place_type_l10n.dart';

/// Nested sheet to multi-select [PlaceType] values from the full catalog.
class PlaceTypePickerSheet extends StatelessWidget {
  const PlaceTypePickerSheet({super.key});

  static const _radius = 20.0;

  @visibleForTesting
  static const doneButtonKey = Key('placeTypePickerDone');

  static Future<void> show(BuildContext context) {
    final cubit = context.read<PlaceFormTypesCubit>();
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
          value: cubit,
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
            child: const PlaceTypePickerSheet(),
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
    final media = MediaQuery.of(context);
    final maxBodyHeight = (media.size.height - media.viewInsets.bottom - 36)
        .clamp(200.0, double.infinity);

    return Padding(
      padding: EdgeInsets.fromLTRB(28, 12, 16, 24 + media.viewInsets.bottom),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxBodyHeight),
        child: Column(
          mainAxisSize: MainAxisSize.min,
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
              l10n.placeTypesPickerTitle,
              style: textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.placeTypesPickerSubtitle,
              style: textTheme.bodySmall?.copyWith(color: colors.inputHint),
            ),
            const SizedBox(height: 16),
            Flexible(
              child: BlocBuilder<PlaceFormTypesCubit, PlaceFormTypesState>(
                builder: (context, state) {
                  return ListView(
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
                              for (final type in PlaceType.inCategory(category))
                                PlaceTypeChip(
                                  key: ValueKey('place-type-${type.wireValue}'),
                                  label: placeTypeLabel(l10n, type),
                                  selected: state.types.contains(type),
                                  onPressed: () => context
                                      .read<PlaceFormTypesCubit>()
                                      .toggled(type),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],
                    ],
                  );
                },
              ),
            ),
            PrimaryButton(
              key: doneButtonKey,
              label: l10n.placeTypesPickerDone,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}
