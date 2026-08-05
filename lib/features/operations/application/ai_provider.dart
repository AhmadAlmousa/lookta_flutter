import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../app/app_config.dart';
import '../../../core/transport/ai_contract.dart';
import '../data/ai_model_repository.dart';
import '../data/ai_repository.dart';
import '../data/firebase_ai_repository.dart';
import '../data/image_edit_repository.dart';

export '../data/ai_repository.dart' show AiException, AiRepository;
export '../data/firebase_ai_repository.dart' show FirebaseAiRepository;
export '../data/image_edit_repository.dart'
    show ImageEditRepository, SupabaseImageEditRepository;

/// Provides the store for the one model choice the assisted surfaces share.
///
/// Absent rather than throwing when there is no backend, matching the other
/// optional repositories: a build with no Supabase still renders these surfaces,
/// and `Supabase.instance` raises rather than answering null.
final aiModelRepositoryProvider = Provider<AiModelRepository?>((ref) {
  if (!ref.watch(appConfigProvider).hasSupabase) {
    return null;
  }
  try {
    return AiModelRepository(Supabase.instance.client);
  } on StateError {
    // Configured but not initialized, which is a widget test rather than a real
    // deployment. Absent beats throwing: the surface still renders.
    return null;
  }
});

/// The Gemini model every assisted surface calls.
///
/// Kept as a provider rather than read inside the repository so a save on
/// `/admin/ai` can invalidate it and the next action picks up the new model.
final aiTextModelProvider = FutureProvider<String>((ref) async {
  final repository = ref.watch(aiModelRepositoryProvider);
  return repository == null
      ? FirebaseAiRepository.defaultModelName
      : repository.read();
});

/// The Gemini models an administrator may choose between.
///
/// Administrator-only and read on demand, so it is not fetched for the curators
/// who only ever consume the chosen model.
final aiModelCatalogueProvider = FutureProvider<List<GeminiModelOption>>((
  ref,
) async {
  final repository = ref.watch(aiModelRepositoryProvider);
  return repository == null ? const [] : repository.catalogue();
});

/// Provides the image-edit boundary, or null when there is no backend.
///
/// Null rather than throwing, unlike [aiRepositoryProvider]: the gallery is
/// rendered on the credential-free demo build and the editing action simply
/// is not offered there, whereas the assist panel exists to be pressed and so
/// has something to refuse with.
final imageEditRepositoryProvider = Provider<ImageEditRepository?>((ref) {
  if (!ref.watch(appConfigProvider).hasSupabase) {
    return null;
  }
  try {
    return SupabaseImageEditRepository(Supabase.instance.client);
  } on StateError {
    return null;
  }
});

/// Provides the configured AI repository.
///
/// On the credential-free demo build there is nothing to call, so this refuses
/// with the same exception every AI surface already renders rather than
/// pretending a suggestion is on its way.
final aiRepositoryProvider = Provider<AiRepository>((ref) {
  if (!ref.watch(appConfigProvider).hasSupabase) {
    throw const AiException('AI services are unavailable on this build.');
  }
  // Assist runs on Gemini through the Firebase SDK; translation keeps its own
  // provider, which has no model to choose and nothing to gain from the move.
  return FirebaseAiRepository(
    modelName: () => ref.read(aiTextModelProvider.future),
    translator: SupabaseAiRepository(Supabase.instance.client),
  );
});
