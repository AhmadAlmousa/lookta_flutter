import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/transport/ai_contract.dart';
import 'ai_repository.dart';
import 'firebase_ai_repository.dart';

/// The `app_config` key holding the Gemini model every assisted surface uses.
const aiTextModelConfigKey = 'ai.text_model';

/// Reads and writes the one model choice the assisted surfaces share.
///
/// `app_config` is the right home for it rather than `provider_configs`: this is
/// not a credential, and a curator's editor needs to *read* it. That table's
/// grants are administrator-only by design, while `app_config` already carries
/// `is_public`, which its own policy honours — so the administrator writes and
/// every curator reads, with no migration and no second copy of the value.
class AiModelRepository {
  /// Creates a repository over the initialized Supabase client.
  const AiModelRepository(this._client);

  final SupabaseClient _client;

  /// The selected model, or the built-in default when none is stored.
  ///
  /// A missing row is the state every deployment starts in, so it is a default
  /// rather than an error. A read that fails is treated the same way: refusing
  /// to assist because a settings lookup blipped would be a worse outcome than
  /// assisting on the default model.
  Future<String> read() async {
    try {
      final row = await _client
          .from('app_config')
          .select('value')
          .eq('config_key', aiTextModelConfigKey)
          .maybeSingle();
      final value = row?['value'];
      return value is String && value.trim().isNotEmpty
          ? value.trim()
          : FirebaseAiRepository.defaultModelName;
    } on Object {
      return FirebaseAiRepository.defaultModelName;
    }
  }

  /// Stores [modelName] as the model every assisted surface will call.
  Future<void> write(String modelName) {
    return _client.from('app_config').upsert(<String, Object?>{
      'config_key': aiTextModelConfigKey,
      'value': modelName,
      // Curators read this to run their own editor actions, so it is public by
      // necessity. It names a model; it is not a secret.
      'is_public': true,
      'updated_by': _client.auth.currentUser?.id,
    });
  }

  /// Lists the models an administrator may choose between.
  ///
  /// Administrator-only, and it goes through an Edge Function because the
  /// catalogue call needs a Gemini key that must not ship in the app.
  Future<List<GeminiModelOption>> catalogue() async {
    final FunctionResponse response;
    try {
      response = await _client.functions.invoke('gemini-models');
    } on FunctionException catch (error) {
      throw AiException(_reason(error.details));
    }
    final data = response.data;
    if (data is! Map<Object?, Object?> || data['models'] is! List<Object?>) {
      throw const AiException('The model catalogue reply was unusable.');
    }
    try {
      return [
        for (final entry in data['models']! as List<Object?>)
          GeminiModelOption.fromJson(entry),
      ];
    } on FormatException {
      throw const AiException('The model catalogue reply was unusable.');
    }
  }

  /// The server's own explanation, which is safe to show an administrator.
  static String _reason(Object? details) {
    if (details is Map<Object?, Object?>) {
      final error = details['error'];
      if (error is Map<Object?, Object?>) {
        final message = error['message'];
        if (message is String && message.trim().isNotEmpty) {
          return message.trim();
        }
      }
    }
    return 'The model catalogue could not be read.';
  }
}
