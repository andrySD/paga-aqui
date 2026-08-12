part of 'routing_bloc.dart';

enum RoutingPrompt {
  none,
  rationale,
  permanentlyDenied,
  servicesDisabled,
  denied,
}

@freezed
abstract class RoutingState with _$RoutingState {
  const factory RoutingState({
    @Default(UnionState<RoutePlan>.initial()) UnionState<RoutePlan> route,
    LatLng? destination,
    @Default(RoutingPrompt.none) RoutingPrompt prompt,
  }) = _RoutingState;
}
