import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:paga_aqui/data/models/route/route.dart';
import 'package:paga_aqui/data/providers/map/map_viewport.dart';
import 'package:paga_aqui/data/repositories/location/location_repository.dart';
import 'package:paga_aqui/data/repositories/routing/routing_repository.dart';
import 'package:paga_aqui/extensions/build_context_extension.dart';
import 'package:paga_aqui/features/app/di_container.dart';
import 'package:paga_aqui/features/location/presentation/location_rationale_dialog.dart';
import 'package:paga_aqui/features/map/platform/mapsforge_map_controller.dart';
import 'package:paga_aqui/features/map/platform/mapsforge_map_view.dart';
import 'package:paga_aqui/features/routing/bloc/routing_bloc.dart';
import 'package:paga_aqui/l10n/app_localizations.dart';

class DirectionsPage extends StatelessWidget {
  const DirectionsPage({
    required this.placeTitle,
    required this.destination,
    this.locationRepository,
    this.routingRepository,
    super.key,
  });

  final String placeTitle;
  final LatLng destination;
  final LocationRepository? locationRepository;
  final RoutingRepository? routingRepository;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => RoutingBloc(
        locationRepository: locationRepository ?? di<LocationRepository>(),
        routingRepository: routingRepository ?? di<RoutingRepository>(),
      )..add(RoutingEvent.routeRequested(destination: destination)),
      child: _DirectionsView(
        placeTitle: placeTitle,
        destination: destination,
        locationRepository: locationRepository ?? di<LocationRepository>(),
      ),
    );
  }
}

class _DirectionsView extends StatefulWidget {
  const _DirectionsView({
    required this.placeTitle,
    required this.destination,
    required this.locationRepository,
  });

  final String placeTitle;
  final LatLng destination;
  final LocationRepository locationRepository;

  @override
  State<_DirectionsView> createState() => _DirectionsViewState();
}

class _DirectionsViewState extends State<_DirectionsView> {
  late final MapController _mapController = MapController();
  MapsforgeMapController? _nativeMapController;
  RoutePlan? _pendingFit;
  bool _mapReady = false;
  Brightness? _lastBrightness;

  bool get _usesNativeMap => defaultTargetPlatform == TargetPlatform.android;

  @override
  void dispose() {
    _nativeMapController?.dispose();
    _mapController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final brightness = Theme.of(context).brightness;
    if (_lastBrightness == brightness) return;
    _lastBrightness = brightness;
    final controller = _nativeMapController;
    if (controller != null) {
      _syncNativeMapAppearance(controller);
    }
  }

  Future<void> _handlePrompt(RoutingPrompt prompt) async {
    final bloc = context.read<RoutingBloc>();
    switch (prompt) {
      case RoutingPrompt.none:
        return;
      case RoutingPrompt.rationale:
        final accepted = await LocationRationaleDialog.show(context);
        if (!mounted) return;
        bloc.add(
          (accepted ?? false)
              ? const RoutingEvent.rationaleAccepted()
              : const RoutingEvent.rationaleDismissed(),
        );
      case RoutingPrompt.permanentlyDenied:
        bloc.add(const RoutingEvent.promptHandled());
        await _showOpenSettingsDialog(
          message: context.l10n.locationPermissionPermanentlyDenied,
          onOpen: widget.locationRepository.openAppSettings,
        );
      case RoutingPrompt.servicesDisabled:
        bloc.add(const RoutingEvent.promptHandled());
        await _showOpenSettingsDialog(
          message: context.l10n.locationServicesDisabled,
          onOpen: widget.locationRepository.openLocationSettings,
        );
      case RoutingPrompt.denied:
        bloc.add(const RoutingEvent.promptHandled());
        context.showSnackbar(
          context.l10n.locationPermissionDenied,
          isError: true,
        );
    }
  }

