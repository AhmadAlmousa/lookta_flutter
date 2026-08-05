import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/transport/ai_contract.dart';

/// Calls the two AI Edge Functions without exposing transport to the UI.
///
/// Neither method writes anything. `ai-assist` and `translation` return a
/// suggestion, the suggestion lands in form state, and it reaches the database
/// only through the save the curator or administrator was going to make anyway
/// — which keeps validation, ownership and audit in one place.
abstract interface class AiRepository {
  /// Runs one `ai-assist` action and returns the model's own object.
  ///
  /// [input] is the semantic payload for [action]; the server adds the
  /// catalogue constraints, so a caller sends facts rather than a prompt.
  Future<AiAssistResponse> assist({
    required String action,
    required Map<String, Object?> input,
    String? productId,
  });

  /// Translates every string in [content] into [targetLanguage].
  ///
  /// The reply mirrors [content] key for key, so a caller reads back the same
  /// shape it sent. [sourceLanguage] defaults to letting the provider decide.
  Future<TranslationResponse> translate({
    required String action,
    required String targetLanguage,
    required Map<String, Object?> content,
    String sourceLanguage = 'auto',
  });
}

/// Supabase implementation of the AI boundary.
class SupabaseAiRepository implements AiRepository {
  /// Creates a repository using the initialized Supabase client.
  const SupabaseAiRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<AiAssistResponse> assist({
    required String action,
    required Map<String, Object?> input,
    String? productId,
  }) async {
    final data = await _invoke('ai-assist', {
      'action': action,
      'product_id': ?productId,
      'input': input,
    });
    try {
      return AiAssistResponse.fromJson(data);
    } on FormatException {
      throw const AiException('The assistant returned an unusable reply.');
    }
  }

  @override
  Future<TranslationResponse> translate({
    required String action,
    required String targetLanguage,
    required Map<String, Object?> content,
    String sourceLanguage = 'auto',
  }) async {
    final data = await _invoke('translation', {
      'action': action,
      'source_language': sourceLanguage,
      'target_language': targetLanguage,
      'content': content,
    });
    try {
      return TranslationResponse.fromJson(data);
    } on FormatException {
      throw const AiException('The translator returned an unusable reply.');
    }
  }

  Future<Object?> _invoke(String name, Map<String, Object?> body) =>
      invokeAssistedFunction(_client, name, body);

  /// The server's own explanation, which is safe to show here.
  ///
  /// Unlike the shopper-facing boundaries these surfaces are staff-only, and
  /// "no key is configured on /admin/ai" is exactly what an administrator needs
  /// to read rather than a generic unavailability.
  static String? _message(Object? details) {
    if (details is! Map<Object?, Object?>) {
      return null;
    }
    final error = details['error'];
    if (error is! Map<Object?, Object?>) {
      return null;
    }
    final message = error['message'];
    return message is String && message.trim().isNotEmpty ? message : null;
  }

  static String _fallback(int status) => switch (status) {
    401 || 403 => 'You are not allowed to run this AI action.',
    404 => 'The AI service is not deployed.',
    501 => 'This AI action has no provider configured yet.',
    _ => 'The AI service is unavailable. Try again shortly.',
  };
}

/// Calls one assisted Edge Function and raises [AiException] on refusal.
///
/// Shared with `image_edit_repository.dart` rather than copied: these surfaces
/// are staff-only, so all of them show the server's own explanation, and a
/// second copy of that rule would be a second place for it to stop being true.
Future<Object?> invokeAssistedFunction(
  SupabaseClient client,
  String name,
  Map<String, Object?> body,
) async {
  final FunctionResponse response;
  try {
    response = await client.functions.invoke(name, body: body);
  } on FunctionException catch (error) {
    throw AiException(
      SupabaseAiRepository._message(error.details) ??
          SupabaseAiRepository._fallback(error.status),
    );
  }
  final data = response.data;
  if (data is Map<Object?, Object?> && data['error'] is Map<Object?, Object?>) {
    throw AiException(
      SupabaseAiRepository._message(data) ??
          'The AI service refused the request.',
    );
  }
  return data;
}

/// A safe error surfaced by an AI-assisted flow.
class AiException implements Exception {
  /// Creates an AI exception.
  const AiException(this.message);

  /// User-safe failure description.
  final String message;

  @override
  String toString() => message;
}
