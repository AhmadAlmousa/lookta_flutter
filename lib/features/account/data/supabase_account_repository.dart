import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/domain/app_failure.dart';
import '../../auth/domain/app_user.dart';
import '../domain/account_profile.dart';
import 'account_repository.dart';

/// RLS-protected account profile reader.
class SupabaseAccountRepository implements AccountRepository {
  /// Creates a repository using an initialized public Supabase client.
  const SupabaseAccountRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<AccountProfile> fetchProfile(AppUser user) async {
    try {
      final row = await _client
          .from('profiles')
          .select('id, display_name, role, is_active, avatar_url')
          .eq('id', user.id)
          .maybeSingle();
      if (row == null) {
        return AccountProfile.fromUser(user);
      }
      final displayName = row['display_name'];
      final isActive = row['is_active'];
      final avatarUrl = row['avatar_url'];
      if (displayName is! String || isActive is! bool) {
        throw const FormatException('Invalid account profile response.');
      }
      return AccountProfile(
        id: user.id,
        email: user.email,
        displayName: displayName.trim().isEmpty
            ? user.email.split('@').first
            : displayName,
        role: AccountRole.fromJson(row['role']),
        isActive: isActive,
        avatarUrl: avatarUrl is String ? avatarUrl : null,
      );
    } on PostgrestException catch (error) {
      throw AppFailure(
        code: AppFailureCode.unavailable,
        message: 'The account profile could not be refreshed.',
        retryable: true,
        cause: error,
      );
    }
  }
}
