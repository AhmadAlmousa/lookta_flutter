import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/app/app_config.dart';
import 'package:lookta/app/theme/lookta_theme.dart';
import 'package:lookta/core/transport/ai_contract.dart';
import 'package:lookta/features/curator/application/curator_providers.dart';
import 'package:lookta/features/curator/domain/curator_models.dart';
import 'package:lookta/features/curator/presentation/product_editor_page.dart';
import 'package:lookta/features/operations/application/ai_provider.dart';
import 'package:lookta/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

const _title = 'مصباح نحاسي';
const _description = 'وصف قديم';

void main() {
  group('Suggested tags', () {
    test('a tag is matched by its label or its slug, whatever the case', () {
      final matched = resolveSuggestedTags(
        const <ProductTag>[
          ProductTag(id: 't1', slug: 'lighting', name: 'Lighting'),
          ProductTag(id: 't2', slug: 'desk', name: 'Desk'),
        ],
        const <String>['LIGHTING', '  desk  '],
      );

      expect(matched.ids, <String>{'t1', 't2'});
      expect(matched.unknown, 0);
    });

    test('a tag outside the vocabulary is dropped and counted', () {
      final matched = resolveSuggestedTags(
        const <ProductTag>[
          ProductTag(id: 't1', slug: 'lighting', name: 'Lighting'),
        ],
        const <String>['Lighting', 'brass', 'mid-century'],
      );

      expect(matched.ids, <String>{'t1'});
      expect(matched.unknown, 2);
    });

    test('an empty vocabulary never matches an empty suggestion', () {
      final matched = resolveSuggestedTags(
        const <ProductTag>[ProductTag(id: 't1', slug: '', name: '')],
        const <String>['', '   '],
      );

      expect(matched.ids, isEmpty);
      expect(matched.unknown, 0);
    });
  });

  group('Draft from source', () {
    testWidgets('Arabic copy lands in the product, never in a translation', (
      tester,
    ) async {
      final ai = _FakeAi(
        assistResult: const <String, Object?>{
          'title_ar': 'مصباح مكتب نحاسي',
          'description_ar': 'وصف جديد',
          'highlights': <String>['نحاس مصقول'],
          'pros': <String>['ضوء دافئ'],
          'tags': <String>['LIGHTING', 'brass'],
        },
      );
      await tester.pumpWidget(
        _Harness(
          ai: ai,
          tags: const <ProductTag>[
            ProductTag(id: 't1', slug: 'lighting', name: 'Lighting'),
          ],
        ),
      );
      await tester.pumpAndSettle();

      await _tap(tester, find.text('Draft from source'));

      expect(ai.calls, <String>['draft_product']);
      expect(find.text('مصباح مكتب نحاسي'), findsOneWidget);
      expect(find.text('وصف جديد'), findsOneWidget);
      expect(find.text('نحاس مصقول'), findsOneWidget);
      expect(find.text('ضوء دافئ'), findsOneWidget);
      // Arabic is the product's own columns: an `ar` translation row is
      // refused by `save_product_draft`, so no such section may exist.
      expect(find.text('Copy in Arabic'), findsNothing);
      expect(find.text('Copy in English'), findsOneWidget);
    });

    testWidgets('an unknown tag is dropped, and the count is stated', (
      tester,
    ) async {
      final ai = _FakeAi(
        assistResult: const <String, Object?>{
          'title_ar': 'مصباح مكتب نحاسي',
          'tags': <String>['lighting', 'brass', 'mid-century'],
        },
      );
      await tester.pumpWidget(
        _Harness(
          ai: ai,
          tags: const <ProductTag>[
            ProductTag(id: 't1', slug: 'lighting', name: 'Lighting'),
          ],
        ),
      );
      await tester.pumpAndSettle();

      await _tap(tester, find.text('Draft from source'));

      final chip = tester.widget<FilterChip>(
        find.widgetWithText(FilterChip, 'Lighting'),
      );
      expect(chip.selected, isTrue);
      expect(
        find.textContaining('2 suggested tags are outside'),
        findsOneWidget,
      );
    });

    testWidgets('a reply missing most keys applies the one it carries', (
      tester,
    ) async {
      final ai = _FakeAi(
        assistResult: const <String, Object?>{'title_ar': 'مصباح مكتب نحاسي'},
      );
      await tester.pumpWidget(_Harness(ai: ai));
      await tester.pumpAndSettle();

      await _tap(tester, find.text('Draft from source'));

      expect(find.text('مصباح مكتب نحاسي'), findsOneWidget);
      expect(find.text(_description), findsOneWidget);
      expect(
        find.textContaining('The draft was written into the form'),
        findsOneWidget,
      );
    });

    testWidgets('a reply carrying nothing usable says so', (tester) async {
      final ai = _FakeAi(assistResult: const <String, Object?>{'title_ar': 42});
      await tester.pumpWidget(_Harness(ai: ai));
      await tester.pumpAndSettle();

      await _tap(tester, find.text('Draft from source'));

      expect(
        find.text('The assistant returned nothing that could be applied.'),
        findsOneWidget,
      );
    });

    testWidgets('a build with no AI service says so instead of failing', (
      tester,
    ) async {
      await tester.pumpWidget(_Harness(ai: _FakeAi(), hasAiService: false));
      await tester.pumpAndSettle();

      await _tap(tester, find.text('Draft from source'));

      expect(
        find.text('AI services are unavailable on this build.'),
        findsOneWidget,
      );
    });

    testWidgets('a refusal is quoted rather than swallowed', (tester) async {
      final ai = _FakeAi(failure: 'No key is configured on /admin/ai.');
      await tester.pumpWidget(_Harness(ai: ai));
      await tester.pumpAndSettle();

      await _tap(tester, find.text('Draft from source'));

      expect(find.text('No key is configured on /admin/ai.'), findsOneWidget);
    });
  });

  group('Improve one field', () {
    testWidgets('the rewrite replaces that field and nothing else', (
      tester,
    ) async {
      final ai = _FakeAi(
        assistResult: const <String, Object?>{'value': 'مصباح مكتب نحاسي'},
      );
      await tester.pumpWidget(_Harness(ai: ai));
      await tester.pumpAndSettle();

      await _tap(tester, find.byTooltip('Rewrite with the assistant').first);

      expect(ai.calls, <String>['improve_field']);
      expect(ai.lastInput, <String, Object?>{
        'field': 'title',
        'value': _title,
        'language': 'ar',
      });
      expect(find.text('مصباح مكتب نحاسي'), findsOneWidget);
      expect(find.text(_description), findsOneWidget);
    });

    testWidgets('an empty field is never sent to the service', (tester) async {
      final ai = _FakeAi();
      await tester.pumpWidget(_Harness(ai: ai));
      await tester.pumpAndSettle();

      await _tap(tester, find.byTooltip('Rewrite with the assistant').at(2));

      expect(ai.calls, isEmpty);
      expect(
        find.text('This field is empty, so there is nothing to rewrite.'),
        findsOneWidget,
      );
    });
  });

  group('Translation', () {
    testWidgets('English copy comes back on the Arabic side', (tester) async {
      final ai = _FakeAi(
        translation: const <String, Object?>{
          'title': 'مصباح مكتب نحاسي',
          'pros': <String>['ضوء دافئ'],
        },
      );
      await tester.pumpWidget(
        _Harness(
          ai: ai,
          translations: const <String, ProductTranslation>{
            'en': ProductTranslation(
              languageCode: 'en',
              title: 'Copper desk lamp',
              description: '',
              editorialReason: '',
              pros: <String>['Warm light'],
              cons: <String>[],
              useCases: <String>[],
            ),
          },
        ),
      );
      await tester.pumpAndSettle();

      await _tap(tester, find.text('English → Arabic'));

      expect(ai.calls, <String>['translate_fields']);
      expect(ai.lastTargetLanguage, 'ar');
      expect(ai.lastSourceLanguage, 'en');
      expect(ai.lastContent, <String, Object?>{
        'title': 'Copper desk lamp',
        'pros': <String>['Warm light'],
      });
      expect(find.text('مصباح مكتب نحاسي'), findsOneWidget);
      expect(find.text('ضوء دافئ'), findsOneWidget);
    });

    testWidgets('Arabic copy is sent when the direction is reversed', (
      tester,
    ) async {
      final ai = _FakeAi(
        translation: const <String, Object?>{'title': 'Copper lamp'},
      );
      await tester.pumpWidget(_Harness(ai: ai));
      await tester.pumpAndSettle();

      await _tap(tester, find.text('Arabic → English'));

      expect(ai.lastTargetLanguage, 'en');
      expect(ai.lastSourceLanguage, 'ar');
      expect(ai.lastContent, <String, Object?>{
        'title': _title,
        'description': _description,
      });
      // The reply belongs to the other side, so the Arabic title is untouched.
      expect(find.text(_title), findsWidgets);
    });

    testWidgets('an empty source side is never sent to the service', (
      tester,
    ) async {
      final ai = _FakeAi();
      await tester.pumpWidget(_Harness(ai: ai));
      await tester.pumpAndSettle();

      await _tap(tester, find.text('English → Arabic'));

      expect(ai.calls, isEmpty);
      expect(
        find.text('That side is empty, so there is nothing to translate.'),
        findsOneWidget,
      );
    });
  });
}

