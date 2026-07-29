import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../app/app_config.dart';
import '../data/ai_repository.dart';

export '../data/ai_repository.dart' show AiException, AiRepository;

/// Provides the configured AI repository.
///
/// On the credential-free demo build there is nothing to call, so this refuses
/// with the same exception every AI surface already renders rather than
/// pretending a suggestion is on its way.
final aiRepositoryProvider = Provider<AiRepository>((ref) {
  if (!ref.watch(appConfigProvider).hasSupabase) {
    throw const AiException('AI services are unavailable on this build.');
  }
  return SupabaseAiRepository(Supabase.instance.client);
});
