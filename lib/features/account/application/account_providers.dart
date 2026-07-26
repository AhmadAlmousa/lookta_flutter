import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../app/app_config.dart';
import '../../auth/application/auth_controller.dart';
import '../data/account_repository.dart';
import '../data/supabase_account_repository.dart';
import '../domain/account_profile.dart';

/// Provides the configured current-account repository when available.
final accountRepositoryProvider = Provider<AccountRepository?>((ref) {
  try {
    if (!ref.watch(appConfigProvider).hasSupabase) {
      return null;
    }
    return SupabaseAccountRepository(Supabase.instance.client);
  } on StateError {
    return null;
  }
});

/// Loads server-authoritative account presentation metadata.
final accountProfileProvider = FutureProvider<AccountProfile?>((ref) async {
  final user = ref.watch(authControllerProvider).asData?.value;
  if (user == null) {
    return null;
  }
  final repository = ref.watch(accountRepositoryProvider);
  return repository == null
      ? AccountProfile.fromUser(user)
      : repository.fetchProfile(user);
});
