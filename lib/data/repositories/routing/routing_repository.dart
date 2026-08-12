import 'package:latlong2/latlong.dart';
import 'package:paga_aqui/data/models/location/user_location.dart';
import 'package:paga_aqui/data/models/route/route.dart';

abstract class RoutingRepository {
  Future<RoutePlan> getRoute({
    required UserLocation origin,
    required LatLng destination,
  });
}

enum RoutingErrorKind { network, invalidResponse, service }

class RoutingException implements Exception {
  const RoutingException(this.kind, {this.cause});

  final RoutingErrorKind kind;
  final Object? cause;

  @override
  String toString() => 'RoutingException($kind)';
}

class NoRouteException implements Exception {
  const NoRouteException();

  @override
  String toString() => 'NoRouteException()';
}
