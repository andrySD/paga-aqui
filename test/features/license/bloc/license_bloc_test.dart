import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:paga_aqui/core/platform/android_device_id.dart';
import 'package:paga_aqui/core/platform/android_app_launcher.dart';
import 'package:paga_aqui/core/url_launcher/app_url_launcher.dart';
import 'package:paga_aqui/data/models/license/apklis_license_result.dart';
import 'package:paga_aqui/data/models/license/device_trial.dart';
import 'package:paga_aqui/data/repositories/license/device_trial_repository.dart';
import 'package:paga_aqui/data/repositories/license/license_repository.dart';
import 'package:paga_aqui/data/repositories/onboarding/onboarding_repository.dart';
import 'package:paga_aqui/features/license/apklis_links.dart';
import 'package:paga_aqui/features/license/bloc/license_bloc.dart';
import 'package:paga_aqui/features/license/license_gate_notifier.dart';

class _FakeLicenseRepository implements LicenseRepository {
  _FakeLicenseRepository({
    this.gateBypassed = false,
    this.verifyResult = const ApklisLicenseResult(paid: false, statusCode: 402),
    this.purchaseResult = const ApklisLicenseResult(paid: false),
    this.purchaseDelay,
    this.verifyCompleter,
  });

  bool gateBypassed;
  ApklisLicenseResult verifyResult;
  ApklisLicenseResult purchaseResult;
  Completer<void>? purchaseDelay;
  Completer<ApklisLicenseResult>? verifyCompleter;
  Object? verifyError;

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
    if (verifyError case final error?) throw error;
    if (verifyCompleter != null) return verifyCompleter!.future;
    return verifyResult;
  }
}

DeviceTrial _trial({
  DeviceTrialStatus status = DeviceTrialStatus.consumed,
  int remainingHours = 72,
  Duration? remaining,
  bool newlyClaimed = false,
}) {
  final serverNow = DateTime.utc(2026, 9, 12, 12);
  final remainingDuration = remaining ?? Duration(hours: remainingHours);
  final expiresAt = status == DeviceTrialStatus.unclaimed
      ? null
      : serverNow.add(remainingDuration);
  final startedAt = expiresAt?.subtract(const Duration(hours: 72));
  return DeviceTrial(
    status: status,
    serverNow: serverNow,
    startedAt: startedAt,
    expiresAt: expiresAt,
    consumedAt: status == DeviceTrialStatus.consumed ? serverNow : null,
    newlyClaimed: newlyClaimed,
  );
}

class _FakeTrialRepository implements DeviceTrialRepository {
  _FakeTrialRepository({
    DeviceTrial? getResult,
    DeviceTrial? claimResult,
    DeviceTrial? consumeResult,
  }) : getResult = getResult ?? _trial(),
       claimResult =
           claimResult ??
           _trial(status: DeviceTrialStatus.active, newlyClaimed: true),
       consumeResult = consumeResult ?? _trial();

  DeviceTrial getResult;
  DeviceTrial claimResult;
  DeviceTrial consumeResult;
  Object? getError;
  Object? claimError;
  Object? consumeError;
  Completer<DeviceTrial>? getCompleter;
  Completer<DeviceTrial>? claimCompleter;
  Completer<DeviceTrial>? consumeCompleter;

  int getCalls = 0;
  int claimCalls = 0;
  int consumeCalls = 0;

  @override
  Future<DeviceTrial> getTrial() async {
    getCalls++;
    if (getError case final error?) throw error;
    return getCompleter?.future ?? getResult;
  }

  @override
  Future<DeviceTrial> claimTrial() async {
    claimCalls++;
    if (claimError case final error?) throw error;
    return claimCompleter?.future ?? claimResult;
  }

  @override
  Future<DeviceTrial> consumeTrial() async {
    consumeCalls++;
    if (consumeError case final error?) throw error;
    return consumeCompleter?.future ?? consumeResult;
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
  _FakeUrlLauncher({this.canLaunchResult = true, Set<Uri>? launchFailsFor})
    : launchResult = true,
      throwOnLaunch = false,
      canLaunchSchemes = null,
      launchFailsFor = launchFailsFor ?? {};

  bool canLaunchResult;
  bool launchResult;
  bool throwOnLaunch;
  final Set<String>? canLaunchSchemes;
  final Set<Uri> launchFailsFor;
  final launched = <Uri>[];

  @override
  Future<bool> canLaunch(Uri uri) async {
    final schemes = canLaunchSchemes;
    if (schemes != null) return schemes.contains(uri.scheme);
    return canLaunchResult;
  }

  @override
  Future<bool> launch(Uri uri) async {
    launched.add(uri);
    if (throwOnLaunch) throw Exception('launch failed');
    if (launchFailsFor.contains(uri)) return false;
    return launchResult;
  }
}

class _FakeAndroidAppLauncher implements AndroidAppLauncher {
  _FakeAndroidAppLauncher({
    this.uriLaunchResult = true,
    this.launchResult = true,
    this.throwOnLaunch = false,
  });

  bool uriLaunchResult;
  bool launchResult;
  bool throwOnLaunch;
  final launchedPackages = <String>[];
  final launchedUris = <({Uri uri, String packageName})>[];

  @override
  Future<bool> launchPackage(String packageName) async {
    launchedPackages.add(packageName);
    if (throwOnLaunch) throw Exception('package launch failed');
    return launchResult;
  }

  @override
  Future<bool> launchUriInPackage({
    required Uri uri,
    required String packageName,
  }) async {
    launchedUris.add((uri: uri, packageName: packageName));
    if (throwOnLaunch) throw Exception('URI package launch failed');
    return uriLaunchResult;
  }
}

LicenseBloc _bloc({
  required LicenseRepository licenseRepo,
  DeviceTrialRepository? trialRepo,
  bool onboardingComplete = true,
  LicenseGateNotifier? gateNotifier,
  Duration verifyTimeout = const Duration(seconds: 30),
  Duration trialTimeout = const Duration(seconds: 10),
  DateTime Function()? clock,
  Duration lenientResumeWindow = const Duration(days: 1),
  AppUrlLauncher? urlLauncher,
  AndroidAppLauncher? androidAppLauncher,
}) {
  return LicenseBloc(
    licenseRepository: licenseRepo,
    trialRepository: trialRepo ?? _FakeTrialRepository(),
    onboardingRepository: _FakeOnboardingRepository(
      isCompleted: onboardingComplete,
    ),
    urlLauncher: urlLauncher ?? _FakeUrlLauncher(),
    androidAppLauncher: androidAppLauncher ?? _FakeAndroidAppLauncher(),
    gateNotifier: gateNotifier ?? LicenseGateNotifier(),
    verifyTimeout: verifyTimeout,
    trialTimeout: trialTimeout,
    clock: clock ?? DateTime.now,
    lenientResumeWindow: lenientResumeWindow,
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

  test(
    'onboarding completion resolves initial decision without showing paywall first',
    () async {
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
    },
  );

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
    expect(bloc.keepsMapOnResumeFailure, isFalse);
    await bloc.close();
  });

