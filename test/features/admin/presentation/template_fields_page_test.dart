import 'package:checks/checks.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/app/app_config.dart';
import 'package:lookta/app/theme/lookta_theme.dart';
import 'package:lookta/core/transport/ai_contract.dart';
import 'package:lookta/core/transport/ali_ingest_contract.dart';
import 'package:lookta/features/admin/application/admin_providers.dart';
import 'package:lookta/features/admin/data/admin_repository.dart';
import 'package:lookta/features/admin/domain/catalog_governance_models.dart';
import 'package:lookta/features/admin/presentation/template_fields_page.dart';
import 'package:lookta/features/auth/application/auth_controller.dart';
import 'package:lookta/features/auth/domain/app_user.dart';
import 'package:lookta/features/operations/application/ai_provider.dart';
import 'package:lookta/features/operations/application/ali_ingest_provider.dart';
import 'package:lookta/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

const _administrator = AppUser(id: 'admin-1', email: 'admin@lookta.test');
const _templateId = 'template-1';

const _template = CatalogTemplate(
  id: _templateId,
  categoryId: 'category-1',
  categoryName: 'Lighting',
  defaultName: 'Lighting v1',
  version: 1,
  isActive: true,
  fieldCount: 0,
);

void main() {
  group('Field dialog', () {
    testWidgets('Save stays disabled until a label is typed', (tester) async {
      await tester.pumpWidget(
        _Harness(repository: _FakeAdminRepository(), fields: const []),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Add field'));
      await tester.pumpAndSettle();

      FilledButton save() => tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Save'),
      );
      expect(save().onPressed, isNull);

      await tester.enterText(find.widgetWithText(TextField, 'Label'), 'Colour');
      await tester.pump();

      expect(save().onPressed, isNotNull);
    });

    testWidgets('no sort-order field remains; reordering is by drag now', (
      tester,
    ) async {
      await tester.pumpWidget(
        _Harness(repository: _FakeAdminRepository(), fields: const []),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Add field'));
      await tester.pumpAndSettle();

      expect(find.widgetWithText(TextField, 'Sort order'), findsNothing);
    });

    testWidgets('a new field defaults to filterable and writes the English '
        'label separately', (tester) async {
      final repository = _FakeAdminRepository();
      await tester.pumpWidget(
        _Harness(repository: repository, fields: const []),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Add field'));
      await tester.pumpAndSettle();

      await tester.enterText(find.widgetWithText(TextField, 'Label'), 'Colour');
      await tester.enterText(
        find.widgetWithText(TextField, 'Label (English)'),
        'Colour EN',
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await tester.pumpAndSettle();

      check(repository.savedPatch?['default_label']).equals('Colour');
      check(repository.savedPatch?['is_filterable']).equals(true);
      // The dialog itself no longer collects a number: the page computes it
      // from the fields already loaded, here none, so a new one lands first.
      check(repository.savedPatch?['sort_order']).equals(0);
      check(repository.translatedLabel).equals('Colour EN');
    });
  });

  group('Assisted drafting from source URLs', () {
    testWidgets('an invalid or empty URL box still drafts from the category', (
      tester,
    ) async {
      final ai = _CapturingAiRepository(
        result: const <String, Object?>{'fields': <Object?>[]},
      );
      await tester.pumpWidget(
        _Harness(repository: _FakeAdminRepository(), fields: const [], ai: ai),
      );
      await tester.pumpAndSettle();

      final button = find.widgetWithText(OutlinedButton, 'Draft fields');
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pumpAndSettle();

      check(
        ai.lastInput!['source_products'] as List<Object?>,
      ).deepEquals(<Object?>[]);
    });

    testWidgets('a pasted URL is ingested and grounds the request', (
      tester,
    ) async {
      final ai = _CapturingAiRepository(
        result: const <String, Object?>{'fields': <Object?>[]},
      );
      final ingest = _FakeAliIngestRepository();
      await tester.pumpWidget(
        _Harness(
          repository: _FakeAdminRepository(),
          fields: const [],
          ai: ai,
          ingest: ingest,
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextField, 'AliExpress product URLs'),
        'https://www.aliexpress.com/item/1005001234567890.html',
      );
      final button = find.widgetWithText(OutlinedButton, 'Draft fields');
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pumpAndSettle();

      check(ingest.requestedUrls).length.equals(1);
      final sourceProducts = ai.lastInput?['source_products'] as List<Object?>?;
      check(sourceProducts).isNotNull();
      check(sourceProducts!.single).isA<Map<String, Object?>>();
      final product = sourceProducts.single as Map<String, Object?>;
      check(product['title']).equals('Brass Desk Lamp');
      final properties = product['properties'] as List<Object?>;
      check(
        properties.single as Map<Object?, Object?>,
      ).deepEquals(<String, Object?>{'name': 'Material', 'value': 'Brass'});
    });
  });
}

class _Harness extends StatelessWidget {
  const _Harness({
    required this.repository,
    required this.fields,
    this.ai,
    this.ingest,
  });

  final AdminRepository repository;
  final List<CatalogTemplateField> fields;
  final AiRepository? ai;
  final AliIngestRepository? ingest;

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
        authControllerProvider.overrideWith(_FakeAuthController.new),
        adminRepositoryProvider.overrideWithValue(repository),
        adminTemplatesProvider.overrideWith((ref) => [_template]),
        adminTemplateFieldsProvider.overrideWith((ref, id) => fields),
        if (ai != null) aiRepositoryProvider.overrideWithValue(ai!),
        if (ingest != null)
          aliIngestRepositoryProvider.overrideWithValue(ingest!),
      ],
      child: MaterialApp(
        locale: const Locale('en'),
        theme: LooktaTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const TemplateFieldsPage(templateId: _templateId),
      ),
    );
  }
}

