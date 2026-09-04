import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:paga_aqui/core/share/app_share.dart';
import 'package:paga_aqui/data/models/place/place.dart';
import 'package:paga_aqui/data/repositories/places/places_repository.dart';
import 'package:paga_aqui/extensions/build_context_extension.dart';
import 'package:paga_aqui/features/app/di_container.dart';
import 'package:paga_aqui/features/app/dialogs/show_app_dialog.dart';
import 'package:paga_aqui/features/app/navigation/app_routes.dart';
import 'package:paga_aqui/features/app/widgets/app_svg_icon.dart';
import 'package:paga_aqui/features/app/widgets/primary_button.dart';
import 'package:paga_aqui/features/auth/bloc/auth_bloc.dart';
import 'package:paga_aqui/features/favorites/bloc/favorites_bloc.dart';
import 'package:paga_aqui/features/map/bloc/place_report_cubit.dart';
import 'package:paga_aqui/features/map/bloc/place_share_cubit.dart';
import 'package:paga_aqui/features/map/presentation/place_type_chip.dart';
import 'package:paga_aqui/features/map/presentation/place_type_l10n.dart';
import 'package:paga_aqui/generated/assets.gen.dart';

/// Bottom sheet showing place title, types, and description, with favorite + report.
class PlaceDetailsSheet extends StatelessWidget {
  const PlaceDetailsSheet({required this.place, super.key});

  final Place place;

  static const _radius = 20.0;

  @visibleForTesting
  static const dragHandleKey = Key('placeDetailsSheetDragHandle');

