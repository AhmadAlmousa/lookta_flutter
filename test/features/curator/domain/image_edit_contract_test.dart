import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/core/transport/image_edit_contract.dart';

const _path =
    '11111111-1111-4111-8111-111111111111/generated/'
    '22222222-2222-4222-8222-222222222222.png';

Map<String, Object?> _reply({
  Object? storagePath = _path,
  Object? mimeType = 'image/png',
  Map<String, Object?>? provenance,
}) => <String, Object?>{
  'storage_path': storagePath,
  'mime_type': mimeType,
  'provenance':
      provenance ??
      <String, Object?>{
        'generated': true,
        'provider': 'google',
        'model': 'gemini-2.5-flash-image',
        'human_fidelity_review_required': true,
      },
};

void main() {
  group('GeneratedImage', () {
    test('a complete reply is parsed', () {
      final image = GeneratedImage.fromJson(_reply());

      expect(image.storagePath, _path);
      expect(image.mimeType, 'image/png');
      expect(image.provider, 'google');
      expect(image.model, 'gemini-2.5-flash-image');
    });

    test('the product is read from the path, not from the caller', () {
      // `save_product_draft` accepts the object only under the product whose
      // folder it names, so the path is the authoritative owner.
      expect(
        GeneratedImage.fromJson(_reply()).productId,
        '11111111-1111-4111-8111-111111111111',
      );
    });

    test('a path the database would refuse is refused here first', () {
      // Matching the RPC's own shape means a reply that could never be saved
      // fails at the boundary that received it, rather than surviving as far
      // as a save the server rejects.
      for (final path in <String>[
        '11111111-1111-4111-8111-111111111111/uploads/x.png',
        'not-a-uuid/generated/22222222-2222-4222-8222-222222222222.png',
        '11111111-1111-4111-8111-111111111111/generated/x.png',
        '11111111-1111-4111-8111-111111111111/generated/'
            '22222222-2222-4222-8222-222222222222.gif',
      ]) {
        expect(
          () => GeneratedImage.fromJson(_reply(storagePath: path)),
          throwsFormatException,
          reason: path,
        );
      }
    });

    test('an output type outside the three allowed is refused', () {
      expect(
        () => GeneratedImage.fromJson(_reply(mimeType: 'image/gif')),
        throwsFormatException,
      );
    });

    test('a reply that drops the fidelity caution is refused', () {
      // The caution is `const true` in the contract. A reply without it would
      // otherwise become an image the editor never asks anyone to check.
      expect(
        () => GeneratedImage.fromJson(
          _reply(
            provenance: <String, Object?>{
              'generated': true,
              'human_fidelity_review_required': false,
            },
          ),
        ),
        throwsFormatException,
      );
    });

    test('a reply that does not claim to be generated is refused', () {
      expect(
        () => GeneratedImage.fromJson(
          _reply(
            provenance: <String, Object?>{
              'generated': false,
              'human_fidelity_review_required': true,
            },
          ),
        ),
        throwsFormatException,
      );
    });

    test('an unknown top-level field is refused', () {
      expect(
        () => GeneratedImage.fromJson(_reply()..['extra'] = 1),
        throwsFormatException,
      );
    });
  });
}
