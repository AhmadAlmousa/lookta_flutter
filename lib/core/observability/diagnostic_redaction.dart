/// Removes credentials and personal data from text that leaves the device.
///
/// A diagnostic is written for an engineer, but a crash report is stored by a
/// third party and kept for months, so anything that reaches one has to be
/// safe to keep. Redaction is applied to the message *and* to the exception,
/// because provider clients routinely put the failing request — headers,
/// query string and all — into `toString()`.
///
/// The rules deliberately keep the shapes that make a report worth reading:
/// identifiers with dashes (product, campaign, and session UUIDs) survive,
/// because they are how a report is matched against a server-side row, and
/// they name a catalogue entry rather than a person.
library;

/// Replacement written wherever a secret was removed.
const _secret = '<redacted>';

/// Ordered redactions. Order matters: a whole-query strip has to run before
/// the assignment rule, or a query string is only partly cleaned.
final List<(RegExp, String Function(Match))> _rules = [
  // JSON Web Tokens, which is what every Supabase session carries.
  (
    RegExp(r'eyJ[A-Za-z0-9_=-]{4,}\.[A-Za-z0-9_=-]{4,}\.[A-Za-z0-9_=-]*'),
    (_) => _secret,
  ),
  // Supabase publishable and secret keys.
  (RegExp(r'sb_(?:publishable|secret)_[A-Za-z0-9_-]{8,}'), (_) => _secret),
  // Authorization headers, however they were spelled.
  (
    RegExp(r'\b(bearer|basic)\s+[A-Za-z0-9._~+/=-]{8,}', caseSensitive: false),
    (match) => '${match.group(1)} $_secret',
  ),
  // A URL keeps its origin and path and loses its query outright. A query
  // carries the shopper's own search terms as often as it carries a key, and
  // neither belongs in a crash report.
  (
    RegExp(r'(https?://[^\s?#"]+)\?[^\s"]*'),
    (match) => '${match.group(1)}?$_secret',
  ),
  // Named assignments, in a URL, a header dump, or a JSON body. The value is
  // skipped when it is an authorization scheme or an already-redacted run, so
  // `Authorization: Bearer …` keeps the word that says which scheme failed.
  (
    RegExp(
      r'''\b(api[_-]?key|apikey|key|token|access_token|refresh_token'''
      r'''|password|secret|app_secret|sign|signature|authorization)'''
      r'''(\s*[=:]\s*)"?(?!bearer\b|basic\b|<redacted>)[^\s&"',}]+''',
      caseSensitive: false,
    ),
    (match) => '${match.group(1)}${match.group(2)}$_secret',
  ),
  (
    RegExp(r'''[A-Za-z0-9._%+-]+@[A-Za-z0-9-]+(?:\.[A-Za-z]{2,})+'''),
    (_) => _secret,
  ),
  // A long unbroken hexadecimal run is an AliExpress application secret or a
  // signature. A UUID is dashed, so it does not match and is kept.
  (RegExp(r'\b[0-9a-fA-F]{32,}\b'), (_) => _secret),
];

/// Returns [value] with every credential and personal identifier removed.
String redactDiagnostic(String value) {
  var redacted = value;
  for (final (pattern, replace) in _rules) {
    redacted = redacted.replaceAllMapped(pattern, replace);
  }
  return redacted;
}

/// An exception rewritten so it is safe to store off the device.
///
/// The original runtime type is kept, because "which client threw" is most of
/// what a report is read for; only its text is replaced.
class RedactedError implements Exception {
  /// Wraps [error], keeping its type name and redacting its description.
  RedactedError(Object error)
    : typeName = error.runtimeType.toString(),
      description = redactDiagnostic(error.toString());

  /// Runtime type of the original error.
  final String typeName;

  /// The original description, with secrets and personal data removed.
  final String description;

  @override
  String toString() => '$typeName: $description';
}
