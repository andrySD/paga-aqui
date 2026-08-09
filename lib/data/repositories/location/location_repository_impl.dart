import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:paga_aqui/data/models/location/user_location.dart';
import 'package:paga_aqui/data/repositories/location/location_repository.dart';

/// [LocationRepository] backed by the geolocator plugin (foreground only).
class LocationRepositoryImpl implements LocationRepository {
  const LocationRepositoryImpl();

  @override
  Future<bool> isLocationServiceEnabled() =>
      Geolocator.isLocationServiceEnabled();

  @override
  Future<LocationPermissionStatus> checkPermission() async =>
      _map(await Geolocator.checkPermission());

  @override
  Future<LocationPermissionStatus> requestPermission() async =>
      _map(await Geolocator.requestPermission());

  @override
  Stream<UserLocation> positionStream() {
    return Geolocator.getPositionStream(locationSettings: _settings()).map(
      (position) => UserLocation(
        lat: position.latitude,
        lng: position.longitude,
        accuracy: position.accuracy,
      ),
    );
  }

  /// On Android, force the raw platform LocationManager (GPS) instead of the
  /// fused provider: fused applies velocity-based smoothing that overshoots by
  /// ~1 block when movement stops, and it depends on Google Play Services,
  /// which is often absent on the Cuban devices we target.
  LocationSettings _settings() {
    const accuracy = LocationAccuracy.high;
    // Emit on ~5m moves to follow travel without flooding updates.
    const distanceFilter = 5;
    if (defaultTargetPlatform == TargetPlatform.android) {
      return AndroidSettings(
        accuracy: accuracy,
        distanceFilter: distanceFilter,
        forceLocationManager: true,
        // Cap update rate — emulator Routes can spam noisy fixes otherwise.
        intervalDuration: Duration(seconds: 1),
      );
    }
    return const LocationSettings(
      accuracy: accuracy,
      distanceFilter: distanceFilter,
    );
  }

  @override
  Future<bool> openAppSettings() => Geolocator.openAppSettings();

  @override
  Future<bool> openLocationSettings() => Geolocator.openLocationSettings();

  LocationPermissionStatus _map(LocationPermission permission) {
    switch (permission) {
      case LocationPermission.always:
      case LocationPermission.whileInUse:
        return LocationPermissionStatus.granted;
      case LocationPermission.deniedForever:
        return LocationPermissionStatus.permanentlyDenied;
      case LocationPermission.unableToDetermine:
        return LocationPermissionStatus.restricted;
      case LocationPermission.denied:
        return LocationPermissionStatus.denied;
    }
  }
}
