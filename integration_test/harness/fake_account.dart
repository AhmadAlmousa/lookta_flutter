import 'package:lookta/features/account/data/account_repository.dart';
import 'package:lookta/features/account/domain/account_profile.dart';
import 'package:lookta/features/auth/domain/app_user.dart';

/// The server-authoritative role and active state, under journey control.
///
/// Role changes are made here rather than on the client so a journey proves
/// what the product promises: the server decides, and the app re-resolves.
class FakeAccountRepository implements AccountRepository {
  /// Role granted to any account without an explicit entry.
  AccountRole defaultRole = AccountRole.shopper;

  /// Explicit per-account roles, keyed by email.
  final Map<String, AccountRole> roles = <String, AccountRole>{};

  /// Accounts the backend has disabled, keyed by email.
  final Set<String> disabled = <String>{};

  /// How many times a profile has been read, to prove re-resolution happened.
  int reads = 0;

  /// Names written through account settings, in the order they were saved.
  final List<String> renames = <String>[];

  /// Outcome the server reports for a closure, per the account's contents.
  AccountClosure closureOutcome = AccountClosure.deleted;

  /// Whether the account was closed.
  bool closed = false;

  /// Display name overriding the one derived from the email.
  String? displayNameOverride;

  @override
  Future<AccountProfile> fetchProfile(AppUser user) async {
    reads++;
    return AccountProfile(
      id: user.id,
      email: user.email,
      displayName: displayNameOverride ?? user.email.split('@').first,
      role: roles[user.email] ?? defaultRole,
      isActive: !disabled.contains(user.email),
    );
  }

  @override
  Future<void> updateDisplayName(String displayName) async {
    renames.add(displayName);
    displayNameOverride = displayName;
  }

  @override
  Future<AccountClosure> closeAccount() async {
    closed = true;
    return closureOutcome;
  }
}
