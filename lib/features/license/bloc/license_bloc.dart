import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:paga_aqui/core/errors/app_error.dart';
import 'package:paga_aqui/core/errors/app_error_mapper.dart';
import 'package:paga_aqui/core/platform/android_app_launcher.dart';
import 'package:paga_aqui/core/platform/android_device_id.dart';
import 'package:paga_aqui/core/url_launcher/app_url_launcher.dart';
import 'package:paga_aqui/data/models/license/apklis_license_result.dart';
import 'package:paga_aqui/data/models/license/device_trial.dart';
import 'package:paga_aqui/data/repositories/license/device_trial_repository.dart';
import 'package:paga_aqui/data/repositories/license/license_repository.dart';
import 'package:paga_aqui/data/repositories/onboarding/onboarding_repository.dart';
import 'package:paga_aqui/features/license/apklis_links.dart';
import 'package:paga_aqui/features/license/license_gate_notifier.dart';

part 'license_bloc.freezed.dart';
part 'license_event.dart';
part 'license_state.dart';

enum _PendingTrialOperation { none, read, claim, consume }

/// Apklis license gate: verify on every open; unlock is in-memory only.
class LicenseBloc extends Bloc<LicenseEvent, LicenseState> {
  LicenseBloc({
    required LicenseRepository licenseRepository,
    required DeviceTrialRepository trialRepository,
    required OnboardingRepository onboardingRepository,
    required AppUrlLauncher urlLauncher,
    required AndroidAppLauncher androidAppLauncher,
    required LicenseGateNotifier gateNotifier,
    Duration verifyTimeout = const Duration(seconds: 30),
    Duration trialTimeout = const Duration(seconds: 10),
    DateTime Function() clock = DateTime.now,
    Duration lenientResumeWindow = const Duration(days: 1),
  }) : _licenseRepository = licenseRepository,
       _trialRepository = trialRepository,
       _onboardingRepository = onboardingRepository,
       _urlLauncher = urlLauncher,
       _androidAppLauncher = androidAppLauncher,
       _gateNotifier = gateNotifier,
       _verifyTimeout = verifyTimeout,
       _trialTimeout = trialTimeout,
       _clock = clock,
       _lenientResumeWindow = lenientResumeWindow,
       _graceStartedAt = clock(),
       _lastSeenAt = clock(),
       super(const LicenseState()) {
    on<_LicenseEventStarted>(_onStarted);
    on<_LicenseEventOnboardingCompleted>(_onOnboardingCompleted);
    on<_LicenseEventRetryPressed>(_onRetryPressed);
    on<_LicenseEventStartTrialPressed>(_onStartTrialPressed);
    on<_LicenseEventPurchasePressed>(_onPurchasePressed);
    on<_LicenseEventOpenApklisPressed>(_onOpenApklisPressed);
    on<_LicenseEventAppResumed>(_onAppResumed);
    on<_LicenseEventTrialDayElapsed>(_onTrialDayElapsed);
    on<_LicenseEventTrialExpired>(_onTrialExpired);
  }

  final LicenseRepository _licenseRepository;
  final DeviceTrialRepository _trialRepository;
  final OnboardingRepository _onboardingRepository;
  final AppUrlLauncher _urlLauncher;
  final AndroidAppLauncher _androidAppLauncher;
  final LicenseGateNotifier _gateNotifier;
  final Duration _verifyTimeout;
  final Duration _trialTimeout;
  final DateTime Function() _clock;
  final Duration _lenientResumeWindow;

  DateTime _graceStartedAt;
  DateTime _lastSeenAt;
  bool _resetGraceOnStrictUnlock = false;
  bool _remoteInFlight = false;
  bool _expiryRefreshPending = false;
  _PendingTrialOperation _pendingOperation = _PendingTrialOperation.none;
  Timer? _trialDayTimer;
  Timer? _trialExpiryTimer;

  bool _graceElapsed(DateTime now) {
    if (now.isBefore(_lastSeenAt) || now.isBefore(_graceStartedAt)) {
      return true;
    }
    return now.difference(_graceStartedAt) >= _lenientResumeWindow;
  }

  /// Resume may keep the map when a later check fails (24h Cuba offline grace).
  bool get keepsMapOnResumeFailure =>
      state.isUnlocked && !_graceElapsed(_clock());

