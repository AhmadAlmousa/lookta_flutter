import 'package:checks/checks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/core/domain/app_failure.dart';
import 'package:lookta/core/transport/ai_contract.dart';
import 'package:lookta/features/admin/data/admin_repository.dart';
import 'package:lookta/features/admin/domain/admin_models.dart';
import 'package:lookta/features/curator/domain/curator_models.dart';
import 'package:lookta/features/operations/data/ai_repository.dart';

Map<String, Object?> _row({
  String id = 'p1',
  String titleAr = 'مصباح مكتبي',
  String descriptionAr = '',
  List<String> languages = const <String>[],
  int revision = 3,
}) => <String, Object?>{
  'id': id,
  'status': 'approved',
  'title_ar': titleAr,
  'description_ar': descriptionAr,
  'editorial_reason_ar': '',
  'pros': const <Object?>[],
  'cons': const <Object?>[],
  'use_cases': const <Object?>[],
  'editor_revision': revision,
  'product_translations': <Map<String, Object?>>[
    for (final code in languages) <String, Object?>{'language_code': code},
  ],
};

TranslationCandidate _candidate({
  String id = 'p1',
  String titleAr = 'مصباح مكتبي',
  String descriptionAr = '',
  List<String> languages = const <String>[],
  int revision = 3,
}) => TranslationCandidate.fromRow(
  _row(
    id: id,
    titleAr: titleAr,
    descriptionAr: descriptionAr,
    languages: languages,
    revision: revision,
  ),
);

