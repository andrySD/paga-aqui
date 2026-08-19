import 'package:paga_aqui/features/app/startup/maintenance_gate_notifier.dart';
import 'package:paga_aqui/features/license/license_gate_notifier.dart';

/// Removes the preserved native splash once startup can safely render UI.
final class StartupSplashGate {
  StartupSplashGate();

  bool _removed = false;

  bool get isRemoved => _removed;

  bool shouldRemove({
    required MaintenanceGateStatus maintenanceGateStatus,
    required bool isOnboardingCompleted,
    required LicenseGateStatus licenseGateStatus,
  }) {
    if (_removed) return false;
    if (maintenanceGateStatus == MaintenanceGateStatus.pending) {
      return false;
    }
    if (maintenanceGateStatus == MaintenanceGateStatus.enabled ||
        maintenanceGateStatus == MaintenanceGateStatus.unreachable) {
      return true;
    }
    return !isOnboardingCompleted ||
        licenseGateStatus != LicenseGateStatus.pending;
  }

  void markRemoved() {
    _removed = true;
  }
}