  test(
    'paid resume skips consume and never leaves the unlocked gate',
    () async {
      final license = _FakeLicenseRepository(
        verifyResult: const ApklisLicenseResult(paid: true),
      );
      final trial = _FakeTrialRepository();
      final gate = LicenseGateNotifier();
      final bloc = _bloc(
        licenseRepo: license,
        trialRepo: trial,
        gateNotifier: gate,
      );

      bloc.add(const LicenseEvent.started());
      await bloc.stream.firstWhere((state) => state.isPaid);
      expect(trial.consumeCalls, 1);

      trial.consumeError = StateError('resume must not consume');
      final gateAfterUnlock = <LicenseGateStatus>[];
      gate.addListener(() => gateAfterUnlock.add(gate.status));
      final unlockedAfter = <bool>[];
      final sub = bloc.stream.listen(
        (state) => unlockedAfter.add(state.isUnlocked),
      );

      bloc.add(const LicenseEvent.appResumed());
      await bloc.stream.firstWhere(
        (state) => state.isPaid && !state.isChecking,
      );

      expect(license.verifyCalls, 2);
      expect(trial.consumeCalls, 1);
      expect(trial.getCalls, 0);
      expect(bloc.state.isPaid, isTrue);
      expect(gate.status, LicenseGateStatus.unlocked);
      expect(gateAfterUnlock, isEmpty);
      expect(unlockedAfter, isNotEmpty);
      expect(unlockedAfter, everyElement(isTrue));
      await sub.cancel();
      await bloc.close();
    },
  );

  test('paid resume keeps unlock when Apklis transport fails', () async {
    for (final scenario in ['timeout', 'throw']) {
      final verifyCompleter = Completer<ApklisLicenseResult>();
      final license = _FakeLicenseRepository(
        verifyResult: const ApklisLicenseResult(paid: true),
      );
      final trial = _FakeTrialRepository(
        getResult: _trial(status: DeviceTrialStatus.consumed),
      );
      final gate = LicenseGateNotifier();
      final bloc = _bloc(
        licenseRepo: license,
        trialRepo: trial,
        gateNotifier: gate,
        verifyTimeout: const Duration(milliseconds: 20),
      );
      addTearDown(() async {
        if (!verifyCompleter.isCompleted) {
          verifyCompleter.complete(
            const ApklisLicenseResult(paid: false, statusCode: 402),
          );
        }
        await bloc.close();
      });

      bloc.add(const LicenseEvent.started());
      await bloc.stream.firstWhere((state) => state.isPaid);

      if (scenario == 'timeout') {
        license.verifyCompleter = verifyCompleter;
      } else {
        license.verifyError = StateError('verify crashed');
      }
      final gateAfterUnlock = <LicenseGateStatus>[];
      gate.addListener(() => gateAfterUnlock.add(gate.status));

      bloc.add(const LicenseEvent.appResumed());
      await bloc.stream.firstWhere(
        (state) => state.isPaid && !state.isChecking,
      );

      expect(bloc.state.isPaid, isTrue, reason: scenario);
      expect(gate.status, LicenseGateStatus.unlocked, reason: scenario);
      expect(trial.getCalls, 0, reason: scenario);
      expect(trial.consumeCalls, 1, reason: scenario);
      expect(gateAfterUnlock, isEmpty, reason: scenario);
    }
  });

  test(
    'paid resume keeps unlock when Apklis returns a plugin failure result',
    () async {
      final license = _FakeLicenseRepository(
        verifyResult: const ApklisLicenseResult(paid: true),
      );
      final trial = _FakeTrialRepository(
        getResult: _trial(status: DeviceTrialStatus.consumed),
      );
      final gate = LicenseGateNotifier();
      final bloc = _bloc(
        licenseRepo: license,
        trialRepo: trial,
        gateNotifier: gate,
      );

      bloc.add(const LicenseEvent.started());
      await bloc.stream.firstWhere((state) => state.isPaid);

      license.verifyResult = const ApklisLicenseResult(
        paid: false,
        isPluginFailure: true,
      );
      trial.getError = StateError('trial must not be read');
      final gateAfterUnlock = <LicenseGateStatus>[];
      gate.addListener(() => gateAfterUnlock.add(gate.status));

      bloc.add(const LicenseEvent.appResumed());
      await bloc.stream.firstWhere(
        (state) => state.isPaid && !state.isChecking,
      );

      expect(bloc.state.isPaid, isTrue);
      expect(gate.status, LicenseGateStatus.unlocked);
      expect(trial.getCalls, 0);
      expect(gateAfterUnlock, isEmpty);
      expect(bloc.keepsMapOnResumeFailure, isTrue);
      await bloc.close();
    },
  );

  test(
    'paid resume keeps unlock when unpaid Apklis cannot read trial',
    () async {
      final license = _FakeLicenseRepository(
        verifyResult: const ApklisLicenseResult(paid: true),
      );
      final trial = _FakeTrialRepository(
        getResult: _trial(status: DeviceTrialStatus.consumed),
      );
      final gate = LicenseGateNotifier();
      final bloc = _bloc(
        licenseRepo: license,
        trialRepo: trial,
        gateNotifier: gate,
      );

      bloc.add(const LicenseEvent.started());
      await bloc.stream.firstWhere((state) => state.isPaid);

      license.verifyResult = const ApklisLicenseResult(
        paid: false,
        statusCode: 402,
      );
      trial.getError = StateError('offline');
      final gateAfterUnlock = <LicenseGateStatus>[];
      gate.addListener(() => gateAfterUnlock.add(gate.status));

      bloc.add(const LicenseEvent.appResumed());
      await bloc.stream.firstWhere(
        (state) => state.isPaid && !state.isChecking,
      );

      expect(bloc.state.isPaid, isTrue);
      expect(gate.status, LicenseGateStatus.unlocked);
      expect(trial.getCalls, 1);
      expect(gateAfterUnlock, isEmpty);
      expect(gateAfterUnlock, isNot(contains(LicenseGateStatus.unreachable)));
      await bloc.close();
    },
  );

  test('keepsMapOnResumeFailure follows unlock and the 24h window', () async {
    var now = DateTime.utc(2026, 9, 14, 13);
    final license = _FakeLicenseRepository(
      verifyResult: const ApklisLicenseResult(paid: true),
    );
    final bloc = _bloc(licenseRepo: license, clock: () => now);

    expect(bloc.keepsMapOnResumeFailure, isFalse);

    bloc.add(const LicenseEvent.started());
    await bloc.stream.firstWhere((state) => state.isPaid);
    expect(bloc.keepsMapOnResumeFailure, isTrue);

    now = now.add(const Duration(days: 1) - const Duration(microseconds: 1));
    expect(bloc.keepsMapOnResumeFailure, isTrue);

    now = now.add(const Duration(microseconds: 1));
    expect(bloc.keepsMapOnResumeFailure, isFalse);

    await bloc.close();
  });

  test(
    'plugin-failure result with a 402 code still keeps paid unlock',
    () async {
      final license = _FakeLicenseRepository(
        verifyResult: const ApklisLicenseResult(paid: true),
      );
      final trial = _FakeTrialRepository(
        getResult: _trial(status: DeviceTrialStatus.consumed),
      );
      final gate = LicenseGateNotifier();
      final bloc = _bloc(
        licenseRepo: license,
        trialRepo: trial,
        gateNotifier: gate,
      );

      bloc.add(const LicenseEvent.started());
      await bloc.stream.firstWhere((state) => state.isPaid);

      license.verifyResult = const ApklisLicenseResult(
        paid: false,
        statusCode: 402,
        isPluginFailure: true,
      );
      trial.getError = StateError('must not treat plugin 402 as unpaid');
      final gateAfterUnlock = <LicenseGateStatus>[];
      gate.addListener(() => gateAfterUnlock.add(gate.status));

      bloc.add(const LicenseEvent.appResumed());
      await bloc.stream.firstWhere(
        (state) => state.isPaid && !state.isChecking,
      );

      expect(bloc.state.isPaid, isTrue);
      expect(gate.status, LicenseGateStatus.unlocked);
      expect(trial.getCalls, 0);
      expect(gateAfterUnlock, isEmpty);
      await bloc.close();
    },
  );

