part of 'routing_bloc.dart';

@freezed
class RoutingEvent with _$RoutingEvent {
  const factory RoutingEvent.routeRequested({required LatLng destination}) =
      _RoutingEventRouteRequested;

  const factory RoutingEvent.retryPressed() = _RoutingEventRetryPressed;

  const factory RoutingEvent.rationaleAccepted() =
      _RoutingEventRationaleAccepted;

  const factory RoutingEvent.rationaleDismissed() =
      _RoutingEventRationaleDismissed;

  const factory RoutingEvent.promptHandled() = _RoutingEventPromptHandled;
}
