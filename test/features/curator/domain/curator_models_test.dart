import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/core/domain/app_failure.dart';
import 'package:lookta/features/curator/data/curator_repository.dart';
import 'package:lookta/features/curator/domain/curator_models.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  group('draftSlug', () {
    const validSlug = r'^[a-z0-9]+(?:-[a-z0-9]+)*$';

    test('builds a readable slug ending in the source identifier', () {
      expect(
        draftSlug(sourceTitle: 'Warm Brass Desk Lamp', aliProductId: '1005006'),
        'warm-brass-desk-lamp-1005006',
      );
    });

    test('falls back to the identifier when the title has no latin words', () {
      expect(
        draftSlug(sourceTitle: 'مصباح مكتب', aliProductId: '1005006'),
        '1005006',
      );
    });

    test('stays valid for punctuation, casing, and an empty title', () {
      for (final title in <String?>[
        null,
        '',
        '   ',
        '2-Pack — LED / Bulb (E27), 9W!',
        '★★★ 100% Cotton ★★★',
        'a' * 400,
      ]) {
        final slug = draftSlug(sourceTitle: title, aliProductId: '32999');
        expect(RegExp(validSlug).hasMatch(slug), isTrue, reason: '$title');
        expect(slug.length, lessThanOrEqualTo(180), reason: '$title');
        expect(slug, endsWith('32999'), reason: '$title');
      }
    });

    test('never produces an invalid slug without an identifier', () {
      final slug = draftSlug(sourceTitle: null, aliProductId: '');
      expect(RegExp(validSlug).hasMatch(slug), isTrue);
    });
  });

  group('ProductWorkflowStatus', () {
    test('an unrecognized server status is tolerated, not fatal', () {
      expect(
        ProductWorkflowStatus.fromWire('archived_2027'),
        ProductWorkflowStatus.unknown,
      );
      expect(
        ProductWorkflowStatus.fromWire(null),
        ProductWorkflowStatus.unknown,
      );
    });

    test('only a draft or a returned product is curator editable', () {
      expect(ProductWorkflowStatus.draft.isCuratorEditable, isTrue);
      expect(ProductWorkflowStatus.rejected.isCuratorEditable, isTrue);
      for (final locked in <ProductWorkflowStatus>[
        ProductWorkflowStatus.pending,
        ProductWorkflowStatus.approved,
        ProductWorkflowStatus.unpublished,
        ProductWorkflowStatus.unknown,
      ]) {
        expect(locked.isCuratorEditable, isFalse, reason: locked.name);
      }
    });
  });

  group('CuratorProduct', () {
    Map<String, Object?> row({Object? status = 'draft'}) => <String, Object?>{
      'id': 'p1',
      'slug': 'warm-lamp-1005',
      'status': status,
      'title_ar': 'مصباح',
      'description_ar': '',
      'editorial_reason_ar': '',
      'pros': <Object?>['متين', '', 42],
      'cons': <Object?>[],
      'use_cases': <Object?>['مكتب'],
      'curator_rating': '4.5',
      'editor_revision': 3,
      'ali_product_id': '1005',
      'source_url': 'https://www.aliexpress.com/item/1005.html',
      'category_id': 'c1',
      'updated_at': '2026-07-27T09:00:00Z',
    };

    test('keeps only usable strings in editorial lists', () {
      expect(CuratorProduct.fromRow(row()).pros, <String>['متين']);
    });

    test('reads a numeric rating delivered as a string', () {
      expect(CuratorProduct.fromRow(row()).curatorRating, 4.5);
    });

    test('names the submission blockers instead of failing at the server', () {
      expect(
        CuratorProduct.fromRow(row()).submissionBlockers,
        <SubmissionBlocker>[
          SubmissionBlocker.description,
          SubmissionBlocker.editorialReason,
        ],
      );
    });

    test('a complete draft has no blockers', () {
      final complete = CuratorProduct.fromRow(<String, Object?>{
        ...row(),
        'description_ar': 'وصف',
        'editorial_reason_ar': 'سبب',
      });
      expect(complete.submissionBlockers, isEmpty);
    });
  });

  group('CuratorWorkload', () {
    test('counts each status and totals only what exists', () {
      final workload = CuratorWorkload.of(<CuratorProduct>[
        _product(ProductWorkflowStatus.draft),
        _product(ProductWorkflowStatus.draft),
        _product(ProductWorkflowStatus.rejected),
        _product(ProductWorkflowStatus.approved),
      ]);

      expect(workload.count(ProductWorkflowStatus.draft), 2);
      expect(workload.count(ProductWorkflowStatus.pending), 0);
      expect(workload.total, 4);
      expect(workload.needsAttention, 3);
    });
  });

  group('ProductRevision', () {
    test('reads the display fields out of the stored snapshot', () {
      final revision = ProductRevision.fromRow(<String, Object?>{
        'revision': 2,
        'created_at': '2026-07-28T10:00:00Z',
        'snapshot': <String, Object?>{
          'status': 'rejected',
          'title_ar': 'مصباح',
          'rejection_note': 'الصور غير كافية',
        },
      });

      expect(revision.revision, 2);
      expect(revision.status, ProductWorkflowStatus.rejected);
      expect(revision.titleAr, 'مصباح');
      expect(revision.rejectionNote, 'الصور غير كافية');
    });

    test('tolerates a missing snapshot instead of failing to parse', () {
      final revision = ProductRevision.fromRow(<String, Object?>{
        'revision': 1,
        'created_at': '2026-07-28T10:00:00Z',
      });

      expect(revision.status, ProductWorkflowStatus.unknown);
      expect(revision.titleAr, '');
      expect(revision.rejectionNote, isNull);
    });
  });

  group('curatorFailureCode', () {
    test('separates a lost race from a refusal and a rule violation', () {
      expect(curatorFailureCode('40001'), AppFailureCode.conflict);
      expect(curatorFailureCode('42501'), AppFailureCode.forbidden);
      expect(curatorFailureCode('23514'), AppFailureCode.validation);
      expect(curatorFailureCode('22023'), AppFailureCode.validation);
      expect(curatorFailureCode('P0002'), AppFailureCode.notFound);
      expect(curatorFailureCode('PGRST116'), AppFailureCode.notFound);
      expect(curatorFailureCode(null), AppFailureCode.unavailable);
    });
  });

  group('ProductTag', () {
    test('prefers the interface language over the default name', () {
      final row = <String, Object?>{
        'id': 't1',
        'slug': 'desk-lamp',
        'default_name': 'Desk lamp',
        'translations': <String, Object?>{'ar': 'مصباح مكتب'},
      };

      expect(ProductTag.fromRow(row, languageCode: 'ar').name, 'مصباح مكتب');
      expect(ProductTag.fromRow(row, languageCode: 'en').name, 'Desk lamp');
    });

    test('an untranslated tag stays selectable', () {
      final tag = ProductTag.fromRow(<String, Object?>{
        'id': 't2',
        'slug': 'travel',
        'default_name': 'Travel',
        'translations': <String, Object?>{},
      }, languageCode: 'ar');

      expect(tag.name, 'Travel');
    });
  });

  group('translationsPatch', () {
    test('a language nobody wrote is dropped rather than sent blank', () {
      // `save_product_draft` refuses a translation without a title, so an
      // untouched form must not reach it at all.
      final patch = translationsPatch([
        ProductTranslation.empty('en'),
        ProductTranslation.empty('fr'),
      ]);

      expect(patch, isEmpty);
    });

    test('carries the whole written set, trimmed', () {
      final patch = translationsPatch([
        const ProductTranslation(
          languageCode: 'en',
          title: '  Warm brass lamp  ',
          description: ' A small lamp. ',
          editorialReason: '',
          pros: <String>['Warm light'],
          cons: <String>[],
          useCases: <String>['Bedside'],
        ),
      ]);

      expect(patch, [
        {
          'language_code': 'en',
          'title': 'Warm brass lamp',
          'description': 'A small lamp.',
          'editorial_reason': '',
          'pros': ['Warm light'],
          'cons': <String>[],
          'use_cases': ['Bedside'],
        },
      ]);
    });

    test('copy without a title is not published, whatever else it holds', () {
      final patch = translationsPatch([
        const ProductTranslation(
          languageCode: 'en',
          title: '   ',
          description: 'Left over from an abandoned edit.',
          editorialReason: '',
          pros: <String>[],
          cons: <String>[],
          useCases: <String>[],
        ),
      ]);

      expect(patch, isEmpty);
    });
  });

  _sourceDriftTests();
}

