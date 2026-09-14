import 'dart:async';
import 'dart:convert';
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
    if (_authExceptionLooksBanned(error)) {
      return AppError.userBanned;
    }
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
    final moderation = _appErrorFromModerationFunctionDetails(error.details);
    if (moderation != null) {
      return moderation;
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
    if (message.contains('over_request_rate_limit')) {
      return AppError.overRequestRateLimit;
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
  if (text.contains('over_request_rate_limit')) {
    return AppError.overRequestRateLimit;
  }
  if (text.contains('duplicate key') ||
      text.contains('unique constraint') ||
      text.contains('already_reported')) {
    return AppError.alreadyReported;
  }

  return AppError.unknown;
}

bool _functionDetailsPlacesHidden(Object? details) {
  final map = _asStringKeyMap(details);
  return map?['places_hidden'] == true;
}

bool _authExceptionLooksBanned(AuthException error) {
  final code = (error.code ?? '').toLowerCase();
  final message = error.message.toLowerCase();
  if (code == AppError.userBanned.code || code.contains('ban')) {
    return true;
  }
  return message.contains('ban');
}

/// Maps moderate-place Edge Function JSON (`code` + `reasons` + `fields`) to [AppError].
AppError? _appErrorFromModerationFunctionDetails(Object? details) {
  final map = _asStringKeyMap(details);
  if (map == null) return null;
  final code = map['code']?.toString();
  if (code == 'user_banned') {
    return AppError.userBanned;
  }
  if (code != 'content_blocked' && code != 'validation_error') {
    return null;
  }

  final fields = _parseBlockedFields(map['fields']);
  if (fields.contains('title') && fields.contains('description')) {
    return AppError.contentBlockedBoth;
  }
  if (fields.contains('description') && !fields.contains('title')) {
    return AppError.contentBlockedDescription;
  }
  if (fields.contains('title')) {
    return AppError.contentBlockedTitle;
  }

  // Missing fields: show on both so we never blame title alone for a
  // description-only reject (legacy payloads without fields[]).
  return AppError.contentBlockedBoth;
}

List<String> _parseBlockedFields(Object? raw) {
  if (raw is! List) return const [];
  final out = <String>[];
  for (final item in raw) {
    final value = item.toString();
    if ((value == 'title' || value == 'description') && !out.contains(value)) {
      out.add(value);
    }
  }
  return out;
}

Map<String, dynamic>? _asStringKeyMap(Object? details) {
  if (details is Map) {
    return Map<String, dynamic>.from(details);
  }
  if (details is String) {
    final trimmed = details.trim();
    if (trimmed.isEmpty) return null;
    try {
      final decoded = jsonDecode(trimmed);
      if (decoded is Map) {
        return Map<String, dynamic>.from(decoded);
      }
    } catch (_) {
      return null;
    }
  }
  return null;
}
