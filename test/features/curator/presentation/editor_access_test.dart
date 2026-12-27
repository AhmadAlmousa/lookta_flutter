import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/app/app_config.dart';
import 'package:lookta/app/theme/lookta_theme.dart';
import 'package:lookta/features/account/application/account_providers.dart';
import 'package:lookta/features/account/domain/account_profile.dart';
import 'package:lookta/features/curator/application/curator_providers.dart';
import 'package:lookta/features/curator/domain/curator_models.dart';
import 'package:lookta/features/curator/presentation/product_editor_page.dart';
import 'package:lookta/features/operations/application/ai_provider.dart';
import 'package:lookta/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

const _first = CuratorMedia(
  id: 'm1',
  isHero: true,
  sortOrder: 0,
  sourceUrl: 'https://ae01.alicdn.com/kf/a.jpg',
);

const _second = CuratorMedia(
  id: 'm2',
  isHero: false,
  sortOrder: 1,
  sourceUrl: 'https://ae01.alicdn.com/kf/b.jpg',
);

void main() {
  group('who may edit', () {
    testWidgets('a curator cannot change an approved product', (tester) async {
      await tester.pumpWidget(
        const _Harness(status: ProductWorkflowStatus.approved),
      );
      await tester.pumpAndSettle();

      expect(find.text('This product is locked'), findsOneWidget);
      expect(find.text('Save draft'), findsNothing);
      expect(find.byTooltip('Hide image'), findsNothing);
    });

    testWidgets('an approved product still reads while locked', (tester) async {
      // The lock is a notice, not a replacement: a curator opens a published
      // product to look at its gallery, options and source evidence, and
      // hiding those would make the page useless rather than read-only.
      await tester.pumpWidget(
        const _Harness(status: ProductWorkflowStatus.approved),
      );
      await tester.pumpAndSettle();

      // Each label appears in the jump tabs and again as the section heading.
      expect(find.text('Images'), findsNWidgets(2));
      expect(find.text('Source evidence'), findsNWidgets(2));
    });

    testWidgets('an administrator can change an approved product', (
      tester,
    ) async {
      // `private.can_edit_product` has always allowed this; only the client
      // refused, so the console's own "Edit directly" landed on a lock.
      await tester.pumpWidget(
        const _Harness(
          status: ProductWorkflowStatus.approved,
          role: AccountRole.administrator,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('This product is locked'), findsNothing);
      expect(find.text('Save draft'), findsOneWidget);
    });
  });

  group('hiding an image', () {
    testWidgets('the gallery offers hiding, never deleting', (tester) async {
      await tester.pumpWidget(const _Harness());
      await tester.pumpAndSettle();

      expect(find.byTooltip('Hide image'), findsNWidgets(2));
      expect(find.byTooltip('Remove image'), findsNothing);
    });

    testWidgets('a hidden image stays in the list, marked and reversible', (
      tester,
    ) async {
      await tester.pumpWidget(const _Harness());
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byTooltip('Hide image').last);
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Hide image').last);
      await tester.pumpAndSettle();

      expect(find.text('Image 2 of 2 · Full frame · Hidden'), findsOneWidget);
      expect(find.byTooltip('Show image'), findsOneWidget);
    });

    testWidgets('the last visible image cannot be hidden', (tester) async {
      // Hiding it would leave the product with no hero to publish.
      await tester.pumpWidget(const _Harness(media: [_first]));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byTooltip('Hide image'));
      await tester.pumpAndSettle();
      final button = tester.widget<IconButton>(
        find.ancestor(
          of: find.byIcon(Icons.visibility_outlined),
          matching: find.byType(IconButton),
        ),
      );
      expect(button.onPressed, isNull);
    });
  });

  group('governing tags from the product', () {
    testWidgets('a curator is offered selection only', (tester) async {
      await tester.pumpWidget(const _Harness());
      await tester.pumpAndSettle();

      expect(find.text('New tag'), findsNothing);
    });

    testWidgets('an administrator can add one without leaving', (tester) async {
      await tester.pumpWidget(const _Harness(role: AccountRole.administrator));
      await tester.pumpAndSettle();

      expect(find.text('New tag'), findsOneWidget);
      expect(find.text('Add tag'), findsOneWidget);
    });
  });
}

class _Harness extends StatelessWidget {
  const _Harness({
    this.media = const [_first, _second],
    this.status = ProductWorkflowStatus.draft,
    this.role = AccountRole.curator,
  });

  final List<CuratorMedia> media;
  final ProductWorkflowStatus status;
  final AccountRole role;

  ProductEditorData get _data => (
    product: CuratorProduct(
      id: '11111111-1111-4111-8111-111111111111',
      slug: 'copper-lamp-1005',
      status: status,
      titleAr: 'مصباح نحاسي',
      descriptionAr: 'وصف',
      editorialReasonAr: 'اختير لجودة الإضاءة',
      pros: const <String>[],
      cons: const <String>[],
      useCases: const <String>[],
      editorRevision: 2,
      aliProductId: '1005',
      sourceUrl: 'https://www.aliexpress.com/item/1005.html',
      categoryId: 'c1',
      updatedAt: DateTime(2026, 8, 8),
    ),
    templateFields: const <TemplateField>[],
    specs: const <String, Object?>{},
    media: media,
    tags: const <ProductTag>[],
    selectedTagIds: const <String>{},
    translations: const <String, ProductTranslation>{},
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
        imageEditRepositoryProvider.overrideWithValue(null),
        accountProfileProvider.overrideWith(
          (ref) async => AccountProfile(
            id: 'u1',
            email: 'tester@lookta.test',
            displayName: 'Tester',
            role: role,
            isActive: true,
          ),
        ),
        ownedProductProvider.overrideWith((ref, productId) => _data),
      ],
      child: MaterialApp(
        theme: LooktaTheme.light,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: ProductEditorPage(
            productId: '11111111-1111-4111-8111-111111111111',
          ),
        ),
      ),
    );
  }
}