  test(
    'paid resume keeps unlock on purchase-timeout and unknown Apklis codes',
    () async {
      for (final result in const [
        ApklisLicenseResult(paid: false, statusCode: 400),
        ApklisLicenseResult(paid: false, statusCode: 500),
        ApklisLicenseResult(paid: false),
      ]) {
        final license = _FakeLicenseRepository(
          verifyResult: const ApklisLicenseResult(paid: true),
        );
        final trial = _FakeTrialRepository(
          getResult: _trial(status: DeviceTrialStatus.consumed),
        )..getError = StateError('must not read trial');
        final gate = LicenseGateNotifier();
        final bloc = _bloc(
          licenseRepo: license,
          trialRepo: trial,
          gateNotifier: gate,
        );

        bloc.add(const LicenseEvent.started());
        await bloc.stream.firstWhere((state) => state.isPaid);

        license.verifyResult = result;
        bloc.add(const LicenseEvent.appResumed());
        await bloc.stream.firstWhere(
          (state) => state.isPaid && !state.isChecking,
        );

        expect(bloc.state.isPaid, isTrue, reason: '$result');
        expect(gate.status, LicenseGateStatus.unlocked, reason: '$result');
        expect(trial.getCalls, 0, reason: '$result');
        await bloc.close();
      }
    },
  );

  test(
    'paid resume 403 with consumed trial still paywalls inside grace',
    () async {
      final license = _FakeLicenseRepository(
        verifyResult: const ApklisLicenseResult(paid: true),
      );
      final trial = _FakeTrialRepository(
        getResult: _trial(status: DeviceTrialStatus.consumed),
      );
      final bloc = _bloc(licenseRepo: license, trialRepo: trial);

      bloc.add(const LicenseEvent.started());
      await bloc.stream.firstWhere((state) => state.isPaid);

      license.verifyResult = const ApklisLicenseResult(
        paid: false,
        statusCode: 403,
      );
      bloc.add(const LicenseEvent.appResumed());
      final state = await bloc.stream.firstWhere((s) => !s.isUnlocked);

      expect(state.paywallKind, LicensePaywallKind.needsApklisAuth);
      expect(trial.getCalls, 1);
      expect(bloc.keepsMapOnResumeFailure, isFalse);
      await bloc.close();
    },
  );

  test('paid resume 404 keeps the map when trial read times out', () async {
    final license = _FakeLicenseRepository(
      verifyResult: const ApklisLicenseResult(paid: true),
    );
    final trial = _FakeTrialRepository(
      getResult: _trial(status: DeviceTrialStatus.consumed),
    )..getCompleter = Completer<DeviceTrial>();
    final gate = LicenseGateNotifier();
    final bloc = _bloc(
      licenseRepo: license,
      trialRepo: trial,
      gateNotifier: gate,
      trialTimeout: const Duration(milliseconds: 20),
    );

    bloc.add(const LicenseEvent.started());
    await bloc.stream.firstWhere((state) => state.isPaid);

    license.verifyResult = const ApklisLicenseResult(
      paid: false,
      statusCode: 404,
    );
    bloc.add(const LicenseEvent.appResumed());
    await bloc.stream.firstWhere((state) => state.isPaid && !state.isChecking);

    expect(bloc.state.isPaid, isTrue);
    expect(gate.status, LicenseGateStatus.unlocked);
    expect(trial.getCalls, 1);
    await bloc.close();
  });

  test(
    'trial resume keeps unlock when Apklis returns a plugin failure',
    () async {
      final license = _FakeLicenseRepository(
        verifyResult: const ApklisLicenseResult(paid: false, statusCode: 402),
      );
      final trial = _FakeTrialRepository(
        getResult: _trial(status: DeviceTrialStatus.active),
      );
      final gate = LicenseGateNotifier();
      final bloc = _bloc(
        licenseRepo: license,
        trialRepo: trial,
        gateNotifier: gate,
      );

      bloc.add(const LicenseEvent.started());
      await bloc.stream.firstWhere((state) => state.isTrialActive);
      final remainingDays = bloc.state.remainingTrialDays;

      license.verifyResult = const ApklisLicenseResult(
        paid: false,
        isPluginFailure: true,
      );
      trial.getError = StateError('must not re-read trial');
      final gateAfterUnlock = <LicenseGateStatus>[];
      gate.addListener(() => gateAfterUnlock.add(gate.status));

      bloc.add(const LicenseEvent.appResumed());
      await bloc.stream.firstWhere(
        (state) => state.isTrialActive && !state.isChecking,
      );

      expect(bloc.state.isTrialActive, isTrue);
      expect(bloc.state.remainingTrialDays, remainingDays);
      expect(gate.status, LicenseGateStatus.unlocked);
      expect(trial.getCalls, 1);
      expect(gateAfterUnlock, isEmpty);
      await bloc.close();
    },
  );

  test('trial resume 402 keeps the map when trial read fails', () async {
    final license = _FakeLicenseRepository(
      verifyResult: const ApklisLicenseResult(paid: false, statusCode: 402),
    );
    final trial = _FakeTrialRepository(
      getResult: _trial(status: DeviceTrialStatus.active),
    );
    final gate = LicenseGateNotifier();
    final bloc = _bloc(
      licenseRepo: license,
      trialRepo: trial,
      gateNotifier: gate,
    );

    bloc.add(const LicenseEvent.started());
    await bloc.stream.firstWhere((state) => state.isTrialActive);

    trial.getError = StateError('offline');
    bloc.add(const LicenseEvent.appResumed());
    await bloc.stream.firstWhere(
      (state) => state.isTrialActive && !state.isChecking,
    );

    expect(bloc.state.isTrialActive, isTrue);
    expect(gate.status, LicenseGateStatus.unlocked);
    expect(trial.getCalls, 2);
    await bloc.close();
  });

  test('second resume is ignored while Apklis verify is in flight', () async {
    final verifyCompleter = Completer<ApklisLicenseResult>();
    final license = _FakeLicenseRepository(
      verifyResult: const ApklisLicenseResult(paid: true),
    );
    final trial = _FakeTrialRepository();
    final bloc = _bloc(licenseRepo: license, trialRepo: trial);

    bloc.add(const LicenseEvent.started());
    await bloc.stream.firstWhere((state) => state.isPaid);

    license.verifyCompleter = verifyCompleter;
    bloc.add(const LicenseEvent.appResumed());
    await bloc.stream.firstWhere((state) => state.isChecking);
    bloc.add(const LicenseEvent.appResumed());

    verifyCompleter.complete(const ApklisLicenseResult(paid: true));
    await bloc.stream.firstWhere((state) => state.isPaid && !state.isChecking);

    expect(license.verifyCalls, 2);
    expect(bloc.state.isPaid, isTrue);
    await bloc.close();
  });

