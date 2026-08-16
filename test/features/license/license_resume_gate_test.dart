import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paga_aqui/features/license/license_resume_gate.dart';

void main() {
  test('notification shade or call overlay does not re-verify', () {
    final gate = LicenseResumeGate();

    expect(gate.consume(AppLifecycleState.inactive), isFalse);
    expect(gate.consume(AppLifecycleState.resumed), isFalse);
    expect(gate.consume(AppLifecycleState.inactive), isFalse);
    expect(gate.consume(AppLifecycleState.resumed), isFalse);
  });

  test('home / app switch paused then resumed re-verifies once', () {
    final gate = LicenseResumeGate();

    expect(gate.consume(AppLifecycleState.inactive), isFalse);
    expect(gate.consume(AppLifecycleState.paused), isFalse);
    expect(gate.consume(AppLifecycleState.resumed), isTrue);
    expect(gate.consume(AppLifecycleState.resumed), isFalse);
  });

  test('hidden then resumed re-verifies once', () {
    final gate = LicenseResumeGate();

    expect(gate.consume(AppLifecycleState.hidden), isFalse);
    expect(gate.consume(AppLifecycleState.resumed), isTrue);
    expect(gate.consume(AppLifecycleState.resumed), isFalse);
  });

  test('paused then overlay then resumed still re-verifies', () {
    final gate = LicenseResumeGate();

    expect(gate.consume(AppLifecycleState.paused), isFalse);
    expect(gate.consume(AppLifecycleState.inactive), isFalse);
    expect(gate.consume(AppLifecycleState.resumed), isTrue);
  });

  test('detached then resumed does not re-verify', () {
    final gate = LicenseResumeGate();

    expect(gate.consume(AppLifecycleState.detached), isFalse);
    expect(gate.consume(AppLifecycleState.resumed), isFalse);
  });
}
