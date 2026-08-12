import 'package:checks/checks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/app/app_config.dart';
import 'package:lookta/app/theme/lookta_theme.dart';
import 'package:lookta/features/admin/application/admin_providers.dart';
import 'package:lookta/features/admin/data/admin_repository.dart';
import 'package:lookta/features/admin/domain/catalog_governance_models.dart';
import 'package:lookta/features/admin/presentation/catalog_categories_page.dart';
import 'package:lookta/features/auth/application/auth_controller.dart';
import 'package:lookta/features/auth/domain/app_user.dart';
import 'package:lookta/l10n/generated/app_localizations.dart';

const _administrator = AppUser(id: 'admin-1', email: 'admin@lookta.test');

const _lighting = CatalogCategory(
  id: 'category-lighting',
  slug: 'lighting',
  defaultName: 'Lighting',
  sortOrder: 0,
  isVisible: true,
  translations: <String, String>{'en': 'Lighting'},
);

/// A category named the way the live catalogue names them: in Arabic.
const _home = CatalogCategory(
  id: 'category-home',
  slug: 'almnzl',
  defaultName: 'المنزل',
  sortOrder: 0,
  isVisible: true,
);

const _kitchen = CatalogCategory(
  id: 'category-kitchen',
  slug: 'kitchen',
  defaultName: 'Kitchen',
  sortOrder: 1,
  isVisible: true,
);