  test(
    'trial resume paid consume failure stays unlocked and retries silently',
    () async {
      final license = _FakeLicenseRepository(
        verifyResult: const ApklisLicenseResult(paid: false, statusCode: 402),
      );
      final trial = _FakeTrialRepository(
        getResult: _trial(status: DeviceTrialStatus.active),
      )..consumeError = StateError('write failed');
      final gate = LicenseGateNotifier();
      final bloc = _bloc(
        licenseRepo: license,
        trialRepo: trial,
        gateNotifier: gate,
      );

      bloc.add(const LicenseEvent.started());
      await bloc.stream.firstWhere((state) => state.isTrialActive);

      license.verifyResult = const ApklisLicenseResult(paid: true);
      final gateAfterUnlock = <LicenseGateStatus>[];
      gate.addListener(() => gateAfterUnlock.add(gate.status));
      final unlockedAfter = <bool>[];
      final sub = bloc.stream.listen(
        (state) => unlockedAfter.add(state.isUnlocked),
      );

      bloc.add(const LicenseEvent.appResumed());
      await bloc.stream.firstWhere(
        (state) => state.isTrialActive && !state.isChecking,
      );

      expect(bloc.state.isTrialActive, isTrue);
      expect(gate.status, LicenseGateStatus.unlocked);
      expect(trial.consumeCalls, 1);
      expect(trial.getCalls, 1);
      expect(gateAfterUnlock, isNot(contains(LicenseGateStatus.pending)));
      expect(
        gateAfterUnlock,
        isNot(contains(LicenseGateStatus.accessVerificationFailed)),
      );

      trial.consumeError = null;
      bloc.add(const LicenseEvent.appResumed());
      await bloc.stream.firstWhere((state) => state.isPaid);

      expect(license.verifyCalls, 3);
      expect(trial.consumeCalls, 2);
      expect(bloc.state.isPaid, isTrue);
      expect(gate.status, LicenseGateStatus.unlocked);
      expect(gateAfterUnlock, isNot(contains(LicenseGateStatus.pending)));
      expect(unlockedAfter, isNotEmpty);
      expect(unlockedAfter, everyElement(isTrue));
      await sub.cancel();
      await bloc.close();
    },
  );

  test(
    'resume after 24h pending-verifies like cold start then resets grace',
    () async {
      var now = DateTime.utc(2026, 9, 14, 13);
      final license = _FakeLicenseRepository(
        verifyResult: const ApklisLicenseResult(paid: true),
      );
      final trial = _FakeTrialRepository();
      final gate = LicenseGateNotifier();
      final bloc = _bloc(
        licenseRepo: license,
        trialRepo: trial,
        gateNotifier: gate,
        clock: () => now,
      );

      bloc.add(const LicenseEvent.started());
      await bloc.stream.firstWhere((state) => state.isPaid);
      expect(trial.consumeCalls, 1);

      now = now.add(const Duration(days: 1));
      final gateAfterUnlock = <LicenseGateStatus>[];
      gate.addListener(() => gateAfterUnlock.add(gate.status));

      bloc.add(const LicenseEvent.appResumed());
      await bloc.stream.firstWhere(
        (state) => state.isPaid && !state.isChecking,
      );

      expect(license.verifyCalls, 2);
      expect(trial.consumeCalls, 2);
      expect(gate.status, LicenseGateStatus.unlocked);
      expect(gateAfterUnlock, contains(LicenseGateStatus.pending));
      expect(bloc.state.isPaid, isTrue);

      now = now.add(const Duration(hours: 1));
      gateAfterUnlock.clear();
      trial.consumeError = StateError('same-day resume must not consume');
      bloc.add(const LicenseEvent.appResumed());
      await bloc.stream.firstWhere(
        (state) => state.isPaid && !state.isChecking,
      );

      expect(license.verifyCalls, 3);
      expect(trial.consumeCalls, 2);
      expect(gate.status, LicenseGateStatus.unlocked);
      expect(gateAfterUnlock, isEmpty);
      await bloc.close();
    },
  );

  test(
    'resume after 24h Apklis timeout leaves the map via consumed trial',
    () async {
      var now = DateTime.utc(2026, 9, 14, 13);
      final verifyCompleter = Completer<ApklisLicenseResult>();
      final license = _FakeLicenseRepository(
        verifyResult: const ApklisLicenseResult(paid: true),
      );
      final trial = _FakeTrialRepository(
        getResult: _trial(status: DeviceTrialStatus.consumed),
      );
      final gate = LicenseGateNotifier();
      final bloc = _bloc(
        licenseRepo: license,
        trialRepo: trial,
        gateNotifier: gate,
        clock: () => now,
        verifyTimeout: const Duration(milliseconds: 20),
      );
      addTearDown(() {
        if (!verifyCompleter.isCompleted) {
          verifyCompleter.complete(
            const ApklisLicenseResult(paid: false, statusCode: 402),
          );
        }
      });

      bloc.add(const LicenseEvent.started());
      await bloc.stream.firstWhere((state) => state.isPaid);

      now = now.add(const Duration(days: 1));
      license.verifyCompleter = verifyCompleter;
      bloc.add(const LicenseEvent.appResumed());
      await bloc.stream.firstWhere(
        (state) => state.hasResolvedInitialDecision && !state.isChecking,
      );

      expect(bloc.state.isUnlocked, isFalse);
      expect(bloc.state.paywallKind, LicensePaywallKind.pluginError);
      expect(gate.status, LicenseGateStatus.locked);
      expect(trial.getCalls, 1);
      await bloc.close();
    },
  );

  test('clock rollback during grace makes the next resume strict', () async {
    var now = DateTime.utc(2026, 9, 14, 13);
    final verifyCompleter = Completer<ApklisLicenseResult>();
    final license = _FakeLicenseRepository(
      verifyResult: const ApklisLicenseResult(paid: true),
    );
    final trial = _FakeTrialRepository(
      getResult: _trial(status: DeviceTrialStatus.consumed),
    );
    final gate = LicenseGateNotifier();
    final bloc = _bloc(
      licenseRepo: license,
      trialRepo: trial,
      gateNotifier: gate,
      clock: () => now,
      verifyTimeout: const Duration(milliseconds: 20),
    );
    addTearDown(() {
      if (!verifyCompleter.isCompleted) {
        verifyCompleter.complete(
          const ApklisLicenseResult(paid: false, statusCode: 402),
        );
      }
    });

    bloc.add(const LicenseEvent.started());
    await bloc.stream.firstWhere((state) => state.isPaid);

    now = now.subtract(const Duration(hours: 1));
    license.verifyCompleter = verifyCompleter;
    bloc.add(const LicenseEvent.appResumed());
    await bloc.stream.firstWhere(
      (state) => state.hasResolvedInitialDecision && !state.isChecking,
    );

    expect(bloc.state.isUnlocked, isFalse);
    expect(gate.status, LicenseGateStatus.locked);
    expect(trial.getCalls, 1);
    await bloc.close();
  });

