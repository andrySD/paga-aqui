import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:paga_aqui/core/url_launcher/app_url_launcher.dart';
import 'package:paga_aqui/data/models/license/apklis_license_result.dart';
import 'package:paga_aqui/data/repositories/license/license_repository.dart';
import 'package:paga_aqui/data/repositories/onboarding/onboarding_repository.dart';
import 'package:paga_aqui/features/license/bloc/license_bloc.dart';
import 'package:paga_aqui/features/license/license_gate_notifier.dart';

class _FakeLicenseRepository implements LicenseRepository {
  _FakeLicenseRepository({
    this.gateBypassed = false,
    this.verifyResult = const ApklisLicenseResult(paid: false, statusCode: 402),
    this.purchaseResult = const ApklisLicenseResult(paid: false),
    this.purchaseDelay,
  });

  bool gateBypassed;
  ApklisLicenseResult verifyResult;
  ApklisLicenseResult purchaseResult;
  Completer<void>? purchaseDelay;

  int verifyCalls = 0;
  int purchaseCalls = 0;

  @override
  bool get isGateBypassed => gateBypassed;

  @override
  Future<ApklisLicenseResult> purchaseWithApklis() async {
    purchaseCalls++;
    if (purchaseDelay != null) await purchaseDelay!.future;
    return purchaseResult;
  }

  @override
  Future<ApklisLicenseResult> verifyWithApklis() async {
    verifyCalls++;
    return verifyResult;
  }
}

class _FakeOnboardingRepository implements OnboardingRepository {
  _FakeOnboardingRepository({this.isCompleted = true});

  @override
  bool isCompleted;

  @override
  Future<void> markCompleted() async {
    isCompleted = true;
  }
}

class _FakeUrlLauncher implements AppUrlLauncher {
  @override
  Future<bool> canLaunch(Uri uri) async => true;

  @override
  Future<bool> launch(Uri uri) async => true;
}

LicenseBloc _bloc({
  required LicenseRepository licenseRepo,
  bool onboardingComplete = true,
  LicenseGateNotifier? gateNotifier,
  Duration verifyTimeout = const Duration(seconds: 30),
}) {
  return LicenseBloc(
    licenseRepository: licenseRepo,
    onboardingRepository: _FakeOnboardingRepository(
      isCompleted: onboardingComplete,
    ),
    urlLauncher: _FakeUrlLauncher(),
    gateNotifier: gateNotifier ?? LicenseGateNotifier(),
    verifyTimeout: verifyTimeout,
  );
}

class _ThrowingVerifyRepository implements LicenseRepository {
  @override
  bool get isGateBypassed => false;

  @override
  Future<ApklisLicenseResult> purchaseWithApklis() async {
    return const ApklisLicenseResult(paid: false);
  }

  @override
  Future<ApklisLicenseResult> verifyWithApklis() async {
    throw StateError('verify crashed');
  }
}

class _HungVerifyRepository implements LicenseRepository {
  _HungVerifyRepository();

  final verifyGate = Completer<ApklisLicenseResult>();

  @override
  bool get isGateBypassed => false;

  @override
  Future<ApklisLicenseResult> purchaseWithApklis() async {
    return const ApklisLicenseResult(paid: false);
  }

  @override
  Future<ApklisLicenseResult> verifyWithApklis() => verifyGate.future;
}

