import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paga_aqui/data/models/place/place.dart';
import 'package:paga_aqui/data/providers/map/map_viewport.dart';
import 'package:paga_aqui/features/map/platform/mapsforge_map_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channelName = 'com.asddev.paga_aqui/mapsforge_map_7';

  late List<MethodCall> log;
  late MapsforgeMapController controller;
  Object? cameraResponse;
  Object? cameraError;

  setUp(() {
    log = <MethodCall>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel(channelName), (
          call,
        ) async {
          log.add(call);
          if (call.method == 'getCamera') {
            final error = cameraError;
            if (error != null) throw error;
            return cameraResponse;
          }
          return null;
        });
    controller = MapsforgeMapController(viewId: 7);
  });

  tearDown(() {
    controller.dispose();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel(channelName), null);
  });

  test('setPlaces encodes WGS84 lat/lng payloads', () async {
    final place = Place(
      id: 'p1',
      title: 'Cafe',
      description: 'notes',
      lat: 23.1136,
      lng: -82.3666,
      createdAt: DateTime.utc(2026, 1, 1),
    );

    await controller.setPlaces([place]);

    expect(log, hasLength(1));
    expect(log.single.method, 'setPlaces');
    final args = log.single.arguments as List<dynamic>;
    expect(args, hasLength(1));
    final payload = args.single as Map;
    expect(payload['id'], 'p1');
    expect(payload['title'], 'Cafe');
    expect(payload['lat'], 23.1136);
    expect(payload['lng'], -82.3666);
    expect(payload['needsAttention'], isFalse);
  });

  test('setPlaces toggles needsAttention only above 10 reports', () async {
    final atThreshold = Place(
      id: 'p10',
      title: 'Threshold',
      description: '10 reports',
      lat: 23.1,
      lng: -82.4,
      createdAt: DateTime.utc(2026, 1, 1),
      reportCount: 10,
    );
    final aboveThreshold = Place(
      id: 'p11',
      title: 'Above threshold',
      description: '11 reports',
      lat: 23.2,
      lng: -82.5,
      createdAt: DateTime.utc(2026, 1, 1),
      reportCount: 11,
    );

    await controller.setPlaces([atThreshold, aboveThreshold]);

    expect(log, hasLength(1));
    final args = log.single.arguments as List<dynamic>;
    expect(args, hasLength(2));
    expect((args[0] as Map)['needsAttention'], isFalse);
    expect((args[1] as Map)['needsAttention'], isTrue);
  });

  test('bounceMarker forwards placeId; empty id stops the loop', () async {
    await controller.bounceMarker('fav-1');
    await controller.bounceMarker('');

    expect(log.map((c) => c.method), ['bounceMarker', 'bounceMarker']);
    expect(log[0].arguments, 'fav-1');
    expect(log[1].arguments, '');
  });

  test('rebindPlaceId forwards oldId and place payload', () async {
    final place = Place(
      id: 'server-1',
      title: 'Saved',
      description: 'x',
      lat: 23.1,
      lng: -82.4,
      createdAt: DateTime.utc(2026, 1, 1),
    );

    await controller.rebindPlaceId(oldId: '__create_draft__', place: place);

    expect(log, hasLength(1));
    expect(log.single.method, 'rebindPlaceId');
    final args = log.single.arguments as Map;
    expect(args['oldId'], '__create_draft__');
    final payload = args['place'] as Map;
    expect(payload['id'], 'server-1');
    expect(payload['title'], 'Saved');
    expect(payload['lat'], 23.1);
    expect(payload['lng'], -82.4);
  });

  test(
    'zoomBy, moveTo, reload, and setRenderTheme forward to the platform channel',
    () async {
      await controller.zoomBy(1);
      await controller.moveTo(lat: 23.1, lng: -82.4, zoom: 15);
      await controller.reload();
      await controller.setRenderTheme(dark: true);

      expect(log.map((c) => c.method), [
        'zoomBy',
        'moveTo',
        'reload',
        'setRenderTheme',
      ]);
      expect((log[0].arguments as Map)['delta'], 1);
      expect((log[1].arguments as Map)['lat'], 23.1);
      expect((log[1].arguments as Map)['lng'], -82.4);
      expect((log[1].arguments as Map)['zoom'], 15);
      expect((log[3].arguments as Map)['dark'], isTrue);
    },
  );

  test('getCamera decodes a valid bounded native response', () async {
    cameraResponse = <String, Object?>{
      'lat': 23.1136,
      'lng': -82.3666,
      'zoom': 17.5,
    };

    expect(
      await controller.getCamera(),
      MapViewport.tryCreate(lat: 23.1136, lng: -82.3666, zoom: 17.5),
    );
    expect(log.single.method, 'getCamera');
  });

  test('getCamera returns null for malformed responses and failures', () async {
    for (final response in <Object?>[
      null,
      <Object?>[],
      <String, Object?>{'lat': '23.1', 'lng': -82.4, 'zoom': 6.2},
      <String, Object?>{'lat': 23.1, 'lng': -82.4, 'zoom': double.nan},
      <String, Object?>{'lat': 23.1, 'lng': -82.4, 'zoom': 22.0},
    ]) {
      cameraResponse = response;
      expect(await controller.getCamera(), isNull, reason: '$response');
    }

    cameraResponse = null;
    cameraError = PlatformException(code: 'bridge_failure');
    expect(await controller.getCamera(), isNull);
  });

  test('incoming mapTap preserves lat/lng order', () async {
    double? lat;
    double? lng;
    controller.onMapTap = (tappedLat, tappedLng) {
      lat = tappedLat;
      lng = tappedLng;
    };

    await TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .handlePlatformMessage(
          channelName,
          const StandardMethodCodec().encodeMethodCall(
            const MethodCall('mapTap', <String, Object?>{
              'lat': 23.1,
              'lng': -82.4,
            }),
          ),
          (_) {},
        );

    expect(lat, 23.1);
    expect(lng, -82.4);
  });

  test('incoming markerTap and mapReady/mapError fire callbacks', () async {
    var ready = false;
    String? errorCode;
    String? placeId;
    controller.onMapReady = () => ready = true;
    controller.onMapError = (code, _) => errorCode = code;
    controller.onMarkerTap = (id) => placeId = id;

    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    final codec = const StandardMethodCodec();

    await messenger.handlePlatformMessage(
      channelName,
      codec.encodeMethodCall(const MethodCall('mapReady')),
      (_) {},
    );
    await messenger.handlePlatformMessage(
      channelName,
      codec.encodeMethodCall(
        const MethodCall('mapError', <String, Object?>{
          'code': 'mapTileLoadError',
          'message': 'boom',
        }),
      ),
      (_) {},
    );
    await messenger.handlePlatformMessage(
      channelName,
      codec.encodeMethodCall(
        const MethodCall('markerTap', <String, Object?>{'placeId': 'abc'}),
      ),
      (_) {},
    );

    expect(ready, isTrue);
    expect(errorCode, 'mapTileLoadError');
    expect(placeId, 'abc');
  });

  test(
    'setUserLocation includes heading when provided and omits when null',
    () async {
      await controller.setUserLocation(
        lat: 23.1,
        lng: -82.4,
        color: 0xFF1A73E8,
        ring: 0xFFFFFFFF,
        accuracy: 12,
        heading: 90,
      );
      await controller.setUserLocation(
        lat: 23.1,
        lng: -82.4,
        color: 0xFF1A73E8,
        ring: 0xFFFFFFFF,
      );

      expect(log, hasLength(2));
      expect(log[0].method, 'setUserLocation');
      expect((log[0].arguments as Map)['heading'], 90);
      expect((log[0].arguments as Map)['accuracy'], 12);
      expect((log[1].arguments as Map).containsKey('heading'), isFalse);
    },
  );

  test('setUserHeading forwards optional heading', () async {
    await controller.setUserHeading(45);
    await controller.setUserHeading(null);
    expect(log, hasLength(2));
    expect(log[0].method, 'setUserHeading');
    expect((log[0].arguments as Map)['heading'], 45);
    expect((log[1].arguments as Map).containsKey('heading'), isFalse);
  });
}