  test('never reads trial while Apklis verification is pending', () async {
    final verifyCompleter = Completer<ApklisLicenseResult>();
    final license = _FakeLicenseRepository(verifyCompleter: verifyCompleter);
    final trial = _FakeTrialRepository(
      getResult: _trial(status: DeviceTrialStatus.unclaimed),
    );
    final bloc = _bloc(licenseRepo: license, trialRepo: trial);
    addTearDown(() {
      if (!verifyCompleter.isCompleted) {
        verifyCompleter.complete(
          const ApklisLicenseResult(paid: false, statusCode: 402),
        );
      }
    });

    bloc.add(const LicenseEvent.started());
    await bloc.stream.firstWhere((state) => state.isChecking);

    expect(license.verifyCalls, 1);
    expect(trial.getCalls, 0);
    expect(trial.claimCalls, 0);
    expect(trial.consumeCalls, 0);

    verifyCompleter.complete(
      const ApklisLicenseResult(paid: false, statusCode: 402),
    );
    await bloc.stream.firstWhere(
      (state) => state.accessKind == LicenseAccessKind.trialAvailable,
    );
    expect(trial.getCalls, 1);
    await bloc.close();
  });

  test('paid verify stays pending until consumed is stored', () async {
    final consumeCompleter = Completer<DeviceTrial>();
    final license = _FakeLicenseRepository(
      verifyResult: const ApklisLicenseResult(paid: true),
    );
    final trial = _FakeTrialRepository()..consumeCompleter = consumeCompleter;
    final gate = LicenseGateNotifier();
    final bloc = _bloc(
      licenseRepo: license,
      trialRepo: trial,
      gateNotifier: gate,
    );

    bloc.add(const LicenseEvent.started());
    await bloc.stream.firstWhere((state) => state.isChecking);
    await Future<void>.delayed(Duration.zero);

    expect(bloc.state.isUnlocked, isFalse);
    expect(gate.status, LicenseGateStatus.pending);
    expect(trial.getCalls, 0);
    expect(trial.consumeCalls, 1);

    consumeCompleter.complete(_trial());
    final state = await bloc.stream.firstWhere((state) => state.isPaid);
    expect(state.isUnlocked, isTrue);
    expect(gate.status, LicenseGateStatus.unlocked);
    await bloc.close();
  });

  test(
    'consume failure locks map and Retry consumes without rechecking Apklis',
    () async {
      final license = _FakeLicenseRepository(
        verifyResult: const ApklisLicenseResult(paid: true),
      );
      final trial = _FakeTrialRepository()
        ..consumeError = StateError('write failed');
      final gate = LicenseGateNotifier();
      final bloc = _bloc(
        licenseRepo: license,
        trialRepo: trial,
        gateNotifier: gate,
      );

      bloc.add(const LicenseEvent.started());
      await bloc.stream.firstWhere(
        (state) => state.hasResolvedInitialDecision && !state.isChecking,
      );
      expect(gate.status, LicenseGateStatus.accessVerificationFailed);
      expect(bloc.state.isUnlocked, isFalse);
      expect(license.verifyCalls, 1);
      expect(trial.consumeCalls, 1);

      trial.consumeError = null;
      bloc.add(const LicenseEvent.retryPressed());
      await bloc.stream.firstWhere((state) => state.isPaid);

      expect(license.verifyCalls, 1);
      expect(trial.consumeCalls, 2);
      expect(trial.getCalls, 0);
      await bloc.close();
    },
  );

  test(
    'error-screen retry keeps failed gate while consume is in flight',
    () async {
      final consumeCompleter = Completer<DeviceTrial>();
      final license = _FakeLicenseRepository(
        verifyResult: const ApklisLicenseResult(paid: true),
      );
      final trial = _FakeTrialRepository()
        ..consumeError = StateError('write failed');
      final gate = LicenseGateNotifier();
      final bloc = _bloc(
        licenseRepo: license,
        trialRepo: trial,
        gateNotifier: gate,
      );

      bloc.add(const LicenseEvent.started());
      await bloc.stream.firstWhere(
        (state) => state.hasResolvedInitialDecision && !state.isChecking,
      );
      expect(gate.status, LicenseGateStatus.accessVerificationFailed);

      trial.consumeError = null;
      trial.consumeCompleter = consumeCompleter;
      final retry = bloc.retry(enterGatePending: false);
      await bloc.stream.firstWhere((state) => state.isChecking);

      expect(gate.status, LicenseGateStatus.accessVerificationFailed);
      expect(license.verifyCalls, 1);
      expect(trial.consumeCalls, 2);
      expect(trial.getCalls, 0);

      consumeCompleter.complete(_trial());
      await retry;
      expect(bloc.state.isPaid, isTrue);
      expect(gate.status, LicenseGateStatus.unlocked);
      await bloc.close();
    },
  );

  test(
    'error-screen retry keeps unreachable gate while trial read is in flight',
    () async {
      final getCompleter = Completer<DeviceTrial>();
      final trial = _FakeTrialRepository()
        ..getError = StateError('supabase unavailable');
      final gate = LicenseGateNotifier();
      final bloc = _bloc(
        licenseRepo: _FakeLicenseRepository(),
        trialRepo: trial,
        gateNotifier: gate,
      );

      bloc.add(const LicenseEvent.started());
      await bloc.stream.firstWhere(
        (state) => state.hasResolvedInitialDecision && !state.isChecking,
      );
      expect(gate.status, LicenseGateStatus.unreachable);

      trial.getError = null;
      trial.getCompleter = getCompleter;
      final retry = bloc.retry(enterGatePending: false);
      await bloc.stream.firstWhere((state) => state.isChecking);

      expect(gate.status, LicenseGateStatus.unreachable);
      expect(trial.getCalls, 2);

      getCompleter.complete(_trial(status: DeviceTrialStatus.unclaimed));
      await retry;
      expect(gate.status, LicenseGateStatus.trialAvailable);
      expect(bloc.state.accessKind, LicenseAccessKind.trialAvailable);
      await bloc.close();
    },
  );

  test(
    'process restart repeats Apklis then safely retries consumption',
    () async {
      final license = _FakeLicenseRepository(
        verifyResult: const ApklisLicenseResult(paid: true),
      );
      final trial = _FakeTrialRepository()
        ..consumeError = StateError('first process lost connection');

      final first = _bloc(licenseRepo: license, trialRepo: trial);
      first.add(const LicenseEvent.started());
      await first.stream.firstWhere(
        (state) => state.hasResolvedInitialDecision && !state.isChecking,
      );
      expect(first.state.isUnlocked, isFalse);
      await first.close();

      trial.consumeError = null;
      final second = _bloc(licenseRepo: license, trialRepo: trial);
      second.add(const LicenseEvent.started());
      await second.stream.firstWhere((state) => state.isPaid);

      expect(license.verifyCalls, 2);
      expect(trial.consumeCalls, 2);
      expect(trial.getCalls, 0);
      await second.close();
    },
  );

  test('ANDROID_ID failure uses access-verification failure state', () async {
    final license = _FakeLicenseRepository();
    final trial = _FakeTrialRepository()
      ..getError = const AndroidDeviceIdException();
    final gate = LicenseGateNotifier();
    final bloc = _bloc(
      licenseRepo: license,
      trialRepo: trial,
      gateNotifier: gate,
    );

    bloc.add(const LicenseEvent.started());
    await bloc.stream.firstWhere(
      (state) => state.hasResolvedInitialDecision && !state.isChecking,
    );

    expect(gate.status, LicenseGateStatus.accessVerificationFailed);
    expect(bloc.state.isUnlocked, isFalse);
    await bloc.close();
  });

