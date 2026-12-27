import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/app/app_config.dart';
import 'package:lookta/app/theme/lookta_theme.dart';
import 'package:lookta/features/admin/application/admin_providers.dart';
import 'package:lookta/features/admin/domain/admin_models.dart';
import 'package:lookta/features/admin/presentation/admin_dashboard.dart';
import 'package:lookta/features/admin/presentation/admin_products_page.dart';
import 'package:lookta/features/admin/presentation/admin_users_page.dart';
import 'package:lookta/features/auth/application/auth_controller.dart';
import 'package:lookta/features/auth/domain/app_user.dart';
import 'package:lookta/features/curator/domain/curator_models.dart';
import 'package:lookta/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

const _administrator = AppUser(id: 'admin-1', email: 'admin@lookta.test');

AdminProduct _product({
  required String id,
  required ProductWorkflowStatus status,
  String title = 'مصباح نحاسي',
  String owner = 'Nada',
}) => AdminProduct(
  id: id,
  slug: 'lamp-$id',
  status: status,
  titleAr: title,
  ownerId: 'curator-1',
  ownerName: owner,
  categoryName: 'Lighting',
  updatedAt: DateTime(2026, 7, 28),
  isPinned: false,
  hasDrift: false,
  submittedAt: DateTime(2026, 7, 28, 6),
);

AdminOverview _overview({int pending = 0, int gaps = 0}) =>
    AdminOverview.fromJson(<String, Object?>{
      'product_status_counts': <String, Object?>{
        'approved': 12,
        'pending': pending,
      },
      'active_role_counts': <String, Object?>{'administrator': 1},
      'category_without_template_count': gaps,
      'oldest_pending_at': null,
    });

void main() {
  group('Administrator dashboard', () {
    testWidgets('an empty queue says so instead of showing a bare zero', (
      tester,
    ) async {
      await tester.pumpWidget(const _Harness(child: AdminDashboard()));
      await tester.pumpAndSettle();

      expect(find.text('Nothing to review'), findsOneWidget);
      expect(find.text('No governance gaps right now.'), findsOneWidget);
    });

    testWidgets('a governance gap is named and counted', (tester) async {
      await tester.pumpWidget(
        _Harness(overview: _overview(gaps: 4), child: const AdminDashboard()),
      );
      await tester.pumpAndSettle();

      expect(find.text('Categories with no active template'), findsOneWidget);
      expect(find.text('4'), findsWidgets);
    });

    testWidgets('the review queue names the curator and the wait', (
      tester,
    ) async {
      await tester.pumpWidget(
        _Harness(
          overview: _overview(pending: 1),
          queue: [_product(id: '1', status: ProductWorkflowStatus.pending)],
          child: const AdminDashboard(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('مصباح نحاسي'), findsOneWidget);
      expect(find.textContaining('Nada'), findsOneWidget);
    });
  });

  group('Administrator products', () {
    testWidgets('selecting a product reveals the confirmed bulk actions', (
      tester,
    ) async {
      await tester.pumpWidget(
        _Harness(
          products: [_product(id: '1', status: ProductWorkflowStatus.pending)],
          child: const AdminProductsPage(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('1 selected'), findsNothing);

      await tester.tap(find.byType(Checkbox).first);
      await tester.pumpAndSettle();

      expect(find.text('1 selected'), findsOneWidget);
      expect(find.text('Approve and publish'), findsOneWidget);
      expect(find.text('Return to curator'), findsOneWidget);
    });

    testWidgets('returning a batch without a note is refused before sending', (
      tester,
    ) async {
      await tester.pumpWidget(
        _Harness(
          products: [_product(id: '1', status: ProductWorkflowStatus.pending)],
          child: const AdminProductsPage(),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byType(Checkbox).first);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Return to curator'));
      await tester.pumpAndSettle();

      expect(
        find.text('A note is required before returning a product.'),
        findsOneWidget,
      );
      // No confirmation dialog opened, so nothing could have been sent.
      expect(find.byType(AlertDialog), findsNothing);
    });

    testWidgets('a filter that matches nothing says so', (tester) async {
      await tester.pumpWidget(
        _Harness(
          products: [_product(id: '1', status: ProductWorkflowStatus.approved)],
          child: const AdminProductsPage(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).first, 'nothing-matches');
      await tester.pumpAndSettle();

      expect(find.text('Nothing matches this filter.'), findsOneWidget);
    });
  });

  group('Administrator users', () {
    testWidgets('the signed-in administrator cannot change their own role', (
      tester,
    ) async {
      await tester.pumpWidget(
        _Harness(
          users: [
            AdminUser(
              id: _administrator.id,
              displayName: 'Ahmad',
              role: AppUserRole.administrator,
              isActive: true,
              createdAt: DateTime(2026),
            ),
            AdminUser(
              id: 'curator-1',
              displayName: 'Nada',
              role: AppUserRole.curator,
              isActive: true,
              createdAt: DateTime(2026),
            ),
          ],
          child: const AdminUsersPage(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('This is you'), findsOneWidget);

      final dropdowns = tester
          .widgetList<DropdownButtonFormField<AppUserRole>>(
            find.byType(DropdownButtonFormField<AppUserRole>),
          )
          .toList();
      // The first row is the signed-in administrator: its role control is
      // disabled. The backend refuses it too; this only avoids the round trip.
      expect(dropdowns.first.onChanged, isNull);
      expect(dropdowns.last.onChanged, isNotNull);
    });
  });
}

class _Harness extends StatelessWidget {
  const _Harness({
    required this.child,
    this.overview,
    this.queue = const <AdminProduct>[],
    this.products = const <AdminProduct>[],
    this.users = const <AdminUser>[],
  });

  final Widget child;
  final AdminOverview? overview;
  final List<AdminProduct> queue;
  final List<AdminProduct> products;
  final List<AdminUser> users;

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
        adminOverviewProvider.overrideWith((ref) => overview ?? _overview()),
        reviewQueueProvider.overrideWith((ref) => queue),
        adminProductsProvider.overrideWith((ref, status) => products),
        adminUsersProvider.overrideWith((ref) => users),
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
  AppUser? build() => _administrator;
}
