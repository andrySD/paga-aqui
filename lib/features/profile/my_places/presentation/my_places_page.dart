import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:paga_aqui/data/models/place/place.dart';
import 'package:paga_aqui/extensions/build_context_extension.dart';
import 'package:paga_aqui/features/app/dialogs/show_app_dialog.dart';
import 'package:paga_aqui/features/app/widgets/app_svg_icon.dart';
import 'package:paga_aqui/features/map/presentation/place_form_sheet.dart';
import 'package:paga_aqui/features/profile/my_places/bloc/my_places_bloc.dart';
import 'package:paga_aqui/generated/assets.gen.dart';

/// Lists the signed-in user's visible places with search, edit, and hide.
///
/// Shown on the root navigator (above the tab shell) for now.
class MyPlacesPage extends StatefulWidget {
  const MyPlacesPage({super.key});

  @override
  State<MyPlacesPage> createState() => _MyPlacesPageState();
}

class _MyPlacesPageState extends State<MyPlacesPage> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final materialColors = theme.colorScheme;
    final colors = context.colorScheme;
    final bottomInset = MediaQuery.paddingOf(context).bottom + 24;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.myPlacesTitle)),
      body: BlocBuilder<MyPlacesBloc, MyPlacesState>(
        builder: (context, state) {
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: SearchBar(
                  controller: _searchController,
                  hintText: l10n.myPlacesSearchHint,
                  leading: AppSvgIcon(
                    asset: Assets.icons.search,
                    color: materialColors.onSurfaceVariant,
                  ),
                  trailing: state.query.isEmpty
                      ? null
                      : [
                          IconButton(
                            tooltip: l10n.close,
                            onPressed: () {
                              _searchController.clear();
                              context.read<MyPlacesBloc>().add(
                                const MyPlacesEvent.searchQueryChanged(
                                  query: '',
                                ),
                              );
                            },
                            icon: AppSvgIcon(
                              asset: Assets.icons.clear,
                              color: materialColors.onSurfaceVariant,
                            ),
                          ),
                        ],
                  onChanged: (value) => context.read<MyPlacesBloc>().add(
                    MyPlacesEvent.searchQueryChanged(query: value),
                  ),
                  elevation: const WidgetStatePropertyAll(0),
                  backgroundColor: WidgetStatePropertyAll(colors.inputFill),
                  side: WidgetStatePropertyAll(
                    BorderSide(color: colors.inputBorder),
                  ),
                  shape: WidgetStatePropertyAll(
                    RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),
              Expanded(child: _body(context, state, bottomInset)),
            ],
          );
        },
      ),
    );
  }

  Widget _body(BuildContext context, MyPlacesState state, double bottomInset) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final materialColors = theme.colorScheme;

    if (state.load.isLoading && state.places.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.load.isError && state.places.isEmpty) {
      final code = state.load.errorCode;
      final message = code.isNotEmpty
          ? context.localizeError(code: code)
          : l10n.myPlacesLoadError;
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(message, textAlign: TextAlign.center),
        ),
      );
    }

    final places = state.filteredPlaces;
    if (places.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            l10n.myPlacesEmpty,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: materialColors.onSurfaceVariant,
            ),
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        final bloc = context.read<MyPlacesBloc>();
        bloc.add(const MyPlacesEvent.refreshRequested());
        await bloc.stream.firstWhere((s) => !s.refresh.isLoading);
      },
      child: ListView.separated(
        padding: EdgeInsets.fromLTRB(8, 0, 8, bottomInset),
        itemCount: places.length,
        separatorBuilder: (_, _) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final place = places[index];
          return _PlaceTile(
            place: place,
            onTap: () => PlaceFormSheet.showEdit(context, place: place),
            onHide: () => _confirmHide(context, place),
            onReportInfo: place.needsCreatorAttention
                ? () => _showReportInfo(context)
                : null,
          );
        },
      ),
    );
  }

  Future<void> _showReportInfo(BuildContext context) async {
    final l10n = context.l10n;
    await showAppDialog<void>(
      context: context,
      useRootNavigator: true,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            l10n.myPlacesReportInfoTitle,
            textAlign: TextAlign.center,
          ),
          content: Text(l10n.myPlacesReportInfoBody),
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(l10n.myPlacesReportInfoAction),
            ),
          ],
        );
      },
    );
  }

  Future<void> _confirmHide(BuildContext context, Place place) async {
    final l10n = context.l10n;
    final materialColors = Theme.of(context).colorScheme;
    final bloc = context.read<MyPlacesBloc>();

    await showAppDialog<void>(
      context: context,
      useRootNavigator: true,
      barrierDismissible: false,
      builder: (dialogContext) {
        return BlocProvider.value(
          value: bloc,
          child: BlocConsumer<MyPlacesBloc, MyPlacesState>(
            listenWhen: (previous, current) {
              final wasLoading = previous.placeHide.isLoading;
              final nowDone =
                  current.placeHide.isData || current.placeHide.isError;
              return wasLoading && nowDone;
            },
            listener: (context, state) {
              final hide = state.placeHide;
              if (hide.isError) {
                final code = hide.errorCode;
                final message = code.isNotEmpty
                    ? context.localizeError(code: code)
                    : l10n.placeHideError;
                context.showSnackbar(message, isError: true);
              } else if (hide.isData) {
                context.showSnackbar(l10n.placeHideSuccess);
              }
              context.read<MyPlacesBloc>().add(
                const MyPlacesEvent.hidePlaceHandled(),
              );
              Navigator.of(dialogContext).pop();
            },
            buildWhen: (previous, current) =>
                previous.placeHide.isLoading != current.placeHide.isLoading,
            builder: (context, state) {
              final loading = state.placeHide.isLoading;
              return AlertDialog(
                title: Text(
                  l10n.placeHideConfirmTitle,
                  textAlign: TextAlign.center,
                ),
                content: Text(l10n.placeHideConfirmMessage),
                actions: [
                  TextButton(
                    onPressed: loading
                        ? null
                        : () => Navigator.of(dialogContext).pop(),
                    child: Text(l10n.cancel),
                  ),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: materialColors.error,
                      foregroundColor: materialColors.onError,
                      disabledBackgroundColor: materialColors.error,
                      disabledForegroundColor: materialColors.onError,
                    ),
                    onPressed: loading
                        ? null
                        : () => context.read<MyPlacesBloc>().add(
                            MyPlacesEvent.hidePlaceRequested(placeId: place.id),
                          ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Visibility(
                          visible: !loading,
                          maintainSize: true,
                          maintainAnimation: true,
                          maintainState: true,
                          child: Text(l10n.placeHideConfirmAction),
                        ),
                        if (loading)
                          SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: materialColors.onError,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}

class _PlaceTile extends StatelessWidget {
  const _PlaceTile({
    required this.place,
    required this.onTap,
    required this.onHide,
    this.onReportInfo,
  });

  final Place place;
  final VoidCallback onTap;
  final VoidCallback onHide;
  final VoidCallback? onReportInfo;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final materialColors = theme.colorScheme;
    final colors = context.colorScheme;
    final l10n = context.l10n;
    final needsAttention = place.needsCreatorAttention;
    final description = place.description.trim();

    final Widget? subtitle;
    if (needsAttention) {
      subtitle = Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              l10n.myPlacesReportWarning,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.attentionBadge,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          IconButton(
            tooltip: l10n.myPlacesReportInfoTitle,
            onPressed: onReportInfo,
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            icon: AppSvgIcon(
              asset: Assets.icons.info,
              size: 20,
              color: colors.attentionBadge,
            ),
          ),
        ],
      );
    } else if (description.isNotEmpty) {
      subtitle = Text(
        description,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: materialColors.onSurfaceVariant,
        ),
      );
    } else {
      subtitle = null;
    }

    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      title: Text(
        place.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: subtitle,
      trailing: IconButton(
        tooltip: l10n.placeHideConfirmAction,
        onPressed: onHide,
        style: IconButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        icon: AppSvgIcon(
          asset: Assets.icons.profileDeleteAccount,
          color: materialColors.error,
        ),
      ),
    );
  }
}
