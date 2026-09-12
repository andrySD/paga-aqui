import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paga_aqui/core/platform/android_device_id.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('android_id');

  setUp(() {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
  });

  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test('returns a trimmed Android ID', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          expect(call.method, 'getId');
          return '  a1b2c3d4  ';
        });

    const reader = PackageAndroidDeviceId();

    await expectLater(reader.read(), completion('a1b2c3d4'));
  });

  test('rejects a null Android ID without creating a fallback', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (_) async => null);

    const reader = PackageAndroidDeviceId();

    await expectLater(reader.read(), throwsA(isA<AndroidDeviceIdException>()));
  });

  test('rejects a blank Android ID without creating a fallback', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (_) async => '   ');

    const reader = PackageAndroidDeviceId();

    await expectLater(reader.read(), throwsA(isA<AndroidDeviceIdException>()));
  });

  test('normalizes platform failures', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          channel,
          (_) => throw PlatformException(code: 'unavailable'),
        );

    const reader = PackageAndroidDeviceId();

    await expectLater(
      reader.read(),
      throwsA(
        isA<AndroidDeviceIdException>().having(
          (error) => error.cause,
          'cause',
          isA<PlatformException>(),
        ),
      ),
    );
  });

  test('fails closed outside Android', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    const reader = PackageAndroidDeviceId();

    await expectLater(reader.read(), throwsA(isA<AndroidDeviceIdException>()));
  });
}