  Future<void> _onStarted(
    _LicenseEventStarted event,
    Emitter<LicenseState> emit,
  ) async {
    await _refreshEntitlement(emit, requireOnboarding: true);
  }

  Future<void> _onOnboardingCompleted(
    _LicenseEventOnboardingCompleted event,
    Emitter<LicenseState> emit,
  ) async {
    await _refreshEntitlement(emit, requireOnboarding: false);
  }

  Future<void> retry({bool enterGatePending = true}) {
    if (isClosed) return Future<void>.value();
    final completion = Completer<void>();
    add(
      LicenseEvent.retryPressed(
        enterGatePending: enterGatePending,
        completion: completion,
      ),
    );
    return completion.future;
  }

  Future<void> _onRetryPressed(
    _LicenseEventRetryPressed event,
    Emitter<LicenseState> emit,
  ) async {
    try {
      if (state.isBusy || _remoteInFlight) return;
      if (_pendingOperation == _PendingTrialOperation.none) {
        if (_gateNotifier.status == LicenseGateStatus.unreachable ||
            _gateNotifier.status ==
                LicenseGateStatus.accessVerificationFailed) {
          return;
        }
        if (state.isPaid || state.accessKind == LicenseAccessKind.bypassed) {
          return;
        }
        await _verifyRemote(emit);
        return;
      }
      await _retryPendingOperation(
        emit,
        enterGatePending: event.enterGatePending,
      );
    } finally {
      final completion = event.completion;
      if (completion != null && !completion.isCompleted) {
        completion.complete();
      }
    }
  }

  Future<void> _onStartTrialPressed(
    _LicenseEventStartTrialPressed event,
    Emitter<LicenseState> emit,
  ) async {
    if (state.accessKind != LicenseAccessKind.trialAvailable ||
        state.isBusy ||
        _remoteInFlight) {
      return;
    }

    _remoteInFlight = true;
    _pendingOperation = _PendingTrialOperation.claim;
    _gateNotifier.update(status: LicenseGateStatus.pending);
    emit(
      state.copyWith(
        accessKind: LicenseAccessKind.unknown,
        isClaimingTrial: true,
        paywallKind: null,
        errorCode: null,
      ),
    );
    try {
      await _claimTrial(emit);
    } finally {
      _finishRemoteOperation();
    }
  }

  Future<void> _onPurchasePressed(
    _LicenseEventPurchasePressed event,
    Emitter<LicenseState> emit,
  ) async {
    if (state.isBusy ||
        state.isPaid ||
        state.accessKind == LicenseAccessKind.bypassed ||
        _remoteInFlight) {
      return;
    }
    _remoteInFlight = true;
    emit(
      state.copyWith(isPurchasing: true, paywallKind: null, errorCode: null),
    );
    try {
      final result = await _licenseRepository.purchaseWithApklis();
      if (result.paid) {
        await _consumePaidTrial(emit);
        return;
      }
      _emitPurchaseFailure(
        emit,
        paywallKind: _kindForResult(result),
        errorCode: appErrorFromApklisLicenseResult(result).code,
      );
    } catch (error) {
      _emitPurchaseFailure(
        emit,
        paywallKind: LicensePaywallKind.pluginError,
        errorCode: appErrorFromObject(error).code,
      );
    } finally {
      _finishRemoteOperation();
    }
  }

  Future<void> _onOpenApklisPressed(
    _LicenseEventOpenApklisPressed event,
    Emitter<LicenseState> emit,
  ) async {
    if (state.isBusy) return;

    if (await _tryLaunchUriInPackage(
      uri: ApklisLinks.storePageUri,
      packageName: ApklisLinks.apklisPackageName,
    )) {
      return;
    }

    try {
      if (await _androidAppLauncher.launchPackage(
        ApklisLinks.apklisPackageName,
      )) {
        return;
      }
    } catch (_) {}

    for (final uri in ApklisLinks.apklisFallbackUris) {
      if (await _tryLaunchUri(uri)) return;
    }
  }

  Future<bool> _tryLaunchUriInPackage({
    required Uri uri,
    required String packageName,
  }) async {
    try {
      return await _androidAppLauncher.launchUriInPackage(
        uri: uri,
        packageName: packageName,
      );
    } catch (_) {
      return false;
    }
  }

  Future<bool> _tryLaunchUri(Uri uri) async {
    try {
      if (!await _urlLauncher.canLaunch(uri)) return false;
      return await _urlLauncher.launch(uri);
    } catch (_) {
      return false;
    }
  }

