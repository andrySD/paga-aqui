part of 'location_bloc.dart';

@freezed
class LocationEvent with _$LocationEvent {
  /// FAB pressed: run service + permission checks and locate.
  const factory LocationEvent.locateRequested() = _LocationEventLocateRequested;

  /// User accepted the rationale: trigger the OS permission prompt.
  const factory LocationEvent.rationaleAccepted() =
      _LocationEventRationaleAccepted;

  /// User dismissed the rationale without granting.
  const factory LocationEvent.rationaleDismissed() =
      _LocationEventRationaleDismissed;

  /// UI consumed the current one-shot [LocationPrompt]; reset it.
  const factory LocationEvent.promptHandled() = _LocationEventPromptHandled;
}
