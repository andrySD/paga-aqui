import 'package:paga_aqui/core/errors/app_error_mapper.dart';
import 'package:paga_aqui/core/platform/android_device_id.dart';
import 'package:paga_aqui/data/models/contact/contact_message_source.dart';
import 'package:paga_aqui/data/providers/contact/contact_message_provider.dart';
import 'package:paga_aqui/data/repositories/contact/contact_message_repository.dart';

class ContactMessageRepositoryImpl implements ContactMessageRepository {
  ContactMessageRepositoryImpl(
    this._provider, {
    required AndroidDeviceId deviceId,
  }) : _deviceId = deviceId;

  final ContactMessageProvider _provider;
  final AndroidDeviceId _deviceId;

  @override
  Future<void> submit({
    required String message,
    required String phone,
    required String email,
    required ContactMessageSource source,
  }) async {
    String? androidId;
    try {
      androidId = await _deviceId.read();
    } catch (_) {
      androidId = null;
    }

    try {
      await _provider.submit(
        message: message,
        phone: phone,
        email: email,
        source: source.wireValue,
        androidId: androidId,
      );
    } catch (error) {
      throw appErrorFromObject(error);
    }
  }
}