void main() {
  group('Category dialog', () {
    testWidgets('Save stays disabled until a name is typed', (tester) async {
      await tester.pumpWidget(
        _Harness(repository: _FakeAdminRepository(), categories: const []),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Add category'));
      await tester.pumpAndSettle();

      FilledButton save() => tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Save'),
      );
      expect(save().onPressed, isNull);

      await tester.enterText(find.widgetWithText(TextField, 'Name'), 'Lamps');
      await tester.pump();

      expect(save().onPressed, isNotNull);
    });

    testWidgets('creating writes the Arabic name, slug, and English name', (
      tester,
    ) async {
      final repository = _FakeAdminRepository();
      await tester.pumpWidget(
        _Harness(repository: repository, categories: const [_lighting]),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Add category'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextField, 'Name'),
        'Warm Brass Lamps',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Name (English)'),
        'Warm Brass Lamps EN',
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await tester.pumpAndSettle();

      check(repository.created.single.name).equals('Warm Brass Lamps');
      // The English name is the address, not the primary one: it is the one
      // already written in the alphabet a URL is made of.
      check(repository.created.single.slug).equals('warm-brass-lamps-en');
      check(repository.translated.single.categoryId).equals('new-category-id');
      check(repository.translated.single.name).equals('Warm Brass Lamps EN');
    });

    testWidgets('creating derives the slug; editing still offers the field', (
      tester,
    ) async {
      // A new category has no shared URL to preserve, so the address is
      // derived and shown rather than asked for. An existing one does, and
      // changing it is a deliberate act that needs the field.
      await tester.pumpWidget(
        _Harness(
          repository: _FakeAdminRepository(),
          categories: const [_lighting],
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Add category'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(TextField, 'Slug'), findsNothing);

      await tester.enterText(
        find.widgetWithText(TextField, 'Name (English)'),
        'Warm Brass Lamps',
      );
      await tester.pump();
      expect(find.text('Public slug: warm-brass-lamps'), findsOneWidget);

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.edit_outlined).first);
      await tester.pumpAndSettle();
      expect(find.widgetWithText(TextField, 'Slug'), findsOneWidget);
    });

    testWidgets('an Arabic name gets a slug of its own, not a shared one', (
      tester,
    ) async {
      // The bug this covers: every Arabic name reduced to the same fallback,
      // so the first category saved and the second collided on the unique
      // index. A category with no English name yet still has to get an
      // address of its own.
      final repository = _FakeAdminRepository();
      await tester.pumpWidget(
        _Harness(repository: repository, categories: const [_home]),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Add category'));
      await tester.pumpAndSettle();
      await tester.enterText(find.widgetWithText(TextField, 'Name'), 'المطبخ');
      await tester.pump();

      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await tester.pumpAndSettle();

      final slug = repository.created.single.slug;
      check(slug).not((it) => it.equals(_home.slug));
      check(slug).not((it) => it.equals('item'));
    });

    testWidgets('a name whose address is taken is given a distinct one', (
      tester,
    ) async {
      // Nothing to refuse when creating: the address is derived, and a name
      // that reduces onto an existing slug is settled before the write rather
      // than reported afterwards as a collision the administrator never saw.
      final repository = _FakeAdminRepository();
      await tester.pumpWidget(
        _Harness(repository: repository, categories: const [_lighting]),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Add category'));
      await tester.pumpAndSettle();
      await tester.enterText(find.widgetWithText(TextField, 'Name'), 'Lamps');
      await tester.enterText(
        find.widgetWithText(TextField, 'Name (English)'),
        _lighting.slug,
      );
      await tester.pump();

      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await tester.pumpAndSettle();

      check(repository.created.single.slug).equals('${_lighting.slug}-2');
    });

    testWidgets('editing onto a taken slug blocks Save and says so', (
      tester,
    ) async {
      await tester.pumpWidget(
        _Harness(
          repository: _FakeAdminRepository(),
          categories: const [_lighting, _kitchen],
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.edit_outlined).first);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextField, 'Slug'),
        _kitchen.slug,
      );
      await tester.pump();

      expect(
        find.text('Another category already uses this address.'),
        findsOne,
      );
      check(
        tester
            .widget<FilledButton>(find.widgetWithText(FilledButton, 'Save'))
            .onPressed,
      ).isNull();
    });

    testWidgets('the parent dropdown defaults to "No parent" for a new one', (
      tester,
    ) async {
      // Regression coverage for the missing `value: null`: a mismatched
      // dropdown value throws during layout, so simply opening the dialog
      // without a selected parent is enough to catch it.
      await tester.pumpWidget(
        _Harness(
          repository: _FakeAdminRepository(),
          categories: const [_lighting, _kitchen],
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Add category'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('No parent'), findsOneWidget);
    });

    testWidgets('the add action offers every loaded category as a parent', (
      tester,
    ) async {
      // Regression coverage: the add button used to pass a hardcoded empty
      // list here, so a new category could never be placed under an existing
      // one no matter how many the page had already loaded.
      await tester.pumpWidget(
        _Harness(
          repository: _FakeAdminRepository(),
          categories: const [_lighting, _kitchen],
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Add category'));
      await tester.pumpAndSettle();

      // `DropdownButtonFormField` builds every item up front (offstage,
      // for sizing) even while closed, so each name being findable once
      // here is already proof it was offered as a parent.
      expect(find.text('Lighting'), findsOneWidget);
      expect(find.text('Kitchen'), findsOneWidget);
    });
  });

  group('Category list', () {
    testWidgets('renders every category with its English name beside it', (
      tester,
    ) async {
      await tester.pumpWidget(
        _Harness(
          repository: _FakeAdminRepository(),
          categories: const [_lighting, _kitchen],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Lighting'), findsOneWidget);
      expect(find.textContaining('Lighting'), findsWidgets);
      expect(find.textContaining('kitchen'), findsOneWidget);
    });
  });
}

class _Harness extends StatelessWidget {
  const _Harness({required this.repository, required this.categories});

  final AdminRepository repository;
  final List<CatalogCategory> categories;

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
        adminCategoriesProvider.overrideWith((ref) => categories),
      ],
      child: MaterialApp(
        locale: const Locale('en'),
        theme: LooktaTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: CatalogCategoriesPage()),
      ),
    );
  }
}

class _FakeAuthController extends AuthController {
  @override
  AppUser? build() => _administrator;
}

class _FakeAdminRepository implements AdminRepository {
  final List<({String name, String slug, String? parentId})> created =
      <({String name, String slug, String? parentId})>[];
  final List<({String categoryId, String? name})> translated =
      <({String categoryId, String? name})>[];

  @override
  Future<String> createCategory({
    required String name,
    required String slug,
    String? parentId,
    String? emoji,
    int sortOrder = 0,
  }) async {
    created.add((name: name, slug: slug, parentId: parentId));
    return 'new-category-id';
  }

  @override
  Future<void> saveCategoryTranslation(String categoryId, String? name) async {
    translated.add((categoryId: categoryId, name: name));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName} is not faked');
}