void main() {
  test('started always verifies remotely', () async {
    final repo = _FakeLicenseRepository(
      verifyResult: const ApklisLicenseResult(paid: true),
    );
    final gate = LicenseGateNotifier();
    final bloc = _bloc(licenseRepo: repo, gateNotifier: gate);
    bloc.add(const LicenseEvent.started());
    final state = await bloc.stream.firstWhere((s) => s.isUnlocked);
    expect(repo.verifyCalls, 1);
    expect(state.hasResolvedInitialDecision, isTrue);
    expect(gate.isUnlocked, isTrue);
    expect(gate.status, LicenseGateStatus.unlocked);
    await bloc.close();
  });

  test('402 verify stays locked with AppError code not raw JSON', () async {
    final repo = _FakeLicenseRepository(
      verifyResult: const ApklisLicenseResult(
        paid: false,
        statusCode: 402,
        error: '{"detail":"Descripcion del error"}',
      ),
    );
    final bloc = _bloc(licenseRepo: repo);
    bloc.add(const LicenseEvent.started());
    final state = await bloc.stream.firstWhere((s) => s.paywallKind != null);
    expect(state.isUnlocked, isFalse);
    expect(state.hasResolvedInitialDecision, isTrue);
    expect(state.paywallKind, LicensePaywallKind.unpaid);
    expect(state.errorCode, 'license_unpaid');
    expect(state.errorCode, isNot(contains('detail')));
    await bloc.close();
  });

  test('403 maps to needsApklisAuth', () async {
    final repo = _FakeLicenseRepository(
      verifyResult: const ApklisLicenseResult(paid: false, statusCode: 403),
    );
    final bloc = _bloc(licenseRepo: repo);
    bloc.add(const LicenseEvent.retryPressed());
    final state = await bloc.stream.firstWhere((s) => s.paywallKind != null);
    expect(state.paywallKind, LicensePaywallKind.needsApklisAuth);
    await bloc.close();
  });

  test('404 maps to unpublished', () async {
    final repo = _FakeLicenseRepository(
      verifyResult: const ApklisLicenseResult(paid: false, statusCode: 404),
    );
    final bloc = _bloc(licenseRepo: repo);
    bloc.add(const LicenseEvent.retryPressed());
    final state = await bloc.stream.firstWhere((s) => s.paywallKind != null);
    expect(state.paywallKind, LicensePaywallKind.unpublished);
    await bloc.close();
  });

  test('plugin failure maps to pluginError', () async {
    final repo = _FakeLicenseRepository(
      verifyResult: const ApklisLicenseResult(
        paid: false,
        isPluginFailure: true,
      ),
    );
    final bloc = _bloc(licenseRepo: repo);
    bloc.add(const LicenseEvent.retryPressed());
    final state = await bloc.stream.firstWhere((s) => s.paywallKind != null);
    expect(state.paywallKind, LicensePaywallKind.pluginError);
    await bloc.close();
  });

  test('paid verify unlocks without persisting a ticket', () async {
    final repo = _FakeLicenseRepository(
      verifyResult: const ApklisLicenseResult(paid: true, license: 'abc'),
    );
    final bloc = _bloc(licenseRepo: repo);
    bloc.add(const LicenseEvent.retryPressed());
    await bloc.stream.firstWhere((s) => s.isUnlocked);
    expect(repo.verifyCalls, 1);
    await bloc.close();
  });

  test('started before onboarding skips entitlement checks', () async {
    final repo = _FakeLicenseRepository();
    final gate = LicenseGateNotifier();
    final bloc = _bloc(
      licenseRepo: repo,
      onboardingComplete: false,
      gateNotifier: gate,
    );
    bloc.add(const LicenseEvent.started());
    await Future<void>.delayed(Duration.zero);
    expect(repo.verifyCalls, 0);
    expect(bloc.state.isUnlocked, isFalse);
    expect(bloc.state.hasResolvedInitialDecision, isFalse);
    expect(gate.status, LicenseGateStatus.pending);
    await bloc.close();
  });

  test('purchase success unlocks without persist', () async {
    final repo = _FakeLicenseRepository(
      purchaseResult: const ApklisLicenseResult(paid: true),
    );
    final bloc = _bloc(licenseRepo: repo);
    bloc.add(const LicenseEvent.purchasePressed());
    await bloc.stream.firstWhere((s) => s.isUnlocked);
    expect(repo.purchaseCalls, 1);
    expect(repo.verifyCalls, 0);
    await bloc.close();
  });

  test('double purchase while in-flight is ignored', () async {
    final delay = Completer<void>();
    final repo = _FakeLicenseRepository(
      purchaseResult: const ApklisLicenseResult(paid: true),
      purchaseDelay: delay,
    );
    final bloc = _bloc(licenseRepo: repo);
    bloc.add(const LicenseEvent.purchasePressed());
    bloc.add(const LicenseEvent.purchasePressed());
    await Future<void>.delayed(Duration.zero);
    expect(repo.purchaseCalls, 1);
    delay.complete();
    await bloc.close();
  });

  test('gate bypass unlocks immediately without verify', () async {
    final repo = _FakeLicenseRepository(gateBypassed: true);
    final gate = LicenseGateNotifier();
    final bloc = _bloc(licenseRepo: repo, gateNotifier: gate);
    bloc.add(const LicenseEvent.started());
    final state = await bloc.stream.firstWhere((s) => s.isUnlocked);
    expect(repo.verifyCalls, 0);
    expect(state.hasResolvedInitialDecision, isTrue);
    expect(gate.isUnlocked, isTrue);
    await bloc.close();
  });

  test('resume keeps gate bypass unlocked without verify', () async {
    final repo = _FakeLicenseRepository(
      gateBypassed: true,
      verifyResult: const ApklisLicenseResult(paid: false, statusCode: 402),
    );
    final gate = LicenseGateNotifier();
    final bloc = _bloc(licenseRepo: repo, gateNotifier: gate);
    bloc.add(const LicenseEvent.started());
    await bloc.stream.firstWhere((s) => s.isUnlocked);

    bloc.add(const LicenseEvent.appResumed());
    await Future<void>.delayed(Duration.zero);

    expect(repo.verifyCalls, 0);
    expect(bloc.state.isUnlocked, isTrue);
    expect(bloc.state.paywallKind, isNull);
    expect(gate.status, LicenseGateStatus.unlocked);
    await bloc.close();
  });

  test('onboarding completion resolves initial decision without showing paywall first', () async {
    final repo = _FakeLicenseRepository(
      verifyResult: const ApklisLicenseResult(paid: true),
    );
    final gate = LicenseGateNotifier();
    final bloc = _bloc(
      licenseRepo: repo,
      onboardingComplete: false,
      gateNotifier: gate,
    );
    bloc.add(const LicenseEvent.started());
    await Future<void>.delayed(Duration.zero);

    bloc.add(const LicenseEvent.onboardingCompleted());
    final checkingState = await bloc.stream.firstWhere((s) => s.isChecking);
    await Future<void>.delayed(Duration.zero);
    final resolvedState = bloc.state;

    expect(checkingState.hasResolvedInitialDecision, isFalse);
    expect(resolvedState.isUnlocked, isTrue);
    expect(resolvedState.hasResolvedInitialDecision, isTrue);
    expect(gate.status, LicenseGateStatus.unlocked);
    expect(repo.verifyCalls, 1);
    await bloc.close();
  });

  test('verify throw resolves startup gate to locked paywall', () async {
    final gate = LicenseGateNotifier();
    final bloc = _bloc(
      licenseRepo: _ThrowingVerifyRepository(),
      gateNotifier: gate,
    );
    bloc.add(const LicenseEvent.started());
    final state = await bloc.stream.firstWhere((s) => s.paywallKind != null);

    expect(state.isUnlocked, isFalse);
    expect(state.isChecking, isFalse);
    expect(state.hasResolvedInitialDecision, isTrue);
    expect(state.paywallKind, LicensePaywallKind.pluginError);
    expect(gate.status, LicenseGateStatus.locked);
    await bloc.close();
  });

  test('verify timeout resolves startup gate to locked paywall', () async {
    final repo = _HungVerifyRepository();
    final gate = LicenseGateNotifier();
    final bloc = _bloc(
      licenseRepo: repo,
      gateNotifier: gate,
      verifyTimeout: const Duration(milliseconds: 20),
    );
    addTearDown(() {
      if (!repo.verifyGate.isCompleted) {
        repo.verifyGate.complete(const ApklisLicenseResult(paid: false));
      }
    });

    bloc.add(const LicenseEvent.started());
    final state = await bloc.stream.firstWhere((s) => s.paywallKind != null);

    expect(state.isUnlocked, isFalse);
    expect(state.isChecking, isFalse);
    expect(state.hasResolvedInitialDecision, isTrue);
    expect(state.paywallKind, LicensePaywallKind.pluginError);
    expect(state.errorCode, 'network-request-failed');
    expect(gate.status, LicenseGateStatus.locked);
    await bloc.close();
  });

  test('resume re-verifies and locks when unpaid', () async {
    final repo = _FakeLicenseRepository(
      verifyResult: const ApklisLicenseResult(paid: true),
    );
    final bloc = _bloc(licenseRepo: repo);
    bloc.add(const LicenseEvent.started());
    await bloc.stream.firstWhere((s) => s.isUnlocked);

    repo.verifyResult = const ApklisLicenseResult(paid: false, statusCode: 402);
    bloc.add(const LicenseEvent.appResumed());
    final state = await bloc.stream.firstWhere((s) => s.paywallKind != null);
    expect(state.isUnlocked, isFalse);
    expect(state.paywallKind, LicensePaywallKind.unpaid);
    expect(repo.verifyCalls, 2);
    await bloc.close();
  });
}
