import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:paga_aqui/core/errors/app_error_mapper.dart';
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
    required LicenseGateNotifier gateNotifier,
  }) : _licenseRepository = licenseRepository,
       _onboardingRepository = onboardingRepository,
       _urlLauncher = urlLauncher,
       _gateNotifier = gateNotifier,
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
  final LicenseGateNotifier _gateNotifier;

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
        _setUnlocked(emit, unlocked: true);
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
    if (await _urlLauncher.canLaunch(ApklisLinks.appUri)) {
      await _urlLauncher.launch(ApklisLinks.appUri);
      return;
    }
    await _urlLauncher.launch(ApklisLinks.storePageUri);
  }

  Future<void> _onAppResumed(
    _LicenseEventAppResumed event,
    Emitter<LicenseState> emit,
  ) async {
    if (!_onboardingRepository.isCompleted) return;
    if (state.isBusy || _remoteInFlight) return;
    await _verifyRemote(emit);
  }

  Future<void> _refreshEntitlement(
    Emitter<LicenseState> emit, {
    required bool requireOnboarding,
  }) async {
    if (_licenseRepository.isGateBypassed) {
      _setUnlocked(emit, unlocked: true);
      return;
    }

    if (requireOnboarding && !_onboardingRepository.isCompleted) {
      return;
    }

    await _verifyRemote(emit);
  }

  Future<void> _verifyRemote(Emitter<LicenseState> emit) async {
    if (_remoteInFlight) return;
    _remoteInFlight = true;
    emit(state.copyWith(isChecking: true, paywallKind: null, errorCode: null));
    try {
      final result = await _licenseRepository.verifyWithApklis();
      if (result.paid) {
        _setUnlocked(emit, unlocked: true);
        return;
      }

      emit(
        state.copyWith(
          isChecking: false,
          isUnlocked: false,
          paywallKind: _kindForResult(result),
          errorCode: appErrorFromApklisLicenseResult(result).code,
        ),
      );
      _gateNotifier.update(isUnlocked: false);
    } finally {
      _remoteInFlight = false;
    }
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

  void _setUnlocked(Emitter<LicenseState> emit, {required bool unlocked}) {
    emit(
      state.copyWith(
        isUnlocked: unlocked,
        isChecking: false,
        isPurchasing: false,
        paywallKind: null,
        errorCode: null,
      ),
    );
    _gateNotifier.update(isUnlocked: unlocked);
  }
}