  test('trial backend failure uses default unreachable state', () async {
    final trial = _FakeTrialRepository()
      ..getError = StateError('supabase unavailable');
    final gate = LicenseGateNotifier();
    final bloc = _bloc(
      licenseRepo: _FakeLicenseRepository(),
      trialRepo: trial,
      gateNotifier: gate,
    );

    bloc.add(const LicenseEvent.started());
    await bloc.stream.firstWhere(
      (state) => state.hasResolvedInitialDecision && !state.isChecking,
    );

    expect(gate.status, LicenseGateStatus.unreachable);
    expect(bloc.state.isUnlocked, isFalse);
    await bloc.close();
  });

  test('any non-paid Apklis result can expose one unclaimed trial', () async {
    final outcomes = <_FakeLicenseRepository>[
      _FakeLicenseRepository(),
      _FakeLicenseRepository()
        ..verifyResult = const ApklisLicenseResult(
          paid: false,
          statusCode: 403,
        ),
      _FakeLicenseRepository()
        ..verifyResult = const ApklisLicenseResult(
          paid: false,
          isPluginFailure: true,
        ),
      _FakeLicenseRepository()..verifyError = StateError('plugin parser'),
    ];

    for (final license in outcomes) {
      final trial = _FakeTrialRepository(
        getResult: _trial(status: DeviceTrialStatus.unclaimed),
      );
      final gate = LicenseGateNotifier();
      final bloc = _bloc(
        licenseRepo: license,
        trialRepo: trial,
        gateNotifier: gate,
      );

      bloc.add(const LicenseEvent.started());
      final state = await bloc.stream.firstWhere(
        (state) => state.accessKind == LicenseAccessKind.trialAvailable,
      );

      expect(state.isUnlocked, isFalse);
      expect(gate.status, LicenseGateStatus.trialAvailable);
      expect(trial.getCalls, 1);
      await bloc.close();
    }
  });

  test('active server trial unlocks with rounded-up remaining days', () async {
    final trial = _FakeTrialRepository(
      getResult: _trial(status: DeviceTrialStatus.active, remainingHours: 49),
    );
    final gate = LicenseGateNotifier();
    final bloc = _bloc(
      licenseRepo: _FakeLicenseRepository(),
      trialRepo: trial,
      gateNotifier: gate,
    );

    bloc.add(const LicenseEvent.started());
    final state = await bloc.stream.firstWhere((state) => state.isTrialActive);

    expect(state.remainingTrialDays, 3);
    expect(state.isUnlocked, isTrue);
    expect(gate.status, LicenseGateStatus.unlocked);
    await bloc.close();
  });

  test(
    'manual verification surfaces 403 without revoking trial eligibility',
    () async {
      for (final scenario in [
        (
          trialStatus: DeviceTrialStatus.unclaimed,
          accessKind: LicenseAccessKind.trialAvailable,
          gateStatus: LicenseGateStatus.trialAvailable,
        ),
        (
          trialStatus: DeviceTrialStatus.active,
          accessKind: LicenseAccessKind.trialActive,
          gateStatus: LicenseGateStatus.unlocked,
        ),
      ]) {
        final license = _FakeLicenseRepository();
        final trial = _FakeTrialRepository(
          getResult: _trial(status: scenario.trialStatus),
        );
        final gate = LicenseGateNotifier();
        final bloc = _bloc(
          licenseRepo: license,
          trialRepo: trial,
          gateNotifier: gate,
        );

        bloc.add(const LicenseEvent.started());
        final initial = await bloc.stream.firstWhere(
          (state) => state.accessKind == scenario.accessKind,
        );
        expect(initial.errorCode, 'license_unpaid');

        license.verifyResult = const ApklisLicenseResult(
          paid: false,
          statusCode: 403,
        );
        bloc.add(const LicenseEvent.retryPressed());
        final verified = await bloc.stream.firstWhere(
          (state) => state.errorCode == 'license_needs_apklis_auth',
        );

        expect(verified.accessKind, scenario.accessKind);
        expect(verified.paywallKind, LicensePaywallKind.needsApklisAuth);
        expect(gate.status, scenario.gateStatus);
        expect(license.verifyCalls, 2);
        expect(trial.getCalls, 2);
        expect(trial.claimCalls, 0);
        expect(trial.consumeCalls, 0);
        await bloc.close();
      }
    },
  );

  test(
    'resume on the paywall keeps a 403 visible after Apklis fails again',
    () async {
      final license = _FakeLicenseRepository(
        verifyResult: const ApklisLicenseResult(paid: false, statusCode: 403),
      );
      final trial = _FakeTrialRepository(
        getResult: _trial(status: DeviceTrialStatus.expired, remainingHours: 0),
      );
      final bloc = _bloc(licenseRepo: license, trialRepo: trial);

      bloc.add(const LicenseEvent.started());
      await bloc.stream.firstWhere(
        (state) => state.errorCode == 'license_needs_apklis_auth',
      );

      bloc.add(const LicenseEvent.appResumed());
      await bloc.stream.firstWhere((state) => state.isChecking);
      final resumed = await bloc.stream.firstWhere(
        (state) => !state.isChecking && state.hasResolvedInitialDecision,
      );

      expect(resumed.accessKind, LicenseAccessKind.locked);
      expect(resumed.errorCode, 'license_needs_apklis_auth');
      expect(resumed.paywallKind, LicensePaywallKind.needsApklisAuth);
      expect(license.verifyCalls, 2);
      await bloc.close();
    },
  );

  test('re-check clears the visible error until Apklis finishes', () async {
    final verifyCompleter = Completer<ApklisLicenseResult>();
    final license = _FakeLicenseRepository(
      verifyResult: const ApklisLicenseResult(paid: false, statusCode: 403),
    );
    final trial = _FakeTrialRepository(
      getResult: _trial(status: DeviceTrialStatus.expired, remainingHours: 0),
    );
    final bloc = _bloc(licenseRepo: license, trialRepo: trial);
    addTearDown(() {
      if (!verifyCompleter.isCompleted) {
        verifyCompleter.complete(
          const ApklisLicenseResult(paid: false, statusCode: 403),
        );
      }
    });

    bloc.add(const LicenseEvent.started());
    await bloc.stream.firstWhere(
      (state) => state.errorCode == 'license_needs_apklis_auth',
    );

    license.verifyCompleter = verifyCompleter;
    bloc.add(const LicenseEvent.retryPressed());
    final checking = await bloc.stream.firstWhere((state) => state.isChecking);

    expect(checking.errorCode, isNull);
    expect(checking.paywallKind, isNull);
    expect(checking.lastApklisErrorCode, 'license_needs_apklis_auth');

    verifyCompleter.complete(
      const ApklisLicenseResult(paid: false, statusCode: 403),
    );
    final done = await bloc.stream.firstWhere((state) => !state.isChecking);

    expect(done.errorCode, 'license_needs_apklis_auth');
    expect(done.paywallKind, LicensePaywallKind.needsApklisAuth);
    await bloc.close();
  });

  test(
    'resume while trial remains eligible still surfaces the latest Apklis error',
    () async {
      final license = _FakeLicenseRepository(
        verifyResult: const ApklisLicenseResult(paid: false, statusCode: 402),
      );
      final trial = _FakeTrialRepository(
        getResult: _trial(status: DeviceTrialStatus.active),
      );
      final bloc = _bloc(licenseRepo: license, trialRepo: trial);

      bloc.add(const LicenseEvent.started());
      await bloc.stream.firstWhere((state) => state.isTrialActive);
      expect(bloc.state.errorCode, 'license_unpaid');

      license.verifyResult = const ApklisLicenseResult(
        paid: false,
        statusCode: 403,
      );
      bloc.add(const LicenseEvent.appResumed());
      final resumed = await bloc.stream.firstWhere(
        (state) =>
            state.isTrialActive &&
            state.errorCode == 'license_needs_apklis_auth',
      );

      expect(resumed.paywallKind, LicensePaywallKind.needsApklisAuth);
      expect(license.verifyCalls, 2);
      expect(trial.consumeCalls, 0);
      await bloc.close();
    },
  );

