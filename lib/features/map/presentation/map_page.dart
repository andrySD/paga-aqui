import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart' hide MapEvent;
import 'package:latlong2/latlong.dart';
import 'package:paga_aqui/data/models/geo_point/geo_point.dart';
import 'package:paga_aqui/extensions/color_scheme_extension.dart';
import 'package:paga_aqui/extensions/l10n_extension.dart';
import 'package:paga_aqui/extensions/snackbar_extension.dart';
import 'package:paga_aqui/features/map/bloc/map_bloc.dart';

/// Full-screen interactive map centered on Cuba.
class MapPage extends StatefulWidget {
  const MapPage({super.key});

  static const LatLng cubaCenter = LatLng(21.5, -79.5);
  static const double initialZoom = 6;
  static const double minZoom = 5;
  static const double maxZoom = 18;

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  final MapController _mapController = MapController();

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  void _zoomBy(double delta) {
    final camera = _mapController.camera;
    final nextZoom = (camera.zoom + delta).clamp(
      MapPage.minZoom,
      MapPage.maxZoom,
    );
    _mapController.move(camera.center, nextZoom);
  }

  List<Marker> _markersFor(List<GeoPoint> points, Color color) {
    return [
      for (final point in points)
        Marker(
          point: LatLng(point.lat, point.lng),
          width: 40,
          height: 40,
          child: Icon(Icons.location_on, color: color, size: 36),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    final l10n = context.l10n;

    return BlocConsumer<MapBloc, MapState>(
      listenWhen: (previous, current) =>
          previous.loadError != current.loadError ||
          previous.saveError != current.saveError,
      listener: (context, state) {
        if (state.loadError) {
          context.showSnackbar(l10n.mapPointsLoadError, isError: true);
        }
        if (state.saveError) {
          context.showSnackbar(l10n.mapPointSaveError, isError: true);
        }
      },
      builder: (context, state) {
        return Scaffold(
          body: Stack(
            children: [
              FlutterMap(
                mapController: _mapController,
                options: MapOptions(
                  initialCenter: MapPage.cubaCenter,
                  initialZoom: MapPage.initialZoom,
                  minZoom: MapPage.minZoom,
                  maxZoom: MapPage.maxZoom,
                  onMapReady: () =>
                      context.read<MapBloc>().add(const MapEvent.mapReady()),
                  onTap: (_, latLng) {
                    if (state.isSavingPoint) return;
                    context.read<MapBloc>().add(
                          MapEvent.mapTapped(
                            lat: latLng.latitude,
                            lng: latLng.longitude,
                          ),
                        );
                  },
                ),
                children: [
                  TileLayer(
                    key: ValueKey(state.tileLayerKey),
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.example.paga_aqui',
                    maxNativeZoom: 19,
                    errorTileCallback: (tile, error, stackTrace) {
                      context.read<MapBloc>().add(
                            const MapEvent.tileErrorReported(),
                          );
                    },
                  ),
                  MarkerLayer(
                    markers: _markersFor(state.points, colors.markerColor),
                  ),
                  const RichAttributionWidget(
                    attributions: [
                      TextSourceAttribution('OpenStreetMap contributors'),
                    ],
                  ),
                ],
              ),
              if (!state.mapReady || state.isLoadingPoints)
                ColoredBox(
                  color: colors.mapLoadingBackground,
                  child: const Center(child: CircularProgressIndicator()),
                ),
              if (state.tileError)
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
                          Icon(Icons.wifi_off, color: colors.onTileError),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              l10n.mapTileLoadError,
                              style: TextStyle(color: colors.onTileError),
                            ),
                          ),
                          TextButton(
                            onPressed: () => context.read<MapBloc>().add(
                                  const MapEvent.retryPressed(),
                                ),
                            child: Text(l10n.retry),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              if (state.isSavingPoint)
                Positioned(
                  left: 0,
                  right: 0,
                  top: MediaQuery.paddingOf(context).top + 8,
                  child: const Center(
                    child: SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                ),
              Positioned(
                right: 16,
                bottom: MediaQuery.paddingOf(context).bottom + 108,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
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
    );
  }
}
