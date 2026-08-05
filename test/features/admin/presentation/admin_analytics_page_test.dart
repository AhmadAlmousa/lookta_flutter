import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/app/app_config.dart';
import 'package:lookta/app/theme/lookta_theme.dart';
import 'package:lookta/features/admin/application/admin_providers.dart';
import 'package:lookta/features/admin/data/admin_repository.dart';
import 'package:lookta/features/admin/domain/product_analytics.dart';
import 'package:lookta/features/admin/presentation/admin_analytics_page.dart';
import 'package:lookta/features/auth/application/auth_controller.dart';
import 'package:lookta/features/auth/domain/app_user.dart';
import 'package:lookta/l10n/generated/app_localizations.dart';

const _operator = AppUser(id: 'user-1', email: 'admin@lookta.test');

ProductAnalytics _analytics({
  List<Map<String, Object?>> items = const [],
  bool growthAvailable = false,
  String? growthReason = 'no_observations',
}) => ProductAnalytics.fromJson(<String, Object?>{
  'window_days': 30,
  'since': '2026-07-06T00:00:00Z',
  'growth_period': 'month',
  'sort': 'orders_30d',
  'total': items.length,
  'summary': <String, Object?>{
    'tracked_products': items.length,
    'orders_30d': 42,
    'products_with_orders': items.length,
    'attributed_orders': 0,
    'attributed_units': 0,
    'attribution_available': false,
    'attributed_gmv': const <Object?>[],
    'estimated_value': const <Object?>[
      {'currency_code': 'USD', 'amount': '1234.50'},
    ],
    'latest_observed_at': null,
    'observation_count': 0,
    'growth_available': growthAvailable,
    'growth_unavailable_reason': growthReason,
  },
  'items': items,
});

Map<String, Object?> _row({
  String title = 'Wireless headset',
  Object? growthPercent,
  String? growthReason = 'no_observations',
}) => <String, Object?>{
  'id': '00000000-0000-4000-8000-000000000001',
  'slug': 'wireless-headset',
  'title': title,
  'status': 'approved',
  'category_id': null,
  'category_name': 'Audio',
  'parent_category_id': null,
  'parent_category_name': null,
  'hero_image_url': null,
  'source_shop_name': 'Sound Store',
  'orders_30d': 42,
  'growth_percent': growthPercent,
  'growth_reason': growthReason,
  'observations': 0,
  'last_observed_at': null,
  'price': const <Object?>[
    {'currency_code': 'USD', 'amount': '19.90'},
  ],
  'estimated_value': const <Object?>[],
  'top_ship_to_country': null,
};

CountryAnalytics _countries({bool ordersAvailable = false}) =>
    CountryAnalytics.fromJson(<String, Object?>{
      'window_days': 365,
      'since': '2025-08-05T00:00:00Z',
      'selected_country': null,
      'orders_available': ordersAvailable,
      'totals': <String, Object?>{
        'orders': 0,
        'units': 0,
        'product_count': 0,
        'gmv': const <Object?>[],
        'commission': const <Object?>[],
      },
      'countries': const <Object?>[],
      'top_products': const <Object?>[],
    });

OpportunityLeaderboard _leaderboard({List<Object?> items = const []}) =>
    OpportunityLeaderboard.fromJson(<String, Object?>{
      'country_code': 'SA',
      'currency_code': 'SAR',
      'total_components': 6,
      'items': items,
    });

