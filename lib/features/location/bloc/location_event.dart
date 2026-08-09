part of 'location_bloc.dart';

@freezed
class LocationEvent with _$LocationEvent {
  /// FAB pressed: run service + permission checks and start tracking.
  const factory LocationEvent.locateRequested() = _LocationEventLocateRequested;

  /// User accepted the rationale: trigger the OS permission prompt.
  const factory LocationEvent.rationaleAccepted() =
      _LocationEventRationaleAccepted;

  /// User dismissed the rationale without granting.
  const factory LocationEvent.rationaleDismissed() =
      _LocationEventRationaleDismissed;

  /// Stop following the user and drop the current fix.
  const factory LocationEvent.trackingStopped() = _LocationEventTrackingStopped;

  /// UI consumed the current one-shot [LocationPrompt]; reset it.
  const factory LocationEvent.promptHandled() = _LocationEventPromptHandled;

  /// New position from the live stream (internal).
  const factory LocationEvent.positionChanged({
    required UserLocation location,
  }) = _LocationEventPositionChanged;

  /// The position stream errored out (internal).
  const factory LocationEvent.trackingFailed({String? code}) =
      _LocationEventTrackingFailed;
}
