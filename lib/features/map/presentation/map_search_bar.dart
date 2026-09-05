import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:paga_aqui/data/models/place/place.dart';
import 'package:paga_aqui/extensions/build_context_extension.dart';
import 'package:paga_aqui/features/app/widgets/app_svg_icon.dart';
import 'package:paga_aqui/features/map/bloc/map_bloc.dart';
import 'package:paga_aqui/features/map/presentation/map_type_filter_button.dart';
import 'package:paga_aqui/generated/assets.gen.dart';

class MapSearchBar extends StatefulWidget {
  const MapSearchBar({required this.onPlaceSelected, super.key});

  static const height = 56.0;

  @visibleForTesting
  static const resultsKey = Key('mapSearchResults');

  final Future<void> Function(Place place) onPlaceSelected;

  @override
  State<MapSearchBar> createState() => _MapSearchBarState();
}

class _MapSearchBarState extends State<MapSearchBar> {
  late final TextEditingController _controller;
  late final ScrollController _resultsScrollController;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
    _resultsScrollController = ScrollController();
  }

  @override
  void dispose() {
    _controller.dispose();
    _resultsScrollController.dispose();
    super.dispose();
  }

  void _clear() {
    _controller.clear();
    context.read<MapBloc>().add(const MapEvent.searchQueryChanged(query: ''));
  }

  Future<void> _selectPlace(Place place) async {
    FocusScope.of(context).unfocus();
    await widget.onPlaceSelected(place);
    if (!mounted) return;
    context.read<MapBloc>().add(MapEvent.markerSelected(placeId: place.id));
    _clear();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    final materialColors = Theme.of(context).colorScheme;
    final l10n = context.l10n;

    return BlocBuilder<MapBloc, MapState>(
      buildWhen: (previous, current) =>
          previous.searchQuery != current.searchQuery ||
          previous.typeFilter != current.typeFilter ||
          previous.places != current.places,
      builder: (context, state) {
        final hasQuery = state.searchQuery.trim().isNotEmpty;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SearchBar(
              controller: _controller,
              constraints: const BoxConstraints.tightFor(
                height: MapSearchBar.height,
              ),
              hintText: l10n.mapSearchHint,
              leading: AppSvgIcon(
                asset: Assets.icons.search,
                color: materialColors.onSurfaceVariant,
              ),
              trailing: [
                if (state.searchQuery.isNotEmpty)
                  IconButton(
                    tooltip: l10n.close,
                    onPressed: _clear,
                    icon: AppSvgIcon(
                      asset: Assets.icons.clear,
                      color: materialColors.onSurfaceVariant,
                    ),
                  ),
                const MapTypeFilterButton(),
              ],
              onChanged: (query) => context.read<MapBloc>().add(
                MapEvent.searchQueryChanged(query: query),
              ),
              elevation: const WidgetStatePropertyAll(2),
              backgroundColor: WidgetStatePropertyAll(colors.inputFill),
              side: WidgetStatePropertyAll(
                BorderSide(color: colors.inputBorder),
              ),
              shape: WidgetStatePropertyAll(
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
            ),
            if (hasQuery) ...[
              const SizedBox(height: 8),
              Material(
                key: MapSearchBar.resultsKey,
                elevation: 2,
                color: colors.inputFill,
                shape: RoundedRectangleBorder(
                  side: BorderSide(color: colors.inputBorder),
                  borderRadius: BorderRadius.circular(16),
                ),
                clipBehavior: Clip.antiAlias,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 280),
                  child: state.searchResults.isEmpty
                      ? Padding(
                          padding: const EdgeInsets.all(16),
                          child: Text(
                            l10n.mapSearchNoResults,
                            style: TextStyle(color: colors.inputHint),
                          ),
                        )
                      : MediaQuery.removePadding(
                          context: context,
                          removeTop: true,
                          removeBottom: true,
                          child: Scrollbar(
                            controller: _resultsScrollController,
                            thumbVisibility: true,
                            trackVisibility: true,
                            child: ListView.separated(
                              controller: _resultsScrollController,
                              shrinkWrap: true,
                              padding: const EdgeInsets.only(right: 12),
                              itemCount: state.searchResults.length,
                              separatorBuilder: (_, _) =>
                                  Divider(height: 1, color: colors.inputBorder),
                              itemBuilder: (context, index) {
                                final place = state.searchResults[index];
                                return ListTile(
                                  title: Text(place.title),
                                  onTap: () => _selectPlace(place),
                                );
                              },
                            ),
                          ),
                        ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}
