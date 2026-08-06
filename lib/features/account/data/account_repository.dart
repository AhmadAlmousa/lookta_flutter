import '../../auth/domain/app_user.dart';
import '../domain/account_profile.dart';

/// Reads and edits the current account's server-authoritative public profile.
abstract interface class AccountRepository {
  /// Loads profile metadata for the authenticated [user].
  Future<AccountProfile> fetchProfile(AppUser user);

  /// Renames the caller's own profile.
  ///
  /// Only the display name: `private.protect_profile_authorization` refuses a
  /// role, active or visibility change from anyone but an administrator, so
  /// the self-update policy this rides on cannot be widened by accident here.
  Future<void> updateDisplayName(String displayName);

  /// Closes the caller's own account.
  ///
  /// What that means depends on what the account owes the catalogue, and the
  /// server decides: a shopper is deleted outright, while a curator is
  /// deactivated and administrators are asked to reassign the products they
  /// leave behind. Returns the outcome so the app can say which happened.
  Future<AccountClosure> closeAccount();
}

/// What closing an account actually did.
enum AccountClosure {
  /// The account and everything owned by it are gone.
  deleted,

  /// The account is deactivated and its products await reassignment.
  deactivated;

  /// Reads the server's own word for the outcome.
  static AccountClosure fromJson(Object? value) =>
      value == 'deleted' ? AccountClosure.deleted : AccountClosure.deactivated;
}
