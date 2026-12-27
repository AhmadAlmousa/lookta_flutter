import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/app/app_config.dart';
import 'package:lookta/core/transport/ai_contract.dart';
import 'package:lookta/features/admin/application/admin_providers.dart';
import 'package:lookta/features/admin/data/admin_repository.dart';
import 'package:lookta/features/admin/domain/admin_models.dart';
import 'package:lookta/features/admin/domain/catalog_governance_models.dart';
import 'package:lookta/features/admin/presentation/product_review_page.dart';
import 'package:lookta/features/admin/presentation/template_fields_page.dart';
import 'package:lookta/features/auth/application/auth_controller.dart';
import 'package:lookta/features/auth/domain/app_user.dart';
import 'package:lookta/features/curator/domain/curator_models.dart';
import 'package:lookta/features/operations/application/ai_provider.dart';
import 'package:lookta/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

const _administrator = AppUser(id: 'admin-1', email: 'admin@lookta.test');
const _productId = 'product-1';
const _templateId = 'template-1';

final _product = AdminProductDetail.fromRow(<String, Object?>{
  'id': _productId,
  'slug': 'brass-lamp',
  'status': 'pending',
  'title_ar': 'مصباح نحاسي',
  'owner_id': 'curator-1',
  'category_id': 'category-1',
  'updated_at': '2026-07-28T06:00:00Z',
  'submitted_at': '2026-07-28T06:00:00Z',
  'description_ar': 'وصف',
  'editorial_reason_ar': 'سبب',
  'ali_product_id': '1234',
  'source_url': 'https://example.test/1234',
  'editor_revision': 3,
});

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
  group('Assisted review', () {
    testWidgets('a blocking verdict annotates without gating the decision', (
      tester,
    ) async {
      // The requirement most likely to be "improved" away later: the model may
      // argue against approving, and `review_product` still owns the decision.
      await tester.pumpWidget(
        _Harness(
          assist: const <String, Object?>{
            'summary': 'The price looks copied from a different listing.',
            'block': true,
            'findings': <Object?>[
              <String, Object?>{'severity': 'error', 'message': 'Price drift'},
            ],
          },
          child: const ProductReviewPage(productId: _productId),
        ),
      );
      await tester.pumpAndSettle();
      await _runCheck(tester);

      expect(
        find.text('The assistant advises against approving this.'),
        findsOneWidget,
      );
      expect(find.textContaining('Price drift'), findsOneWidget);
      expect(_approve(tester).onPressed, isNotNull);
    });

    testWidgets('a reply missing every optional key still renders', (
      tester,
    ) async {
      await tester.pumpWidget(
        _Harness(
          assist: const <String, Object?>{'findings': <Object?>[]},
          child: const ProductReviewPage(productId: _productId),
        ),
      );
      await tester.pumpAndSettle();
      await _runCheck(tester);

      expect(
        find.text('The assistant answered without anything to flag.'),
        findsOneWidget,
      );
      expect(_approve(tester).onPressed, isNotNull);
    });

    testWidgets('a refusal says why, and leaves the decision alone', (
      tester,
    ) async {
      await tester.pumpWidget(
        _Harness(
          failure: 'No key configured on /admin/ai.',
          child: const ProductReviewPage(productId: _productId),
        ),
      );
      await tester.pumpAndSettle();
      await _runCheck(tester);

      expect(find.text('No key configured on /admin/ai.'), findsOneWidget);
      expect(_approve(tester).onPressed, isNotNull);
    });
  });

  group('Assisted template fields', () {
    testWidgets('a type outside the enum is dropped', (tester) async {
      await tester.pumpWidget(
        _Harness(
          assist: const <String, Object?>{
            'fields': <Object?>[
              <String, Object?>{
                'key': 'lumens',
                'label_en': 'Lumens',
                'label_ar': 'الإضاءة',
                'field_type': 'number',
                'is_required': true,
              },
              <String, Object?>{
                'key': 'colour',
                'label_en': 'Colour',
                'field_type': 'colour_picker',
              },
            ],
          },
          child: const TemplateFieldsPage(templateId: _templateId),
        ),
      );
      await tester.pumpAndSettle();
      await _draft(tester);

      expect(find.text('الإضاءة'), findsOneWidget);
      expect(find.text('Colour'), findsNothing);
    });

    testWidgets('a select with no options cannot be added', (tester) async {
      await tester.pumpWidget(
        _Harness(
          assist: const <String, Object?>{
            'fields': <Object?>[
              <String, Object?>{
                'key': 'mount',
                'label_en': 'Mount',
                'field_type': 'single_select',
                'options': <Object?>[],
              },
            ],
          },
          child: const TemplateFieldsPage(templateId: _templateId),
        ),
      );
      await tester.pumpAndSettle();
      await _draft(tester);

      expect(
        find.textContaining('A select field needs options'),
        findsOneWidget,
      );
      expect(
        tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Add')),
        isA<FilledButton>().having((b) => b.onPressed, 'onPressed', isNull),
      );
    });

    testWidgets('adding a proposal goes through the ordinary field write', (
      tester,
    ) async {
      final repository = _FakeAdminRepository();
      await tester.pumpWidget(
        _Harness(
          repository: repository,
          assist: const <String, Object?>{
            'fields': <Object?>[
              <String, Object?>{
                'key': 'mount',
                'label_en': 'Mount',
                'label_ar': 'التثبيت',
                'field_type': 'single_select',
                'is_required': true,
                'options': <Object?>['wall', 'ceiling'],
              },
            ],
          },
          child: const TemplateFieldsPage(templateId: _templateId),
        ),
      );
      await tester.pumpAndSettle();
      await _draft(tester);

      await tester.tap(find.widgetWithText(FilledButton, 'Add'));
      await tester.pumpAndSettle();

      expect(repository.saved, <String, Object?>{
        'field_key': 'mount',
        'default_label': 'التثبيت',
        'field_type': 'single_select',
        'canonical_options': <String>['wall', 'ceiling'],
        'is_required': true,
      });
      expect(repository.savedTemplateId, _templateId);
      // The staged proposal is gone once it is a real field.
      expect(find.text('التثبيت'), findsNothing);
    });

    testWidgets('a refusal says why instead of staging nothing silently', (
      tester,
    ) async {
      await tester.pumpWidget(
        _Harness(
          failure: 'The AI service is not deployed.',
          child: const TemplateFieldsPage(templateId: _templateId),
        ),
      );
      await tester.pumpAndSettle();
      await _draft(tester);

      expect(find.text('The AI service is not deployed.'), findsOneWidget);
    });
  });
}