  Future<void> _showOpenSettingsDialog({
    required String message,
    required Future<bool> Function() onOpen,
  }) async {
    if (!mounted) return;
    final l10n = context.l10n;
    final open = await showDialog<bool>(
      context: context,
      barrierColor: context.colorScheme.modalBarrier,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(Icons.location_off),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.openSettings),
          ),
        ],
      ),
    );
    if (open ?? false) await onOpen();
  }

  void _handleMapReady() {
    _mapReady = true;
    if (_usesNativeMap) {
      _syncNativeMapState();
    }
    _fitPendingRoute();
  }

  void _onNativeMapControllerCreated(MapsforgeMapController controller) {
    _nativeMapController?.dispose();
    _nativeMapController = controller;
    controller.onMapReady = _handleMapReady;
    controller.onMapError = (_, __) {};
    _syncNativeMapAppearance(controller);
    _syncNativeMapState();
  }

  void _queueFit(RoutePlan plan) {
    if (!plan.hasValidGeometry ||
        !_isValidPoint(plan.origin) ||
        !_isValidPoint(plan.destination)) {
      return;
    }
    _pendingFit = plan;
    if (_mapReady) _fitPendingRoute();
  }

  void _fitPendingRoute() {
    final plan = _pendingFit;
    if (plan == null || !mounted) return;
    _pendingFit = null;
    if (_usesNativeMap) {
      final viewport = _viewportForRoute(plan);
      _nativeMapController?.moveTo(
        lat: viewport.lat,
        lng: viewport.lng,
        zoom: viewport.zoom,
      );
      return;
    }
    final bounds = LatLngBounds.fromPoints([plan.origin, plan.destination]);
    _mapController.fitCamera(
      CameraFit.bounds(
        bounds: bounds,
        padding: const EdgeInsets.all(56),
        maxZoom: 15,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<RoutingBloc, RoutingState>(
      listenWhen: (previous, current) =>
          previous.prompt != current.prompt ||
          previous.route.isData != current.route.isData,
      listener: (context, state) {
        if (state.prompt != RoutingPrompt.none) {
          _handlePrompt(state.prompt);
        }
        final plan = state.route.dataOrNull;
        if (plan != null) _queueFit(plan);
        if (_usesNativeMap) _syncNativeMapState();
      },
      builder: (context, state) {
        final plan = state.route.dataOrNull;
        return Scaffold(
          appBar: AppBar(title: Text(context.l10n.directionsTitle)),
          body: Column(
            children: [
              Expanded(
                flex: plan == null ? 1 : 3,
                child: Stack(
                  children: [
                    _RouteMap(
                      placeTitle: widget.placeTitle,
                      controller: _mapController,
                      nativeControllerCreated: _onNativeMapControllerCreated,
                      destination: widget.destination,
                      plan: plan,
                      onMapReady: _handleMapReady,
                    ),
                    if (state.route.isLoading)
                      _StatusOverlay(
                        icon: const CircularProgressIndicator(),
                        message: context.l10n.directionsLoading,
                      ),
                    if (state.route.isEmpty)
                      _StatusOverlay(
                        icon: Icon(
                          Icons.route_outlined,
                          color: context.colorScheme.markerColor,
                        ),
                        message: context.l10n.directionsNoRoute,
                        action: FilledButton.icon(
                          onPressed: () => context.read<RoutingBloc>().add(
                            const RoutingEvent.retryPressed(),
                          ),
                          icon: const Icon(Icons.refresh),
                          label: Text(context.l10n.retry),
                        ),
                      ),
                    if (state.route.isError)
                      _StatusOverlay(
                        icon: Icon(
                          Icons.cloud_off,
                          color: context.colorScheme.markerColor,
                        ),
                        message: _errorMessage(context, state),
                        action: FilledButton.icon(
                          onPressed: () => context.read<RoutingBloc>().add(
                            const RoutingEvent.retryPressed(),
                          ),
                          icon: const Icon(Icons.refresh),
                          label: Text(context.l10n.retry),
                        ),
                      ),
                    if (state.route.isInitial &&
                        state.prompt == RoutingPrompt.none &&
                        state.destination != null)
                      _StatusOverlay(
                        icon: Icon(
                          Icons.location_on_outlined,
                          color: context.colorScheme.markerColor,
                        ),
                        message: context.l10n.directionsLocationRequired,
                        action: FilledButton.icon(
                          onPressed: () => context.read<RoutingBloc>().add(
                            const RoutingEvent.retryPressed(),
                          ),
                          icon: const Icon(Icons.refresh),
                          label: Text(context.l10n.retry),
                        ),
                      ),
                  ],
                ),
              ),
              if (plan != null)
                Expanded(
                  flex: 2,
                  child: _RouteSummary(
                    placeTitle: widget.placeTitle,
                    plan: plan,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  String _errorMessage(BuildContext context, RoutingState state) {
    if (state.route.errorCode == RoutingErrorKind.network.name) {
      return context.l10n.errorNetworkFailed;
    }
    return context.l10n.directionsError;
  }

  static bool _isValidPoint(LatLng point) =>
      point.latitude.isFinite &&
      point.longitude.isFinite &&
      point.latitude >= -90 &&
      point.latitude <= 90 &&
      point.longitude >= -180 &&
      point.longitude <= 180;

  void _syncNativeMapAppearance(MapsforgeMapController controller) {
    final colors = context.colorScheme;
    controller.setRenderTheme(
      dark: Theme.of(context).brightness == Brightness.dark,
    );
    controller.setMarkerStyle(
      markerColor: colors.markerColor.toARGB32(),
      attentionMarkerColor: colors.markerColor.toARGB32(),
      labelBackground: colors.placeLabelBackground.toARGB32(),
      labelForeground: colors.placeLabelForeground.toARGB32(),
      shadowColor: colors.markerOutline.toARGB32(),
    );
  }

  void _syncNativeMapState() {
    if (!_usesNativeMap || !_mapReady) return;
    final controller = _nativeMapController;
    if (controller == null) return;
    final state = context.read<RoutingBloc>().state;
    final plan = state.route.dataOrNull;
    controller.setRouteDestination(
      title: widget.placeTitle,
      lat: widget.destination.latitude,
      lng: widget.destination.longitude,
    );
    if (plan == null || !plan.hasValidGeometry) {
      controller.clearRouteGeometry();
      controller.clearUserLocation();
      return;
    }
    final colors = context.colorScheme;
    controller.setRouteGeometry(
      plan.geometry,
      color: colors.markerColor.toARGB32(),
    );
    controller.setUserLocation(
      lat: plan.origin.latitude,
      lng: plan.origin.longitude,
      color: colors.userLocation.toARGB32(),
      ring: colors.userLocationRing.toARGB32(),
    );
  }

  MapViewport _viewportForRoute(RoutePlan plan) {
    final points = plan.geometry.isNotEmpty
        ? plan.geometry
        : <LatLng>[plan.origin, plan.destination];
    final lats = points.map((point) => point.latitude);
    final lngs = points.map((point) => point.longitude);
    final south = lats.reduce((a, b) => a < b ? a : b);
    final north = lats.reduce((a, b) => a > b ? a : b);
    final west = lngs.reduce((a, b) => a < b ? a : b);
    final east = lngs.reduce((a, b) => a > b ? a : b);
    final centerLat = (south + north) / 2;
    final centerLng = (west + east) / 2;
    final span = [north - south, east - west].reduce((a, b) => a > b ? a : b);
    final zoom = switch (span) {
      <= 0.01 => 16.5,
      <= 0.03 => 15.2,
      <= 0.08 => 14.2,
      <= 0.16 => 13.2,
      <= 0.28 => 12.4,
      _ => 11.6,
    };
    return MapViewport.tryCreate(lat: centerLat, lng: centerLng, zoom: zoom) ??
        MapViewport.tryCreate(
          lat: widget.destination.latitude,
          lng: widget.destination.longitude,
          zoom: 14,
        )!;
  }
}

class _RouteMap extends StatelessWidget {
  const _RouteMap({
    required this.placeTitle,
    required this.controller,
    required this.nativeControllerCreated,
    required this.destination,
    required this.plan,
    required this.onMapReady,
  });

  final String placeTitle;
  final MapController controller;
  final void Function(MapsforgeMapController controller)
  nativeControllerCreated;
  final LatLng destination;
  final RoutePlan? plan;
  final VoidCallback onMapReady;

  @override
  Widget build(BuildContext context) {
    if (defaultTargetPlatform == TargetPlatform.android) {
      return MapsforgeMapView(
        initialViewport: MapViewport.tryCreate(
          lat: destination.latitude,
          lng: destination.longitude,
          zoom: 14,
        ),
        onControllerCreated: nativeControllerCreated,
      );
    }
    final colors = context.colorScheme;
    final l10n = context.l10n;
    final hasPlanGeometry = plan?.hasValidGeometry ?? false;
    final points = <LatLng>[
      if (plan != null && _isValidPoint(plan!.origin)) plan!.origin,
      destination,
    ];

    return FlutterMap(
      mapController: controller,
      options: MapOptions(
        initialCenter: destination,
        initialZoom: 13,
        backgroundColor: colors.mapLoadingBackground,
        onMapReady: onMapReady,
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.asddev.paga_aqui',
        ),
        if (hasPlanGeometry)
          PolylineLayer(
            polylines: [
              Polyline(
                points: plan!.geometry,
                strokeWidth: 5,
                color: colors.markerColor,
              ),
            ],
          ),
        MarkerLayer(
          markers: [
            if (points.length == 2)
              Marker(
                point: points.first,
                width: 48,
                height: 48,
                child: Icon(
                  Icons.my_location,
                  color: colors.userLocation,
                  size: 34,
                ),
              ),
            Marker(
              point: destination,
              width: 48,
              height: 48,
              child: Icon(
                Icons.location_on,
                color: colors.markerColor,
                size: 38,
              ),
            ),
          ],
        ),
        Positioned(
          right: 8,
          bottom: 8,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: colors.placeLabelBackground,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
              child: Text(
                l10n.mapOsmAttribution,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: colors.placeLabelForeground,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  static bool _isValidPoint(LatLng point) =>
      point.latitude.isFinite &&
      point.longitude.isFinite &&
      point.latitude >= -90 &&
      point.latitude <= 90 &&
      point.longitude >= -180 &&
      point.longitude <= 180;
}

class _StatusOverlay extends StatelessWidget {
  const _StatusOverlay({
    required this.icon,
    required this.message,
    this.action,
  });

  final Widget icon;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    return Positioned.fill(
      child: ColoredBox(
        color: colors.mapLoadingBackground.withValues(alpha: 0.82),
        child: Center(
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  icon,
                  const SizedBox(height: 16),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 280),
                    child: Text(
                      message,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ),
                  if (action != null) ...[const SizedBox(height: 16), action!],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RouteSummary extends StatelessWidget {
  const _RouteSummary({required this.placeTitle, required this.plan});

  final String placeTitle;
  final RoutePlan plan;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    return Material(
      color: Theme.of(context).colorScheme.surface,
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                placeTitle,
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 16,
                runSpacing: 8,
                children: [
                  _SummaryValue(
                    icon: Icons.straighten,
                    value: _formatDistance(l10n, plan.distanceMeters),
                  ),
                  _SummaryValue(
                    icon: Icons.schedule,
                    value: _formatDuration(l10n, plan.durationSeconds),
                  ),
                ],
              ),
              if (plan.steps.isNotEmpty) ...[
                const SizedBox(height: 20),
                Text(
                  l10n.directionsSteps,
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                for (var index = 0; index < plan.steps.length; index++)
                  _RouteStepTile(index: index, step: plan.steps[index]),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _formatDistance(AppLocalizations l10n, double meters) {
    if (meters < 1000) {
      return l10n.routeDistanceMeters(meters.round());
    }
    return l10n.routeDistanceKilometers((meters / 1000).toStringAsFixed(1));
  }

  String _formatDuration(AppLocalizations l10n, double seconds) {
    final totalMinutes = (seconds / 60).ceil();
    if (totalMinutes < 60) return l10n.routeEtaMinutes(totalMinutes);
    return l10n.routeEtaHours(totalMinutes ~/ 60, totalMinutes % 60);
  }
}

class _SummaryValue extends StatelessWidget {
  const _SummaryValue({required this.icon, required this.value});

  final IconData icon;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 20, color: colors.markerColor),
        const SizedBox(width: 6),
        Text(value),
      ],
    );
  }
}

class _RouteStepTile extends StatelessWidget {
  const _RouteStepTile({required this.index, required this.step});

  final int index;
  final RouteStep step;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    final l10n = context.l10n;
    final name = step.name.trim().isEmpty ? l10n.directionsContinue : step.name;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 14,
            backgroundColor: colors.markerColor,
            foregroundColor: Theme.of(context).colorScheme.onPrimary,
            child: Text('${index + 1}'),
          ),
          const SizedBox(width: 12),
          Icon(_stepIcon(step), color: colors.markerColor),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name),
                const SizedBox(height: 2),
                Text(
                  _formatDistance(l10n, step.distanceMeters),
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: colors.inputLabel),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatDistance(AppLocalizations l10n, double meters) {
    if (meters < 1000) return l10n.routeDistanceMeters(meters.round());
    return l10n.routeDistanceKilometers((meters / 1000).toStringAsFixed(1));
  }

  IconData _stepIcon(RouteStep step) {
    final type = step.maneuverType;
    final modifier = step.maneuverModifier ?? '';
    if (type == 'arrive') return Icons.flag_outlined;
    if (type == 'depart') return Icons.navigation_outlined;
    if (type == 'roundabout') return Icons.roundabout_right;
    if (modifier.contains('right')) return Icons.turn_right;
    if (modifier.contains('left')) return Icons.turn_left;
    if (type == 'uturn') return Icons.u_turn_left;
    if (type == 'merge' || type == 'fork') return Icons.alt_route;
    return Icons.straight;
  }
}
