/// Authenticated Lookta identity before profile authorization is resolved.
class AppUser {
  /// Creates an authenticated identity.
  const AppUser({required this.id, required this.email});

  /// Supabase Auth user identifier.
  final String id;

  /// Account email when available.
  final String email;

  // Value equality, because every read mints a fresh instance: the resumed-app
  // recheck and Supabase's own token-refresh event both re-map the same
  // session. Under identity equality each one looked like a sign-in, which
  // recomputed the account profile and made `RoleGate` replace the workspace
  // with its loading state — disposing every open form in it.
  @override
  bool operator ==(Object other) =>
      other is AppUser && other.id == id && other.email == email;

  @override
  int get hashCode => Object.hash(id, email);
}