  test(
    'resume replaces a stale unpaid message when Apklis returns 403',
    () async {
      final license = _FakeLicenseRepository(
        verifyResult: const ApklisLicenseResult(paid: false, statusCode: 402),
      );
      final trial = _FakeTrialRepository(
        getResult: _trial(status: DeviceTrialStatus.expired, remainingHours: 0),
      );
      final bloc = _bloc(licenseRepo: license, trialRepo: trial);

      bloc.add(const LicenseEvent.started());
      await bloc.stream.firstWhere(
        (state) => state.errorCode == 'license_unpaid',
      );

      license.verifyResult = const ApklisLicenseResult(
        paid: false,
        statusCode: 403,
      );
      bloc.add(const LicenseEvent.appResumed());
      final resumed = await bloc.stream.firstWhere(
        (state) => state.errorCode == 'license_needs_apklis_auth',
      );

      expect(resumed.accessKind, LicenseAccessKind.locked);
      expect(resumed.paywallKind, LicensePaywallKind.needsApklisAuth);
      expect(license.verifyCalls, 2);
      await bloc.close();
    },
  );

  test('trial lookup timeout fails closed on the connection route', () async {
    final getCompleter = Completer<DeviceTrial>();
    final trial = _FakeTrialRepository()..getCompleter = getCompleter;
    final gate = LicenseGateNotifier();
    final bloc = _bloc(
      licenseRepo: _FakeLicenseRepository(),
      trialRepo: trial,
      gateNotifier: gate,
      trialTimeout: const Duration(milliseconds: 20),
    );
    addTearDown(() {
      if (!getCompleter.isCompleted) getCompleter.complete(_trial());
    });

    bloc.add(const LicenseEvent.started());
    await bloc.stream.firstWhere(
      (state) => state.hasResolvedInitialDecision && !state.isChecking,
    );

    expect(gate.status, LicenseGateStatus.unreachable);
    expect(bloc.state.isUnlocked, isFalse);
    await bloc.close();
  });

  test('server-duration expiry rechecks Apklis before locking', () async {
    final license = _FakeLicenseRepository();
    final trial = _FakeTrialRepository(
      getResult: _trial(
        status: DeviceTrialStatus.active,
        remaining: const Duration(milliseconds: 30),
      ),
    );
    final bloc = _bloc(licenseRepo: license, trialRepo: trial);

    bloc.add(const LicenseEvent.started());
    await bloc.stream.firstWhere((state) => state.isTrialActive);
    trial.getResult = _trial(
      status: DeviceTrialStatus.expired,
      remainingHours: 0,
    );

    final state = await bloc.stream
        .firstWhere((state) => state.accessKind == LicenseAccessKind.locked)
        .timeout(const Duration(seconds: 1));

    expect(state.remainingTrialDays, 0);
    expect(license.verifyCalls, 2);
    expect(trial.getCalls, 2);
    await bloc.close();
  });

  test(
    'retry with a failure gate but no pending operation stays closed',
    () async {
      final license = _FakeLicenseRepository();
      final trial = _FakeTrialRepository();
      final gate = LicenseGateNotifier()
        ..update(status: LicenseGateStatus.accessVerificationFailed);
      final bloc = _bloc(
        licenseRepo: license,
        trialRepo: trial,
        gateNotifier: gate,
      );

      bloc.add(const LicenseEvent.retryPressed());
      await Future<void>.delayed(Duration.zero);

      expect(license.verifyCalls, 0);
      expect(trial.getCalls, 0);
      expect(gate.status, LicenseGateStatus.accessVerificationFailed);
      await bloc.close();
    },
  );

  test('trial starts only after tap and ignores a double tap', () async {
    final claimCompleter = Completer<DeviceTrial>();
    final trial = _FakeTrialRepository(
      getResult: _trial(status: DeviceTrialStatus.unclaimed),
    )..claimCompleter = claimCompleter;
    final bloc = _bloc(licenseRepo: _FakeLicenseRepository(), trialRepo: trial);

    bloc.add(const LicenseEvent.started());
    await bloc.stream.firstWhere(
      (state) => state.accessKind == LicenseAccessKind.trialAvailable,
    );
    expect(trial.claimCalls, 0);

    bloc
      ..add(const LicenseEvent.startTrialPressed())
      ..add(const LicenseEvent.startTrialPressed());
    await bloc.stream.firstWhere((state) => state.isClaimingTrial);
    expect(trial.claimCalls, 1);

    claimCompleter.complete(
      _trial(status: DeviceTrialStatus.active, newlyClaimed: true),
    );
    await bloc.stream.firstWhere((state) => state.isTrialActive);
    expect(trial.claimCalls, 1);
    await bloc.close();
  });

  test('failed claim retries claim without verifying Apklis again', () async {
    final trial = _FakeTrialRepository(
      getResult: _trial(status: DeviceTrialStatus.unclaimed),
    )..claimError = const AndroidDeviceIdException();
    final gate = LicenseGateNotifier();
    final license = _FakeLicenseRepository();
    final bloc = _bloc(
      licenseRepo: license,
      trialRepo: trial,
      gateNotifier: gate,
    );

    bloc.add(const LicenseEvent.started());
    await bloc.stream.firstWhere(
      (state) => state.accessKind == LicenseAccessKind.trialAvailable,
    );
    bloc.add(const LicenseEvent.startTrialPressed());
    await bloc.stream.firstWhere(
      (state) => state.hasResolvedInitialDecision && !state.isClaimingTrial,
    );
    expect(gate.status, LicenseGateStatus.accessVerificationFailed);

    trial.claimError = null;
    bloc.add(const LicenseEvent.retryPressed());
    await bloc.stream.firstWhere((state) => state.isTrialActive);

    expect(license.verifyCalls, 1);
    expect(trial.getCalls, 1);
    expect(trial.claimCalls, 2);
    await bloc.close();
  });

  test('expired or consumed devices never receive another trial', () async {
    for (final status in [
      DeviceTrialStatus.expired,
      DeviceTrialStatus.consumed,
    ]) {
      final trial = _FakeTrialRepository(
        getResult: _trial(status: status, remainingHours: 0),
      );
      final gate = LicenseGateNotifier();
      final bloc = _bloc(
        licenseRepo: _FakeLicenseRepository(),
        trialRepo: trial,
        gateNotifier: gate,
      );

      bloc.add(const LicenseEvent.started());
      final state = await bloc.stream.firstWhere(
        (state) => state.accessKind == LicenseAccessKind.locked,
      );

      expect(state.paywallKind, LicensePaywallKind.unpaid);
      expect(gate.status, LicenseGateStatus.locked);
      expect(trial.claimCalls, 0);
      await bloc.close();
    }
  });

