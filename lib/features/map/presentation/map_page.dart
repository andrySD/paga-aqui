import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:paga_aqui/data/models/place/place.dart';
import 'package:paga_aqui/extensions/build_context_extension.dart';
import 'package:paga_aqui/features/app/navigation/app_routes.dart';
import 'package:paga_aqui/features/auth/bloc/auth_bloc.dart';
import 'package:paga_aqui/features/map/bloc/map_bloc.dart';
import 'package:paga_aqui/features/map/data/cuba_map_framing.dart';
import 'package:paga_aqui/features/map/platform/mapsforge_map_controller.dart';
import 'package:paga_aqui/features/map/platform/mapsforge_map_view.dart';
import 'package:paga_aqui/features/map/presentation/create_place_sheet.dart';
import 'package:paga_aqui/features/map/presentation/place_details_dialog.dart';

/// Full-screen interactive map centered on Cuba (native Mapsforge basemap).
class MapPage extends StatefulWidget {
  const MapPage({super.key});

  static const double centerLat = CubaMapFraming.centerLat;
  static const double centerLng = CubaMapFraming.centerLng;
  static const double initialZoom = CubaMapFraming.initialZoom;

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  MapsforgeMapController? _mapController;
  List<Place> _lastSyncedPlaces = const [];
  bool _markerStyleSent = false;

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }

  void _onControllerCreated(MapsforgeMapController controller) {
    _mapController?.dispose();
    _mapController = controller;
    _markerStyleSent = false;

    controller.onMapReady = () {
      if (!mounted) return;
      final bloc = context.read<MapBloc>();
      bloc.add(const MapEvent.mapReady());
      _syncPlaces(bloc.state.places);
      _sendMarkerStyle();
    };
    controller.onMapError = (code, _) {
      if (!mounted) return;
      context.read<MapBloc>().add(MapEvent.mapErrorReported(code: code));
    };
    controller.onMapTap = (lat, lng) {
      if (!mounted) return;
      final state = context.read<MapBloc>().state;
      if (state.placeSave.isLoading) return;
      final isAuthenticated = context.read<AuthBloc>().state.isAuthenticated;
      if (!isAuthenticated) {
        const AuthRoute().push(context);
        return;
      }
      CreatePlaceSheet.show(context, lat: lat, lng: lng);
    };
    controller.onMarkerTap = (placeId) {
      if (!mounted) return;
      context.read<MapBloc>().add(MapEvent.markerSelected(placeId: placeId));
    };
  }

  Future<void> _syncPlaces(List<Place> places) async {
    final controller = _mapController;
    if (controller == null) return;
    if (listEquals(places, _lastSyncedPlaces)) return;
    _lastSyncedPlaces = places;
    try {
      await controller.setPlaces(places);
    } catch (error, stackTrace) {
      debugPrint('Mapsforge setPlaces failed: $error\n$stackTrace');
    }
  }

  Future<void> _applyMapPatch(PlaceMapPatch patch) async {
    final controller = _mapController;
    if (controller == null) return;
    try {
      await patch.when(
        removed: (placeId) async {
          await controller.removePlace(placeId);
          _lastSyncedPlaces = [
            for (final p in _lastSyncedPlaces)
              if (p.id != placeId) p,
          ];
        },
        upserted: (place) async {
          await controller.upsertPlace(place);
          final without = [
            for (final p in _lastSyncedPlaces)
              if (p.id != place.id) p,
          ];
          _lastSyncedPlaces = [...without, place];
        },
        replaced: (places) async {
          if (listEquals(places, _lastSyncedPlaces)) return;
          _lastSyncedPlaces = places;
          await controller.setPlaces(places);
        },
      );
    } catch (error, stackTrace) {
      debugPrint('Mapsforge place patch failed: $error\n$stackTrace');
    }
  }

  Future<void> _sendMarkerStyle() async {
    final controller = _mapController;
    if (controller == null || _markerStyleSent || !mounted) return;
    final colors = context.colorScheme;
    try {
      await controller.setMarkerStyle(
        markerColor: colors.markerColor.toARGB32(),
        labelBackground: colors.placeLabelBackground.toARGB32(),
        labelForeground: colors.placeLabelForeground.toARGB32(),
        shadowColor: colors.navBarShadow.toARGB32(),
      );
      _markerStyleSent = true;
    } catch (error, stackTrace) {
      debugPrint('Mapsforge setMarkerStyle failed: $error\n$stackTrace');
    }
  }

  Future<void> _zoomBy(double delta) async {
    try {
      await _mapController?.zoomBy(delta);
    } catch (error, stackTrace) {
      debugPrint('Mapsforge zoomBy failed: $error\n$stackTrace');
    }
  }

  Future<void> _retryBasemap() async {
    context.read<MapBloc>().add(const MapEvent.retryPressed());
    _lastSyncedPlaces = const [];
    _markerStyleSent = false;
    try {
      await _mapController?.reload();
    } catch (error, stackTrace) {
      debugPrint('Mapsforge reload failed: $error\n$stackTrace');
    }
  }

  Future<void> _openSelectedPlace(Place place) async {
    await PlaceDetailsDialog.show(context, place: place);
    if (!mounted) return;
    context.read<MapBloc>().add(const MapEvent.markerSelectionCleared());
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    final l10n = context.l10n;
    final isAndroid = defaultTargetPlatform == TargetPlatform.android;

    return MultiBlocListener(
      listeners: [
        BlocListener<MapBloc, MapState>(
          listenWhen: (previous, current) =>
              previous.placesLoad.isError != current.placesLoad.isError &&
              current.placesLoad.isError,
          listener: (context, state) {
            final code = state.placesLoad.errorCode;
            final message = code.isNotEmpty
                ? context.localizeError(code: code)
                : l10n.mapPlacesLoadError;
            context.showSnackbar(message, isError: true);
          },
        ),
        BlocListener<MapBloc, MapState>(
          listenWhen: (previous, current) {
            final wasLoading = previous.placesRefresh.isLoading;
            final nowError = current.placesRefresh.isError;
            final nowSuccess = current.placesRefresh.isData ||
                current.placesRefresh.isEmpty;
            return wasLoading && (nowError || nowSuccess);
          },
          listener: (context, state) {
            if (state.placesRefresh.isError) {
              final code = state.placesRefresh.errorCode;
              final message = code.isNotEmpty
                  ? context.localizeError(code: code)
                  : l10n.mapPlacesRefreshError;
              context.showSnackbar(message, isError: true);
              return;
            }
            context.showSnackbar(l10n.mapPlacesRefreshSuccess);
          },
        ),
        BlocListener<MapBloc, MapState>(
          listenWhen: (previous, current) =>
              current.mapReady &&
              current.lastPatch != null &&
              previous.lastPatch != current.lastPatch,
          listener: (context, state) {
            final patch = state.lastPatch;
            if (patch != null) {
              _applyMapPatch(patch);
            }
          },
        ),
        BlocListener<MapBloc, MapState>(
          listenWhen: (previous, current) =>
              previous.selectedPlaceId != current.selectedPlaceId &&
              current.selectedPlace != null,
          listener: (context, state) {
            final place = state.selectedPlace;
            if (place != null) {
              _openSelectedPlace(place);
            }
          },
        ),
      ],
      child: BlocBuilder<MapBloc, MapState>(
        builder: (context, state) {
          final refreshing = state.placesRefresh.isLoading;
          return Scaffold(
            body: Stack(
              children: [
                if (isAndroid)
                  MapsforgeMapView(onControllerCreated: _onControllerCreated)
                else
                  ColoredBox(
                    color: colors.mapLoadingBackground,
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          l10n.mapAndroidOnly,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      ),
                    ),
                  ),
                if (state.basemapLoading && !state.basemapError)
                  ColoredBox(
                    color: colors.mapLoadingBackground,
                    child: const Center(child: CircularProgressIndicator()),
                  ),
                if (state.basemapError)
                  Positioned(
                    left: 16,
                    right: 16,
                    top: MediaQuery.paddingOf(context).top + 16,
                    child: Material(
                      elevation: 2,
                      borderRadius: BorderRadius.circular(8),
                      color: colors.tileErrorContainer,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.map_outlined, color: colors.onTileError),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                l10n.mapTileLoadError,
                                style: TextStyle(color: colors.onTileError),
                              ),
                            ),
                            TextButton(
                              onPressed: _retryBasemap,
                              child: Text(l10n.retry),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                Positioned(
                  left: 16,
                  bottom: MediaQuery.paddingOf(context).bottom + 108,
                  child: Material(
                    color: colors.placeLabelBackground,
                    borderRadius: BorderRadius.circular(8),
                    elevation: 1,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      child: Text(
                        l10n.mapOsmAttribution,
                        style: TextStyle(
                          fontSize: 11,
                          color: colors.placeLabelForeground,
                        ),
                      ),
                    ),
                  ),
                ),
                if (isAndroid && state.showPlacesRefreshHint)
                  Positioned(
                    right: 72,
                    bottom: MediaQuery.paddingOf(context).bottom + 108 + 96,
                    left: 16,
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: Material(
                        color: colors.placeLabelBackground,
                        elevation: 2,
                        borderRadius: BorderRadius.circular(8),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Flexible(
                                child: Text(
                                  l10n.mapPlacesRefreshHint,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: colors.placeLabelForeground,
                                  ),
                                ),
                              ),
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                tooltip: l10n.close,
                                onPressed: () {
                                  context.read<MapBloc>().add(
                                        const MapEvent
                                            .placesRefreshHintDismissed(),
                                      );
                                },
                                icon: Icon(
                                  Icons.close,
                                  size: 18,
                                  color: colors.placeLabelForeground,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                if (isAndroid)
                  Positioned(
                    right: 16,
                    bottom: MediaQuery.paddingOf(context).bottom + 108,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        FloatingActionButton.small(
                          heroTag: 'refresh_places',
                          tooltip: l10n.refreshPlacesTooltip,
                          onPressed: refreshing
                              ? null
                              : () {
                                  context.read<MapBloc>().add(
                                        const MapEvent.placesRefreshRequested(),
                                      );
                                },
                          child: refreshing
                              ? SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: colors.markerColor,
                                  ),
                                )
                              : const Icon(Icons.refresh),
                        ),
                        const SizedBox(height: 8),
                        FloatingActionButton.small(
                          heroTag: 'zoom_in',
                          tooltip: l10n.zoomInTooltip,
                          onPressed: () => _zoomBy(1),
                          child: const Icon(Icons.add),
                        ),
                        const SizedBox(height: 8),
                        FloatingActionButton.small(
                          heroTag: 'zoom_out',
                          tooltip: l10n.zoomOutTooltip,
                          onPressed: () => _zoomBy(-1),
                          child: const Icon(Icons.remove),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
