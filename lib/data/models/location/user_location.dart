import 'package:freezed_annotation/freezed_annotation.dart';

part 'user_location.freezed.dart';

/// In-memory device GPS fix (WGS84) with optional horizontal [accuracy] meters
/// and optional [heading] (degrees clockwise from north).
@freezed
abstract class UserLocation with _$UserLocation {
  const factory UserLocation({
    required double lat,
    required double lng,
    double? accuracy,

    /// Device/course heading in degrees clockwise from north (0–360).
    /// Null when unavailable (no compass, stationary GPS without course, etc.).
    double? heading,
  }) = _UserLocation;

  const UserLocation._();

  /// Returns [raw] when it is a usable heading; otherwise null.
  ///
  /// Geolocator commonly reports `-1` (or NaN) when course is unknown.
  static double? sanitizeHeading(double? raw) {
    if (raw == null || raw.isNaN || raw.isInfinite) return null;
    if (raw < 0 || raw > 360) return null;
    return raw;
  }
}
