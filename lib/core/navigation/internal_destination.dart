/// Validates destinations that may be opened inside the Lookta application.
String? validInternalDestination(String? value) {
  if (value == null || !value.startsWith('/') || value.startsWith('//')) {
    return null;
  }
  final uri = Uri.tryParse(value);
  if (uri == null || uri.hasAuthority || uri.scheme.isNotEmpty) {
    return null;
  }
  return value;
}
