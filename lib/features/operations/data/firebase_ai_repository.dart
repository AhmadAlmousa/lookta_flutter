import 'dart:async';
import 'dart:convert';

import 'package:firebase_ai/firebase_ai.dart';
import 'package:firebase_core/firebase_core.dart';

import '../../../core/transport/ai_contract.dart';
import 'ai_repository.dart';

/// Runs the assisted actions on Gemini through the Firebase AI Logic SDK.
///
/// This replaces the `ai-assist` Edge Function for the assist actions. That
/// function reached an OpenAI-compatible endpoint chosen by *name* from a preset
/// table, which meant an administrator configured a provider, a model, a
/// fallback pair and a pasted key on `/admin/ai` — five ways to be wrong, and
/// pasting an address into the provider field failed with a message that never
/// mentioned the field. Here there is one model name and no credential: the
/// Firebase app is the identity, and App Check proves it.
///
/// Translation deliberately stays where it was. It has its own provider with no
/// model to choose, so moving it would buy nothing.
class FirebaseAiRepository implements AiRepository {
  /// Creates a repository that resolves its model per call.
  ///
  /// [modelName] is a resolver rather than a value because the model is an
  /// administrator setting: reading it when the action runs means a change on
  /// `/admin/ai` takes effect without rebuilding anything that holds this.
  const FirebaseAiRepository({
    required this.modelName,
    required this.translator,
  });

  /// Resolves the model to call, once per action.
  final Future<String> Function() modelName;

  /// Where [translate] goes, unchanged from before this class existed.
  final AiRepository translator;

  /// Default when an administrator has never chosen one on `/admin/ai`.
  ///
  /// Verified against this project rather than assumed: the 2.5 flash models
  /// answer `models.list` but return 404 "no longer available to new users" on
  /// `generateContent`, so a plausible-looking older default would have shipped
  /// broken.
  static const defaultModelName = 'gemini-3.6-flash';

  @override
  Future<AiAssistResponse> assist({
    required String action,
    required Map<String, Object?> input,
    String? productId,
  }) async {
    // A build without Firebase configuration refuses here rather than at the
    // SDK boundary, where the failure reads as an internal error. Translation
    // still works in that build, which is why this guard is per-action.
    if (Firebase.apps.isEmpty) {
      throw const AiException(
        'Firebase is not configured for this build, so the assistant is '
        'unavailable.',
      );
    }
    final schema = _responseSchemas[action];
    if (schema == null) {
      throw AiException('The AI action "$action" is not supported.');
    }
    final model = FirebaseAI.googleAI().generativeModel(
      model: await modelName(),
      systemInstruction: Content.system(_systemInstruction),
      generationConfig: GenerationConfig(
        responseMimeType: 'application/json',
        responseSchema: schema,
      ),
    );
    // The model receives facts, not a prompt: the same `{action, input}` body
    // the Edge Function used to forward. Callers keep sending what they sent.
    final request = jsonEncode(<String, Object?>{
      'action': action,
      'input': input,
      'product_id': ?productId,
    });

    final String? text;
    try {
      final response = await model.generateContent([Content.text(request)]);
      text = response.text;
    } on FirebaseAIException catch (error) {
      throw AiException(_message(error));
    }

    final result = _objectFrom(text);
    if (result == null) {
      throw const AiException('The assistant returned an unusable reply.');
    }
    return AiAssistResponse(
      action: action,
      result: result,
      humanReviewRequired: true,
    );
  }

  /// Runs the smallest real action on [modelName] and throws if it will not.
  ///
  /// `models.list` reports what the catalogue contains, not what the project may
  /// call: the retired 2.5 flash models are listed and answer `generateContent`
  /// with 404 for a project created after they were withdrawn. So being offered
  /// in the dropdown proves nothing, and `/admin/ai` runs this before saving —
  /// which is the check that was missing when a misconfigured provider looked
  /// saved and failed only later, inside somebody's half-written draft.
  static Future<void> probe(String modelName) async {
    if (Firebase.apps.isEmpty) {
      throw const AiException('Firebase is not configured for this build.');
    }
    final model = FirebaseAI.googleAI().generativeModel(
      model: modelName,
      generationConfig: GenerationConfig(maxOutputTokens: 8),
    );
    try {
      // Bounded, because the operator is watching a spinner. A model that has
      // not answered in twenty seconds has failed this check whatever it does
      // next, and an unbounded wait reports that as "still working".
      await model
          .generateContent([Content.text('Reply with: ok')])
          .timeout(const Duration(seconds: 20));
    } on TimeoutException {
      throw const AiException('The model did not answer within 20 seconds.');
    } on FirebaseAIException catch (error) {
      throw AiException(_message(error));
    }
  }

