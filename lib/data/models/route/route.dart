import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:latlong2/latlong.dart';

part 'route.freezed.dart';

@freezed
abstract class RouteStep with _$RouteStep {
  const factory RouteStep({
    required double distanceMeters,
    required double durationSeconds,
    required String name,
    String? maneuverType,
    String? maneuverModifier,
  }) = _RouteStep;
}

@freezed
abstract class RoutePlan with _$RoutePlan {
  const factory RoutePlan({
    required LatLng origin,
    required LatLng destination,
    required List<LatLng> geometry,
    required double distanceMeters,
    required double durationSeconds,
    @Default(<RouteStep>[]) List<RouteStep> steps,
  }) = _RoutePlan;

  const RoutePlan._();

  /// Prevents camera fitting from using a bad point if a provider changes.
  bool get hasValidGeometry =>
      geometry.length >= 2 &&
      geometry.every(
        (point) =>
            point.latitude.isFinite &&
            point.longitude.isFinite &&
            point.latitude >= -90 &&
            point.latitude <= 90 &&
            point.longitude >= -180 &&
            point.longitude <= 180,
      );
}
