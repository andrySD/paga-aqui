import 'package:android_id/android_id.dart';

abstract interface class AndroidDeviceId {
  Future<String> read();
}

final class AndroidDeviceIdException implements Exception {
  const AndroidDeviceIdException({this.cause});

  final Object? cause;

  @override
  String toString() => 'AndroidDeviceIdException($cause)';
}

final class PackageAndroidDeviceId implements AndroidDeviceId {
  const PackageAndroidDeviceId({AndroidId androidId = const AndroidId()})
    : _androidId = androidId;

  final AndroidId _androidId;

  @override
  Future<String> read() async {
    try {
      final value = (await _androidId.getId())?.trim();
      if (value == null || value.isEmpty || value.length > 256) {
        throw const AndroidDeviceIdException();
      }
      return value;
    } on AndroidDeviceIdException {
      rethrow;
    } catch (error) {
      throw AndroidDeviceIdException(cause: error);
    }
  }
}
