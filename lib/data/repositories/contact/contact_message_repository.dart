import 'package:paga_aqui/data/models/contact/contact_message_source.dart';

abstract interface class ContactMessageRepository {
  Future<void> submit({
    required String message,
    required String phone,
    required String email,
    required ContactMessageSource source,
  });
}
