import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:paga_aqui/core/errors/app_error.dart';
import 'package:paga_aqui/core/errors/app_error_mapper.dart';
import 'package:paga_aqui/data/repositories/app_config/app_config_repository.dart';

enum MaintenanceGateStatus { pending, enabled, disabled, unreachable }

final class MaintenanceGateNotifier extends ChangeNotifier {
  MaintenanceGateNotifier(
    this._repository, {
    Duration fetchTimeout = const Duration(seconds: 10),
  }) : _fetchTimeout = fetchTimeout;

  final AppConfigRepository _repository;
  final Duration _fetchTimeout;

  MaintenanceGateStatus _status = MaintenanceGateStatus.pending;
  bool _refreshInFlight = false;

  MaintenanceGateStatus get status => _status;

  bool get isPending => _status == MaintenanceGateStatus.pending;
  bool get isEnabled => _status == MaintenanceGateStatus.enabled;
  bool get isDisabled => _status == MaintenanceGateStatus.disabled;
  bool get isUnreachable => _status == MaintenanceGateStatus.unreachable;

  Future<void> refresh({
    bool enterPending = true,
    bool keepLastOnFailure = false,
  }) async {
    if (_refreshInFlight) return;
    _refreshInFlight = true;
    if (enterPending) {
      _update(MaintenanceGateStatus.pending);
    }
    try {
      final maintenanceMode = await _repository.fetchMaintenanceMode().timeout(
        _fetchTimeout,
      );
      _update(
        maintenanceMode
            ? MaintenanceGateStatus.enabled
            : MaintenanceGateStatus.disabled,
      );
    } on TimeoutException {
      if (!_shouldKeepLastOnFailure(keepLastOnFailure)) {
        _update(MaintenanceGateStatus.unreachable);
      }
    } catch (error) {
      if (!_shouldKeepLastOnFailure(keepLastOnFailure)) {
        _update(_statusFromFetchError(error));
      }
    } finally {
      _refreshInFlight = false;
    }
  }

  bool _shouldKeepLastOnFailure(bool keepLastOnFailure) =>
      keepLastOnFailure && _status == MaintenanceGateStatus.disabled;

  MaintenanceGateStatus _statusFromFetchError(Object error) {
    if (appErrorFromObject(error) == AppError.networkFailed) {
      return MaintenanceGateStatus.unreachable;
    }
    return MaintenanceGateStatus.enabled;
  }

  void _update(MaintenanceGateStatus next) {
    if (_status == next) return;
    _status = next;
    notifyListeners();
  }
}
