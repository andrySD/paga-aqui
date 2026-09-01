import 'dart:io';

import 'package:flutter/services.dart';

/// Opens an installed Android app, optionally at a URI it handles.
abstract class AndroidAppLauncher {
  Future<bool> launchPackage(String packageName);

  Future<bool> launchUriInPackage({
    required Uri uri,
    required String packageName,
  });
}

/// No-op launcher for tests and non-Android platforms.
class UnsupportedAndroidAppLauncher implements AndroidAppLauncher {
  const UnsupportedAndroidAppLauncher();

  @override
  Future<bool> launchPackage(String packageName) async => false;

  @override
  Future<bool> launchUriInPackage({
    required Uri uri,
    required String packageName,
  }) async => false;
}

/// Native [getLaunchIntentForPackage] via MethodChannel.
class MethodChannelAndroidAppLauncher implements AndroidAppLauncher {
  MethodChannelAndroidAppLauncher({MethodChannel? channel})
    : _channel = channel ?? const MethodChannel(channelName);

  static const channelName = 'com.asddev.paga_aqui/android_app_launcher';
  static const launchPackageMethod = 'launchPackage';
  static const launchUriInPackageMethod = 'launchUriInPackage';

  final MethodChannel _channel;

  @override
  Future<bool> launchPackage(String packageName) async {
    try {
      final launched = await _channel.invokeMethod<bool>(
        launchPackageMethod,
        packageName,
      );
      return launched ?? false;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> launchUriInPackage({
    required Uri uri,
    required String packageName,
  }) async {
    try {
      final launched = await _channel.invokeMethod<bool>(
        launchUriInPackageMethod,
        <String, String>{'uri': uri.toString(), 'packageName': packageName},
      );
      return launched ?? false;
    } catch (_) {
      return false;
    }
  }
}

AndroidAppLauncher createAndroidAppLauncher() {
  if (Platform.isAndroid) {
    return MethodChannelAndroidAppLauncher();
  }
  return const UnsupportedAndroidAppLauncher();
}
