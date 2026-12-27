import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/app/app_config.dart';
import 'package:lookta/app/theme/lookta_theme.dart';
import 'package:lookta/features/admin/application/admin_providers.dart';
import 'package:lookta/features/admin/data/admin_repository.dart';
import 'package:lookta/features/admin/domain/shop_analytics.dart';
import 'package:lookta/features/admin/presentation/admin_shop_analytics_page.dart';
import 'package:lookta/features/auth/application/auth_controller.dart';
import 'package:lookta/features/auth/domain/app_user.dart';
import 'package:lookta/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

const _operator = AppUser(id: 'user-1', email: 'admin@lookta.test');

ShopAnalytics _analytics({
  List<Map<String, Object?>> shops = const [],
  int withoutShop = 0,
}) => ShopAnalytics.fromJson(<String, Object?>{
  'window_days': 30,
  'since': '2026-07-06T00:00:00Z',
  'shop_count': shops.length,
  'truncated': false,
  'products_without_shop': withoutShop,
  'commission': <String, Object?>{
    'available': false,
    'reason': 'not_stored',
    'rates': const <Object?>[
      {'name': 'commission_rate', 'value': null, 'reason': 'not_stored'},
      {
        'name': 'relevant_market_commission_rate',
        'value': null,
        'reason': 'not_stored',
      },
      {
        'name': 'hot_product_commission_rate',
        'value': null,
        'reason': 'not_stored',
      },
    ],
  },
  'shops': shops,
});

Map<String, Object?> _shop({
  String name = 'Luxus Store',
  Object? orders30d = 42,
  String? demandReason,
}) => <String, Object?>{
  'shop_name': name,
  'product_count': 3,
  'approved_count': 2,
  'added_in_window': 1,
  'drift_count': 0,
  'orders_30d': orders30d,
  'products_with_orders': orders30d == null ? 0 : 3,
  'demand_reason': demandReason,
  'feedback_percent': 88.1,
  'feedback_reason': null,
  'lowest_price': const <Object?>[
    {'currency_code': 'USD', 'amount': '6.92'},
  ],
  'highest_price': const <Object?>[
    {'currency_code': 'USD', 'amount': '35.83'},
  ],
  'catalogue_value': const <Object?>[
    {'currency_code': 'USD', 'amount': '62.05'},
  ],
};

void main() {
  group('Shop analytics', () {
    testWidgets('the three commission rates refuse rather than show zero', (
      tester,
    ) async {
      await tester.pumpWidget(
        _Harness(analytics: _analytics(shops: [_shop()])),
      );
      await tester.pumpAndSettle();

      // All three are named and present as absences. Dropping them would let
      // a reader assume the question was never asked.
      expect(find.text('Standard rate'), findsOneWidget);
      expect(find.text('Relevant-market rate'), findsOneWidget);
      expect(find.text('Hot-product rate'), findsOneWidget);
      expect(find.text('Not stored'), findsNWidgets(3));
      // And never as a rate of zero, which would say the shop pays nothing.
      expect(find.text('0.00%'), findsNothing);
      expect(
        find.textContaining('No commission rate is stored anywhere'),
        findsOneWidget,
      );
    });

    testWidgets('it says why the rates are three figures and not one', (
      tester,
    ) async {
      await tester.pumpWidget(
        _Harness(analytics: _analytics(shops: [_shop()])),
      );
      await tester.pumpAndSettle();

      expect(
        find.textContaining('the hot-product rate is never the effective rate'),
        findsOneWidget,
      );
    });

    testWidgets('a shop renders its real prices and demand', (tester) async {
      await tester.pumpWidget(
        _Harness(analytics: _analytics(shops: [_shop()])),
      );
      await tester.pumpAndSettle();

      expect(find.text('Luxus Store'), findsOneWidget);
      expect(find.text('42'), findsOneWidget);
      expect(find.text('6.92 USD'), findsOneWidget);
      expect(find.text('62.05 USD'), findsOneWidget);
    });

    testWidgets('an unmeasured shop says so instead of showing zero', (
      tester,
    ) async {
      await tester.pumpWidget(
        _Harness(
          analytics: _analytics(
            shops: [_shop(orders30d: null, demandReason: 'no_order_readings')],
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Not measured'), findsOneWidget);
    });

    testWidgets('products with no shop are counted and explained', (
      tester,
    ) async {
      await tester.pumpWidget(
        _Harness(analytics: _analytics(shops: [_shop()], withoutShop: 4)),
      );
      await tester.pumpAndSettle();

      expect(find.text('4'), findsOneWidget);
      expect(find.textContaining('counted but not grouped'), findsOneWidget);
    });

    testWidgets('an empty catalogue still states the commission refusal', (
      tester,
    ) async {
      await tester.pumpWidget(_Harness(analytics: _analytics()));
      await tester.pumpAndSettle();

      expect(find.text('No shops to group by'), findsOneWidget);
      // The refusal is a property of the database, not of the rows, so it
      // stays on screen even when there is nothing to group.
      expect(find.text('Not stored'), findsNWidgets(3));
    });
  });
}

class _Harness extends StatelessWidget {
  const _Harness({required this.analytics});

  final ShopAnalytics analytics;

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
        adminRepositoryProvider.overrideWithValue(_FakeAdminRepository()),
        shopAnalyticsProvider.overrideWith((ref) => analytics),
      ],
      child: MaterialApp(
        locale: const Locale('en'),
        theme: LooktaTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: AdminShopAnalyticsPage()),
      ),
    );
  }
}

class _FakeAuthController extends AuthController {
  @override
  AppUser? build() => _operator;
}

class _FakeAdminRepository implements AdminRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName} is not faked');
}