  Future<void> _onAppResumed(
    _LicenseEventAppResumed event,
    Emitter<LicenseState> emit,
  ) async {
    if (!_onboardingRepository.isCompleted) return;
    if (state.isBusy || _remoteInFlight) return;
    if (_licenseRepository.isGateBypassed) {
      _emitBypassed(emit);
      return;
    }
    final now = _clock();
    final forceGatePending = _graceElapsed(now);
    _lastSeenAt = now;
    await _verifyRemote(emit, forceGatePending: forceGatePending);
  }

  void _onTrialDayElapsed(
    _LicenseEventTrialDayElapsed event,
    Emitter<LicenseState> emit,
  ) {
    if (!state.isTrialActive || state.remainingTrialDays <= 1) return;
    emit(state.copyWith(remainingTrialDays: state.remainingTrialDays - 1));
    if (state.remainingTrialDays > 1) {
      _trialDayTimer = Timer(const Duration(days: 1), () {
        if (!isClosed) add(const LicenseEvent.trialDayElapsed());
      });
    }
  }

  Future<void> _onTrialExpired(
    _LicenseEventTrialExpired event,
    Emitter<LicenseState> emit,
  ) async {
    if (!state.isTrialActive) return;
    if (_remoteInFlight || state.isBusy) {
      _expiryRefreshPending = true;
      return;
    }
    _cancelTrialTimers();
    await _verifyRemote(emit, forceGatePending: true);
  }

  Future<void> _refreshEntitlement(
    Emitter<LicenseState> emit, {
    required bool requireOnboarding,
  }) async {
    if (_licenseRepository.isGateBypassed) {
      _emitBypassed(emit);
      return;
    }

    if (requireOnboarding && !_onboardingRepository.isCompleted) {
      return;
    }

    await _verifyRemote(
      emit,
      forceGatePending: !state.hasResolvedInitialDecision,
    );
  }

  Future<void> _verifyRemote(
    Emitter<LicenseState> emit, {
    bool forceGatePending = false,
  }) async {
    if (_remoteInFlight) return;
    _remoteInFlight = true;
    _pendingOperation = _PendingTrialOperation.none;
    _resetGraceOnStrictUnlock = forceGatePending;
    final keepLastUnlock = state.isUnlocked && !forceGatePending;
    if (forceGatePending) {
      _cancelTrialTimers();
      _gateNotifier.update(status: LicenseGateStatus.pending);
    }
    emit(
      state.copyWith(
        accessKind: forceGatePending
            ? LicenseAccessKind.unknown
            : state.accessKind,
        isChecking: true,
        isClaimingTrial: false,
        paywallKind: null,
        errorCode: null,
        trial: forceGatePending ? null : state.trial,
        remainingTrialDays: forceGatePending ? 0 : state.remainingTrialDays,
      ),
    );
    try {
      ApklisLicenseResult result;
      try {
        result = await _licenseRepository.verifyWithApklis().timeout(
          _verifyTimeout,
        );
      } on TimeoutException {
        if (keepLastUnlock) {
          emit(state.copyWith(isChecking: false));
          return;
        }
        await _readTrial(
          emit,
          paywallKind: LicensePaywallKind.pluginError,
          errorCode: appErrorFromObject(TimeoutException('verify')).code,
        );
        return;
      } catch (error) {
        if (keepLastUnlock) {
          emit(state.copyWith(isChecking: false));
          return;
        }
        await _readTrial(
          emit,
          paywallKind: LicensePaywallKind.pluginError,
          errorCode: appErrorFromObject(error).code,
        );
        return;
      }

      if (result.paid) {
        if (state.isPaid) {
          _emitPaid(emit);
          return;
        }
        await _consumePaidTrial(emit, enterGatePending: !keepLastUnlock);
        return;
      }

      if (keepLastUnlock && !_isAuthoritativeUnpaid(result)) {
        emit(state.copyWith(isChecking: false));
        return;
      }

      await _readTrial(
        emit,
        paywallKind: _kindForResult(result),
        errorCode: appErrorFromApklisLicenseResult(result).code,
        keepLastUnlock: keepLastUnlock,
      );
    } finally {
      _finishRemoteOperation();
    }
  }

