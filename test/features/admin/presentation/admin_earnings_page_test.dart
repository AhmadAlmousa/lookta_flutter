import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/app/app_config.dart';
import 'package:lookta/app/theme/lookta_theme.dart';
import 'package:lookta/features/admin/application/admin_providers.dart';
import 'package:lookta/features/admin/data/admin_repository.dart';
import 'package:lookta/features/admin/domain/admin_models.dart';
import 'package:lookta/features/admin/domain/earnings_models.dart';
import 'package:lookta/features/admin/presentation/admin_earnings_page.dart';
import 'package:lookta/features/auth/application/auth_controller.dart';
import 'package:lookta/features/auth/domain/app_user.dart';
import 'package:lookta/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

const _administrator = AppUser(id: 'admin-1', email: 'admin@lookta.test');

Map<String, Object?> _amount(String code, String value) => <String, Object?>{
  'currency_code': code,
  'amount': value,
};

AffiliateEarnings _earned() => AffiliateEarnings.fromJson(<String, Object?>{
  'window_days': 365,
  'totals': <String, Object?>{
    'orders': 4,
    'settled_orders': 1,
    'invalid_orders': 2,
    'paid_amount': <Object?>[
      _amount('USD', '120.00'),
      _amount('SAR', '300.50'),
    ],
    'estimated_commission': <Object?>[_amount('USD', '12.30')],
    'settled_commission': <Object?>[_amount('SAR', '30.00')],
  },
  'monthly': <Object?>[
    <String, Object?>{
      'month': '2026-08',
      'orders': 3,
      'commission': <Object?>[_amount('USD', '12.30')],
    },
  ],
  'top_products': <Object?>[
    <String, Object?>{
      'id': 'product-1',
      'name': 'مصباح نحاسي',
      'orders': 3,
      'commission': <Object?>[_amount('USD', '12.30')],
    },
  ],
  'top_curators': <Object?>[
    <String, Object?>{
      'id': 'curator-1',
      'name': 'Nadia',
      'orders': 3,
      'commission': <Object?>[_amount('USD', '12.30')],
    },
  ],
});

AffiliateFunnel _funnel({int impressions = 0}) =>
    AffiliateFunnel.fromJson(<String, Object?>{
      'impressions': impressions,
      'affiliate_clicks': 0,
      'orders': 0,
      'attributed_orders': 0,
      'attribution_available': false,
    });

void main() {
  group('Administrator earnings', () {
    testWidgets('an empty window says why it is empty, not zero', (
      tester,
    ) async {
      await tester.pumpWidget(
        _Harness(
          repository: _FakeAdminRepository(
            earnings: AffiliateEarnings.fromJson(null),
            funnel: _funnel(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('No orders recorded yet'), findsOneWidget);
      expect(
        find.text('Commissions appear here after the next order pull.'),
        findsOneWidget,
      );
      // The six figures are absent entirely rather than drawn as zeroes.
      expect(find.text('Paid (GMV)'), findsNothing);
      expect(find.text('Settled commission'), findsNothing);
    });

    testWidgets('the six figures report counts and per-currency money', (
      tester,
    ) async {
      await tester.pumpWidget(
        _Harness(
          repository: _FakeAdminRepository(
            earnings: _earned(),
            funnel: _funnel(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Orders'), findsWidgets);
      expect(find.text('Settled'), findsWidgets);
      expect(find.text('Invalid'), findsWidgets);
      expect(find.text('Paid (GMV)'), findsOneWidget);
      expect(find.text('Estimated commission'), findsOneWidget);
      expect(find.text('Settled commission'), findsOneWidget);

      // Two currencies are two figures. Never their sum, which would be
      // 420.50 of nothing in particular.
      expect(find.text('120.00 USD'), findsOneWidget);
      expect(find.text('300.50 SAR'), findsOneWidget);
      expect(find.textContaining('420.5'), findsNothing);
    });

    testWidgets('a month and both ranked lists name what they earned', (
      tester,
    ) async {
      await tester.pumpWidget(
        _Harness(
          repository: _FakeAdminRepository(
            earnings: _earned(),
            funnel: _funnel(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('2026-08'), findsOneWidget);
      expect(find.text('مصباح نحاسي'), findsOneWidget);
      expect(find.text('Nadia'), findsOneWidget);
      expect(find.text('3 orders'), findsWidgets);
    });

    testWidgets('an unmeasurable attribution is named, not shown as zero', (
      tester,
    ) async {
      await tester.pumpWidget(
        _Harness(
          repository: _FakeAdminRepository(
            earnings: _earned(),
            funnel: _funnel(impressions: 40),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Attributed orders'), findsNothing);
      expect(
        find.textContaining('every affiliate link shares one tracking id'),
        findsOneWidget,
      );
    });

    testWidgets('a measured attribution shows its orders and commission', (
      tester,
    ) async {
      await tester.pumpWidget(
        _Harness(
          repository: _FakeAdminRepository(
            earnings: _earned(),
            funnel: AffiliateFunnel.fromJson(<String, Object?>{
              'impressions': 40,
              'orders': 3,
              'attributed_orders': 2,
              'attribution_available': true,
              'attributed_commission': <Object?>[_amount('USD', '4.00')],
            }),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Attributed orders'), findsOneWidget);
      expect(find.text('4.00 USD'), findsOneWidget);
      expect(
        find.textContaining('every affiliate link shares one tracking id'),
        findsNothing,
      );
    });

    testWidgets('pulling orders reports what it pulled and saved', (
      tester,
    ) async {
      await tester.pumpWidget(
        _Harness(
          repository: _FakeAdminRepository(
            earnings: _earned(),
            funnel: _funnel(),
            aliOrders: const JobRunResult(
              jobRunId: 'run-1',
              status: JobRunStatus.succeeded,
              scannedCount: 12,
              changedCount: 9,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Pull latest orders'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Pull latest orders'));
      await tester.pumpAndSettle();

      expect(find.text('Pulled 12, saved 9 orders.'), findsOneWidget);
    });
  });
}

class _Harness extends StatelessWidget {
  const _Harness({required this.repository});

  final AdminRepository repository;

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
      ],
      child: MaterialApp(
        theme: LooktaTheme.light,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: AdminEarningsPage()),
      ),
    );
  }
}

class _FakeAuthController extends AuthController {
  @override
  AppUser? build() => _administrator;
}

class _FakeAdminRepository implements AdminRepository {
  _FakeAdminRepository({
    required this.earnings,
    required this.funnel,
    this.aliOrders,
  });

  final AffiliateEarnings earnings;
  final AffiliateFunnel funnel;
  final JobRunResult? aliOrders;

  @override
  Future<AffiliateEarnings> fetchAffiliateEarnings({int days = 365}) async =>
      earnings;

  @override
  Future<AffiliateFunnel> fetchAffiliateFunnel({int days = 365}) async =>
      funnel;

  @override
  Future<JobRunResult> runAliOrdersSync() async => aliOrders!;

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName} is not faked');
}
