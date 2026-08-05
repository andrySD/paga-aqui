import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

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

  /// Bumps to rebuild [TileLayer] and clear failed tiles on retry.
  int _tileLayerKey = 0;
  bool _mapReady = false;
  bool _tileError = false;

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  void _onMapReady() {
    if (!mounted) return;
    setState(() => _mapReady = true);
  }

  void _onTileError(TileImage tile, Object error, StackTrace? stackTrace) {
    if (!mounted || _tileError) return;
    setState(() => _tileError = true);
  }

  void _retryTiles() {
    setState(() {
      _tileError = false;
      _tileLayerKey++;
    });
  }

  void _zoomBy(double delta) {
    final camera = _mapController.camera;
    final nextZoom = (camera.zoom + delta).clamp(
      MapPage.minZoom,
      MapPage.maxZoom,
    );
    _mapController.move(camera.center, nextZoom);
  }

  @override
  Widget build(BuildContext context) {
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
              onMapReady: _onMapReady,
            ),
            children: [
              TileLayer(
                key: ValueKey(_tileLayerKey),
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.paga_aqui',
                maxNativeZoom: 19,
                errorTileCallback: _onTileError,
              ),
              const RichAttributionWidget(
                attributions: [
                  TextSourceAttribution('OpenStreetMap contributors'),
                ],
              ),
            ],
          ),
          if (!_mapReady)
            const ColoredBox(
              color: Color(0xFFE8EEF2),
              child: Center(child: CircularProgressIndicator()),
            ),
          if (_tileError)
            Positioned(
              left: 16,
              right: 16,
              top: MediaQuery.paddingOf(context).top + 16,
              child: Material(
                elevation: 2,
                borderRadius: BorderRadius.circular(8),
                color: Theme.of(context).colorScheme.errorContainer,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.wifi_off,
                        color: Theme.of(context).colorScheme.onErrorContainer,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'No se pudieron cargar los tiles del mapa.',
                          style: TextStyle(
                            color: Theme.of(
                              context,
                            ).colorScheme.onErrorContainer,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: _retryTiles,
                        child: const Text('Reintentar'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          Positioned(
            right: 16,
            bottom: MediaQuery.paddingOf(context).bottom + 72,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                FloatingActionButton.small(
                  heroTag: 'zoom_in',
                  tooltip: 'Acercar',
                  onPressed: () => _zoomBy(1),
                  child: const Icon(Icons.add),
                ),
                const SizedBox(height: 8),
                FloatingActionButton.small(
                  heroTag: 'zoom_out',
                  tooltip: 'Alejar',
                  onPressed: () => _zoomBy(-1),
                  child: const Icon(Icons.remove),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
