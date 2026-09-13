import 'package:flutter_test/flutter_test.dart';
import 'package:paga_aqui/features/app/startup/maintenance_gate_notifier.dart';
import 'package:paga_aqui/features/app/startup/startup_splash_gate.dart';
import 'package:paga_aqui/features/license/license_gate_notifier.dart';

void main() {
  test('keeps splash while onboarding-complete startup gate is pending', () {
    final gate = StartupSplashGate();

    expect(
      gate.shouldRemove(
        maintenanceGateStatus: MaintenanceGateStatus.disabled,
        isOnboardingCompleted: true,
        licenseGateStatus: LicenseGateStatus.pending,
      ),
      isFalse,
    );
  });

  test('removes splash immediately when onboarding is incomplete', () {
    final gate = StartupSplashGate();

    expect(
      gate.shouldRemove(
        maintenanceGateStatus: MaintenanceGateStatus.disabled,
        isOnboardingCompleted: false,
        licenseGateStatus: LicenseGateStatus.pending,
      ),
      isTrue,
    );
  });

  test('removes splash once the initial license gate resolves', () {
    final gate = StartupSplashGate();

    expect(
      gate.shouldRemove(
        maintenanceGateStatus: MaintenanceGateStatus.disabled,
        isOnboardingCompleted: true,
        licenseGateStatus: LicenseGateStatus.unlocked,
      ),
      isTrue,
    );

    gate.markRemoved();

    expect(
      gate.shouldRemove(
        maintenanceGateStatus: MaintenanceGateStatus.disabled,
        isOnboardingCompleted: true,
        licenseGateStatus: LicenseGateStatus.locked,
      ),
      isFalse,
    );
  });

  test('trial and verification-error decisions remove native splash', () {
    for (final status in [
      LicenseGateStatus.trialAvailable,
      LicenseGateStatus.unreachable,
      LicenseGateStatus.accessVerificationFailed,
    ]) {
      final gate = StartupSplashGate();
      expect(
        gate.shouldRemove(
          maintenanceGateStatus: MaintenanceGateStatus.disabled,
          isOnboardingCompleted: true,
          licenseGateStatus: status,
        ),
        isTrue,
      );
    }
  });

  test('keeps splash while maintenance gate is pending', () {
    final gate = StartupSplashGate();

    expect(
      gate.shouldRemove(
        maintenanceGateStatus: MaintenanceGateStatus.pending,
        isOnboardingCompleted: false,
        licenseGateStatus: LicenseGateStatus.unlocked,
      ),
      isFalse,
    );
  });

  test('removes splash when maintenance mode is enabled', () {
    final gate = StartupSplashGate();

    expect(
      gate.shouldRemove(
        maintenanceGateStatus: MaintenanceGateStatus.enabled,
        isOnboardingCompleted: true,
        licenseGateStatus: LicenseGateStatus.pending,
      ),
      isTrue,
    );
  });

  test('removes splash when config fetch is unreachable', () {
    final gate = StartupSplashGate();

    expect(
      gate.shouldRemove(
        maintenanceGateStatus: MaintenanceGateStatus.unreachable,
        isOnboardingCompleted: true,
        licenseGateStatus: LicenseGateStatus.pending,
      ),
      isTrue,
    );
  });
}
