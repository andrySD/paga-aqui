import 'dart:async';
import 'dart:io';

import 'package:paga_aqui/core/errors/app_error.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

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
