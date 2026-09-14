import 'package:flutter_test/flutter_test.dart';
import 'package:paga_aqui/core/errors/app_error.dart';
import 'package:paga_aqui/core/errors/app_error_mapper.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  test('maps contact RPC rate-limit PostgrestException', () {
    final error = PostgrestException(
      message: 'over_request_rate_limit',
      code: 'P0001',
    );
    expect(appErrorFromObject(error), AppError.overRequestRateLimit);
  });

  test('does not map invalid contact input to alreadyReported', () {
    final error = PostgrestException(
      message: 'invalid contact message',
      code: '22023',
    );
    expect(appErrorFromObject(error), AppError.unknown);
    expect(appErrorFromObject(error), isNot(AppError.alreadyReported));
  });
}