void main() {
  group('the Arabic-script heuristic', () {
    test('an Arabic title is not flagged', () {
      check(
        _candidate(titleAr: 'مصباح مكتبي بإضاءة دافئة').needsArabic,
      ).isFalse();
    });

    test('the provider English title stored in title_ar is flagged', () {
      // `create_product_draft` is passed the provider's own title as
      // `title_ar`, so this is what every import looks like: a full Arabic
      // column holding no Arabic at all.
      check(
        _candidate(titleAr: 'LED Desk Lamp with Warm Light').needsArabic,
      ).isTrue();
    });

    test('a title of digits or punctuation alone is flagged', () {
      check(_candidate(titleAr: '2024 - 12.5W (x3)!').needsArabic).isTrue();
      check(_candidate(titleAr: '   ').needsArabic).isTrue();
    });

    test('a mixed title is not flagged', () {
      // One Arabic word is enough: the copy exists and a person edited it.
      check(_candidate(titleAr: 'مصباح LED 12W').needsArabic).isFalse();
    });

    test('Arabic-Indic digits alone are not mistaken for Arabic copy', () {
      check(_candidate(titleAr: '١٢٣٤').needsArabic).isTrue();
    });
  });

  group('missing English', () {
    test('no translation row at all needs English', () {
      final candidate = _candidate();
      check(candidate.needsEnglish).isTrue();
      check(candidate.needs(TranslationDirection.toEnglish)).isTrue();
    });

    test('an English row is enough', () {
      check(_candidate(languages: ['en']).needsEnglish).isFalse();
    });

    test('another language is not English', () {
      // Only `en` counts; the RPC refuses an `ar` row outright, so a stored
      // one would still leave the English side missing.
      check(_candidate(languages: ['fr']).needsEnglish).isTrue();
    });

    test('the read carries the revision the product was seen at', () {
      check(_candidate(revision: 9).editorRevision).equals(9);
      check(_candidate().status).equals(ProductWorkflowStatus.approved);
    });
  });

  group('the patch a run writes', () {
    test('English lands in a translation row, never as Arabic', () {
      final candidate = _candidate(descriptionAr: 'وصف عربي');
      final patch = candidate.patchFor(
        TranslationDirection.toEnglish,
        <String, Object?>{'title': 'Desk lamp', 'description': 'A description'},
      );

      final rows = patch['translations']! as List<Map<String, Object?>>;
      check(rows).length.equals(1);
      check(rows.single['language_code']).equals('en');
      check(rows.single['title']).equals('Desk lamp');
      // The Arabic side is the product's own columns, so a patch writing
      // English must not touch them.
      check(patch.containsKey('title_ar')).isFalse();
    });

    test('Arabic lands in the product own columns', () {
      final candidate = _candidate(
        titleAr: 'LED Desk Lamp',
        descriptionAr: 'A warm desk lamp',
      );
      final patch = candidate.patchFor(
        TranslationDirection.toArabic,
        <String, Object?>{'title': 'مصباح مكتبي', 'description': 'مصباح دافئ'},
      );

      check(patch['title_ar']).equals('مصباح مكتبي');
      check(patch['description_ar']).equals('مصباح دافئ');
      check(patch.containsKey('translations')).isFalse();
    });

    test('a field the provider dropped keeps the copy already stored', () {
      final candidate = _candidate(
        titleAr: 'LED Desk Lamp',
        descriptionAr: 'A warm desk lamp',
      );
      final patch = candidate.patchFor(
        TranslationDirection.toArabic,
        const <String, Object?>{},
      );

      check(patch['title_ar']).equals('LED Desk Lamp');
      check(patch['description_ar']).equals('A warm desk lamp');
    });

    test('an empty field is never sent to be translated', () {
      final content = _candidate().sourceContent;
      check(content.keys).deepEquals(<String>['title']);
    });
  });

  group('a run', () {
    test('one product failing does not abort the rest', () async {
      final admin = _FakeAdmin(refuse: {'p2': 'The product changed.'});
      final outcomes = await runTranslationBatch(
        admin: admin,
        ai: _FakeAi(),
        candidates: [
          _candidate(id: 'p1', titleAr: 'First'),
          _candidate(id: 'p2', titleAr: 'Second'),
          _candidate(id: 'p3', titleAr: 'Third'),
        ],
        direction: TranslationDirection.toEnglish,
      );

      check(outcomes).length.equals(3);
      check(outcomes.applied).equals(2);
      check(outcomes.refused).equals(1);
      // The product after the refusal was still translated, which is the
      // whole point of a per-product loop.
      check(admin.saved.map((save) => save.productId)).deepEquals(['p1', 'p3']);
    });

    test('a stale revision is that product own outcome', () async {
      final admin = _FakeAdmin(
        refuse: {'p1': 'The product changed on another device.'},
      );
      final outcomes = await runTranslationBatch(
        admin: admin,
        ai: _FakeAi(),
        candidates: [_candidate(id: 'p1', titleAr: 'First')],
        direction: TranslationDirection.toEnglish,
      );

      check(outcomes.single.succeeded).isFalse();
      check(outcomes.single.title).equals('First');
      check(
        outcomes.single.reason,
      ).equals('The product changed on another device.');
    });

    test('a refused translation fails that product alone', () async {
      final admin = _FakeAdmin();
      final outcomes = await runTranslationBatch(
        admin: admin,
        ai: _FakeAi(refuse: {'First'}),
        candidates: [
          _candidate(id: 'p1', titleAr: 'First'),
          _candidate(id: 'p2', titleAr: 'Second'),
        ],
        direction: TranslationDirection.toEnglish,
      );

      check(outcomes.first.succeeded).isFalse();
      check(outcomes.first.reason).equals('No key is configured.');
      check(outcomes.last.succeeded).isTrue();
      // Nothing was written for the product whose translation never arrived.
      check(admin.saved).length.equals(1);
    });

    test(
      'every product is reported by name, with progress as it goes',
      () async {
        final progress = <int>[];
        final outcomes = await runTranslationBatch(
          admin: _FakeAdmin(),
          ai: _FakeAi(),
          candidates: [
            _candidate(id: 'p1', titleAr: 'First'),
            _candidate(id: 'p2', titleAr: 'Second'),
          ],
          direction: TranslationDirection.toEnglish,
          onProgress: progress.add,
        );

        check(progress).deepEquals([1, 2]);
        check(
          outcomes.map((outcome) => outcome.title),
        ).deepEquals(['First', 'Second']);
      },
    );

    test('the revision the product was read at is what is sent', () async {
      final admin = _FakeAdmin();
      await runTranslationBatch(
        admin: admin,
        ai: _FakeAi(),
        candidates: [_candidate(id: 'p1', revision: 7)],
        direction: TranslationDirection.toEnglish,
      );

      check(admin.saved.single.expectedRevision).equals(7);
    });

    test('a run is bounded by the batch cap', () async {
      final admin = _FakeAdmin();
      final outcomes = await runTranslationBatch(
        admin: admin,
        ai: _FakeAi(),
        candidates: [
          for (var index = 0; index < AdminRepository.bulkLimit + 5; index++)
            _candidate(id: 'p$index'),
        ],
        direction: TranslationDirection.toEnglish,
      );

      check(outcomes).length.equals(AdminRepository.bulkLimit);
    });
  });
}

typedef _Save = ({
  String productId,
  int expectedRevision,
  Map<String, Object?> patch,
});

class _FakeAdmin implements AdminRepository {
  _FakeAdmin({this.refuse = const <String, String>{}});

  /// Products the server refuses, mapped to its own explanation.
  final Map<String, String> refuse;

  final saved = <_Save>[];

  @override
  Future<void> saveProductDraft({
    required String productId,
    required int expectedRevision,
    required Map<String, Object?> patch,
  }) async {
    if (refuse[productId] case final message?) {
      throw AppFailure(code: AppFailureCode.conflict, message: message);
    }
    saved.add((
      productId: productId,
      expectedRevision: expectedRevision,
      patch: patch,
    ));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName} is not faked');
}

class _FakeAi implements AiRepository {
  _FakeAi({this.refuse = const <String>{}});

  /// Source titles the service refuses to translate.
  final Set<String> refuse;

  @override
  Future<TranslationResponse> translate({
    required String action,
    required String targetLanguage,
    required Map<String, Object?> content,
    String sourceLanguage = 'auto',
  }) async {
    if (refuse.contains(content['title'])) {
      throw const AiException('No key is configured.');
    }
    return TranslationResponse(
      action: action,
      targetLanguage: targetLanguage,
      content: <String, Object?>{
        for (final entry in content.entries)
          entry.key: entry.value is String
              ? '$targetLanguage:${entry.value}'
              : entry.value,
      },
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName} is not faked');
}
