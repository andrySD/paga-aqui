import 'package:flutter/widgets.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';

abstract interface class AppStartupSplashController {
  void preserve({required WidgetsBinding widgetsBinding});

  void remove();
}

final class FlutterNativeStartupSplashController
    implements AppStartupSplashController {
  const FlutterNativeStartupSplashController();

  @override
  void preserve({required WidgetsBinding widgetsBinding}) {
    FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);
  }

  @override
  void remove() {
    FlutterNativeSplash.remove();
  }
}