  Future<void> _retryPendingOperation(
    Emitter<LicenseState> emit, {
    bool enterGatePending = true,
  }) async {
    final operation = _pendingOperation;
    if (operation == _PendingTrialOperation.none || _remoteInFlight) return;

    _remoteInFlight = true;
    final preserveAccess = state.isUnlocked && !enterGatePending;
    if (!preserveAccess) {
      _cancelTrialTimers();
    }
    if (enterGatePending) {
      _gateNotifier.update(status: LicenseGateStatus.pending);
    }
    emit(
      preserveAccess
          ? state.copyWith(
              isChecking: operation != _PendingTrialOperation.claim,
              isPurchasing: false,
              isClaimingTrial: operation == _PendingTrialOperation.claim,
              paywallKind: null,
              errorCode: null,
            )
          : state.copyWith(
              accessKind: LicenseAccessKind.unknown,
              isChecking: operation != _PendingTrialOperation.claim,
              isPurchasing: false,
              isClaimingTrial: operation == _PendingTrialOperation.claim,
              paywallKind: null,
              errorCode: null,
              trial: null,
              remainingTrialDays: 0,
            ),
    );

    try {
      switch (operation) {
        case _PendingTrialOperation.none:
          return;
        case _PendingTrialOperation.read:
          await _readTrial(
            emit,
            paywallKind:
                state.lastApklisPaywallKind ?? LicensePaywallKind.pluginError,
            errorCode:
                state.lastApklisErrorCode ?? AppError.licensePluginError.code,
          );
          break;
        case _PendingTrialOperation.claim:
          await _claimTrial(emit);
          break;
        case _PendingTrialOperation.consume:
          await _consumePaidTrial(emit, enterGatePending: enterGatePending);
          break;
      }
    } finally {
      _finishRemoteOperation();
    }
  }

  Future<void> _readTrial(
    Emitter<LicenseState> emit, {
    required LicensePaywallKind paywallKind,
    required String errorCode,
    bool keepLastUnlock = false,
  }) async {
    _pendingOperation = _PendingTrialOperation.read;
    emit(
      state.copyWith(
        lastApklisPaywallKind: paywallKind,
        lastApklisErrorCode: errorCode,
      ),
    );

    try {
      final trial = await _trialRepository.getTrial().timeout(_trialTimeout);
      switch (trial.status) {
        case DeviceTrialStatus.unclaimed:
          _emitTrialAvailable(emit, trial);
          break;
        case DeviceTrialStatus.active:
          _emitActiveTrial(emit, trial);
          break;
        case DeviceTrialStatus.expired:
        case DeviceTrialStatus.consumed:
          _emitLockedFromLastApklis(
            emit,
            paywallKind: paywallKind,
            errorCode: errorCode,
          );
          break;
      }
    } catch (error) {
      if (keepLastUnlock && state.isUnlocked) {
        _pendingOperation = _PendingTrialOperation.none;
        emit(
          state.copyWith(
            isChecking: false,
            isPurchasing: false,
            isClaimingTrial: false,
          ),
        );
        return;
      }
      _emitTrialOperationFailure(
        emit,
        error: error,
        operation: _PendingTrialOperation.read,
      );
    }
  }

  Future<void> _claimTrial(Emitter<LicenseState> emit) async {
    _pendingOperation = _PendingTrialOperation.claim;
    try {
      final trial = await _trialRepository.claimTrial().timeout(_trialTimeout);
      switch (trial.status) {
        case DeviceTrialStatus.active:
          _emitActiveTrial(emit, trial);
          break;
        case DeviceTrialStatus.expired:
        case DeviceTrialStatus.consumed:
          _emitLockedFromLastApklis(emit);
          break;
        case DeviceTrialStatus.unclaimed:
          throw const FormatException(
            'claim_device_trial returned unclaimed state',
          );
      }
    } catch (error) {
      _emitTrialOperationFailure(
        emit,
        error: error,
        operation: _PendingTrialOperation.claim,
      );
    }
  }

