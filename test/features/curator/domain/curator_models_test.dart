import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/core/domain/app_failure.dart';
import 'package:lookta/features/curator/data/curator_repository.dart';
import 'package:lookta/features/curator/domain/curator_models.dart';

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
