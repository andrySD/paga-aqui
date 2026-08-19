import 'package:paga_aqui/features/license/license_gate_notifier.dart';

/// Removes the preserved native splash once startup can safely render UI.
final class StartupSplashGate {
  StartupSplashGate();

  bool _removed = false;

  bool get isRemoved => _removed;

  bool shouldRemove({
    required bool isOnboardingCompleted,
    required LicenseGateStatus licenseGateStatus,
  }) {
    if (_removed) return false;
    return !isOnboardingCompleted ||
        licenseGateStatus != LicenseGateStatus.pending;
  }

  void markRemoved() {
    _removed = true;
  }
}
