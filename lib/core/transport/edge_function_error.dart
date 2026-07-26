import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/app_failure.dart';

/// Maps an Edge Function failure onto a typed [AppFailure].
///
/// Every Lookta Edge Function replies with `{"error": {"code", "message"}}` and
/// a matching HTTP status. Both the affiliate and market boundaries route
/// through here so one mapping stays correct for all of them.
///
/// The server's message is deliberately not shown to shoppers: [fallbackMessage]
/// is the localizable, user-safe text, while the server code only decides the
/// failure category and whether retrying is worthwhile.
AppFailure edgeFunctionFailure(
  FunctionException error,
  String fallbackMessage,
) {
  final code = _serverCode(error.details);
  return switch (code) {
    'provider_not_configured' => AppFailure(
      code: AppFailureCode.unavailable,
      message: fallbackMessage,
      cause: error,
    ),
    'product_not_found' => AppFailure(
      code: AppFailureCode.notFound,
      message: fallbackMessage,
      cause: error,
    ),
    'invalid_input' ||
    'invalid_body' ||
    'invalid_json' ||
    'invalid_campaign' ||
    'anonymous_session_required' ||
    'payload_too_large' ||
    'unsafe_url' ||
    'invalid_url' => AppFailure(
      code: AppFailureCode.validation,
      message: fallbackMessage,
      cause: error,
    ),
    _ => AppFailure(
      code: switch (error.status) {
        401 => AppFailureCode.unauthorized,
        403 => AppFailureCode.forbidden,
        404 => AppFailureCode.notFound,
        _ => AppFailureCode.unavailable,
      },
      message: fallbackMessage,
      retryable: error.status >= 500,
      cause: error,
    ),
  };
}

String? _serverCode(Object? details) {
  if (details is! Map<Object?, Object?>) {
    return null;
  }
  final error = details['error'];
  if (error is! Map<Object?, Object?>) {
    return null;
  }
  final code = error['code'];
  return code is String ? code : null;
}
