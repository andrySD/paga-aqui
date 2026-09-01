import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paga_aqui/core/platform/android_app_launcher.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel(MethodChannelAndroidAppLauncher.channelName);

  late List<MethodCall> log;
  late MethodChannelAndroidAppLauncher launcher;
  Object? response;
  Object? error;

  setUp(() {
    log = <MethodCall>[];
    response = true;
    error = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          log.add(call);
          final thrown = error;
          if (thrown != null) throw thrown;
          return response;
        });
    launcher = MethodChannelAndroidAppLauncher();
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test('launchPackage encodes package name and returns true', () async {
    final launched = await launcher.launchPackage('cu.uci.android.apklis');

    expect(launched, isTrue);
    expect(log, hasLength(1));
    expect(log.single.method, 'launchPackage');
    expect(log.single.arguments, 'cu.uci.android.apklis');
  });

  test('launchUriInPackage encodes URI and target package', () async {
    final uri = Uri.parse(
      'https://www.apklis.cu/application/com.asddev.paga_aqui',
    );

    final launched = await launcher.launchUriInPackage(
      uri: uri,
      packageName: 'cu.uci.android.apklis',
    );

    expect(launched, isTrue);
    expect(log, hasLength(1));
    expect(log.single.method, 'launchUriInPackage');
    expect(log.single.arguments, <String, String>{
      'uri': uri.toString(),
      'packageName': 'cu.uci.android.apklis',
    });
  });

  test('null platform response is treated as not launched', () async {
    response = null;
    expect(await launcher.launchPackage('cu.uci.android.apklis'), isFalse);
  });

  test('platform exception is treated as not launched', () async {
    error = PlatformException(code: 'channel-error', message: 'gone');
    expect(await launcher.launchPackage('cu.uci.android.apklis'), isFalse);
  });

  test('unsupported launcher never claims success', () async {
    const launcher = UnsupportedAndroidAppLauncher();

    expect(await launcher.launchPackage('cu.uci.android.apklis'), isFalse);
    expect(
      await launcher.launchUriInPackage(
        uri: Uri.parse('https://www.apklis.cu/application/example'),
        packageName: 'cu.uci.android.apklis',
      ),
      isFalse,
    );
  });
}
