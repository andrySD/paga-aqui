import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:latlong2/latlong.dart';
import 'package:paga_aqui/data/models/location/user_location.dart';
import 'package:paga_aqui/data/repositories/routing/routing_repository.dart';
import 'package:paga_aqui/data/repositories/routing/routing_repository_impl.dart';

const _origin = UserLocation(lat: 23.1, lng: -82.4);
const _destination = LatLng(23.2, -82.3);

Map<String, dynamic> _validResponse() => {
  'code': 'Ok',
  'routes': [
    {
      'distance': 1250.5,
      'duration': 420.0,
      'geometry': {
        'type': 'LineString',
        'coordinates': [
          [-82.4, 23.1],
          [-82.35, 23.15],
          [-82.3, 23.2],
        ],
      },
      'legs': [
        {
          'steps': [
            {
              'distance': 500,
              'duration': 120,
              'name': 'Avenida 23',
              'maneuver': {'type': 'depart'},
            },
            {
              'distance': 750.5,
              'duration': 300,
              'name': 'Calle 12',
              'maneuver': {'type': 'turn', 'modifier': 'right'},
            },
          ],
        },
      ],
    },
  ],
};

Future<void> _expectRoutingError(
  Future<Object?> Function() action,
  RoutingErrorKind kind,
) async {
  await expectLater(
    action,
    throwsA(
      isA<RoutingException>().having((error) => error.kind, 'kind', kind),
    ),
  );
}

void main() {
  test(
    'sends longitude-first OSRM request and parses geometry and steps',
    () async {
      late http.Request request;
      final client = MockClient((incoming) async {
        request = incoming;
        return http.Response(jsonEncode(_validResponse()), 200);
      });
      final repository = OsrmRoutingRepository(client: client);

      final route = await repository.getRoute(
        origin: _origin,
        destination: _destination,
      );

      expect(
        request.url.path,
        contains('/route/v1/driving/-82.4,23.1;-82.3,23.2'),
      );
      expect(request.url.queryParameters, {
        'steps': 'true',
        'geometries': 'geojson',
        'overview': 'full',
        'alternatives': 'false',
      });
      expect(request.headers['accept'], 'application/json');
      expect(request.headers['user-agent'], OsrmRoutingRepository.userAgent);
      expect(route.origin, const LatLng(23.1, -82.4));
      expect(route.destination, _destination);
      expect(route.geometry, const [
        LatLng(23.1, -82.4),
        LatLng(23.15, -82.35),
        LatLng(23.2, -82.3),
      ]);
      expect(route.distanceMeters, 1250.5);
      expect(route.durationSeconds, 420);
      expect(route.steps, hasLength(2));
      expect(route.steps.last.name, 'Calle 12');
      expect(route.steps.last.maneuverType, 'turn');
      expect(route.steps.last.maneuverModifier, 'right');
    },
  );

  test('does not accept an empty GeoJSON geometry', () async {
    final body = _validResponse();
    (body['routes']! as List).first['geometry']['coordinates'] = [];
    final repository = OsrmRoutingRepository(
      client: MockClient((_) async => http.Response(jsonEncode(body), 200)),
    );

    await _expectRoutingError(
      () => repository.getRoute(origin: _origin, destination: _destination),
      RoutingErrorKind.invalidResponse,
    );
  });

  test('does not accept malformed or non-finite coordinate data', () async {
    final body = _validResponse();
    (body['routes']! as List).first['geometry']['coordinates'] = <Object?>[
      <Object?>[-82.4, 23.1],
      <Object?>['west', 23.15],
      <Object?>[-82.3, 23.2],
    ];
    final repository = OsrmRoutingRepository(
      client: MockClient((_) async => http.Response(jsonEncode(body), 200)),
    );

    await _expectRoutingError(
      () => repository.getRoute(origin: _origin, destination: _destination),
      RoutingErrorKind.invalidResponse,
    );
  });

  test(
    'maps non-200 responses to a service error instead of parsing them',
    () async {
      final repository = OsrmRoutingRepository(
        client: MockClient((_) async => http.Response('unavailable', 503)),
      );

      await _expectRoutingError(
        () => repository.getRoute(origin: _origin, destination: _destination),
        RoutingErrorKind.service,
      );
    },
  );

  test('preserves OSRM NoRoute as a distinct no-route result', () async {
    final repository = OsrmRoutingRepository(
      client: MockClient(
        (_) async => http.Response(jsonEncode({'code': 'NoRoute'}), 200),
      ),
    );

    await expectLater(
      repository.getRoute(origin: _origin, destination: _destination),
      throwsA(isA<NoRouteException>()),
    );
  });

  test('rejects a response with a missing OSRM code as malformed', () async {
    final repository = OsrmRoutingRepository(
      client: MockClient(
        (_) async => http.Response(jsonEncode({'routes': []}), 200),
      ),
    );

    await _expectRoutingError(
      () => repository.getRoute(origin: _origin, destination: _destination),
      RoutingErrorKind.invalidResponse,
    );
  });

  test('maps timeout and network failures to a network error', () async {
    final timeoutRepository = OsrmRoutingRepository(
      client: MockClient((_) async => throw TimeoutException('slow')),
    );
    final socketRepository = OsrmRoutingRepository(
      client: MockClient((_) async => throw const SocketException('offline')),
    );

    await _expectRoutingError(
      () => timeoutRepository.getRoute(
        origin: _origin,
        destination: _destination,
      ),
      RoutingErrorKind.network,
    );
    await _expectRoutingError(
      () =>
          socketRepository.getRoute(origin: _origin, destination: _destination),
      RoutingErrorKind.network,
    );
  });
}