  Future<void> _consumePaidTrial(
    Emitter<LicenseState> emit, {
    bool enterGatePending = true,
  }) async {
    final preserveAccess = state.isUnlocked;
    _pendingOperation = _PendingTrialOperation.consume;
    if (!preserveAccess) {
      _cancelTrialTimers();
    }
    if (enterGatePending && !preserveAccess) {
      _gateNotifier.update(status: LicenseGateStatus.pending);
    }
    emit(
      preserveAccess
          ? state.copyWith(
              isChecking: !state.isPurchasing,
              isClaimingTrial: false,
              paywallKind: null,
              errorCode: null,
            )
          : state.copyWith(
              accessKind: LicenseAccessKind.unknown,
              isChecking: !state.isPurchasing,
              isClaimingTrial: false,
              trial: null,
              remainingTrialDays: 0,
              paywallKind: null,
              errorCode: null,
            ),
    );

    try {
      final trial = await _trialRepository.consumeTrial().timeout(
        _trialTimeout,
      );
      if (trial.status != DeviceTrialStatus.consumed) {
        throw const FormatException(
          'consume_device_trial did not return consumed state',
        );
      }
      _emitPaid(emit);
    } catch (error) {
      if (preserveAccess) {
        emit(
          state.copyWith(
            isChecking: false,
            isPurchasing: false,
            isClaimingTrial: false,
          ),
        );
        return;
      }
      _emitTrialOperationFailure(
        emit,
        error: error,
        operation: _PendingTrialOperation.consume,
      );
    }
  }

  void _emitTrialOperationFailure(
    Emitter<LicenseState> emit, {
    required Object error,
    required _PendingTrialOperation operation,
  }) {
    _cancelTrialTimers();
    emit(
      state.copyWith(
        accessKind: LicenseAccessKind.unknown,
        isChecking: false,
        isPurchasing: false,
        isClaimingTrial: false,
        hasResolvedInitialDecision: true,
        trial: null,
        remainingTrialDays: 0,
        paywallKind: null,
        errorCode: null,
      ),
    );
    final accessVerificationFailure =
        error is AndroidDeviceIdException ||
        operation == _PendingTrialOperation.consume;
    _gateNotifier.update(
      status: accessVerificationFailure
          ? LicenseGateStatus.accessVerificationFailed
          : LicenseGateStatus.unreachable,
    );
  }

  void _emitTrialAvailable(Emitter<LicenseState> emit, DeviceTrial trial) {
    _pendingOperation = _PendingTrialOperation.none;
    _cancelTrialTimers();
    emit(
      state.copyWith(
        accessKind: LicenseAccessKind.trialAvailable,
        isChecking: false,
        isPurchasing: false,
        isClaimingTrial: false,
        hasResolvedInitialDecision: true,
        trial: trial,
        remainingTrialDays: 0,
        paywallKind: state.lastApklisPaywallKind,
        errorCode: state.lastApklisErrorCode,
      ),
    );
    _gateNotifier.update(status: LicenseGateStatus.trialAvailable);
  }

  void _emitActiveTrial(Emitter<LicenseState> emit, DeviceTrial trial) {
    final remaining = trial.remaining;
    if (remaining <= Duration.zero) {
      _emitLockedFromLastApklis(emit);
      return;
    }

    _pendingOperation = _PendingTrialOperation.none;
    final days = trial.remainingDays.clamp(1, 3);
    emit(
      state.copyWith(
        accessKind: LicenseAccessKind.trialActive,
        isChecking: false,
        isPurchasing: false,
        isClaimingTrial: false,
        hasResolvedInitialDecision: true,
        trial: trial,
        remainingTrialDays: days,
        paywallKind: state.lastApklisPaywallKind,
        errorCode: state.lastApklisErrorCode,
      ),
    );
    _gateNotifier.update(status: LicenseGateStatus.unlocked);
    _scheduleTrialTimers(remaining: remaining, remainingDays: days);
    _commitGraceResetIfStrictUnlock();
  }

  void _emitLockedFromLastApklis(
    Emitter<LicenseState> emit, {
    LicensePaywallKind? paywallKind,
    String? errorCode,
  }) {
    _pendingOperation = _PendingTrialOperation.none;
    _cancelTrialTimers();
    final resolvedKind =
        paywallKind ??
        state.lastApklisPaywallKind ??
        LicensePaywallKind.pluginError;
    final resolvedCode =
        errorCode ??
        state.lastApklisErrorCode ??
        AppError.licensePluginError.code;
    emit(
      state.copyWith(
        accessKind: LicenseAccessKind.locked,
        isChecking: false,
        isPurchasing: false,
        isClaimingTrial: false,
        hasResolvedInitialDecision: true,
        trial: null,
        remainingTrialDays: 0,
        paywallKind: resolvedKind,
        errorCode: resolvedCode,
        lastApklisPaywallKind: resolvedKind,
        lastApklisErrorCode: resolvedCode,
      ),
    );
    _gateNotifier.update(status: LicenseGateStatus.locked);
  }

