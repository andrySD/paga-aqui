part of 'location_bloc.dart';

/// One-shot UI signal the [LocationBloc] raises for the map to react to.
enum LocationPrompt {
  /// Nothing pending.
  none,

  /// Show the rationale before the OS permission prompt.
  rationale,

  /// Permission is permanently denied; offer to open app settings.
  permanentlyDenied,

  /// Device location service is off; offer to open location settings.
  servicesDisabled,

  /// Permission denied this attempt; inform the user.
  denied,
}

@freezed
abstract class LocationState with _$LocationState {
  const factory LocationState({
    @Default(UnionState<UserLocation>.initial())
    UnionState<UserLocation> locate,
    @Default(LocationPrompt.none) LocationPrompt prompt,
    /// Whether the live position stream is active (following the user).
    @Default(false) bool tracking,
  }) = _LocationState;

  const LocationState._();
}
