import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/core/observability/diagnostic_redaction.dart';

void main() {
  group('redactDiagnostic', () {
    test('removes a Supabase session token', () {
      const token =
          'eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiIxMjM0NSJ9.9pQ4rTPk_signature';

      final redacted = redactDiagnostic('Refresh failed for $token');

      expect(redacted, isNot(contains(token)));
      expect(redacted, startsWith('Refresh failed for'));
    });

    test('removes publishable and secret Supabase keys', () {
      final redacted = redactDiagnostic(
        'apikey sb_publishable_abcdef0123456789 and sb_secret_zyxwvu98765432',
      );

      expect(redacted, isNot(contains('sb_publishable_abcdef0123456789')));
      expect(redacted, isNot(contains('sb_secret_zyxwvu98765432')));
    });

    test('removes an authorization header while keeping its scheme', () {
      final redacted = redactDiagnostic('Authorization: Bearer abcdef123456');

      expect(redacted, contains('Bearer'));
      expect(redacted, isNot(contains('abcdef123456')));
    });

    test('keeps a URL origin and path but drops its whole query', () {
      final redacted = redactDiagnostic(
        'GET https://example.supabase.co/rest/v1/products?q=هدية&apikey=abc',
      );

      expect(
        redacted,
        contains('https://example.supabase.co/rest/v1/products'),
      );
      // The search term is the shopper's, and it is dropped with the key.
      expect(redacted, isNot(contains('هدية')));
      expect(redacted, isNot(contains('apikey=abc')));
    });

    test('removes an email address', () {
      final redacted = redactDiagnostic('Sign-in failed for buyer@example.com');

      expect(redacted, isNot(contains('buyer@example.com')));
      expect(redacted, startsWith('Sign-in failed for'));
    });

    test('removes a long hexadecimal application secret', () {
      const secret = '0123456789abcdef0123456789abcdef';

      expect(redactDiagnostic('sign $secret'), isNot(contains(secret)));
    });

    test('keeps a product identifier, which names a catalogue row', () {
      const productId = '4f6c2f2e-9a3b-4c1d-8e5f-1a2b3c4d5e6f';

      expect(
        redactDiagnostic('Product $productId could not be read'),
        contains(productId),
      );
    });

    test('leaves an ordinary message untouched', () {
      const message = 'The AliExpress link could not be opened.';

      expect(redactDiagnostic(message), message);
    });
  });

  group('RedactedError', () {
    test('keeps the runtime type and redacts the description', () {
      final error = RedactedError(
        const FormatException('token=abcdef1234567890 rejected'),
      );

      expect(error.typeName, 'FormatException');
      expect(error.description, isNot(contains('abcdef1234567890')));
      expect(error.toString(), startsWith('FormatException:'));
    });
  });
}
