abstract interface class ContactMessageProvider {
  Future<void> submit({
    required String message,
    required String phone,
    required String email,
    required String source,
    String? androidId,
  });
}
