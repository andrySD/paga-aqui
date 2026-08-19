import 'package:flutter_test/flutter_test.dart';
import 'package:paga_aqui/features/app/startup/startup_splash_gate.dart';
import 'package:paga_aqui/features/license/license_gate_notifier.dart';

void main() {
  test('keeps splash while onboarding-complete startup gate is pending', () {
    final gate = StartupSplashGate();

    expect(
      gate.shouldRemove(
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
        isOnboardingCompleted: true,
        licenseGateStatus: LicenseGateStatus.unlocked,
      ),
      isTrue,
    );

    gate.markRemoved();

    expect(
      gate.shouldRemove(
        isOnboardingCompleted: true,
        licenseGateStatus: LicenseGateStatus.locked,
      ),
      isFalse,
    );
  });
}
