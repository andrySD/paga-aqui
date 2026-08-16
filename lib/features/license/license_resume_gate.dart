import 'package:flutter/widgets.dart';

/// Decides when a lifecycle transition should re-check the Apklis license.
///
/// Only [AppLifecycleState.paused] / [AppLifecycleState.hidden] count as
/// leaving the foreground. Overlay interruptions ([AppLifecycleState.inactive]
/// — notification shade, incoming call UI) must not re-verify.
class LicenseResumeGate {
  bool _wasInBackground = false;

  bool consume(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      _wasInBackground = true;
      return false;
    }
    if (state == AppLifecycleState.resumed && _wasInBackground) {
      _wasInBackground = false;
      return true;
    }
    return false;
  }
}
