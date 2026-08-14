import 'dart:async';
import 'dart:io';

import 'package:paga_aqui/core/errors/app_error.dart';
import 'package:paga_aqui/data/models/license/apklis_license_result.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Maps an Apklis verify/purchase result to a user-facing [AppError].
///
/// Never surfaces raw API payloads like `{"detail":"..."}`.
AppError appErrorFromApklisLicenseResult(ApklisLicenseResult result) {
  if (result.isPluginFailure) {
    final raw = result.error?.toLowerCase() ?? '';
    if (raw.contains('socket') ||
        raw.contains('network') ||
        raw.contains('timeout') ||
        raw.contains('timed out') ||
        raw.contains('failed host lookup') ||
        raw.contains('connection')) {
      return AppError.networkFailed;
    }
    return AppError.licensePluginError;
  }

  return switch (result.statusCode) {
    402 => AppError.licenseUnpaid,
    403 => AppError.licenseNeedsApklisAuth,
    404 => AppError.licenseUnpublished,
    400 => AppError.licensePurchaseTimeout,
    _ => AppError.licensePluginError,
  };
}

/// Maps provider / network failures to [AppError] wire codes for UnionState.
AppError appErrorFromObject(Object error) {
  if (error is AuthException) {
    final code = error.code;
    if (code != null && code.isNotEmpty) {
      return AppError.fromCode(code);
    }
    return AppError.unknown;
  }

  if (error is AuthRetryableFetchException ||
      error is SocketException ||
      error is TimeoutException ||
      error is HandshakeException) {
    return AppError.networkFailed;
  }

  if (error is FunctionException) {
    if (error is FunctionsFetchException || error.status == 0) {
      return AppError.networkFailed;
    }
    if (_functionDetailsPlacesHidden(error.details)) {
      return AppError.deleteAccountPlacesHidden;
    }
  }

  if (error is PostgrestException) {
    final message = error.message.toLowerCase();
    final code = error.code;
    if (code == '23505' ||
        message.contains('duplicate key') ||
        message.contains('unique constraint')) {
      return AppError.alreadyReported;
    }
    if (code == 'PGRST301' ||
        message.contains('jwt') ||
        message.contains('not authenticated')) {
      return AppError.sessionExpired;
    }
    if (message.contains('failed host lookup') ||
        message.contains('socket') ||
        message.contains('network')) {
      return AppError.networkFailed;
    }
  }

  final text = error.toString().toLowerCase();
  if (text.contains('socketexception') ||
      text.contains('failed host lookup') ||
      text.contains('network') ||
      text.contains('timed out') ||
      text.contains('timeout')) {
    return AppError.networkFailed;
  }
  if (text.contains('duplicate key') ||
      text.contains('unique constraint') ||
      text.contains('already_reported')) {
    return AppError.alreadyReported;
  }

  return AppError.unknown;
}

bool _functionDetailsPlacesHidden(Object? details) {
  if (details is Map) {
    return details['places_hidden'] == true;
  }
  return false;
}
