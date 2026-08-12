import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import 'package:paga_aqui/data/models/location/user_location.dart';
import 'package:paga_aqui/data/models/route/route.dart';
import 'package:paga_aqui/data/repositories/routing/routing_repository.dart';

class OsrmRoutingRepository implements RoutingRepository {
  OsrmRoutingRepository({
    required http.Client client,
    Duration requestTimeout = const Duration(seconds: 15),
  }) : _client = client,
       _requestTimeout = requestTimeout;

  static const baseUrl = 'https://router.project-osrm.org';
  static const userAgent =
      'PagaAqui/0.1 (+https://github.com/andrySD/paga-aqui)';

  final http.Client _client;
  final Duration _requestTimeout;

  @override
  Future<RoutePlan> getRoute({
    required UserLocation origin,
    required LatLng destination,
  }) async {
    final uri =
        Uri.parse(
          '$baseUrl/route/v1/driving/'
          '${origin.lng},${origin.lat};${destination.longitude},${destination.latitude}',
        ).replace(
          queryParameters: const {
            'steps': 'true',
            'geometries': 'geojson',
            'overview': 'full',
            'alternatives': 'false',
          },
        );

    late http.Response response;
    try {
      response = await _client
          .get(
            uri,
            headers: const {
              'Accept': 'application/json',
              'User-Agent': userAgent,
            },
          )
          .timeout(_requestTimeout);
    } on TimeoutException catch (error) {
      throw RoutingException(RoutingErrorKind.network, cause: error);
    } on SocketException catch (error) {
      throw RoutingException(RoutingErrorKind.network, cause: error);
    } on http.ClientException catch (error) {
      throw RoutingException(RoutingErrorKind.network, cause: error);
    }

    if (response.statusCode != 200) {
      throw const RoutingException(RoutingErrorKind.service);
    }

    final Object? payload;
    try {
      payload = jsonDecode(response.body);
    } on FormatException catch (error) {
      throw RoutingException(RoutingErrorKind.invalidResponse, cause: error);
    }

    final body = _asMap(payload);
    final code = body['code'];
    if (code is! String) {
      throw const RoutingException(RoutingErrorKind.invalidResponse);
    }
    if (code == 'NoRoute') throw const NoRouteException();
    if (code != 'Ok') {
      throw const RoutingException(RoutingErrorKind.service);
    }

    final routes = body['routes'];
    if (routes is! List) {
      throw const RoutingException(RoutingErrorKind.invalidResponse);
    }
    if (routes.isEmpty) {
      throw const NoRouteException();
    }

    final route = _asMap(routes.first);
    final geometry = _parseGeometry(route['geometry']);
    final distanceMeters = _nonNegativeFinite(route['distance']);
    final durationSeconds = _nonNegativeFinite(route['duration']);

    return RoutePlan(
      origin: LatLng(origin.lat, origin.lng),
      destination: destination,
      geometry: geometry,
      distanceMeters: distanceMeters,
      durationSeconds: durationSeconds,
      steps: _parseSteps(route['legs']),
    );
  }

  Map<String, dynamic> _asMap(Object? value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) {
      return value.map((key, value) => MapEntry(key.toString(), value));
    }
    throw const RoutingException(RoutingErrorKind.invalidResponse);
  }

  List<LatLng> _parseGeometry(Object? value) {
    final geometry = _asMap(value);
    if (geometry['type'] != 'LineString') {
      throw const RoutingException(RoutingErrorKind.invalidResponse);
    }

    final coordinates = geometry['coordinates'];
    if (coordinates is! List || coordinates.length < 2) {
      throw const RoutingException(RoutingErrorKind.invalidResponse);
    }

    return coordinates
        .map((coordinate) {
          if (coordinate is! List || coordinate.length < 2) {
            throw const RoutingException(RoutingErrorKind.invalidResponse);
          }
          final longitude = _coordinate(coordinate[0]);
          final latitude = _coordinate(coordinate[1]);
          if (longitude < -180 ||
              longitude > 180 ||
              latitude < -90 ||
              latitude > 90) {
            throw const RoutingException(RoutingErrorKind.invalidResponse);
          }
          return LatLng(latitude, longitude);
        })
        .toList(growable: false);
  }

  List<RouteStep> _parseSteps(Object? value) {
    if (value == null) return const [];
    if (value is! List) {
      throw const RoutingException(RoutingErrorKind.invalidResponse);
    }

    final steps = <RouteStep>[];
    for (final rawLeg in value) {
      final leg = _asMap(rawLeg);
      final rawSteps = leg['steps'];
      if (rawSteps == null) continue;
      if (rawSteps is! List) {
        throw const RoutingException(RoutingErrorKind.invalidResponse);
      }
      for (final rawStep in rawSteps) {
        final step = _asMap(rawStep);
        final rawName = step['name'];
        if (rawName != null && rawName is! String) {
          throw const RoutingException(RoutingErrorKind.invalidResponse);
        }

        String? maneuverType;
        String? maneuverModifier;
        final rawManeuver = step['maneuver'];
        if (rawManeuver != null) {
          final maneuver = _asMap(rawManeuver);
          final rawType = maneuver['type'];
          final rawModifier = maneuver['modifier'];
          if (rawType != null && rawType is! String ||
              rawModifier != null && rawModifier is! String) {
            throw const RoutingException(RoutingErrorKind.invalidResponse);
          }
          maneuverType = rawType as String?;
          maneuverModifier = rawModifier as String?;
        }

        steps.add(
          RouteStep(
            distanceMeters: _nonNegativeFinite(step['distance']),
            durationSeconds: _nonNegativeFinite(step['duration']),
            name: rawName as String? ?? '',
            maneuverType: maneuverType,
            maneuverModifier: maneuverModifier,
          ),
        );
      }
    }
    return steps;
  }

  double _coordinate(Object? value) {
    if (value is! num || !value.toDouble().isFinite) {
      throw const RoutingException(RoutingErrorKind.invalidResponse);
    }
    return value.toDouble();
  }

  double _nonNegativeFinite(Object? value) {
    final number = _coordinate(value);
    if (number < 0) {
      throw const RoutingException(RoutingErrorKind.invalidResponse);
    }
    return number;
  }
}