CuratorProduct _product(ProductWorkflowStatus status) => CuratorProduct(
  id: status.name,
  slug: status.name,
  status: status,
  titleAr: 'عنوان',
  descriptionAr: '',
  editorialReasonAr: '',
  pros: const <String>[],
  cons: const <String>[],
  useCases: const <String>[],
  editorRevision: 1,
  aliProductId: '1',
  sourceUrl: 'https://www.aliexpress.com/item/1.html',
  categoryId: 'c1',
  updatedAt: DateTime(2026, 7, 27),
);

void _sourceDriftTests() {
  group('source drift', () {
    Map<String, Object?> row({bool? drifted}) => <String, Object?>{
      'id': 'p1',
      'slug': 'lamp',
      'status': 'approved',
      'title_ar': 'مصباح',
      'ali_product_id': '1',
      'source_url': 'https://www.aliexpress.com/item/1.html',
      'category_id': 'c1',
      'updated_at': '2026-07-30T10:00:00Z',
      'snapshot_has_drift': ?drifted,
    };

    test('a product is not drifted unless the server says so', () {
      // Drift detection does not run yet, so the absent column has to read as
      // "no drift" rather than as unknown — the banner keys off exactly this.
      expect(CuratorProduct.fromRow(row()).hasSourceDrift, isFalse);
      expect(
        CuratorProduct.fromRow(row(drifted: false)).hasSourceDrift,
        isFalse,
      );
    });

    test('the flag is carried through when it is set', () {
      expect(CuratorProduct.fromRow(row(drifted: true)).hasSourceDrift, isTrue);
    });
  });

  /// A refused re-import has to offer the draft it collided with.
  ///
  /// `create_product_draft` used to let Postgres answer, and Postgres said
  /// `duplicate key value violates unique constraint "products_slug_key"`. The
  /// function now names the situation and puts the existing product in the
  /// error's `detail` — but only when the caller owns it, because the editor
  /// route refuses anybody else's product and a link into a refusal is worse
  /// than no link at all.
  group('alreadyImportedProductId', () {
    AppFailure failure({String? hint, Object? details}) => AppFailure(
      code: AppFailureCode.validation,
      message: 'You have already imported this product.',
      cause: PostgrestException(
        message: 'You have already imported this product.',
        code: '23505',
        details: details,
        hint: hint,
      ),
    );

    const existing = '8f14e45f-ceea-467a-9c2b-6a4a1dd0c1f0';

    test('offers the draft when the curator owns it', () {
      expect(
        alreadyImportedProductId(
          failure(
            hint: 'product_already_imported_by_caller',
            details: existing,
          ),
        ),
        existing,
      );
    });

    test('offers nothing when another curator owns it', () {
      expect(
        alreadyImportedProductId(failure(hint: 'product_already_imported')),
        isNull,
      );
    });

    test('offers nothing for any other refusal', () {
      expect(alreadyImportedProductId(failure()), isNull);
      expect(alreadyImportedProductId(Exception('boom')), isNull);
      expect(
        alreadyImportedProductId(
          const AppFailure(
            code: AppFailureCode.validation,
            message: 'no cause at all',
          ),
        ),
        isNull,
      );
    });

    /// The detail is server text reaching a route, so it is checked rather
    /// than trusted: anything that is not an identifier cannot become one.
    test('refuses a detail that is not an identifier', () {
      expect(
        alreadyImportedProductId(
          failure(
            hint: 'product_already_imported_by_caller',
            details: '../../admin/users',
          ),
        ),
        isNull,
      );
      expect(
        alreadyImportedProductId(
          failure(hint: 'product_already_imported_by_caller', details: 42),
        ),
        isNull,
      );
    });
  });
}
