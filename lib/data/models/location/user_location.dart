import 'package:freezed_annotation/freezed_annotation.dart';

part 'user_location.freezed.dart';

/// In-memory device GPS fix (WGS84) with optional horizontal [accuracy] meters.
@freezed
abstract class UserLocation with _$UserLocation {
  const factory UserLocation({
    required double lat,
    required double lng,
    double? accuracy,
  }) = _UserLocation;

  const UserLocation._();
}