  @override
  Future<TranslationResponse> translate({
    required String action,
    required String targetLanguage,
    required Map<String, Object?> content,
    String sourceLanguage = 'auto',
  }) {
    return translator.translate(
      action: action,
      targetLanguage: targetLanguage,
      content: content,
      sourceLanguage: sourceLanguage,
    );
  }

  /// Turns an SDK failure into something the person on the form can act on.
  ///
  /// These surfaces are staff-only, so the cause is worth showing: "this model
  /// is not available" and "App Check rejected this device" need different
  /// responses, and a single generic notice would hide which one happened.
  static String _message(FirebaseAIException error) => switch (error) {
    InvalidApiKey() =>
      'Firebase rejected this app. Check that App Check is '
          'registered for this build.',
    UnsupportedUserLocation() => 'Gemini is not available in this region.',
    ServiceApiNotEnabled() => error.message,
    QuotaExceeded() => 'The Gemini quota is exhausted. Try again later.',
    _ => 'The assistant failed: ${error.message}',
  };

  /// Reads the model's object, tolerating a code fence around it.
  ///
  /// `responseSchema` makes bare JSON overwhelmingly likely, but a fence costs
  /// one line to survive and a fenced reply would otherwise read as a total
  /// failure rather than the good suggestion it is.
  static Map<String, Object?>? _objectFrom(String? text) {
    if (text == null || text.trim().isEmpty) {
      return null;
    }
    final unfenced = text
        .trim()
        .replaceFirst(RegExp(r'^```[a-z]*\s*', caseSensitive: false), '')
        .replaceFirst(RegExp(r'\s*```$'), '');
    try {
      final decoded = jsonDecode(unfenced);
      return decoded is Map<String, Object?> ? decoded : null;
    } on FormatException {
      return null;
    }
  }
}

/// The constraints the Edge Function used to send, stated once.
///
/// Kept word for word from `supabase/functions/_shared/ai_text.ts` so the two
/// paths cannot drift apart while both exist.
const _systemInstruction =
    "You are Lookta's editorial assistant for a curated AliExpress catalogue. "
    "Arabic is the catalogue's primary language. "
    'Never invent a product fact that is not present in the input. '
    'Preserve the source facts, and remember a person reviews everything you '
    'write before it reaches a shopper.';

/// The reply shape each action must answer with.
///
/// Mirrors `outputShapes` in `ai_text.ts` and the per-action description in
/// `contracts/schemas/ai_assist_response.schema.json`. Enforced by the model
/// here rather than merely asked for in prose, which is what the old OpenAI
/// compatibility path had to settle for.
final _responseSchemas = <String, Schema>{
  'draft_product': Schema.object(
    properties: {
      'title_ar': Schema.string(),
      'description_ar': Schema.string(),
      'highlights': Schema.array(items: Schema.string()),
      'pros': Schema.array(items: Schema.string()),
      'cons': Schema.array(items: Schema.string()),
      'use_cases': Schema.array(items: Schema.string()),
      'tags': Schema.array(items: Schema.string()),
    },
  ),
  'improve_field': Schema.object(properties: {'value': Schema.string()}),
  'generate_pros_cons': Schema.object(
    properties: {
      'pros': Schema.array(items: Schema.string()),
      'cons': Schema.array(items: Schema.string()),
    },
  ),
  'generate_use_cases': Schema.object(
    properties: {'use_cases': Schema.array(items: Schema.string())},
  ),
  'suggest_template': Schema.object(
    properties: {
      'fields': Schema.array(
        items: Schema.object(
          properties: {
            'key': Schema.string(),
            'label_en': Schema.string(),
            'label_ar': Schema.string(),
            'field_type': Schema.enumString(
              enumValues: [
                'text',
                'number',
                'boolean',
                'single_select',
                'multi_select',
              ],
            ),
            'is_required': Schema.boolean(),
            'options': Schema.array(items: Schema.string()),
          },
        ),
      ),
    },
  ),
  'assist_review': Schema.object(
    properties: {
      'summary': Schema.string(),
      'block': Schema.boolean(),
      'findings': Schema.array(
        items: Schema.object(
          properties: {
            'severity': Schema.enumString(
              enumValues: ['info', 'warning', 'error'],
            ),
            'message': Schema.string(),
          },
        ),
      ),
    },
  ),
  // Strengths and risks are separate from the summary because a leaderboard
  // row is read to decide what to merchandise, and "why it ranks" and "what
  // would make this a mistake" are two answers a paragraph tends to blur.
  'explain_opportunity': Schema.object(
    properties: {
      'summary': Schema.string(),
      'strengths': Schema.array(items: Schema.string()),
      'risks': Schema.array(items: Schema.string()),
    },
  ),
};
