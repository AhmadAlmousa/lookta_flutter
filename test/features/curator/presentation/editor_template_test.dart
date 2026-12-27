import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lookta/app/app_config.dart';
import 'package:lookta/app/theme/lookta_theme.dart';
import 'package:lookta/features/account/application/account_providers.dart';
import 'package:lookta/features/account/domain/account_profile.dart';
import 'package:lookta/features/catalog/application/discovery_providers.dart';
import 'package:lookta/features/catalog/domain/catalog_item.dart';
import 'package:lookta/features/catalog/domain/discovery_models.dart';
import 'package:lookta/features/curator/application/curator_providers.dart';
import 'package:lookta/features/curator/domain/curator_models.dart';
import 'package:lookta/features/curator/presentation/product_editor_page.dart';
import 'package:lookta/features/operations/application/ai_provider.dart';
import 'package:lookta/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../integration_test/harness/fake_curator.dart';

const _headphones = 'category-headphones';
const _kettles = 'category-kettles';

/// The category the editor shows and the template the server judges by.
///
/// These are two reads of the same thing and they can disagree: the editor
/// asks the category which template is live, while the product carries the one
/// it adopted at its last save. Everything here is about what happens when
/// they part company.
void main() {
  late FakeCuratorRepository curator;
  late CuratorProduct product;

  setUp(() async {
    curator = FakeCuratorRepository();
    product = await curator.createDraft(
      slug: 'quiet-headphones-1005',
      categoryId: _headphones,
      titleAr: 'سماعات',
      aliProductId: '1005',
      sourceUrl: 'https://www.aliexpress.com/item/1005.html',
      media: [Uri.parse('https://ae01.alicdn.com/kf/a.jpg')],
    );
    await curator.saveDraft(
      productId: product.id,
      expectedRevision: product.editorRevision,
      patch: <String, Object?>{
        'description_ar': 'وصف',
        'editorial_reason_ar': 'اختير لجودة الصوت',
      },
    );
  });

  testWidgets('a template activated after the import is adopted, not skipped', (
    tester,
  ) async {
    // The reported failure, in the order it happened: the editor is opened on
    // a product whose category has no live template, an administrator
    // activates one, and the curator submits without reloading. The save
    // adopts the new template — and the submission behind it was refused for
    // specifications the editor had never shown anybody, while the panel above
    // still said there was no template at all.
    await tester.pumpWidget(_Harness(curator: curator, productId: product.id));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'This category has no specification template yet, so there is '
        'nothing to fill in.',
      ),
      findsOneWidget,
    );

    curator.addTemplateField(
      templateId: curator.addTemplate(_headphones),
      fieldKey: 'loudness',
      label: 'Loudness',
      isRequired: true,
    );
    await _submit(tester);

    expect(
      find.textContaining('This category now has a specification template'),
      findsOneWidget,
    );
    // The save landed, and the reload it forced shows what is now being asked.
    expect(find.text('Loudness'), findsOneWidget);
  });

  testWidgets('an unchanged template lets the submission through', (
    tester,
  ) async {
    await tester.pumpWidget(_Harness(curator: curator, productId: product.id));
    await tester.pumpAndSettle();

    await _submit(tester);

    final submitted = await curator.fetchProduct(product.id);
    expect(submitted.status, ProductWorkflowStatus.pending);
  });

  testWidgets('the category is offered as a change, behind a confirmation', (
    tester,
  ) async {
    curator.addTemplateField(
      templateId: curator.addTemplate(_kettles),
      fieldKey: 'capacity',
      label: 'Capacity',
    );

    await tester.pumpWidget(_Harness(curator: curator, productId: product.id));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Specifications'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownButtonFormField<String>).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kettles').last);
    await tester.pumpAndSettle();

    expect(find.text('Move to another category?'), findsOneWidget);
    // Dismissing leaves the product exactly where it was.
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect((await curator.fetchProduct(product.id)).categoryId, _headphones);

    await tester.tap(find.byType(DropdownButtonFormField<String>).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kettles').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Move product'));
    await tester.pumpAndSettle();

    expect((await curator.fetchProduct(product.id)).categoryId, _kettles);
    expect(find.text('Capacity'), findsOneWidget);
  });
}

/// Presses Submit and clears the quality warnings it always asks about.
///
/// These drafts carry no tags, one image and no translations, which is three
/// warnings — none of them blocking, all of them named once before a reviewer
/// sees the product.
Future<void> _submit(WidgetTester tester) async {
  await tester.ensureVisible(find.text('Submit for review'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Submit for review'));
  await tester.pumpAndSettle();
  if (find.text('Submit anyway').evaluate().isNotEmpty) {
    await tester.tap(find.text('Submit anyway'));
    await tester.pumpAndSettle();
  }
}

class _Harness extends StatelessWidget {
  const _Harness({required this.curator, required this.productId});

  final FakeCuratorRepository curator;
  final String productId;

  static const _discovery = HomeDiscovery(
    categories: [
      DiscoveryCategory(
        id: _headphones,
        slug: 'headphones',
        name: 'Headphones',
        description: '',
        emoji: null,
        productCount: 0,
      ),
      DiscoveryCategory(
        id: _kettles,
        slug: 'kettles',
        name: 'Kettles',
        description: '',
        emoji: null,
        productCount: 0,
      ),
    ],
    sections: <DiscoverySection>[],
    trending: <CatalogItem>[],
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
        curatorRepositoryProvider.overrideWithValue(curator),
        homeDiscoveryProvider.overrideWith((ref) async => _discovery),
        accountProfileProvider.overrideWith(
          (ref) async => const AccountProfile(
            id: 'user-curator',
            email: 'curator@lookta.test',
            displayName: 'Curator',
            role: AccountRole.curator,
            isActive: true,
          ),
        ),
      ],
      // Routed rather than a bare `home`: a successful submission leaves the
      // editor, and `context.canPop()` needs a GoRouter to answer.
      child: MaterialApp.router(
        theme: LooktaTheme.light,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: GoRouter(
          routes: [
            GoRoute(
              path: '/',
              builder: (context, state) => MediaQuery(
                data: const MediaQueryData(disableAnimations: true),
                child: ProductEditorPage(productId: productId),
              ),
            ),
            GoRoute(
              path: '/curator/products',
              builder: (context, state) => const Scaffold(body: Text('Left')),
            ),
          ],
        ),
      ),
    );
  }
}