class _FakeAuthController extends AuthController {
  @override
  AppUser? build() => _administrator;
}

class _FakeAdminRepository implements AdminRepository {
  Map<String, Object?>? savedPatch;
  String? translatedLabel;

  @override
  Future<String> saveTemplateField({
    String? fieldId,
    required String templateId,
    required Map<String, Object?> patch,
  }) async {
    savedPatch = patch;
    return fieldId ?? 'new-field-id';
  }

  @override
  Future<void> saveTemplateFieldTranslation(
    String fieldId, {
    required String? label,
    String? placeholder,
  }) async {
    translatedLabel = label;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName} is not faked');
}

class _CapturingAiRepository implements AiRepository {
  _CapturingAiRepository({required this.result});

  final Map<String, Object?> result;
  Map<String, Object?>? lastInput;

  @override
  Future<AiAssistResponse> assist({
    required String action,
    required Map<String, Object?> input,
    String? productId,
  }) async {
    lastInput = input;
    return AiAssistResponse(
      action: action,
      result: result,
      humanReviewRequired: true,
    );
  }

  @override
  Future<TranslationResponse> translate({
    required String action,
    required String targetLanguage,
    required Map<String, Object?> content,
    String sourceLanguage = 'auto',
  }) async => throw UnimplementedError('translate is not faked');
}

class _FakeAliIngestRepository implements AliIngestRepository {
  final List<String> requestedUrls = <String>[];

  @override
  Future<AliIngestResponse> preview(String sourceUrl) async {
    requestedUrls.add(sourceUrl);
    return AliIngestResponse(
      source: AliIngestSource(
        productId: '1005001234567890',
        canonicalUrl: Uri.parse(sourceUrl),
      ),
      content: const AliIngestContent(
        sourceTitle: 'Brass Desk Lamp',
        sourceDescription: null,
      ),
      trust: const AliIngestTrust(
        positiveFeedbackPercent: null,
        thirtyDayOrders: null,
        marketplaceRating: null,
        marketplaceReviewCount: null,
      ),
      media: const <Uri>[],
      variants: const <Object?>[],
      completeness: const AliIngestCompleteness(
        hasTitle: true,
        hasMedia: false,
        requiresEditorReview: true,
      ),
      properties: const <AliIngestProperty>[
        AliIngestProperty(name: 'Material', value: 'Brass'),
      ],
    );
  }
}
