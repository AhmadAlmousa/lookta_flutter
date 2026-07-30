import 'contract_validation.dart';

/// Typed envelope of an `ai-assist` reply.
///
/// The envelope is closed and validated like every other contract here, but
/// [result] deliberately is not: it is authored by a language model, and a
/// suggestion arriving with one key missing is a weaker suggestion rather than
/// an invalid response. Read it with [aiText] and [aiTextList], which answer
/// null or empty instead of throwing.
final class AiAssistResponse {
  /// Creates a parsed assist reply.
  const AiAssistResponse({
    required this.action,
    required this.result,
    required this.humanReviewRequired,
  });

  /// Parses the closed `ai-assist` envelope.
  factory AiAssistResponse.fromJson(Object? value) {
    const fields = <String>{'action', 'result', 'human_review_required'};
    final json = ContractValidation.object(value, 'ai-assist response');
    ContractValidation.requireFields(json, fields, 'ai-assist response');
    ContractValidation.rejectUnknownFields(json, fields, 'ai-assist response');
    return AiAssistResponse(
      action: ContractValidation.requiredNonEmptyString(json, 'action'),
      result: ContractValidation.object(json['result'], 'ai-assist result'),
      humanReviewRequired: ContractValidation.requiredBoolean(
        json,
        'human_review_required',
      ),
    );
  }

  /// The action the server actually ran.
  final String action;

  /// The model's own object. Never written to the database as it stands.
  final Map<String, Object?> result;

  /// Always true: nothing here is applied without a person confirming it.
  final bool humanReviewRequired;
}

/// One Gemini model an administrator may select on `/admin/ai`.
///
/// Listed by `gemini-models`, which reads the provider's own catalogue. Being
/// listed is not a promise it will serve: retired models still appear and fail
/// on the first real call, which is why the surface offers a test beside them.
final class GeminiModelOption {
  /// Creates a selectable model.
  const GeminiModelOption({
    required this.name,
    required this.displayName,
    required this.inputTokenLimit,
    required this.outputTokenLimit,
  });

  /// Parses one entry of the closed `gemini-models` reply.
  factory GeminiModelOption.fromJson(Object? value) {
    const fields = <String>{
      'name',
      'displayName',
      'inputTokenLimit',
      'outputTokenLimit',
    };
    final json = ContractValidation.object(value, 'gemini model');
    ContractValidation.requireFields(json, fields, 'gemini model');
    ContractValidation.rejectUnknownFields(json, fields, 'gemini model');
    return GeminiModelOption(
      name: ContractValidation.requiredNonEmptyString(json, 'name'),
      displayName: ContractValidation.requiredNonEmptyString(
        json,
        'displayName',
      ),
      inputTokenLimit:
          ContractValidation.nullableNonNegativeInteger(
            json,
            'inputTokenLimit',
          ) ??
          0,
      outputTokenLimit:
          ContractValidation.nullableNonNegativeInteger(
            json,
            'outputTokenLimit',
          ) ??
          0,
    );
  }

  /// Model identifier passed to the SDK, such as `gemini-3.6-flash`.
  final String name;

  /// The provider's own label for it.
  final String displayName;

  /// Largest prompt the model accepts, in tokens.
  final int inputTokenLimit;

  /// Largest reply the model produces, in tokens.
  final int outputTokenLimit;
}

/// Typed envelope of a `translation` reply.
final class TranslationResponse {
  /// Creates a parsed translation reply.
  const TranslationResponse({
    required this.action,
    required this.targetLanguage,
    required this.content,
  });

  /// Parses the closed `translation` envelope.
  ///
  /// [content] mirrors the request's own `content` key for key, so a caller
  /// reads back what it sent rather than a flattened list it has to reassemble.
  factory TranslationResponse.fromJson(Object? value) {
    const fields = <String>{'action', 'target_language', 'result'};
    final json = ContractValidation.object(value, 'translation response');
    ContractValidation.requireFields(json, fields, 'translation response');
    ContractValidation.rejectUnknownFields(
      json,
      fields,
      'translation response',
    );
    final result = ContractValidation.object(
      json['result'],
      'translation result',
    );
    ContractValidation.requireFields(result, const {
      'content',
    }, 'translation result');
    return TranslationResponse(
      action: ContractValidation.requiredNonEmptyString(json, 'action'),
      targetLanguage: ContractValidation.requiredNonEmptyString(
        json,
        'target_language',
      ),
      content: ContractValidation.object(
        result['content'],
        'translation content',
      ),
    );
  }

  /// The action the server actually ran.
  final String action;

  /// The language [content] came back in.
  final String targetLanguage;

  /// The request's `content`, translated, in the same shape.
  final Map<String, Object?> content;
}

/// Reads one trimmed string out of a model-authored object, or null.
///
/// A model that answered with a number, a null, or nothing at all is treated
/// as having no suggestion for that field.
String? aiText(Map<String, Object?> result, String key) {
  final value = result[key];
  if (value is! String) {
    return null;
  }
  final trimmed = value.trim();
  return trimmed.isEmpty ? null : trimmed;
}

/// Reads a list of trimmed, non-empty strings out of a model-authored object.
///
/// Non-string elements are dropped rather than failing the whole suggestion,
/// and [limit] bounds what an unbounded reply can push into a form.
List<String> aiTextList(
  Map<String, Object?> result,
  String key, {
  int limit = 20,
}) {
  final value = result[key];
  if (value is! List<Object?>) {
    return const [];
  }
  return [
    for (final item in value)
      if (item is String && item.trim().isNotEmpty) item.trim(),
  ].take(limit).toList(growable: false);
}

/// Reads a list of nested objects out of a model-authored object.
///
/// Used where a suggestion is structured — template fields, review findings —
/// and the same tolerance applies: anything that is not an object is dropped.
List<Map<String, Object?>> aiObjectList(
  Map<String, Object?> result,
  String key, {
  int limit = 40,
}) {
  final value = result[key];
  if (value is! List<Object?>) {
    return const [];
  }
  return [
    for (final item in value)
      if (item is Map<Object?, Object?>)
        <String, Object?>{
          for (final entry in item.entries)
            if (entry.key is String) entry.key as String: entry.value,
        },
  ].take(limit).toList(growable: false);
}