  static Future<void> show(
    BuildContext context, {
    required Place place,
    PlacesRepository? repository,
    AppShare? appShare,
  }) {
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
        return MultiBlocProvider(
          providers: [
            BlocProvider(
              create: (_) =>
                  PlaceReportCubit(repository ?? di<PlacesRepository>()),
            ),
            BlocProvider(
              create: (_) => PlaceShareCubit(
                appShare ??
                    (di.isRegistered<AppShare>()
                        ? di<AppShare>()
                        : const SharePlusAppShare()),
              ),
            ),
          ],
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
            child: PlaceDetailsSheet(place: place),
          ),
        );
      },
    );
  }

  void _onFavoritePressed(BuildContext context) {
    final isAuthenticated = context.read<AuthBloc>().state.isAuthenticated;
    if (!isAuthenticated) {
      const AuthRoute().push(context);
      return;
    }
    context.read<FavoritesBloc>().add(
      FavoritesEvent.toggleRequested(placeId: place.id),
    );
  }

  Future<void> _onReportPressed(BuildContext context) async {
    final authState = context.read<AuthBloc>().state;
    final colors = context.colorScheme;
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);

    if (!authState.isAuthenticated) {
      messenger.showAppSnackbar(
        l10n.reportSignInRequired,
        isError: true,
        colors: colors,
      );
      // Skip navigation when no GoRouter (e.g. isolated widget tests).
      if (GoRouter.maybeOf(context) != null) {
        const AuthRoute().push(context);
      }
      return;
    }

    final userId = authState.user?.id;
    if (userId != null && userId == place.createdBy) {
      messenger.showAppSnackbar(
        l10n.reportOwnPlace,
        isError: true,
        colors: colors,
      );
      return;
    }

    final cubit = context.read<PlaceReportCubit>();
    final confirmed = await _confirmReport(context);
    if (confirmed != true) return;

    cubit.report(place.id);
  }

  Future<bool?> _confirmReport(BuildContext context) {
    final l10n = context.l10n;
    return showAppDialog<bool>(
      context: context,
      useRootNavigator: true,
      builder: (dialogContext) {
        return _matchedDialog(
          dialogContext,
          title: l10n.reportConfirmTitle,
          message: l10n.reportConfirmMessage,
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.cancel),
            ),
            const SizedBox(width: 8),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(l10n.reportConfirmAction),
            ),
          ],
        );
      },
    );
  }

  /// Compact nested dialog used for report confirm (not the details sheet).
  Widget _matchedDialog(
    BuildContext context, {
    required String title,
    required String message,
    required List<Widget> actions,
  }) {
    final textTheme = Theme.of(context).textTheme;
    final materialColors = Theme.of(context).colorScheme;
    final colors = context.colorScheme;

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      backgroundColor: materialColors.surface,
      shadowColor: colors.navBarShadow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(_radius),
      ),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                title,
                textAlign: TextAlign.center,
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                message,
                style: textTheme.bodyMedium?.copyWith(color: colors.inputLabel),
              ),
              const SizedBox(height: 20),
              Row(mainAxisAlignment: MainAxisAlignment.end, children: actions),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final materialColors = Theme.of(context).colorScheme;
    final description = place.description.trim();
    final userId = context.select<AuthBloc, String?>((b) => b.state.user?.id);
    final isOwnPlace = userId != null && userId == place.createdBy;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return MultiBlocListener(
      listeners: [
        BlocListener<FavoritesBloc, FavoritesState>(
          listenWhen: (previous, current) {
            if (current.togglingPlaceId != place.id) return false;
            final wasLoading = previous.toggle.isLoading;
            final nowDone = current.toggle.isData || current.toggle.isError;
            return wasLoading && nowDone;
          },
          listener: (context, state) {
            final toggle = state.toggle;
            context.read<FavoritesBloc>().add(
              const FavoritesEvent.toggleHandled(),
            );

            if (!toggle.isError && !toggle.isData) return;

            final message = toggle.isError
                ? (toggle.errorCode.isNotEmpty
                      ? context.localizeError(code: toggle.errorCode)
                      : l10n.favoriteToggleError)
                : (state.toggleAdded
                      ? l10n.favoriteAddSuccess
                      : l10n.favoriteRemoveSuccess);

            // Close first so the snackbar is not covered by the sheet barrier.
            final messenger = ScaffoldMessenger.of(context);
            final colors = context.colorScheme;
            Navigator.of(context).pop();
            messenger.showAppSnackbar(
              message,
              isError: toggle.isError,
              colors: colors,
            );
          },
        ),
        BlocListener<PlaceReportCubit, PlaceReportState>(
          listenWhen: (previous, current) {
            final wasLoading = previous.report.isLoading;
            final nowDone = current.report.isData || current.report.isError;
            return wasLoading && nowDone;
          },
          listener: (context, state) {
            final report = state.report;
            context.read<PlaceReportCubit>().handled();

            if (!report.isError && !report.isData) return;

            final message = report.isError
                ? (report.errorCode.isNotEmpty
                      ? context.localizeError(code: report.errorCode)
                      : l10n.reportError)
                : l10n.reportSuccess;

            final messenger = ScaffoldMessenger.of(context);
            final colors = context.colorScheme;
            Navigator.of(context).pop();
            messenger.showAppSnackbar(
              message,
              isError: report.isError,
              colors: colors,
            );
          },
        ),
        BlocListener<PlaceShareCubit, PlaceShareState>(
          listenWhen: (previous, current) =>
              !previous.shareFailure && current.shareFailure,
          listener: (context, state) {
            context.read<PlaceShareCubit>().shareFailureHandled();
            final messenger = ScaffoldMessenger.of(context);
            final colors = context.colorScheme;
            Navigator.of(context).pop();
            messenger.showAppSnackbar(
              l10n.placeShareError,
              isError: true,
              colors: colors,
            );
          },
        ),
      ],
      child: Padding(
        padding: EdgeInsets.fromLTRB(28, 12, 28, 24 + bottomInset),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  key: dragHandleKey,
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: colors.inputHint.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              if (place.needsCreatorAttention) ...[
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.attentionBadge.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: colors.attentionBadge.withValues(alpha: 0.28),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppSvgIcon(
                          asset: Assets.icons.flagFilled,
                          size: 18,
                          color: colors.attentionBadge,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            l10n.placeReportedIndicator,
                            style: textTheme.bodyMedium?.copyWith(
                              color: colors.attentionBadge,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Text(
                      place.title,
                      style: textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  BlocBuilder<PlaceShareCubit, PlaceShareState>(
                    buildWhen: (previous, current) =>
                        previous.isSharing != current.isSharing,
                    builder: (context, state) {
                      return IconButton(
                        tooltip: l10n.placeShareTooltip,
                        onPressed: state.isSharing
                            ? null
                            : () => context.read<PlaceShareCubit>().share(
                                place,
                                l10n,
                              ),
                        icon: state.isSharing
                            ? SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: materialColors.primary,
                                ),
                              )
                            : AppSvgIcon(
                                asset: Assets.icons.share,
                                color: materialColors.onSurfaceVariant,
                              ),
                      );
                    },
                  ),
                  if (!isOwnPlace)
                    BlocBuilder<PlaceReportCubit, PlaceReportState>(
                      buildWhen: (previous, current) =>
                          previous.report.isLoading != current.report.isLoading,
                      builder: (context, reportState) {
                        final loading = reportState.report.isLoading;
                        return IconButton(
                          tooltip: l10n.reportPlaceTooltip,
                          onPressed: loading
                              ? null
                              : () => _onReportPressed(context),
                          icon: loading
                              ? SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: materialColors.error,
                                  ),
                                )
                              : AppSvgIcon(
                                  asset: Assets.icons.flag,
                                  color: materialColors.onSurfaceVariant,
                                ),
                        );
                      },
                    ),
                  BlocBuilder<FavoritesBloc, FavoritesState>(
                    buildWhen: (previous, current) =>
                        previous.isFavorite(place.id) !=
                            current.isFavorite(place.id) ||
                        previous.toggle.isLoading != current.toggle.isLoading ||
                        previous.togglingPlaceId != current.togglingPlaceId,
                    builder: (context, state) {
                      final isFavorite = state.isFavorite(place.id);
                      final loading =
                          state.toggle.isLoading &&
                          state.togglingPlaceId == place.id;
                      return IconButton(
                        tooltip: isFavorite
                            ? l10n.unfavoriteTooltip
                            : l10n.favoriteTooltip,
                        onPressed: loading
                            ? null
                            : () => _onFavoritePressed(context),
                        icon: loading
                            ? SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: materialColors.primary,
                                ),
                              )
                            : AppSvgIcon(
                                asset: isFavorite
                                    ? Assets.icons.navFavoriteFilled
                                    : Assets.icons.navFavorite,
                                color: isFavorite
                                    ? materialColors.primary
                                    : materialColors.onSurfaceVariant,
                              ),
                      );
                    },
                  ),
                ],
              ),
              if (description.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(
                  l10n.placeDetailsDescriptionLabel,
                  style: textTheme.labelMedium?.copyWith(
                    color: colors.inputLabel,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: textTheme.bodyLarge?.copyWith(
                    color: colors.inputLabel,
                  ),
                ),
              ],
              if (place.types.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(
                  l10n.placeTypesLabel,
                  style: textTheme.labelMedium?.copyWith(
                    color: colors.inputLabel,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                IgnorePointer(
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final type in place.types)
                        PlaceTypeChip(
                          key: ValueKey('place-details-type-${type.wireValue}'),
                          label: placeTypeLabel(l10n, type),
                          selected: true,
                        ),
                    ],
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
    );
  }
}
