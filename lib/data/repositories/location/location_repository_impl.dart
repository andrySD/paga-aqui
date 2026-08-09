import 'package:geolocator/geolocator.dart';
import 'package:paga_aqui/core/errors/app_error_mapper.dart';
import 'package:paga_aqui/core/union_state/union_state.dart';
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
  Future<UnionState<UserLocation>> getCurrentPosition() async {
    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
      return UnionState.data(
        UserLocation(
          lat: position.latitude,
          lng: position.longitude,
          accuracy: position.accuracy,
        ),
      );
    } catch (e) {
      final appError = appErrorFromObject(e);
      return UnionState.error(code: appError.code, message: e.toString());
    }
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
