import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:paga_aqui/data/models/place/place.dart';
import 'package:paga_aqui/extensions/build_context_extension.dart';
import 'package:paga_aqui/features/app/components/signed_out_prompt.dart';
import 'package:paga_aqui/features/app/navigation/app_routes.dart';
import 'package:paga_aqui/features/app/shell/floating_nav_bar.dart';
import 'package:paga_aqui/features/auth/bloc/auth_bloc.dart';
import 'package:paga_aqui/features/favorites/bloc/favorites_bloc.dart';

/// Favorites tab — lists favorited places when signed in.
class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fabBottom =
        MediaQuery.paddingOf(context).bottom + FloatingNavBar.bottomInset + 72;
    final listBottomInset = fabBottom + 56;

    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, authState) {
        if (!authState.isAuthenticated) {
          return SignedOutPrompt(
            title: l10n.navFavorites,
            message: l10n.favoritesSignInPrompt,
          );
        }

        return BlocListener<FavoritesBloc, FavoritesState>(
          listenWhen: (previous, current) {
            final wasLoading = previous.refresh.isLoading;
            final nowError = current.refresh.isError;
            final nowSuccess =
                current.refresh.isData || current.refresh.isEmpty;
            return wasLoading && (nowError || nowSuccess);
          },
          listener: (context, state) {
            if (state.refresh.isError) {
              final code = state.refresh.errorCode;
              final message = code.isNotEmpty
                  ? context.localizeError(code: code)
                  : l10n.favoritesRefreshError;
              context.showSnackbar(message, isError: true);
              return;
            }
            context.showSnackbar(l10n.favoritesRefreshSuccess);
          },
          child: BlocBuilder<FavoritesBloc, FavoritesState>(
            builder: (context, state) {
              final refreshing = state.refresh.isLoading;
              final materialColors = Theme.of(context).colorScheme;
              return Scaffold(
                body: Stack(
                  children: [
                    SafeArea(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
                            child: Text(
                              l10n.navFavorites,
                              style: Theme.of(context).textTheme.headlineSmall,
                            ),
                          ),
                          Expanded(
                            child: _FavoritesBody(
                              state: state,
                              bottomInset: listBottomInset,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      right: 16,
                      bottom: fabBottom,
                      child: Tooltip(
                        message: l10n.refreshFavoritesTooltip,
                        preferBelow: false,
                        child: FloatingActionButton.small(
                          heroTag: 'refresh_favorites',
                          onPressed: refreshing
                              ? null
                              : () {
                                  context.read<FavoritesBloc>().add(
                                        const FavoritesEvent.refreshRequested(),
                                      );
                                },
                          child: refreshing
                              ? SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: materialColors.onPrimary,
                                  ),
                                )
                              : const Icon(Icons.refresh),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class _FavoritesBody extends StatelessWidget {
  const _FavoritesBody({
    required this.state,
    required this.bottomInset,
  });

  final FavoritesState state;
  final double bottomInset;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final materialColors = theme.colorScheme;

    if (state.load.isLoading && state.places.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    final places = state.places;
    if (places.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            l10n.favoritesEmpty,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: materialColors.onSurfaceVariant,
            ),
          ),
        ),
      );
    }

    return ListView.separated(
      padding: EdgeInsets.fromLTRB(8, 0, 8, bottomInset),
      itemCount: places.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final place = places[index];
        return _FavoriteTile(
          place: place,
          onTap: () => MapRoute(placeId: place.id).go(context),
        );
      },
    );
  }
}

class _FavoriteTile extends StatelessWidget {
  const _FavoriteTile({
    required this.place,
    required this.onTap,
  });

  final Place place;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final materialColors = theme.colorScheme;

    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      leading: Icon(Icons.favorite, color: materialColors.primary),
      title: Text(
        place.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: place.description.trim().isEmpty
          ? null
          : Text(
              place.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: materialColors.onSurfaceVariant,
              ),
            ),
      trailing: Icon(
        Icons.chevron_right,
        color: materialColors.onSurfaceVariant,
      ),
    );
  }
}
