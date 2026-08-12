import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:paga_aqui/data/models/place/place.dart';
import 'package:paga_aqui/data/repositories/places/places_repository.dart';
import 'package:paga_aqui/extensions/build_context_extension.dart';
import 'package:paga_aqui/features/app/di_container.dart';
import 'package:paga_aqui/features/app/navigation/app_routes.dart';
import 'package:paga_aqui/features/app/widgets/primary_button.dart';
import 'package:paga_aqui/features/auth/bloc/auth_bloc.dart';
import 'package:paga_aqui/features/favorites/bloc/favorites_bloc.dart';
import 'package:paga_aqui/features/map/bloc/place_report_cubit.dart';

/// Animated dialog showing place title and description, with favorite + report.
class PlaceDetailsDialog extends StatelessWidget {
  const PlaceDetailsDialog({required this.place, super.key});

  final Place place;

  static const _radius = 20.0;
  static const _animationDuration = Duration(milliseconds: 220);

  static Future<void> show(
    BuildContext context, {
    required Place place,
    PlacesRepository? repository,
  }) {
    final barrierColor = context.colorScheme.modalBarrier;

    return showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: barrierColor,
      transitionDuration: _animationDuration,
      pageBuilder: (dialogContext, animation, secondaryAnimation) {
        return BlocProvider(
          create: (_) => PlaceReportCubit(repository ?? di<PlacesRepository>()),
          child: PlaceDetailsDialog(place: place),
        );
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
    return showDialog<bool>(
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

  Future<void> _showReportInfo(BuildContext context) {
    final l10n = context.l10n;
    return showDialog<void>(
      context: context,
      useRootNavigator: true,
      builder: (dialogContext) {
        return _matchedDialog(
          dialogContext,
          title: l10n.placeReportedInfoTitle,
          message: l10n.placeReportedInfoBody,
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(l10n.placeReportedInfoAction),
            ),
          ],
        );
      },
    );
  }

  void _onDirectionsPressed(BuildContext context) {
    final router = GoRouter.maybeOf(context);
    final location = DirectionsRoute(
      placeId: place.id,
      placeTitle: place.title,
      destinationLat: place.lat,
      destinationLng: place.lng,
    ).location;
    Navigator.of(context).pop();
    router?.push(location);
  }

  /// Dialog that mirrors [PlaceDetailsDialog]'s width wrapper (24px side inset,
  /// `maxWidth` 360, radius 20) so nested dialogs match the card width exactly.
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

            // Close first so the snackbar is not covered by the dialog barrier.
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
      ],
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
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
                        if (!isOwnPlace)
                          BlocBuilder<PlaceReportCubit, PlaceReportState>(
                            buildWhen: (previous, current) =>
                                previous.report.isLoading !=
                                current.report.isLoading,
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
                                    : Icon(
                                        Icons.flag_outlined,
                                        color: materialColors.onSurfaceVariant,
                                      ),
                              );
                            },
                          ),
                        BlocBuilder<FavoritesBloc, FavoritesState>(
                          buildWhen: (previous, current) =>
                              previous.isFavorite(place.id) !=
                                  current.isFavorite(place.id) ||
                              previous.toggle.isLoading !=
                                  current.toggle.isLoading ||
                              previous.togglingPlaceId !=
                                  current.togglingPlaceId,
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
                                  : Icon(
                                      isFavorite
                                          ? Icons.favorite
                                          : Icons.favorite_border,
                                      color: isFavorite
                                          ? materialColors.primary
                                          : materialColors.onSurfaceVariant,
                                    ),
                            );
                          },
                        ),
                      ],
                    ),
                    if (place.needsCreatorAttention) ...[
                      const SizedBox(height: 12),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.flag_rounded,
                            size: 18,
                            color: colors.attentionBadge,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              l10n.placeReportedIndicator,
                              style: textTheme.bodyMedium?.copyWith(
                                color: colors.attentionBadge,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: l10n.placeReportedInfoTitle,
                            onPressed: () => _showReportInfo(context),
                            visualDensity: VisualDensity.compact,
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(
                              minWidth: 32,
                              minHeight: 32,
                            ),
                            icon: Icon(
                              Icons.info_outline,
                              size: 20,
                              color: colors.attentionBadge,
                            ),
                          ),
                        ],
                      ),
                    ],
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
                    const SizedBox(height: 28),
                    OutlinedButton.icon(
                      onPressed: () => _onDirectionsPressed(context),
                      icon: const Icon(Icons.directions),
                      label: Text(l10n.getDirections),
                    ),
                    const SizedBox(height: 8),
                    PrimaryButton(
                      label: l10n.close,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
