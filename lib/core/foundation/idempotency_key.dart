import 'dart:convert';
import 'dart:math';

/// Creates opaque keys for safe retryable mutations and event delivery.
class IdempotencyKey {
  /// Generates a URL-safe, 128-bit random key with an optional [prefix].
  static String create({String prefix = 'lookta'}) {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    return '$prefix-${base64UrlEncode(bytes).replaceAll('=', '')}';
  }
}