  test(
    'successful purchase during trial consumes before paid access',
    () async {
      final license = _FakeLicenseRepository(
        purchaseResult: const ApklisLicenseResult(paid: true),
      );
      final trial = _FakeTrialRepository(
        getResult: _trial(status: DeviceTrialStatus.active),
      );
      final bloc = _bloc(licenseRepo: license, trialRepo: trial);

      bloc.add(const LicenseEvent.started());
      await bloc.stream.firstWhere((state) => state.isTrialActive);
      bloc.add(const LicenseEvent.purchasePressed());
      await bloc.stream.firstWhere((state) => state.isPaid);

      expect(license.purchaseCalls, 1);
      expect(trial.consumeCalls, 1);
      await bloc.close();
    },
  );

  test('stale trial timer events cannot replace paid access', () async {
    final license = _FakeLicenseRepository(
      verifyResult: const ApklisLicenseResult(paid: true),
    );
    final trial = _FakeTrialRepository();
    final bloc = _bloc(licenseRepo: license, trialRepo: trial);

    bloc.add(const LicenseEvent.started());
    await bloc.stream.firstWhere((state) => state.isPaid);
    bloc
      ..add(const LicenseEvent.trialDayElapsed())
      ..add(const LicenseEvent.trialExpired());
    await Future<void>.delayed(Duration.zero);

    expect(bloc.state.isPaid, isTrue);
    expect(license.verifyCalls, 1);
    expect(trial.consumeCalls, 1);
    expect(trial.getCalls, 0);
    await bloc.close();
  });

  test('failed purchase preserves the immutable active trial', () async {
    final license = _FakeLicenseRepository(
      purchaseResult: const ApklisLicenseResult(paid: false, statusCode: 400),
    );
    final serverTrial = _trial(
      status: DeviceTrialStatus.active,
      remainingHours: 49,
    );
    final trial = _FakeTrialRepository(getResult: serverTrial);
    final gate = LicenseGateNotifier();
    final bloc = _bloc(
      licenseRepo: license,
      trialRepo: trial,
      gateNotifier: gate,
    );

    bloc.add(const LicenseEvent.started());
    await bloc.stream.firstWhere((state) => state.isTrialActive);
    bloc.add(const LicenseEvent.purchasePressed());
    final state = await bloc.stream.firstWhere(
      (state) => state.errorCode == 'license_purchase_timeout',
    );

    expect(state.isTrialActive, isTrue);
    expect(state.trial?.expiresAt, serverTrial.expiresAt);
    expect(gate.status, LicenseGateStatus.unlocked);
    expect(trial.consumeCalls, 0);
    await bloc.close();
  });

  test('open Apklis targets Paga Aquí listing inside Apklis', () async {
    final launcher = _FakeUrlLauncher();
    final android = _FakeAndroidAppLauncher();
    final bloc = _bloc(
      licenseRepo: _FakeLicenseRepository(),
      urlLauncher: launcher,
      androidAppLauncher: android,
    );

    bloc.add(const LicenseEvent.openApklisPressed());
    await Future<void>.delayed(Duration.zero);

    expect(android.launchedUris, [
      (
        uri: ApklisLinks.storePageUri,
        packageName: ApklisLinks.apklisPackageName,
      ),
    ]);
    expect(android.launchedPackages, isEmpty);
    expect(launcher.launched, isEmpty);
    expect(bloc.state.paywallKind, isNull);
    await bloc.close();
  });

  test('open Apklis launches its home when targeted listing fails', () async {
    final launcher = _FakeUrlLauncher();
    final android = _FakeAndroidAppLauncher(uriLaunchResult: false);
    final bloc = _bloc(
      licenseRepo: _FakeLicenseRepository(),
      urlLauncher: launcher,
      androidAppLauncher: android,
    );

    bloc.add(const LicenseEvent.openApklisPressed());
    await Future<void>.delayed(Duration.zero);

    expect(android.launchedPackages, [ApklisLinks.apklisPackageName]);
    expect(launcher.launched, isEmpty);
    await bloc.close();
  });

  test('open Apklis uses web fallback when app is unavailable', () async {
    final launcher = _FakeUrlLauncher();
    final android = _FakeAndroidAppLauncher(
      uriLaunchResult: false,
      launchResult: false,
    );
    final bloc = _bloc(
      licenseRepo: _FakeLicenseRepository(),
      urlLauncher: launcher,
      androidAppLauncher: android,
    );

    bloc.add(const LicenseEvent.openApklisPressed());
    await Future<void>.delayed(Duration.zero);

    expect(android.launchedPackages, [ApklisLinks.apklisPackageName]);
    expect(launcher.launched, [ApklisLinks.apklisAppStoreUri]);
    expect(launcher.launched, isNot(contains(ApklisLinks.storePageUri)));
    await bloc.close();
  });

  test(
    'open Apklis does not crash or mutate paywall when all targets fail',
    () async {
      final launcher = _FakeUrlLauncher(canLaunchResult: false);
      final android = _FakeAndroidAppLauncher(
        uriLaunchResult: false,
        launchResult: false,
      );
      final repo = _FakeLicenseRepository(
        verifyResult: const ApklisLicenseResult(paid: false, statusCode: 402),
      );
      final bloc = _bloc(
        licenseRepo: repo,
        urlLauncher: launcher,
        androidAppLauncher: android,
      );
      bloc.add(const LicenseEvent.retryPressed());
      await bloc.stream.firstWhere((s) => s.paywallKind != null);
      final before = bloc.state;

      bloc.add(const LicenseEvent.openApklisPressed());
      await Future<void>.delayed(Duration.zero);

      expect(android.launchedPackages, [ApklisLinks.apklisPackageName]);
      expect(android.launchedUris, hasLength(1));
      expect(launcher.launched, isEmpty);
      expect(bloc.state.paywallKind, before.paywallKind);
      expect(bloc.state.errorCode, before.errorCode);
      expect(bloc.state.isUnlocked, isFalse);
      await bloc.close();
    },
  );

  test(
    'open Apklis falls through to URI fallback when native launch throws',
    () async {
      final launcher = _FakeUrlLauncher();
      final android = _FakeAndroidAppLauncher(throwOnLaunch: true);
      final bloc = _bloc(
        licenseRepo: _FakeLicenseRepository(),
        urlLauncher: launcher,
        androidAppLauncher: android,
      );

      bloc.add(const LicenseEvent.openApklisPressed());
      await Future<void>.delayed(Duration.zero);

      expect(android.launchedPackages, [ApklisLinks.apklisPackageName]);
      expect(android.launchedUris, hasLength(1));
      expect(launcher.launched, [ApklisLinks.apklisAppStoreUri]);
      await bloc.close();
    },
  );

  test('open Apklis is ignored while verify is in flight', () async {
    final repo = _HungVerifyRepository();
    final launcher = _FakeUrlLauncher();
    final android = _FakeAndroidAppLauncher();
    final bloc = _bloc(
      licenseRepo: repo,
      urlLauncher: launcher,
      androidAppLauncher: android,
      verifyTimeout: const Duration(days: 1),
    );
    addTearDown(() {
      if (!repo.verifyGate.isCompleted) {
        repo.verifyGate.complete(const ApklisLicenseResult(paid: false));
      }
    });

    bloc.add(const LicenseEvent.started());
    await bloc.stream.firstWhere((s) => s.isChecking);
    bloc.add(const LicenseEvent.openApklisPressed());
    await Future<void>.delayed(Duration.zero);

    expect(android.launchedPackages, isEmpty);
    expect(android.launchedUris, isEmpty);
    expect(launcher.launched, isEmpty);
    expect(bloc.state.isChecking, isTrue);
    await bloc.close();
  });
}
