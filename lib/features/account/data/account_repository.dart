import '../../auth/domain/app_user.dart';
import '../domain/account_profile.dart';

/// Reads the current account's server-authoritative public profile.
abstract interface class AccountRepository {
  /// Loads profile metadata for the authenticated [user].
  Future<AccountProfile> fetchProfile(AppUser user);
}
