import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:paga_aqui/core/theme/app_color_scheme.dart';
import 'package:paga_aqui/data/models/location/user_location.dart';
import 'package:paga_aqui/data/models/place/place.dart';
import 'package:paga_aqui/data/providers/map/map_viewport.dart';
import 'package:paga_aqui/data/providers/map/map_viewport_local_cache.dart';
import 'package:paga_aqui/data/repositories/location/location_repository.dart';
import 'package:paga_aqui/extensions/build_context_extension.dart';
import 'package:paga_aqui/features/app/di_container.dart';
import 'package:paga_aqui/features/app/dialogs/show_app_dialog.dart';
import 'package:paga_aqui/features/app/navigation/app_routes.dart';
import 'package:paga_aqui/features/app/widgets/app_svg_icon.dart';
import 'package:paga_aqui/features/app/widgets/refresh_floating_button.dart';
import 'package:paga_aqui/features/auth/bloc/auth_bloc.dart';
import 'package:paga_aqui/features/license/bloc/license_bloc.dart';
import 'package:paga_aqui/features/location/bloc/location_bloc.dart';
import 'package:paga_aqui/features/location/presentation/location_rationale_dialog.dart';
import 'package:paga_aqui/features/map/bloc/map_bloc.dart';
import 'package:paga_aqui/features/map/data/cuba_map_framing.dart';
import 'package:paga_aqui/features/map/platform/mapsforge_map_controller.dart';
import 'package:paga_aqui/features/map/platform/mapsforge_map_view.dart';
import 'package:paga_aqui/features/map/presentation/create_place_sheet.dart';
import 'package:paga_aqui/features/map/presentation/map_search_bar.dart';
import 'package:paga_aqui/features/map/presentation/map_trial_bar.dart';
import 'package:paga_aqui/features/map/presentation/place_details_sheet.dart';
import 'package:paga_aqui/generated/assets.gen.dart';

/// Full-screen interactive map centered on Cuba (native Mapsforge basemap).
class MapPage extends StatefulWidget {
  const MapPage({super.key});

  static const double centerLat = CubaMapFraming.centerLat;
  static const double centerLng = CubaMapFraming.centerLng;
  static const double initialZoom = CubaMapFraming.initialZoom;

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> with WidgetsBindingObserver {
  MapsforgeMapController? _mapController;
  late final MapViewportLocalCache _viewportCache;
  MapViewport? _initialViewport;
  List<Place> _lastSyncedPlaces = const [];
  bool _markerStyleSent = false;
  Brightness? _lastBrightness;
  Place? _deferredFocusPlace;
  bool _deferredFocusCenter = false;
  // Zoom to street level only on the first fix; later updates just recenter so
  // the camera follows without resetting the user's zoom each tick.
  bool _followZoomApplied = false;
  // Last camera-follow coordinates — used so heading-only updates do not call
  // moveTo (native SensorManager owns continuous arrow rotation).
  double? _lastFollowLat;
  double? _lastFollowLng;
  // Monotonic token: each _showUserLocation bumps it; after an await, if the
  // token no longer matches this call was superseded and must not touch camera
  // state (avoids MethodChannel backlog / out-of-order paints).
  int _locationPaintGeneration = 0;

  @override
  void initState() {
    super.initState();
    _viewportCache = di<MapViewportLocalCache>();
    _initialViewport = _viewportCache.read();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      unawaited(_persistMapViewport());
    }
  }

  Future<void> _persistMapViewport() async {
    final controller = _mapController;
    if (controller == null) return;

    try {
      final viewport = await controller.getCamera();
      if (viewport == null) return;
      await _viewportCache.write(viewport);
    } catch (error, stackTrace) {
      debugPrint('Mapsforge camera persistence failed: $error\n$stackTrace');
    }
  }

  @override
  void dispose() {
    // Route disposal can happen while the app stays foregrounded, so persist
    // before releasing the native controller as well as on app lifecycle pause.
    unawaited(_persistMapViewport());
    WidgetsBinding.instance.removeObserver(this);
    _mapController?.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final brightness = Theme.of(context).brightness;
    final previous = _lastBrightness;
    _lastBrightness = brightness;
    // First call only seeds brightness; theme was already passed via creationParams.
    if (previous == null || previous == brightness) return;
    _applyTheme(brightness);
  }

