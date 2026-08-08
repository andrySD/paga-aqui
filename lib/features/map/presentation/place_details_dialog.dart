import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:paga_aqui/data/models/place/place.dart';
import 'package:paga_aqui/extensions/build_context_extension.dart';
import 'package:paga_aqui/features/app/widgets/primary_button.dart';
import 'package:paga_aqui/features/auth/bloc/auth_bloc.dart';
import 'package:paga_aqui/features/app/navigation/app_routes.dart';
import 'package:paga_aqui/features/favorites/bloc/favorites_bloc.dart';

/// Animated dialog showing place title and description, with favorite toggle.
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

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final materialColors = Theme.of(context).colorScheme;
    final description = place.description.trim();

    return BlocListener<FavoritesBloc, FavoritesState>(
      listenWhen: (previous, current) {
        if (current.togglingPlaceId != place.id) return false;
        final wasLoading = previous.toggle.isLoading;
        final nowDone = current.toggle.isData || current.toggle.isError;
        return wasLoading && nowDone;
      },
      listener: (context, state) {
        final toggle = state.toggle;
        context.read<FavoritesBloc>().add(const FavoritesEvent.toggleHandled());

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
      child: Center(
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
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          place.title,
                          style: textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      BlocBuilder<FavoritesBloc, FavoritesState>(
                        buildWhen: (previous, current) =>
                            previous.isFavorite(place.id) !=
                                current.isFavorite(place.id) ||
                            previous.toggle.isLoading !=
                                current.toggle.isLoading ||
                            previous.togglingPlaceId != current.togglingPlaceId,
                        builder: (context, state) {
                          final isFavorite = state.isFavorite(place.id);
                          final loading = state.toggle.isLoading &&
                              state.togglingPlaceId == place.id;
                          return IconButton(
                            tooltip: isFavorite
                                ? l10n.unfavoriteTooltip
                                : l10n.favoriteTooltip,
                            onPressed:
                                loading ? null : () => _onFavoritePressed(context),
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
      ),
    );
  }
}