/// Runs the opt-in review check.
Future<void> _runCheck(WidgetTester tester) async {
  final button = find.widgetWithText(OutlinedButton, 'Check this submission');
  await tester.ensureVisible(button);
  await tester.pumpAndSettle();
  await tester.tap(button);
  await tester.pumpAndSettle();
}

/// Asks for staged field proposals.
Future<void> _draft(WidgetTester tester) async {
  final button = find.widgetWithText(OutlinedButton, 'Draft fields');
  await tester.ensureVisible(button);
  await tester.pumpAndSettle();
  await tester.tap(button);
  await tester.pumpAndSettle();
}

/// The Approve control, which no AI verdict is allowed to close.
FilledButton _approve(WidgetTester tester) => tester.widget<FilledButton>(
  find.ancestor(
    of: find.text('Approve and publish'),
    matching: find.byType(FilledButton),
  ),
);

class _Harness extends StatelessWidget {
  const _Harness({
    required this.child,
    this.assist = const <String, Object?>{},
    this.failure,
    this.repository,
  });

  final Widget child;
  final Map<String, Object?> assist;
  final String? failure;
  final AdminRepository? repository;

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
        aiRepositoryProvider.overrideWithValue(
          _FakeAiRepository(result: assist, failure: failure),
        ),
        adminProductProvider.overrideWith(
          (ref, id) => (
            product: _product,
            media: const <CuratorMedia>[],
            specs: const <ReviewedSpec>[],
          ),
        ),
        adminTemplatesProvider.overrideWith((ref) => [_template]),
        adminTemplateFieldsProvider.overrideWith(
          (ref, id) => const <CatalogTemplateField>[],
        ),
      ],
      child: MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: child,
      ),
    );
  }
}

class _FakeAuthController extends AuthController {
  @override
  AppUser? build() => _administrator;
}

class _FakeAiRepository implements AiRepository {
  const _FakeAiRepository({required this.result, this.failure});

  final Map<String, Object?> result;
  final String? failure;

  @override
  Future<AiAssistResponse> assist({
    required String action,
    required Map<String, Object?> input,
    String? productId,
  }) async {
    if (failure case final message?) {
      throw AiException(message);
    }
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

class _FakeAdminRepository implements AdminRepository {
  Map<String, Object?>? saved;
  String? savedTemplateId;

  @override
  Future<String> saveTemplateField({
    String? fieldId,
    required String templateId,
    required Map<String, Object?> patch,
  }) async {
    saved = patch;
    savedTemplateId = templateId;
    return fieldId ?? 'field-1';
  }

  @override
  Future<void> saveTemplateFieldTranslation(
    String fieldId, {
    required String? label,
    String? placeholder,
  }) async {}

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName} is not faked');
}
