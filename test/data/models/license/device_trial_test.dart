import 'package:flutter_test/flutter_test.dart';
import 'package:paga_aqui/data/models/license/device_trial.dart';

DeviceTrial _activeWith(Duration remaining) {
  final expiresAt = DateTime.utc(2026, 9, 15);
  return DeviceTrial(
    status: DeviceTrialStatus.active,
    serverNow: expiresAt.subtract(remaining),
    startedAt: expiresAt.subtract(const Duration(hours: 72)),
    expiresAt: expiresAt,
  );
}

void main() {
  test('rounds server-authoritative remaining duration upward', () {
    expect(_activeWith(const Duration(hours: 72)).remainingDays, 3);
    expect(
      _activeWith(const Duration(hours: 48, milliseconds: 1)).remainingDays,
      3,
    );
    expect(_activeWith(const Duration(hours: 48)).remainingDays, 2);
    expect(
      _activeWith(const Duration(hours: 24, milliseconds: 1)).remainingDays,
      2,
    );
    expect(_activeWith(const Duration(hours: 24)).remainingDays, 1);
    expect(_activeWith(const Duration(microseconds: 1)).remainingDays, 1);
  });

  test('non-active states never expose remaining access', () {
    final now = DateTime.utc(2026, 9, 15);
    final expired = DeviceTrial(
      status: DeviceTrialStatus.expired,
      serverNow: now,
      startedAt: now.subtract(const Duration(hours: 72)),
      expiresAt: now,
    );

    expect(expired.remaining, Duration.zero);
    expect(expired.remainingDays, 0);
  });
}
