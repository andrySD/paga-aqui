import 'package:flutter/foundation.dart';

/// Notifies [GoRouter] when license unlock state changes.
final class LicenseGateNotifier extends ChangeNotifier {
  bool _isUnlocked = false;

  bool get isUnlocked => _isUnlocked;

  void update({required bool isUnlocked}) {
    if (_isUnlocked == isUnlocked) return;
    _isUnlocked = isUnlocked;
    notifyListeners();
  }
}