  void _emitPurchaseFailure(
    Emitter<LicenseState> emit, {
    required LicensePaywallKind paywallKind,
    required String errorCode,
  }) {
    final canKeepTrial =
        state.accessKind == LicenseAccessKind.trialActive ||
        state.accessKind == LicenseAccessKind.trialAvailable;
    if (canKeepTrial) {
      emit(
        state.copyWith(
          isPurchasing: false,
          paywallKind: paywallKind,
          errorCode: errorCode,
          lastApklisPaywallKind: paywallKind,
          lastApklisErrorCode: errorCode,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        lastApklisPaywallKind: paywallKind,
        lastApklisErrorCode: errorCode,
      ),
    );
    _emitLockedFromLastApklis(emit);
  }

  void _emitPaid(Emitter<LicenseState> emit) {
    _pendingOperation = _PendingTrialOperation.none;
    _cancelTrialTimers();
    emit(
      state.copyWith(
        accessKind: LicenseAccessKind.paid,
        isChecking: false,
        isPurchasing: false,
        isClaimingTrial: false,
        hasResolvedInitialDecision: true,
        trial: null,
        remainingTrialDays: 0,
        paywallKind: null,
        errorCode: null,
      ),
    );
    _gateNotifier.update(status: LicenseGateStatus.unlocked);
    _commitGraceResetIfStrictUnlock();
  }

  void _commitGraceResetIfStrictUnlock() {
    if (!_resetGraceOnStrictUnlock) return;
    _resetGraceOnStrictUnlock = false;
    final now = _clock();
    _graceStartedAt = now;
    _lastSeenAt = now;
  }

  void _emitBypassed(Emitter<LicenseState> emit) {
    _pendingOperation = _PendingTrialOperation.none;
    _cancelTrialTimers();
    emit(
      state.copyWith(
        accessKind: LicenseAccessKind.bypassed,
        isChecking: false,
        isPurchasing: false,
        isClaimingTrial: false,
        hasResolvedInitialDecision: true,
        trial: null,
        remainingTrialDays: 0,
        paywallKind: null,
        errorCode: null,
      ),
    );
    _gateNotifier.update(status: LicenseGateStatus.unlocked);
  }

  void _scheduleTrialTimers({
    required Duration remaining,
    required int remainingDays,
  }) {
    _cancelTrialTimers();
    _trialExpiryTimer = Timer(remaining, () {
      if (!isClosed) add(const LicenseEvent.trialExpired());
    });

    if (remainingDays <= 1) return;
    final nextBoundary = remaining - Duration(days: remainingDays - 1);
    _trialDayTimer = Timer(
      nextBoundary > Duration.zero
          ? nextBoundary
          : const Duration(milliseconds: 1),
      () {
        if (!isClosed) add(const LicenseEvent.trialDayElapsed());
      },
    );
  }

  void _cancelTrialTimers() {
    _trialDayTimer?.cancel();
    _trialDayTimer = null;
    _trialExpiryTimer?.cancel();
    _trialExpiryTimer = null;
  }

  void _finishRemoteOperation() {
    _remoteInFlight = false;
    if (!_expiryRefreshPending) return;
    _expiryRefreshPending = false;
    if (!isClosed) add(const LicenseEvent.trialExpired());
  }

  @override
  Future<void> close() {
    _cancelTrialTimers();
    return super.close();
  }

  LicensePaywallKind _kindForResult(ApklisLicenseResult result) {
    if (result.isPluginFailure) {
      return LicensePaywallKind.pluginError;
    }
    return switch (result.statusCode) {
      402 => LicensePaywallKind.unpaid,
      403 => LicensePaywallKind.needsApklisAuth,
      404 => LicensePaywallKind.unpublished,
      400 => LicensePaywallKind.purchaseTimeout,
      _ => LicensePaywallKind.pluginError,
    };
  }

  bool _isAuthoritativeUnpaid(ApklisLicenseResult result) {
    if (result.paid || result.isPluginFailure) return false;
    return switch (result.statusCode) {
      402 || 403 || 404 => true,
      _ => false,
    };
  }
}
