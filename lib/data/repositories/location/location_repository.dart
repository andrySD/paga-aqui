import 'package:paga_aqui/data/models/location/user_location.dart';

/// App-level view of the device location permission, decoupled from the plugin.
enum LocationPermissionStatus {
  /// Granted (foreground / while-in-use or always).
  granted,

  /// Denied this time; can be requested again.
  denied,

  /// Denied forever; only the OS settings screen can re-enable it.
  permanentlyDenied,

  /// Blocked by device policy / parental controls.
  restricted,
}

/// Device location access: services state, permission, and the current fix.
abstract class LocationRepository {
  /// Whether the device location service (GPS) is turned on.
  Future<bool> isLocationServiceEnabled();

  /// Current permission without prompting the user.
  Future<LocationPermissionStatus> checkPermission();

  /// Triggers the OS permission prompt and returns the resulting status.
  Future<LocationPermissionStatus> requestPermission();

  /// Live position updates (assumes permission granted + services on).
  ///
  /// Optional [UserLocation.heading] is GPS course when available (seed for the
  /// native arrow until device sensors report). Device compass heading is
  /// owned by the Android Mapsforge layer.
  Stream<UserLocation> positionStream();

  /// Gets one current fix (assumes permission granted + services on).
  Future<UserLocation> currentPosition();

  /// Opens the app settings page (for `permanentlyDenied`).
  Future<bool> openAppSettings();

  /// Opens the device location settings page (for services off).
  Future<bool> openLocationSettings();
}
