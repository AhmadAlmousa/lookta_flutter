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

  @override
  Future<void> updateDisplayName(String displayName) async {
    final id = _client.auth.currentUser?.id;
    if (id == null) {
      throw const AppFailure(
        code: AppFailureCode.unauthorized,
        message: 'Sign in to change your name.',
      );
    }
    try {
      await _client
          .from('profiles')
          .update(<String, Object?>{'display_name': displayName.trim()})
          .eq('id', id);
    } on PostgrestException catch (error) {
      throw AppFailure(
        code: AppFailureCode.unavailable,
        message: 'The name could not be saved.',
        retryable: true,
        cause: error,
      );
    }
  }

  @override
  Future<AccountClosure> closeAccount() async {
    try {
      final response = await _client.functions.invoke('account-close');
      final data = response.data;
      if (data is! Map) {
        throw const FormatException('Invalid account closure response.');
      }
      return AccountClosure.fromJson(data['outcome']);
    } on FunctionException catch (error) {
      throw AppFailure(
        code: AppFailureCode.unavailable,
        message: 'The account could not be closed.',
        retryable: true,
        cause: error,
      );
    }
  }
}