void main() {
  group('Product analytics', () {
    testWidgets('an unmeasured growth is named rather than shown as zero', (
      tester,
    ) async {
      await tester.pumpWidget(_Harness(analytics: _analytics(items: [_row()])));
      await tester.pumpAndSettle();

      expect(find.text('Wireless headset'), findsOneWidget);
      // The load-bearing assertion: no product has a measurable growth
      // figure today, and the row must say so rather than print "0%".
      expect(find.text('0.0%'), findsNothing);
      expect(find.textContaining('Not measured'), findsWidgets);
      // And it names which absence it is: a sync that never ran, rather than
      // a product that never grew.
      expect(
        find.textContaining('the product sync has never run'),
        findsOneWidget,
      );
    });

    testWidgets('a measured growth is shown with its direction', (
      tester,
    ) async {
      await tester.pumpWidget(
        _Harness(
          analytics: _analytics(
            items: [_row(growthPercent: 12.5, growthReason: null)],
            growthAvailable: true,
            growthReason: null,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('+12.5%'), findsOneWidget);
    });

    testWidgets('the estimated value is always labelled an estimate', (
      tester,
    ) async {
      await tester.pumpWidget(_Harness(analytics: _analytics(items: [_row()])));
      await tester.pumpAndSettle();

      expect(find.text('1234.50 USD'), findsOneWidget);
      // It multiplies a price by a provider order count, so it must never
      // read as money anyone actually earned.
      expect(
        find.textContaining('None of this money was settled'),
        findsOneWidget,
      );
    });

    testWidgets('attribution names the missing tracking rather than zero', (
      tester,
    ) async {
      await tester.pumpWidget(_Harness(analytics: _analytics(items: [_row()])));
      await tester.pumpAndSettle();

      expect(
        find.textContaining('one tracking identifier for every product'),
        findsOneWidget,
      );
    });

    testWidgets('an empty catalogue and a filtered-out one differ', (
      tester,
    ) async {
      await tester.pumpWidget(_Harness(analytics: _analytics()));
      await tester.pumpAndSettle();

      expect(find.text('No products yet'), findsOneWidget);
      expect(find.text('Nothing matches these filters'), findsNothing);
    });

    testWidgets('the country view names the job that never ran', (
      tester,
    ) async {
      await tester.pumpWidget(_Harness(analytics: _analytics()));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ChoiceChip, 'Countries'));
      await tester.pumpAndSettle();

      expect(find.text('No orders to break down'), findsOneWidget);
      expect(
        find.textContaining('not a market that never bought'),
        findsOneWidget,
      );
    });

    testWidgets('the country view renders totals once an order exists', (
      tester,
    ) async {
      await tester.pumpWidget(
        _Harness(
          analytics: _analytics(),
          countries: _countries(ordersAvailable: true),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ChoiceChip, 'Countries'));
      await tester.pumpAndSettle();

      // The refusal is conditional on the data, not hard-coded: the same
      // screen shows its totals the moment `ali-orders` has ever run.
      expect(find.text('No orders to break down'), findsNothing);
      expect(find.text('Across every country'), findsOneWidget);
    });

    testWidgets('a partial opportunity score says how much it rests on', (
      tester,
    ) async {
      await tester.pumpWidget(
        _Harness(
          analytics: _analytics(),
          leaderboard: _leaderboard(
            items: [
              <String, Object?>{
                'id': '00000000-0000-4000-8000-000000000001',
                'slug': 'wireless-headset',
                'title': 'Wireless headset',
                'status': 'approved',
                'hero_image_url': null,
                'score': 40.0,
                'measured_components': 2,
                'orders_30d': 42,
                'clicks': null,
                'orders': null,
                'observations': 0,
                'last_observed_at': null,
                'market_observed_at': null,
                'is_available': true,
                'delivery_min_days': null,
                'delivery_max_days': null,
                'commission_percent': null,
                'price': const <Object?>[],
                'shipping': const <Object?>[],
                'components': const <Object?>[
                  {'name': 'demand', 'value': 80.0, 'reason': null},
                  {
                    'name': 'momentum',
                    'value': null,
                    'reason': 'no_observations',
                  },
                  {
                    'name': 'monetization',
                    'value': null,
                    'reason': 'not_stored',
                  },
                  {
                    'name': 'conversion',
                    'value': null,
                    'reason': 'no_attribution',
                  },
                  {'name': 'market_fit', 'value': 100.0, 'reason': null},
                  {
                    'name': 'stability',
                    'value': null,
                    'reason': 'no_observations',
                  },
                ],
              },
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ChoiceChip, 'Opportunities'));
      await tester.pumpAndSettle();

      expect(find.text('40.0'), findsOneWidget);
      // A score out of six where only two components could be measured is a
      // different claim from a score out of six, and the number alone lies.
      expect(find.text('2 of 6 components measured'), findsOneWidget);
      expect(find.text('Scored for SA, priced in SAR.'), findsOneWidget);
    });
  });
}

class _Harness extends StatelessWidget {
  const _Harness({required this.analytics, this.countries, this.leaderboard});

  final ProductAnalytics analytics;
  final CountryAnalytics? countries;
  final OpportunityLeaderboard? leaderboard;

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
        productAnalyticsProvider.overrideWith((ref) => analytics),
        countryAnalyticsProvider.overrideWith(
          (ref) => countries ?? _countries(),
        ),
        opportunityLeaderboardProvider.overrideWith(
          (ref) => leaderboard ?? _leaderboard(),
        ),
      ],
      child: MaterialApp(
        locale: const Locale('en'),
        theme: LooktaTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: AdminAnalyticsPage()),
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
