import 'dart:math';

/// Creates opaque keys for safe retryable mutations and event delivery.
class IdempotencyKey {
  /// Generates a random RFC 4122 version 4 UUID.
  ///
  /// The server stores every idempotency key in a `uuid` column and both the
  /// affiliate-link and product-event contracts validate the UUID form, so an
  /// opaque token of any other shape would be rejected on arrival.
  static String create() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;

    final hex = bytes
        .map((byte) => byte.toRadixString(16).padLeft(2, '0'))
        .join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
        '${hex.substring(12, 16)}-${hex.substring(16, 20)}-'
        '${hex.substring(20)}';
  }
}
