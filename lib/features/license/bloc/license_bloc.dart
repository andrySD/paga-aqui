import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:paga_aqui/core/errors/app_error_mapper.dart';
import 'package:paga_aqui/core/platform/android_app_launcher.dart';
import 'package:paga_aqui/core/url_launcher/app_url_launcher.dart';
import 'package:paga_aqui/data/models/license/apklis_license_result.dart';
import 'package:paga_aqui/data/repositories/license/license_repository.dart';
import 'package:paga_aqui/data/repositories/onboarding/onboarding_repository.dart';
import 'package:paga_aqui/features/license/apklis_links.dart';
import 'package:paga_aqui/features/license/license_gate_notifier.dart';

part 'license_bloc.freezed.dart';
part 'license_event.dart';
part 'license_state.dart';

/// Apklis license gate: verify on every open; unlock is in-memory only.
class LicenseBloc extends Bloc<LicenseEvent, LicenseState> {
  LicenseBloc({
    required LicenseRepository licenseRepository,
    required OnboardingRepository onboardingRepository,
    required AppUrlLauncher urlLauncher,
    required AndroidAppLauncher androidAppLauncher,
    required LicenseGateNotifier gateNotifier,
    Duration verifyTimeout = const Duration(seconds: 30),
  }) : _licenseRepository = licenseRepository,
       _onboardingRepository = onboardingRepository,
       _urlLauncher = urlLauncher,
       _androidAppLauncher = androidAppLauncher,
       _gateNotifier = gateNotifier,
       _verifyTimeout = verifyTimeout,
       super(const LicenseState()) {
    on<_LicenseEventStarted>(_onStarted);
    on<_LicenseEventOnboardingCompleted>(_onOnboardingCompleted);
    on<_LicenseEventRetryPressed>(_onRetryPressed);
    on<_LicenseEventPurchasePressed>(_onPurchasePressed);
    on<_LicenseEventOpenApklisPressed>(_onOpenApklisPressed);
    on<_LicenseEventAppResumed>(_onAppResumed);
  }

  final LicenseRepository _licenseRepository;
  final OnboardingRepository _onboardingRepository;
  final AppUrlLauncher _urlLauncher;
  final AndroidAppLauncher _androidAppLauncher;
  final LicenseGateNotifier _gateNotifier;
  final Duration _verifyTimeout;

  bool _remoteInFlight = false;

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

  Future<void> _onRetryPressed(
    _LicenseEventRetryPressed event,
    Emitter<LicenseState> emit,
  ) async {
    if (state.isBusy || state.isUnlocked) return;
    await _verifyRemote(emit);
  }

  Future<void> _onPurchasePressed(
    _LicenseEventPurchasePressed event,
    Emitter<LicenseState> emit,
  ) async {
    if (state.isBusy || state.isUnlocked || _remoteInFlight) return;
    _remoteInFlight = true;
    emit(
      state.copyWith(isPurchasing: true, paywallKind: null, errorCode: null),
    );
    try {
      final result = await _licenseRepository.purchaseWithApklis();
      if (result.paid) {
        _setUnlocked(emit, unlocked: true, hasResolvedInitialDecision: true);
        return;
      }
      emit(
        state.copyWith(
          isPurchasing: false,
          paywallKind: _kindForResult(result),
          errorCode: appErrorFromApklisLicenseResult(result).code,
        ),
      );
    } finally {
      _remoteInFlight = false;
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
      _setUnlocked(emit, unlocked: true, hasResolvedInitialDecision: true);
      return;
    }
    await _verifyRemote(emit);
  }

  Future<void> _refreshEntitlement(
    Emitter<LicenseState> emit, {
    required bool requireOnboarding,
  }) async {
    if (_licenseRepository.isGateBypassed) {
      _setUnlocked(emit, unlocked: true, hasResolvedInitialDecision: true);
      return;
    }

    if (requireOnboarding && !_onboardingRepository.isCompleted) {
      return;
    }

    await _verifyRemote(
      emit,
      markInitialDecisionResolved: !state.hasResolvedInitialDecision,
    );
  }

  Future<void> _verifyRemote(
    Emitter<LicenseState> emit, {
    bool markInitialDecisionResolved = false,
  }) async {
    if (_remoteInFlight) return;
    _remoteInFlight = true;
    if (markInitialDecisionResolved) {
      _gateNotifier.update(status: LicenseGateStatus.pending);
    }
    emit(
      state.copyWith(
        isChecking: true,
        paywallKind: null,
        errorCode: null,
        hasResolvedInitialDecision:
            state.hasResolvedInitialDecision && !markInitialDecisionResolved,
      ),
    );
    try {
      final result = await _licenseRepository.verifyWithApklis().timeout(
        _verifyTimeout,
      );
      if (result.paid) {
        _setUnlocked(
          emit,
          unlocked: true,
          hasResolvedInitialDecision:
              state.hasResolvedInitialDecision || markInitialDecisionResolved,
        );
        return;
      }

      _emitLockedAfterVerify(
        emit,
        markInitialDecisionResolved: markInitialDecisionResolved,
        paywallKind: _kindForResult(result),
        errorCode: appErrorFromApklisLicenseResult(result).code,
      );
    } on TimeoutException {
      _emitLockedAfterVerify(
        emit,
        markInitialDecisionResolved: markInitialDecisionResolved,
        paywallKind: LicensePaywallKind.pluginError,
        errorCode: appErrorFromObject(TimeoutException('verify')).code,
      );
    } catch (error) {
      _emitLockedAfterVerify(
        emit,
        markInitialDecisionResolved: markInitialDecisionResolved,
        paywallKind: LicensePaywallKind.pluginError,
        errorCode: appErrorFromObject(error).code,
      );
    } finally {
      _remoteInFlight = false;
    }
  }

  void _emitLockedAfterVerify(
    Emitter<LicenseState> emit, {
    required bool markInitialDecisionResolved,
    required LicensePaywallKind paywallKind,
    required String errorCode,
  }) {
    emit(
      state.copyWith(
        isChecking: false,
        isUnlocked: false,
        hasResolvedInitialDecision:
            state.hasResolvedInitialDecision || markInitialDecisionResolved,
        paywallKind: paywallKind,
        errorCode: errorCode,
      ),
    );
    _gateNotifier.update(status: LicenseGateStatus.locked);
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

  void _setUnlocked(
    Emitter<LicenseState> emit, {
    required bool unlocked,
    required bool hasResolvedInitialDecision,
  }) {
    emit(
      state.copyWith(
        isUnlocked: unlocked,
        isChecking: false,
        isPurchasing: false,
        hasResolvedInitialDecision: hasResolvedInitialDecision,
        paywallKind: null,
        errorCode: null,
      ),
    );
    _gateNotifier.update(
      status: unlocked ? LicenseGateStatus.unlocked : LicenseGateStatus.locked,
    );
  }
}
