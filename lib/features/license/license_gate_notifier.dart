import 'package:flutter/foundation.dart';

/// Notifies [GoRouter] when license unlock state changes.
enum LicenseGateStatus {
  pending,
  trialAvailable,
  locked,
  unlocked,
  unreachable,
  accessVerificationFailed,
}

final class LicenseGateNotifier extends ChangeNotifier {
  LicenseGateStatus _status = LicenseGateStatus.pending;

  LicenseGateStatus get status => _status;

  bool get isUnlocked => _status == LicenseGateStatus.unlocked;

  bool get isResolved => _status != LicenseGateStatus.pending;

  void update({required LicenseGateStatus status}) {
    if (_status == status) return;
    _status = status;
    notifyListeners();
  }
}
