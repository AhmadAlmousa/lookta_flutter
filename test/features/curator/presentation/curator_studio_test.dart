import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/app/app_config.dart';
import 'package:lookta/app/theme/lookta_theme.dart';
import 'package:lookta/features/auth/application/auth_controller.dart';
import 'package:lookta/features/auth/domain/app_user.dart';
import 'package:lookta/features/curator/application/curator_providers.dart';
import 'package:lookta/features/curator/domain/curator_models.dart';
import 'package:lookta/features/curator/presentation/curator_dashboard.dart';
import 'package:lookta/features/curator/presentation/my_products_page.dart';
import 'package:lookta/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

const _curator = AppUser(id: 'curator-1', email: 'curator@lookta.test');

CuratorProduct _product({
  required String id,
  required ProductWorkflowStatus status,
  String title = 'مصباح نحاسي',
  String description = 'وصف',
  String reason = 'سبب',
  String? rejectionNote,
}) => CuratorProduct(
  id: id,
  slug: 'lamp-$id',
  status: status,
  titleAr: title,
  descriptionAr: description,
  editorialReasonAr: reason,
  pros: const <String>[],
  cons: const <String>[],
  useCases: const <String>[],
  editorRevision: 2,
  aliProductId: '1005$id',
  sourceUrl: 'https://www.aliexpress.com/item/1005$id.html',
  categoryId: 'c1',
  updatedAt: DateTime(2026, 7, 27),
  rejectionNote: rejectionNote,
);

void main() {
  group('Curator dashboard', () {
    testWidgets('a curator with no products is told where to start', (
      tester,
    ) async {
      await tester.pumpWidget(const _Harness(child: CuratorDashboard()));
      await tester.pumpAndSettle();

      expect(find.text('No products yet'), findsOneWidget);
    });

    testWidgets('workload counters name every status in words', (tester) async {
      await tester.pumpWidget(
        _Harness(
          products: <CuratorProduct>[
            _product(id: '1', status: ProductWorkflowStatus.draft),
            _product(id: '2', status: ProductWorkflowStatus.pending),
          ],
          child: const CuratorDashboard(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Drafts'), findsWidgets);
      expect(find.text('Awaiting review'), findsWidgets);
      expect(find.text('Returned to you'), findsWidgets);
    });

    testWidgets('returned work is listed before an untouched draft', (
      tester,
    ) async {
      await tester.pumpWidget(
        _Harness(
          products: <CuratorProduct>[
            _product(
              id: '1',
              status: ProductWorkflowStatus.draft,
              title: 'مسودة',
            ),
            _product(
              id: '2',
              status: ProductWorkflowStatus.rejected,
              title: 'مرفوض',
              rejectionNote: 'Add a sharper rationale.',
            ),
          ],
          child: const CuratorDashboard(),
        ),
      );
      await tester.pumpAndSettle();

      final rejected = tester.getTopLeft(find.text('مرفوض')).dy;
      final draft = tester.getTopLeft(find.text('مسودة')).dy;
      expect(rejected, lessThan(draft));
      expect(find.text('Add a sharper rationale.'), findsOneWidget);
    });
  });

  group('My products', () {
    testWidgets('a submitted product offers no editor', (tester) async {
      await tester.pumpWidget(
        _Harness(
          products: <CuratorProduct>[
            _product(id: '1', status: ProductWorkflowStatus.pending),
          ],
          child: const MyProductsPage(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Open editor'), findsNothing);
      expect(
        find.textContaining('Editing reopens only if an administrator'),
        findsOneWidget,
      );
    });

    testWidgets('an incomplete draft states what is missing', (tester) async {
      await tester.pumpWidget(
        _Harness(
          products: <CuratorProduct>[
            _product(
              id: '1',
              status: ProductWorkflowStatus.draft,
              description: '',
              reason: '   ',
            ),
          ],
          child: const MyProductsPage(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('Add an Arabic description.'), findsOneWidget);
      expect(find.text('Open editor'), findsOneWidget);
    });

    testWidgets('a status filter narrows the list to that status', (
      tester,
    ) async {
      await tester.pumpWidget(
        _Harness(
          products: <CuratorProduct>[
            _product(
              id: '1',
              status: ProductWorkflowStatus.draft,
              title: 'مسودة',
            ),
            _product(
              id: '2',
              status: ProductWorkflowStatus.approved,
              title: 'منشور',
            ),
          ],
          child: const MyProductsPage(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('منشور'), findsOneWidget);
      await tester.tap(find.text('Drafts · 1'));
      await tester.pumpAndSettle();

      expect(find.text('مسودة'), findsOneWidget);
      expect(find.text('منشور'), findsNothing);
    });

    testWidgets('a search that matches nothing says so', (tester) async {
      await tester.pumpWidget(
        _Harness(
          products: <CuratorProduct>[
            _product(id: '1', status: ProductWorkflowStatus.draft),
          ],
          child: const MyProductsPage(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'nothing-matches-this');
      await tester.pumpAndSettle();

      expect(find.text('No products match this filter.'), findsOneWidget);
    });
  });
}

class _Harness extends StatelessWidget {
  const _Harness({
    required this.child,
    this.products = const <CuratorProduct>[],
  });

  final Widget child;
  final List<CuratorProduct> products;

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
        authControllerProvider.overrideWith(() => _FakeAuthController()),
        ownedProductsProvider.overrideWith((ref) => products),
      ],
      child: MaterialApp(
        theme: LooktaTheme.light,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: child),
      ),
    );
  }
}

class _FakeAuthController extends AuthController {
  @override
  AppUser? build() => _curator;
}