/// Scrolls one assisted action into view and taps it.
///
/// The editor is one long form, so every one of them sits below the fold at
/// the test surface size.
Future<void> _tap(WidgetTester tester, Finder target) async {
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

/// An [AiRepository] that answers from the test's own maps and records the
/// request it was given.
class _FakeAi implements AiRepository {
  _FakeAi({
    this.assistResult = const <String, Object?>{},
    this.translation = const <String, Object?>{},
    this.failure,
  });

  final Map<String, Object?> assistResult;
  final Map<String, Object?> translation;
  final String? failure;
  final List<String> calls = <String>[];
  Map<String, Object?>? lastInput;
  Map<String, Object?>? lastContent;
  String? lastTargetLanguage;
  String? lastSourceLanguage;

  @override
  Future<AiAssistResponse> assist({
    required String action,
    required Map<String, Object?> input,
    String? productId,
  }) async {
    calls.add(action);
    lastInput = input;
    if (failure case final message?) {
      throw AiException(message);
    }
    return AiAssistResponse(
      action: action,
      result: assistResult,
      humanReviewRequired: true,
    );
  }

  @override
  Future<TranslationResponse> translate({
    required String action,
    required String targetLanguage,
    required Map<String, Object?> content,
    String sourceLanguage = 'auto',
  }) async {
    calls.add(action);
    lastContent = content;
    lastTargetLanguage = targetLanguage;
    lastSourceLanguage = sourceLanguage;
    if (failure case final message?) {
      throw AiException(message);
    }
    return TranslationResponse(
      action: action,
      targetLanguage: targetLanguage,
      content: translation,
    );
  }
}

class _Harness extends StatelessWidget {
  const _Harness({
    required this.ai,
    this.hasAiService = true,
    this.tags = const <ProductTag>[],
    this.translations = const <String, ProductTranslation>{},
  });

  final _FakeAi ai;

  /// Whether the build has an AI boundary at all, which the demo build has not.
  final bool hasAiService;
  final List<ProductTag> tags;
  final Map<String, ProductTranslation> translations;

  ProductEditorData get _data => (
    product: CuratorProduct(
      id: 'p1',
      slug: 'copper-lamp-1005',
      status: ProductWorkflowStatus.draft,
      titleAr: _title,
      descriptionAr: _description,
      editorialReasonAr: '',
      pros: const <String>[],
      cons: const <String>[],
      useCases: const <String>[],
      editorRevision: 2,
      aliProductId: '1005',
      sourceUrl: 'https://www.aliexpress.com/item/1005.html',
      categoryId: 'c1',
      updatedAt: DateTime(2026, 7, 27),
    ),
    templateFields: const <TemplateField>[],
    specs: const <String, Object?>{},
    media: const <CuratorMedia>[],
    tags: tags,
    selectedTagIds: const <String>{},
    translations: translations,
    variants: const <CuratorVariant>[],
    sourceProperties: const <SourceProperty>[],
  );

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      overrides: [
        appConfigProvider.overrideWithValue(
          const AppConfig(
            environmentName: 'test',
            siteUrl: 'https://lookta.test',
            supabaseUrl: '',
            supabasePublishableKey: '',
            enableFirebase: false,
          ),
        ),
        if (hasAiService) aiRepositoryProvider.overrideWithValue(ai),
        ownedProductProvider.overrideWith((ref, productId) => _data),
      ],
      child: MaterialApp(
        theme: LooktaTheme.light,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const ProductEditorPage(productId: 'p1'),
      ),
    );
  }
}
