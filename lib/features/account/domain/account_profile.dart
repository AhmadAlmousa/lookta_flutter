import '../../auth/domain/app_user.dart';

/// Server-authoritative application roles.
enum AccountRole {
  /// Public shopper account.
  shopper,

  /// Editorial curator account.
  curator,

  /// Administrator account.
  administrator;

  /// Parses a backend role while safely treating unknown values as shopper.
  factory AccountRole.fromJson(Object? value) => switch (value) {
    'curator' => AccountRole.curator,
    'administrator' => AccountRole.administrator,
    _ => AccountRole.shopper,
  };
}

/// Public-safe account profile shown in the shopper Profile destination.
class AccountProfile {
  /// Creates an account profile.
  const AccountProfile({
    required this.id,
    required this.email,
    required this.displayName,
    required this.role,
    required this.isActive,
    this.avatarUrl,
  });

  /// Creates a conservative shopper profile from an authenticated identity.
  factory AccountProfile.fromUser(AppUser user) => AccountProfile(
    id: user.id,
    email: user.email,
    displayName: user.email.split('@').first,
    role: AccountRole.shopper,
    isActive: true,
  );

  /// Stable account identifier.
  final String id;

  /// Authenticated email address.
  final String email;

  /// Server-controlled profile display name.
  final String displayName;

  /// Server-authoritative role.
  final AccountRole role;

  /// Whether the backend still permits account access.
  final bool isActive;

  /// Optional profile avatar URL.
  final String? avatarUrl;

  /// Whether Curator Studio is a relevant secondary destination.
  bool get canCurate =>
      role == AccountRole.curator || role == AccountRole.administrator;

  /// Whether the administrator console is a relevant destination.
  bool get canAdminister => role == AccountRole.administrator;
}
