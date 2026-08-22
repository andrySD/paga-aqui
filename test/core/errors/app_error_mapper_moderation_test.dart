import 'package:flutter_test/flutter_test.dart';
import 'package:paga_aqui/core/errors/app_error.dart';
import 'package:paga_aqui/core/errors/app_error_mapper.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  group('appErrorFromObject moderation FunctionException', () {
    test('maps title field to contentBlockedTitle', () {
      final error = FunctionException(
        status: 422,
        details: {
          'code': 'content_blocked',
          'reasons': ['offensive'],
          'fields': ['title'],
        },
      );
      expect(appErrorFromObject(error), AppError.contentBlockedTitle);
    });

    test('maps description field to contentBlockedDescription', () {
      final error = FunctionException(
        status: 422,
        details: {
          'code': 'content_blocked',
          'reasons': ['political'],
          'fields': ['description'],
        },
      );
      expect(appErrorFromObject(error), AppError.contentBlockedDescription);
    });

    test('maps both fields to contentBlockedBoth', () {
      final error = FunctionException(
        status: 422,
        details: {
          'code': 'content_blocked',
          'reasons': ['offensive'],
          'fields': ['title', 'description'],
        },
      );
      expect(appErrorFromObject(error), AppError.contentBlockedBoth);
    });

    test('maps missing fields to contentBlockedTitle', () {
      final error = FunctionException(
        status: 422,
        details: {
          'code': 'content_blocked',
          'reasons': ['other'],
        },
      );
      expect(appErrorFromObject(error), AppError.contentBlockedTitle);
    });

    test('maps validation_error with title field', () {
      final error = FunctionException(
        status: 400,
        details: {
          'code': 'validation_error',
          'reasons': ['other'],
          'fields': ['title'],
        },
      );
      expect(appErrorFromObject(error), AppError.contentBlockedTitle);
    });

    test('maps fields from JSON string details', () {
      final error = FunctionException(
        status: 422,
        details:
            '{"code":"content_blocked","reasons":["offensive"],"fields":["description"]}',
      );
      expect(appErrorFromObject(error), AppError.contentBlockedDescription);
    });

    test('maps FunctionsHttpException with description field', () {
      final error = FunctionsHttpException(
        status: 422,
        details: {
          'code': 'content_blocked',
          'reasons': ['offensive'],
          'fields': ['description'],
        },
      );
      expect(appErrorFromObject(error), AppError.contentBlockedDescription);
    });

    test('does not treat unrelated function error as moderation', () {
      final error = FunctionException(
        status: 500,
        details: {'code': 'write_failed'},
      );
      expect(appErrorFromObject(error), AppError.unknown);
    });

    test('maps user_banned FunctionException', () {
      final error = FunctionException(
        status: 403,
        details: {'code': 'user_banned'},
      );
      expect(appErrorFromObject(error), AppError.userBanned);
    });

    test('maps user_banned from JSON string details', () {
      final error = FunctionException(
        status: 403,
        details: '{"code":"user_banned"}',
      );
      expect(appErrorFromObject(error), AppError.userBanned);
    });
  });

  group('appErrorFromObject AuthException banned', () {
    test('maps message User is banned', () {
      final error = AuthException('User is banned');
      expect(appErrorFromObject(error), AppError.userBanned);
    });

    test('maps code user_banned', () {
      final error = AuthException('blocked', code: 'user_banned');
      expect(appErrorFromObject(error), AppError.userBanned);
    });

    test('maps code containing ban', () {
      final error = AuthException('no', code: 'user_banned_until');
      expect(appErrorFromObject(error), AppError.userBanned);
    });

    test('does not treat unrelated AuthException as banned', () {
      final error = AuthException(
        'popup closed',
        code: AppError.authPopupClose.code,
      );
      expect(appErrorFromObject(error), AppError.authPopupClose);
    });
  });
}
