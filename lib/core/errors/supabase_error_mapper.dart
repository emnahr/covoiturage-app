import 'dart:async';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import 'app_exception.dart';

abstract final class SupabaseErrorMapper {
  static AppException map(Object error) {
    if (error is AuthRetryableFetchException) {
      return NetworkAppException(error.message, cause: error);
    }

    if (error is AuthWeakPasswordException) {
      return AuthenticationAppException(
        error.message,
        code: error.code,
        statusCode: error.statusCode,
        cause: error,
      );
    }

    if (error is AuthException) {
      return AuthenticationAppException(
        error.message,
        code: error.code,
        statusCode: error.statusCode,
        cause: error,
      );
    }

    if (error is PostgrestException) {
      return DatabaseAppException(
        error.message,
        code: error.code,
        details: error.details,
        hint: error.hint,
        cause: error,
      );
    }

    if (error is SocketException || error is TimeoutException) {
      return NetworkAppException('The network request failed.', cause: error);
    }

    return UnexpectedBackendException(
      'An unexpected backend error occurred.',
      cause: error,
    );
  }
}