  Future<void> _applyTheme(Brightness brightness) async {
    final controller = _mapController;
    if (controller == null || !mounted) return;
    // setRenderTheme awaits full native basemap reload (clears markers).
    _lastSyncedPlaces = const [];
    _markerStyleSent = false;
    // Drop stale native style so Android seeds from brightness defaults.
    try {
      await controller.setRenderTheme(dark: brightness == Brightness.dark);
    } catch (error, stackTrace) {
      debugPrint('Mapsforge setRenderTheme failed: $error\n$stackTrace');
      return;
    }
    if (!mounted) return;
    // Style before places so bitmaps use the correct light/dark chrome.
    await _sendMarkerStyle(force: true);
    if (!mounted) return;
    await _syncPlaces(context.read<MapBloc>().state.placesForMap);
  }

  void _onControllerCreated(MapsforgeMapController controller) {
    _mapController?.dispose();
    _mapController = controller;
    _markerStyleSent = false;

    controller.onMapReady = () {
      if (!mounted) return;
      final bloc = context.read<MapBloc>();
      bloc.add(const MapEvent.mapReady());
      // Style first, then places — avoids painting markers with the previous theme.
      _restyleAndSyncPlaces();
      _flushDeferredFocus();
    };
    controller.onMapError = (code, _) {
      if (!mounted) return;
      context.read<MapBloc>().add(MapEvent.mapErrorReported(code: code));
    };
    controller.onMapTap = (lat, lng) {
      if (!mounted) return;
      final bloc = context.read<MapBloc>();
      final state = bloc.state;
      if (state.placeSave.isLoading) return;
      final isAuthenticated = context.read<AuthBloc>().state.isAuthenticated;
      if (!isAuthenticated) {
        if (state.selectedPlaceId != null) {
          bloc.add(const MapEvent.markerSelectionCleared());
        }
        const AuthRoute().push(context);
        return;
      }
      bloc.add(MapEvent.createDraftStarted(lat: lat, lng: lng));
      CreatePlaceSheet.show(context, lat: lat, lng: lng);
    };
    controller.onMarkerTap = (placeId) {
      if (!mounted) return;
      final bloc = context.read<MapBloc>();
      // Draft pin is only a drop preview while CreatePlaceSheet is open.
      if (placeId == MapBloc.createDraftPlaceId) {
        bloc.add(MapEvent.markerSelected(placeId: placeId));
        return;
      }
      final alreadySelected = bloc.state.selectedPlaceId == placeId;
      final selected = alreadySelected ? bloc.state.selectedPlace : null;
      bloc.add(MapEvent.markerSelected(placeId: placeId));
      // Same pin does not re-emit MapState; still open details (e.g. after
      // a favorites focus that left the hop running).
      if (selected != null) {
        unawaited(_openSelectedPlace(selected, center: false));
      }
    };
  }

  Future<void> _restyleAndSyncPlaces() async {
    await _sendMarkerStyle(force: true);
    if (!mounted) return;
    await _syncPlaces(context.read<MapBloc>().state.placesForMap);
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
      return;
    }
    if (!mounted) return;
    await _bounceSelected(context.read<MapBloc>().state.selectedPlaceId);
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
        draftCommitted: (draftId, place) async {
          await controller.rebindPlaceId(oldId: draftId, place: place);
          final without = [
            for (final p in _lastSyncedPlaces)
              if (p.id != draftId && p.id != place.id) p,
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
      return;
    }
    if (!mounted) return;
    await _bounceSelected(context.read<MapBloc>().state.selectedPlaceId);
  }

