import 'package:flutter/material.dart' hide Theme;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart' hide MapEvent;
import 'package:latlong2/latlong.dart';
import 'package:mbtiles/mbtiles.dart';
import 'package:paga_aqui/data/models/place/place.dart';
import 'package:paga_aqui/extensions/build_context_extension.dart';
import 'package:paga_aqui/features/app/navigation/app_routes.dart';
import 'package:paga_aqui/features/auth/bloc/auth_bloc.dart';
import 'package:paga_aqui/features/map/bloc/map_bloc.dart';
import 'package:paga_aqui/features/map/data/cuba_basemap.dart';
import 'package:paga_aqui/features/map/data/cuba_basemap_loader.dart';
import 'package:paga_aqui/features/map/data/mbtiles_vector_tile_provider.dart';
import 'package:paga_aqui/features/map/presentation/create_place_sheet.dart';
import 'package:paga_aqui/features/map/presentation/place_marker.dart';
import 'package:vector_map_tiles/vector_map_tiles.dart';
import 'package:vector_tile_renderer/vector_tile_renderer.dart';

/// Full-screen interactive map centered on Cuba (bundled Shortbread vector basemap).
class MapPage extends StatefulWidget {
  const MapPage({super.key});

  static const LatLng cubaCenter = LatLng(21.5, -79.5);

  /// Fallback when [CameraFit] cannot run; also floor for bounds fit.
  /// Portrait phones otherwise settle near z5.5 (too much empty ocean).
  static const double initialZoom = 6.2;

  static final LatLngBounds cubaBounds = LatLngBounds(
    const LatLng(CubaBasemap.south, CubaBasemap.west),
    const LatLng(CubaBasemap.north, CubaBasemap.east),
  );

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  final MapController _mapController = MapController();
  MBTiles? _mbtiles;
  Theme? _theme;
  MbtilesVectorTileProvider? _tileProvider;
  Object? _basemapError;
  bool _basemapReady = false;

  @override
  void initState() {
    super.initState();
    _openBasemap();
  }

  Future<void> _openBasemap() async {
    try {
      final resources = await CubaBasemapLoader.load();
      final mbtiles = CubaBasemap.open(resources.path);
      // Do not call mbtiles.getMetadata() — BBBike Shortbread stores
      // version as "1.0" and mbtiles 0.2 parses it with int.parse (throws).
      final provider = MbtilesVectorTileProvider(
        mbtiles: mbtiles,
        minimumZoom: 0,
        maximumZoom: CubaBasemap.maxNativeZoom.round(),
      );
      if (!mounted) {
        mbtiles.dispose();
        return;
      }
      setState(() {
        _mbtiles = mbtiles;
        _theme = resources.theme;
        _tileProvider = provider;
        _basemapReady = true;
        _basemapError = null;
      });
    } catch (error, stackTrace) {
      debugPrint('Cuba basemap failed: $error\n$stackTrace');
      if (!mounted) return;
      setState(() {
        _basemapError = error;
        _basemapReady = false;
      });
    }
  }

  @override
  void dispose() {
    _mbtiles?.dispose();
    _mapController.dispose();
    super.dispose();
  }

  void _zoomBy(double delta) {
    final camera = _mapController.camera;
    final nextZoom = (camera.zoom + delta).clamp(
      CubaBasemap.minZoom,
      CubaBasemap.maxZoom,
    );
    _mapController.move(camera.center, nextZoom);
  }

  List<Marker> _markersFor(List<Place> places, Color color) {
    return [
      for (final place in places)
        Marker(
          point: LatLng(place.lat, place.lng),
          width: PlaceMarker.markerWidth,
          height: PlaceMarker.markerHeight,
          alignment: Alignment.bottomCenter,
          child: PlaceMarker(place: place, markerColor: color),
        ),
    ];
  }

  Future<void> _retryBasemap() async {
    _mbtiles?.dispose();
    CubaBasemapLoader.reset();
    setState(() {
      _mbtiles = null;
      _theme = null;
      _tileProvider = null;
      _basemapReady = false;
      _basemapError = null;
    });
    // Refresh places too (existing retry semantics).
    context.read<MapBloc>().add(const MapEvent.retryPressed());
    await _openBasemap();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    final l10n = context.l10n;

    return BlocConsumer<MapBloc, MapState>(
      listenWhen: (previous, current) =>
          previous.placesLoad.isError != current.placesLoad.isError &&
          current.placesLoad.isError,
      listener: (context, state) {
        if (state.placesLoad.isError) {
          final code = state.placesLoad.errorCode;
          final message = code.isNotEmpty
              ? context.localizeError(code: code)
              : l10n.mapPlacesLoadError;
          context.showSnackbar(message, isError: true);
        }
      },
      builder: (context, state) {
        final showBasemapError = _basemapError != null;
        final tileProvider = _tileProvider;
        final theme = _theme;

        return Scaffold(
          body: Stack(
            children: [
              if (tileProvider != null && theme != null)
                FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter: MapPage.cubaCenter,
                    initialZoom: MapPage.initialZoom,
                    // Frame Cuba with a floor so portrait phones stay closer
                    // than pure bounds-fit (~z5.5). User can zoom out to
                    // [CubaBasemap.minZoom].
                    initialCameraFit: CameraFit.bounds(
                      bounds: MapPage.cubaBounds,
                      minZoom: MapPage.initialZoom,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 24,
                      ),
                    ),
                    minZoom: CubaBasemap.minZoom,
                    maxZoom: CubaBasemap.maxZoom,
                    cameraConstraint: CameraConstraint.containCenter(
                      bounds: MapPage.cubaBounds,
                    ),
                    onMapReady: () => context
                        .read<MapBloc>()
                        .add(const MapEvent.mapReady()),
                    onTap: (_, latLng) {
                      if (state.placeSave.isLoading) return;
                      final isAuthenticated =
                          context.read<AuthBloc>().state.isAuthenticated;
                      if (!isAuthenticated) {
                        const AuthRoute().push(context);
                        return;
                      }
                      CreatePlaceSheet.show(
                        context,
                        lat: latLng.latitude,
                        lng: latLng.longitude,
                      );
                    },
                  ),
                  children: [
                    VectorTileLayer(
                      key: ValueKey(state.tileLayerKey),
                      theme: theme,
                      tileProviders: TileProviders({
                        CubaBasemap.styleSourceId: tileProvider,
                      }),
                      // Raster mode = best FPS (package default; set explicitly).
                      layerMode: VectorTileLayerMode.raster,
                      // Balanced offline caches: cropped Shortbread is already
                      // local SQLite, so a huge file cache mostly duplicates it.
                      concurrency: 2,
                      memoryTileCacheMaxSize: 24 * 1024 * 1024,
                      memoryTileDataCacheMaxSize: 32,
                      fileCacheMaximumSizeInBytes: 50 * 1024 * 1024,
                      textCacheMaxSize: 200,
                      maximumTileSubstitutionDifference: 2,
                    ),
                    MarkerLayer(
                      markers: _markersFor(state.places, colors.markerColor),
                    ),
                    const RichAttributionWidget(
                      attributions: [
                        TextSourceAttribution('OpenStreetMap contributors'),
                        TextSourceAttribution('Shortbread / BBBike'),
                      ],
                    ),
                  ],
                ),
              // Gate only on basemap install/open — mapReady is one post-frame
              // after FlutterMap mounts and needlessly delays first paint.
              if (!_basemapReady && !showBasemapError)
                ColoredBox(
                  color: colors.mapLoadingBackground,
                  child: const Center(child: CircularProgressIndicator()),
                ),
              if (showBasemapError)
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
