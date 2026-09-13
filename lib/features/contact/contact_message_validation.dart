/// Optional follow-up email: empty is fine; otherwise local@domain.tld.
bool isOptionalContactEmailValid(String raw) {
  final email = raw.trim();
  if (email.isEmpty) return true;
  if (email.length > 254) return false;
  return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email);
}

/// Optional phone: empty is fine; otherwise 8–20 digits. `+` does not count.
bool isOptionalContactPhoneValid(String raw) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return true;
  final phone = trimmed.replaceAll(RegExp(r'[^0-9+]'), '');
  if (phone.isEmpty) return false;
  final digits = phone.replaceAll(RegExp(r'[^0-9]'), '');
  return digits.length >= 8 && digits.length <= 20;
}
