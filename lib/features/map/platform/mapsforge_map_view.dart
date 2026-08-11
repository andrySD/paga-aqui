import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:paga_aqui/data/providers/map/map_viewport.dart';
import 'package:paga_aqui/features/map/data/cuba_map_framing.dart';
import 'package:paga_aqui/features/map/platform/mapsforge_map_controller.dart';

/// Android-only Mapsforge basemap hosted in a PlatformView (Texture Layer).
class MapsforgeMapView extends StatefulWidget {
  const MapsforgeMapView({
    required this.onControllerCreated,
    super.key,
    this.initialViewport,
    this.useHybridComposition = false,
  });

  final void Function(MapsforgeMapController controller) onControllerCreated;

  /// Valid saved camera state. Null keeps the default Cuba framing.
  final MapViewport? initialViewport;

  /// When true, uses Hybrid Composition instead of Texture Layer.
  final bool useHybridComposition;

  static const viewType = 'com.asddev.paga_aqui/mapsforge_map';

  @override
  State<MapsforgeMapView> createState() => _MapsforgeMapViewState();
}

class _MapsforgeMapViewState extends State<MapsforgeMapView> {
  MapsforgeMapController? _controller;

  Map<String, dynamic> _creationParams(BuildContext context) {
    final viewport = widget.initialViewport;
    return <String, dynamic>{
      'south': CubaMapFraming.south,
      'west': CubaMapFraming.west,
      'north': CubaMapFraming.north,
      'east': CubaMapFraming.east,
      'centerLat': viewport?.lat ?? CubaMapFraming.centerLat,
      'centerLng': viewport?.lng ?? CubaMapFraming.centerLng,
      'initialZoom': viewport?.zoom ?? CubaMapFraming.initialZoom,
      'minZoom': CubaMapFraming.minZoom,
      'maxZoom': CubaMapFraming.maxZoom,
      'dark': Theme.of(context).brightness == Brightness.dark,
    };
  }

  void _onPlatformViewCreated(int viewId) {
    final controller = MapsforgeMapController(viewId: viewId);
    _controller?.dispose();
    _controller = controller;
    widget.onControllerCreated(controller);
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (defaultTargetPlatform != TargetPlatform.android) {
      return const SizedBox.expand();
    }

    if (widget.useHybridComposition) {
      return PlatformViewLink(
        viewType: MapsforgeMapView.viewType,
        surfaceFactory: (context, controller) {
          return AndroidViewSurface(
            controller: controller as AndroidViewController,
            gestureRecognizers: const <Factory<OneSequenceGestureRecognizer>>{},
            hitTestBehavior: PlatformViewHitTestBehavior.opaque,
          );
        },
        onCreatePlatformView: (params) {
          return PlatformViewsService.initSurfaceAndroidView(
            id: params.id,
            viewType: MapsforgeMapView.viewType,
            layoutDirection: TextDirection.ltr,
            creationParams: _creationParams(context),
            creationParamsCodec: const StandardMessageCodec(),
            onFocus: () => params.onFocusChanged(true),
          )
            ..addOnPlatformViewCreatedListener(params.onPlatformViewCreated)
            ..addOnPlatformViewCreatedListener(_onPlatformViewCreated)
            ..create();
        },
      );
    }

    return AndroidView(
      viewType: MapsforgeMapView.viewType,
      layoutDirection: TextDirection.ltr,
      creationParams: _creationParams(context),
      creationParamsCodec: const StandardMessageCodec(),
      onPlatformViewCreated: _onPlatformViewCreated,
      gestureRecognizers: const <Factory<OneSequenceGestureRecognizer>>{},
    );
  }
}
