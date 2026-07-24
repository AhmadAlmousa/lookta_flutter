/// Authenticated Lookta identity before profile authorization is resolved.
class AppUser {
  /// Creates an authenticated identity.
  const AppUser({required this.id, required this.email});

  /// Supabase Auth user identifier.
  final String id;

  /// Account email when available.
  final String email;
}