  Future<void> _sendMarkerStyle({bool force = false}) async {
    final controller = _mapController;
    if (controller == null || !mounted) return;
    if (_markerStyleSent && !force) return;
    // Pick static light/dark tokens from brightness so a stale ThemeExtension
    // cannot leave dark labels on a light basemap after a live switch.
    final brightness = Theme.of(context).brightness;
    final colors = brightness == Brightness.dark
        ? AppColorScheme.dark
        : AppColorScheme.light;
    try {
      await controller.setMarkerStyle(
        markerColor: colors.markerColor.toARGB32(),
        attentionMarkerColor: colors.attentionBadge.toARGB32(),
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

  Future<void> _bounceSelected(String? placeId) async {
    try {
      await _mapController?.bounceMarker(placeId ?? '');
    } catch (error, stackTrace) {
      debugPrint('Mapsforge bounceMarker failed: $error\n$stackTrace');
    }
  }

  Future<void> _showUserLocation(UserLocation location) async {
    final controller = _mapController;
    if (controller == null || !mounted) return;
    // Static light/dark tokens so a stale ThemeExtension cannot paint the
    // marker with the wrong chrome after a live theme switch.
    final brightness = Theme.of(context).brightness;
    final colors = brightness == Brightness.dark
        ? AppColorScheme.dark
        : AppColorScheme.light;
    // True when the blue-dot/arrow moved (or first fix). False when only
    // accuracy/heading changed — then we refresh the marker but keep camera.
    final latLngChanged =
        _lastFollowLat != location.lat ||
        _lastFollowLng != location.lng ||
        !_followZoomApplied;
    final generation = ++_locationPaintGeneration;
    try {
      // heading is GPS course when available (seed). Continuous arrow updates
      // come from Android SensorManager inside MapsforgeUserLocationLayer.
      await controller.setUserLocation(
        lat: location.lat,
        lng: location.lng,
        color: colors.userLocation.toARGB32(),
        ring: colors.userLocationRing.toARGB32(),
        accuracy: location.accuracy,
        heading: location.heading,
      );
      // Another location event won while we awaited the channel — bail out.
      if (!mounted || generation != _locationPaintGeneration) return;
      if (!latLngChanged) return;
      // First fix: snap to street level. Later position fixes glide to follow.
      await controller.moveTo(
        lat: location.lat,
        lng: location.lng,
        zoom: _followZoomApplied ? null : CubaMapFraming.placeFocusZoom,
        animate: _followZoomApplied,
      );
      if (generation != _locationPaintGeneration) return;
      _followZoomApplied = true;
      _lastFollowLat = location.lat;
      _lastFollowLng = location.lng;
    } catch (error, stackTrace) {
      debugPrint('Mapsforge setUserLocation failed: $error\n$stackTrace');
    }
  }

  Future<void> _clearUserLocation() async {
    _followZoomApplied = false;
    _lastFollowLat = null;
    _lastFollowLng = null;
    // Invalidate any in-flight _showUserLocation so it cannot re-apply after stop.
    _locationPaintGeneration++;
    try {
      await _mapController?.clearUserLocation();
    } catch (error, stackTrace) {
      debugPrint('Mapsforge clearUserLocation failed: $error\n$stackTrace');
    }
  }

  Future<void> _handleLocationPrompt(LocationPrompt prompt) async {
    if (!mounted) return;
    final l10n = context.l10n;
    final bloc = context.read<LocationBloc>();
    switch (prompt) {
      case LocationPrompt.none:
        return;
      case LocationPrompt.rationale:
        final accepted = await LocationRationaleDialog.show(context);
        if (!mounted) return;
        bloc.add(
          (accepted ?? false)
              ? const LocationEvent.rationaleAccepted()
              : const LocationEvent.rationaleDismissed(),
        );
      case LocationPrompt.permanentlyDenied:
        bloc.add(const LocationEvent.promptHandled());
        await _showOpenSettingsDialog(
          message: l10n.locationPermissionPermanentlyDenied,
          onOpen: di<LocationRepository>().openAppSettings,
        );
      case LocationPrompt.servicesDisabled:
        bloc.add(const LocationEvent.promptHandled());
        await _showOpenSettingsDialog(
          message: l10n.locationServicesDisabled,
          onOpen: di<LocationRepository>().openLocationSettings,
        );
      case LocationPrompt.denied:
        bloc.add(const LocationEvent.promptHandled());
        context.showSnackbar(l10n.locationPermissionDenied, isError: true);
    }
  }

  Future<void> _showOpenSettingsDialog({
    required String message,
    required Future<bool> Function() onOpen,
  }) async {
    if (!mounted) return;
    final l10n = context.l10n;
    final open = await showAppDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: AppSvgIcon(
          asset: Assets.icons.locationOff,
          color: Theme.of(dialogContext).colorScheme.secondary,
        ),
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
    if (open ?? false) {
      await onOpen();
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

  Future<void> _centerSearchResult(Place place) async {
    try {
      await _mapController?.moveTo(
        lat: place.lat,
        lng: place.lng,
        zoom: CubaMapFraming.placeFocusZoom,
      );
    } catch (error, stackTrace) {
      debugPrint('Mapsforge search focus failed: $error\n$stackTrace');
    }
  }

  Future<void> _openSelectedPlace(Place place, {required bool center}) async {
    if (center && _mapController == null) {
      _deferredFocusPlace = place;
      _deferredFocusCenter = center;
      return;
    }
    await _presentSelectedPlace(place, center: center);
  }

  Future<void> _flushDeferredFocus() async {
    final place = _deferredFocusPlace;
    if (place == null) return;
    final center = _deferredFocusCenter;
    _deferredFocusPlace = null;
    _deferredFocusCenter = false;
    await _presentSelectedPlace(place, center: center);
  }

  Future<void> _presentSelectedPlace(
    Place place, {
    required bool center,
  }) async {
    // Create-draft pin is selection-for-bounce only; CreatePlaceSheet is the UI.
    if (place.id == MapBloc.createDraftPlaceId) return;
    if (center) {
      try {
        await _mapController?.moveTo(
          lat: place.lat,
          lng: place.lng,
          zoom: CubaMapFraming.placeFocusZoom,
        );
      } catch (error, stackTrace) {
        debugPrint('Mapsforge moveTo failed: $error\n$stackTrace');
      }
      if (!mounted) return;
      // Drop placeId query so re-opening the map tab does not re-focus.
      // Keep selection so the hop loops until another pin or deselect.
      const MapRoute().replace(context);
      return;
    }
    if (!mounted) return;
    await PlaceDetailsSheet.show(context, place: place);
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
            final nowSuccess =
                current.placesRefresh.isData || current.placesRefresh.isEmpty;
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
              previous.selectedPlaceId != current.selectedPlaceId,
          listener: (context, state) {
            unawaited(_bounceSelected(state.selectedPlaceId));
          },
        ),
        BlocListener<MapBloc, MapState>(
          listenWhen: (previous, current) {
            final place = current.selectedPlace;
            if (place == null) return false;
            if (!MapBloc.shouldOpenPlaceDetails(
              previousSelectedId: previous.selectedPlaceId,
              place: place,
            )) {
              return false;
            }
            final idChanged =
                previous.selectedPlaceId != current.selectedPlaceId;
            final placeResolved =
                previous.selectedPlace == null && current.selectedPlace != null;
            return idChanged || placeResolved;
          },
          listener: (context, state) {
            final place = state.selectedPlace;
            if (place != null) {
              _openSelectedPlace(place, center: state.centerOnSelection);
            }
          },
        ),
        BlocListener<LocationBloc, LocationState>(
          listenWhen: (previous, current) =>
              previous.prompt != current.prompt &&
              current.prompt != LocationPrompt.none,
          listener: (context, state) => _handleLocationPrompt(state.prompt),
        ),
        BlocListener<LocationBloc, LocationState>(
          listenWhen: (previous, current) =>
              previous.locate != current.locate &&
              (current.locate.isData || current.locate.isError),
          listener: (context, state) {
            final location = state.locate.dataOrNull;
            if (location != null) {
              _showUserLocation(location);
              return;
            }
            if (state.locate.isError) {
              context.showSnackbar(l10n.locationUnavailable, isError: true);
            }
          },
        ),
        BlocListener<LocationBloc, LocationState>(
          listenWhen: (previous, current) =>
              previous.tracking && !current.tracking,
          listener: (context, state) => _clearUserLocation(),
        ),
      ],
      child: BlocBuilder<MapBloc, MapState>(
        builder: (context, state) {
          final refreshing = state.placesRefresh.isLoading;
          return Scaffold(
            body: Stack(
              children: [
                if (isAndroid)
                  MapsforgeMapView(
                    initialViewport: _initialViewport,
                    onControllerCreated: _onControllerCreated,
                  )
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
                  // Visual-only overlay: do not absorb hits so pan/pinch on the
                  // Mapsforge PlatformView underneath still work if the loader
                  // briefly overlaps the map.
                  IgnorePointer(
                    child: ColoredBox(
                      color: colors.mapLoadingBackground,
                      child: const Center(child: CircularProgressIndicator()),
                    ),
                  ),
                Positioned(
                  left: 0,
                  right: 0,
                  top: MediaQuery.paddingOf(context).top,
                  child: BlocBuilder<LicenseBloc, LicenseState>(
                    buildWhen: (previous, current) =>
                        previous.isTrialActive != current.isTrialActive ||
                        previous.remainingTrialDays !=
                            current.remainingTrialDays,
                    builder: (context, licenseState) {
                      final showTrialBar = licenseState.isTrialActive;
                      return Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (showTrialBar)
                            MapTrialBar(
                              remainingDays: licenseState.remainingTrialDays,
                            ),
                          Padding(
                            padding: EdgeInsets.fromLTRB(
                              16,
                              showTrialBar ? 12 : 16,
                              16,
                              0,
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                if (isAndroid)
                                  MapSearchBar(
                                    onPlaceSelected: _centerSearchResult,
                                  ),
                                if (state.basemapError) ...[
                                  if (isAndroid) const SizedBox(height: 8),
                                  Material(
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
                                          AppSvgIcon(
                                            asset: Assets.icons.navMap,
                                            color: colors.onTileError,
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              l10n.mapTileLoadError,
                                              style: TextStyle(
                                                color: colors.onTileError,
                                              ),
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
                                ],
                              ],
                            ),
                          ),
                        ],
                      );
                    },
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
                                    const MapEvent.placesRefreshHintDismissed(),
                                  );
                                },
                                icon: AppSvgIcon(
                                  asset: Assets.icons.close,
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
                        BlocBuilder<LocationBloc, LocationState>(
                          buildWhen: (previous, current) =>
                              previous.tracking != current.tracking ||
                              previous.locate.isLoading !=
                                  current.locate.isLoading,
                          builder: (context, locationState) {
                            final tracking = locationState.tracking;
                            final acquiring = locationState.locate.isLoading;
                            return Tooltip(
                              message: l10n.myLocationTooltip,
                              preferBelow: false,
                              child: FloatingActionButton.small(
                                heroTag: 'my_location',
                                backgroundColor: tracking
                                    ? colors.userLocation
                                    : null,
                                foregroundColor: tracking
                                    ? colors.userLocationRing
                                    : null,
                                onPressed: () => context.read<LocationBloc>().add(
                                  tracking
                                      ? const LocationEvent.trackingStopped()
                                      : const LocationEvent.locateRequested(),
                                ),
                                child: acquiring
                                    ? SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: tracking
                                              ? colors.userLocationRing
                                              : colors.markerColor,
                                        ),
                                      )
                                    : AppSvgIcon(
                                        asset: Assets.icons.myLocation,
                                        color: tracking
                                            ? colors.userLocationRing
                                            : Theme.of(
                                                context,
                                              ).colorScheme.onPrimaryContainer,
                                      ),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 8),
                        RefreshFloatingButton(
                          heroTag: 'refresh_places',
                          tooltip: l10n.refreshPlacesTooltip,
                          isLoading: refreshing,
                          onPressed: () {
                            context.read<MapBloc>().add(
                              const MapEvent.placesRefreshRequested(),
                            );
                          },
                        ),
                        const SizedBox(height: 8),
                        FloatingActionButton.small(
                          heroTag: 'zoom_in',
                          tooltip: l10n.zoomInTooltip,
                          onPressed: () => _zoomBy(1),
                          child: AppSvgIcon(
                            asset: Assets.icons.add,
                            color: Theme.of(
                              context,
                            ).colorScheme.onPrimaryContainer,
                          ),
                        ),
                        const SizedBox(height: 8),
                        FloatingActionButton.small(
                          heroTag: 'zoom_out',
                          tooltip: l10n.zoomOutTooltip,
                          onPressed: () => _zoomBy(-1),
                          child: AppSvgIcon(
                            asset: Assets.icons.remove,
                            color: Theme.of(
                              context,
                            ).colorScheme.onPrimaryContainer,
                          ),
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
