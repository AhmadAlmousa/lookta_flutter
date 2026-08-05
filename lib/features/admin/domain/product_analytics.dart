/// Product analytics models (backlog item A4).
///
/// These read the five `admin_analytics_*` and `opportunity_leaderboard`
/// aggregates. Three rules run through the whole library, and all three come
/// from the server rather than from a preference here:
///
/// Money stays a [String] and stays per currency, exactly as
/// `earnings_models.dart` established. Every amount arrives as a list of
/// [CurrencyAmount] so a screen renders one figure per currency and never
/// sums across two.
///
/// An unmeasurable figure is null and carries a reason, never zero. The
/// server distinguishes "measured, and it was none" from "nobody has
/// measured", and a model that defaulted a null to `0` would throw that
/// distinction away at the last step. Every nullable figure here that has a
/// reason code keeps them together.
///
/// Nothing is dropped for being empty. `ali_product_observations` has no rows
/// and no affiliate order has ever been ingested, so most of these figures are
/// null today. They are still parsed and still published, so the day a job
/// fills them the screen already renders them.
library;

import '../../../core/transport/contract_validation.dart';
import 'earnings_models.dart';

/// Why a figure this database cannot measure yet is absent.
///
/// The distinction that matters is between a reason that time will fix and
/// one it will not: [noObservations] and [insufficientHistory] resolve once
/// `ali-sync` has run twice, while [noCommissionSource] and [notStored] never
/// will, because the value has no source in this database at all.
enum AnalyticsGap {
  /// The history table is empty, because `ali-sync` has never run.
  noObservations,

  /// There is history, but not yet two readings a period apart.
  insufficientHistory,

  /// Exactly one reading exists, so nothing can be compared to it.
  singleObservation,

  /// No reading old enough to serve as a baseline.
  noBaseline,

  /// Readings exist, but none of them recorded an order count.
  noOrderReadings,

  /// The baseline recorded zero orders, so growth would divide by zero.
  zeroBaseline,

  /// There is history, but fewer than the two readings a comparison needs.
  needsTwoObservations,

  /// The single product reading recorded no order count.
  noOrderReading,

  /// No product in the catalogue carries a demand reading, so a relative
  /// scale has no top to measure against.
  noDemandCeiling,

  /// Nothing was clicked, so a conversion rate has no denominator.
  noClicks,

  /// No market snapshot exists for the requested country and currency.
  noMarketSnapshot,

  /// No commission rate is recorded anywhere in this database.
  noCommissionSource,

  /// The value is not stored anywhere in this database, and will not be
  /// until the provider grants the permission that carries it.
  notStored,

  /// The server sent a reason this build does not know.
  unknown;

  /// Reads a server reason code, or null when the figure was measured.
  ///
  /// Every code here is one the deployed functions actually emit, checked
  /// against the live project rather than assumed: `admin_analytics_products`
  /// produces the growth reasons, `opportunity_leaderboard` the six component
  /// reasons, and `shop_analytics` the two it shares plus [notStored].
  static AnalyticsGap? fromCode(Object? value) {
    if (value == null) return null;
    return switch (value) {
      'no_observations' => AnalyticsGap.noObservations,
      'insufficient_history' => AnalyticsGap.insufficientHistory,
      'single_observation' => AnalyticsGap.singleObservation,
      'no_baseline' => AnalyticsGap.noBaseline,
      'no_order_readings' => AnalyticsGap.noOrderReadings,
      'zero_baseline' => AnalyticsGap.zeroBaseline,
      'needs_two_observations' => AnalyticsGap.needsTwoObservations,
      'no_order_reading' => AnalyticsGap.noOrderReading,
      'no_demand_ceiling' => AnalyticsGap.noDemandCeiling,
      'no_clicks' => AnalyticsGap.noClicks,
      'no_market_snapshot' => AnalyticsGap.noMarketSnapshot,
      'no_commission_source' => AnalyticsGap.noCommissionSource,
      'not_stored' => AnalyticsGap.notStored,
      _ => AnalyticsGap.unknown,
    };
  }
}

/// The filtered product table, its summary, and the page that was asked for.
class ProductAnalytics {
  /// Creates a page of product analytics.
  const ProductAnalytics({
    required this.windowDays,
    required this.growthPeriod,
    required this.sort,
    required this.total,
    required this.summary,
    required this.items,
  });

  /// Reads an `admin_analytics_products` reply.
  factory ProductAnalytics.fromJson(Object? value) {
    final json = ContractValidation.object(value, 'admin_analytics_products');
    return ProductAnalytics(
      windowDays:
          ContractValidation.nullableNonNegativeInteger(json, 'window_days') ??
          30,
      growthPeriod: GrowthPeriod.fromCode(json['growth_period']),
      sort: ProductAnalyticsSort.fromCode(json['sort']),
      total: ContractValidation.nullableNonNegativeInteger(json, 'total') ?? 0,
      summary: ProductAnalyticsSummary.fromJson(json['summary']),
      items: _listOf(json['items'], ProductAnalyticsRow.fromRow),
    );
  }

  /// Trailing window the attributed figures cover, in days.
  final int windowDays;

  /// The period growth compares across.
  final GrowthPeriod growthPeriod;

  /// The key the rows are ordered by.
  final ProductAnalyticsSort sort;

  /// How many products match the filters, before the page was cut.
  final int total;

  /// Catalogue-wide figures for the same filters.
  final ProductAnalyticsSummary summary;

  /// The page of products.
  final List<ProductAnalyticsRow> items;

  /// Whether the filters excluded everything.
  bool get isEmpty => items.isEmpty;
}

/// Catalogue-wide figures for one set of filters.
class ProductAnalyticsSummary {
  /// Creates a summary.
  const ProductAnalyticsSummary({
    required this.trackedProducts,
    required this.orders30d,
    required this.productsWithOrders,
    required this.attributedOrders,
    required this.attributedUnits,
    required this.attributionAvailable,
    required this.attributedGmv,
    required this.estimatedValue,
    required this.observationCount,
    required this.growthAvailable,
    required this.growthGap,
    required this.latestObservedAt,
  });

  /// Reads the `summary` object.
  factory ProductAnalyticsSummary.fromJson(Object? value) {
    final json = ContractValidation.object(value, 'summary');
    return ProductAnalyticsSummary(
      trackedProducts:
          ContractValidation.nullableNonNegativeInteger(
            json,
            'tracked_products',
          ) ??
          0,
      orders30d: ContractValidation.nullableNonNegativeInteger(
        json,
        'orders_30d',
      ),
      productsWithOrders:
          ContractValidation.nullableNonNegativeInteger(
            json,
            'products_with_orders',
          ) ??
          0,
      attributedOrders: ContractValidation.nullableNonNegativeInteger(
        json,
        'attributed_orders',
      ),
      attributedUnits: ContractValidation.nullableNonNegativeInteger(
        json,
        'attributed_units',
      ),
      attributionAvailable: json['attribution_available'] == true,
      attributedGmv: CurrencyAmount.listFrom(json['attributed_gmv']),
      estimatedValue: CurrencyAmount.listFrom(json['estimated_value']),
      observationCount:
          ContractValidation.nullableNonNegativeInteger(
            json,
            'observation_count',
          ) ??
          0,
      growthAvailable: json['growth_available'] == true,
      growthGap: AnalyticsGap.fromCode(json['growth_unavailable_reason']),
      latestObservedAt: _nullableDateTime(json['latest_observed_at']),
    );
  }

  /// Products matching the filters.
  final int trackedProducts;

  /// Provider-reported orders over the last 30 days, summed.
  final int? orders30d;

  /// How many of the matching products carry an order count at all.
  final int productsWithOrders;

  /// Orders matched to the click that produced them.
  ///
  /// Zero in every window today, and [attributionAvailable] says so:
  /// `affiliate-link` sends one static tracking identifier, so no order can
  /// be traced back to a click. This is unmeasured, not measured at zero.
  final int? attributedOrders;

  /// Units across the attributed orders.
  final int? attributedUnits;

  /// Whether any order in the window was attributed to a click.
  final bool attributionAvailable;

  /// Gross merchandise value of the attributed orders, per currency.
  final List<CurrencyAmount> attributedGmv;

  /// Price times provider order count, per currency.
  ///
  /// An estimate by construction, and named one everywhere it is shown: it
  /// multiplies a current price by a 30-day order count the provider
  /// reported, and no money in it was ever settled.
  final List<CurrencyAmount> estimatedValue;

  /// Rows in the observation history table, across the whole catalogue.
  final int observationCount;

  /// Whether any matching product has a measurable growth figure.
  final bool growthAvailable;

  /// Why growth is unmeasurable, when it is.
  final AnalyticsGap? growthGap;

  /// The newest observation across the matching products.
  final DateTime? latestObservedAt;
}

/// One product in the analytics table.
class ProductAnalyticsRow {
  /// Creates a row.
  const ProductAnalyticsRow({
    required this.id,
    required this.slug,
    required this.title,
    required this.status,
    required this.categoryName,
    required this.parentCategoryName,
    required this.heroImageUrl,
    required this.sourceShopName,
    required this.orders30d,
    required this.growthPercent,
    required this.growthGap,
    required this.observations,
    required this.lastObservedAt,
    required this.price,
    required this.estimatedValue,
    required this.topShipToCountry,
  });

  /// Reads one row of `items`.
  factory ProductAnalyticsRow.fromRow(Map<String, Object?> row) {
    return ProductAnalyticsRow(
      id: ContractValidation.requiredUuid(row, 'id'),
      slug: ContractValidation.nullableString(row, 'slug') ?? '',
      title: ContractValidation.nullableString(row, 'title') ?? '',
      status: ContractValidation.nullableString(row, 'status') ?? '',
      categoryName: ContractValidation.nullableString(row, 'category_name'),
      parentCategoryName: ContractValidation.nullableString(
        row,
        'parent_category_name',
      ),
      heroImageUrl: ContractValidation.nullableString(row, 'hero_image_url'),
      sourceShopName: ContractValidation.nullableString(
        row,
        'source_shop_name',
      ),
      orders30d: ContractValidation.nullableNonNegativeInteger(
        row,
        'orders_30d',
      ),
      growthPercent: ContractValidation.nullableNumber(row, 'growth_percent'),
      growthGap: AnalyticsGap.fromCode(row['growth_reason']),
      observations:
          ContractValidation.nullableNonNegativeInteger(row, 'observations') ??
          0,
      lastObservedAt: _nullableDateTime(row['last_observed_at']),
      price: CurrencyAmount.listFrom(row['price']),
      estimatedValue: CurrencyAmount.listFrom(row['estimated_value']),
      topShipToCountry: ContractValidation.nullableString(
        row,
        'top_ship_to_country',
      ),
    );
  }

  /// The product's identifier.
  final String id;

  /// The product's slug, for the shopper-facing route.
  final String slug;

  /// The product's Arabic title.
  final String title;

  /// Lifecycle status, as the enum stores it.
  final String status;

  /// The category the product is filed under.
  final String? categoryName;

  /// That category's parent, when it has one.
  final String? parentCategoryName;

  /// The hero image, or null when the product has no media.
  final String? heroImageUrl;

  /// The AliExpress shop the product came from.
  final String? sourceShopName;

  /// Provider-reported orders over the last 30 days.
  final int? orders30d;

  /// Percentage change in orders across the chosen period.
  ///
  /// Null whenever it cannot be measured, with [growthGap] saying which of
  /// the reasons applies. Never zero as a stand-in.
  final double? growthPercent;

  /// Why [growthPercent] is absent, when it is.
  final AnalyticsGap? growthGap;

  /// How many readings this database holds for the product.
  final int observations;

  /// The newest reading's timestamp.
  final DateTime? lastObservedAt;

  /// The product's current price, as an array of one.
  final List<CurrencyAmount> price;

  /// Price times order count, as an array of one.
  final List<CurrencyAmount> estimatedValue;

  /// The country most of its attributed orders shipped to.
  final String? topShipToCountry;

  /// Whether growth was measurable for this row.
  bool get hasGrowth => growthPercent != null;
}

/// The period growth is compared across.
enum GrowthPeriod {
  /// Seven days.
  week('week'),

  /// Thirty days.
  month('month'),

  /// A year.
  year('year');

  const GrowthPeriod(this.code);

  /// The value the RPC expects.
  final String code;

  /// Reads a server code, defaulting to [month] as the RPC itself does.
  static GrowthPeriod fromCode(Object? value) {
    return GrowthPeriod.values.firstWhere(
      (period) => period.code == value,
      orElse: () => GrowthPeriod.month,
    );
  }
}

/// The key the product table is ordered by.
enum ProductAnalyticsSort {
  /// Provider order count, highest first.
  orders30d('orders_30d'),

  /// Growth percentage, highest first.
  growth('growth'),

  /// Estimated value, highest first.
  estimatedValue('estimated_value'),

  /// Price, lowest first.
  priceLow('price_low'),

  /// Price, highest first.
  priceHigh('price_high');

  const ProductAnalyticsSort(this.code);

  /// The value the RPC expects.
  final String code;

  /// Reads a server code, defaulting to [orders30d] as the RPC itself does.
  static ProductAnalyticsSort fromCode(Object? value) {
    return ProductAnalyticsSort.values.firstWhere(
      (sort) => sort.code == value,
      orElse: () => ProductAnalyticsSort.orders30d,
    );
  }
}

/// Attributed orders grouped by the country they shipped to.
class CountryAnalytics {
  /// Creates a country breakdown.
  const CountryAnalytics({
    required this.windowDays,
    required this.selectedCountry,
    required this.ordersAvailable,
    required this.totals,
    required this.countries,
    required this.topProducts,
  });

  /// Reads an `admin_analytics_countries` reply.
  factory CountryAnalytics.fromJson(Object? value) {
    final json = ContractValidation.object(value, 'admin_analytics_countries');
    return CountryAnalytics(
      windowDays:
          ContractValidation.nullableNonNegativeInteger(json, 'window_days') ??
          365,
      selectedCountry: ContractValidation.nullableString(
        json,
        'selected_country',
      ),
      ordersAvailable: json['orders_available'] == true,
      totals: CountryTotals.fromJson(json['totals']),
      countries: _listOf(json['countries'], CountryRow.fromRow),
      topProducts: _listOf(json['top_products'], CountryProduct.fromRow),
    );
  }

  /// Trailing window covered, in days.
  final int windowDays;

  /// The country filter that was applied, when one was.
  final String? selectedCountry;

  /// Whether the window holds any order at all.
  ///
  /// False in every window today. The screen names the job that has not run
  /// rather than drawing a chart of zeroes.
  final bool ordersAvailable;

  /// Figures across every country in the window.
  final CountryTotals totals;

  /// One entry per ship-to country, busiest first.
  final List<CountryRow> countries;

  /// The products those orders were for, busiest first.
  final List<CountryProduct> topProducts;
}

/// Order and money totals across every country in a window.
class CountryTotals {
  /// Creates the totals.
  const CountryTotals({
    required this.orders,
    required this.units,
    required this.productCount,
    required this.gmv,
    required this.commission,
  });

  /// Reads the `totals` object.
  factory CountryTotals.fromJson(Object? value) {
    final json = ContractValidation.object(value, 'totals');
    return CountryTotals(
      orders:
          ContractValidation.nullableNonNegativeInteger(json, 'orders') ?? 0,
      units: ContractValidation.nullableNonNegativeInteger(json, 'units') ?? 0,
      productCount:
          ContractValidation.nullableNonNegativeInteger(
            json,
            'product_count',
          ) ??
          0,
      gmv: CurrencyAmount.listFrom(json['gmv']),
      commission: CurrencyAmount.listFrom(json['commission']),
    );
  }

  /// Orders in the window.
  final int orders;

  /// Units across those orders.
  final int units;

  /// Distinct products ordered.
  final int productCount;

  /// Gross merchandise value, per currency.
  final List<CurrencyAmount> gmv;

  /// Commission earned, per currency.
  final List<CurrencyAmount> commission;
}

/// One ship-to country's orders.
class CountryRow {
  /// Creates a country row.
  const CountryRow({
    required this.countryCode,
    required this.orders,
    required this.units,
    required this.productCount,
    required this.gmv,
  });

  /// Reads one row of `countries`.
  factory CountryRow.fromRow(Map<String, Object?> row) {
    return CountryRow(
      countryCode: ContractValidation.nullableString(row, 'country_code'),
      orders: ContractValidation.nullableNonNegativeInteger(row, 'orders') ?? 0,
      units: ContractValidation.nullableNonNegativeInteger(row, 'units') ?? 0,
      productCount:
          ContractValidation.nullableNonNegativeInteger(row, 'product_count') ??
          0,
      gmv: CurrencyAmount.listFrom(row['gmv']),
    );
  }

  /// The ISO country code, or null when the order did not record one.
  final String? countryCode;

  /// Orders shipped there.
  final int orders;

  /// Units across those orders.
  final int units;

  /// Distinct products ordered.
  final int productCount;

  /// Gross merchandise value, per currency.
  final List<CurrencyAmount> gmv;
}

/// One product inside a country breakdown.
class CountryProduct {
  /// Creates a product entry.
  const CountryProduct({
    required this.id,
    required this.name,
    required this.orders,
    required this.units,
    required this.gmv,
  });

  /// Reads one row of `top_products`.
  factory CountryProduct.fromRow(Map<String, Object?> row) {
    return CountryProduct(
      id: ContractValidation.requiredUuid(row, 'id'),
      name: ContractValidation.nullableString(row, 'name') ?? '',
      orders: ContractValidation.nullableNonNegativeInteger(row, 'orders') ?? 0,
      units: ContractValidation.nullableNonNegativeInteger(row, 'units') ?? 0,
      gmv: CurrencyAmount.listFrom(row['gmv']),
    );
  }

  /// The product's identifier.
  final String id;

  /// The product's Arabic title.
  final String name;

  /// Orders for it.
  final int orders;

  /// Units across those orders.
  final int units;

  /// Gross merchandise value, per currency.
  final List<CurrencyAmount> gmv;
}

/// Products ranked by a six-component opportunity score.
class OpportunityLeaderboard {
  /// Creates a leaderboard.
  const OpportunityLeaderboard({
    required this.countryCode,
    required this.currencyCode,
    required this.totalComponents,
    required this.items,
  });

  /// Reads an `opportunity_leaderboard` reply.
  factory OpportunityLeaderboard.fromJson(Object? value) {
    final json = ContractValidation.object(value, 'opportunity_leaderboard');
    return OpportunityLeaderboard(
      countryCode:
          ContractValidation.nullableString(json, 'country_code') ?? '',
      currencyCode:
          ContractValidation.nullableString(json, 'currency_code') ?? '',
      totalComponents:
          ContractValidation.nullableNonNegativeInteger(
            json,
            'total_components',
          ) ??
          6,
      items: _listOf(json['items'], OpportunityRow.fromRow),
    );
  }

  /// The market the score was computed for.
  final String countryCode;

  /// The currency that market's prices were read in.
  final String currencyCode;

  /// How many components a fully measured score would have.
  final int totalComponents;

  /// The ranked products.
  final List<OpportunityRow> items;
}

/// One product's opportunity score and the components behind it.
class OpportunityRow {
  /// Creates a leaderboard row.
  const OpportunityRow({
    required this.id,
    required this.slug,
    required this.title,
    required this.status,
    required this.heroImageUrl,
    required this.score,
    required this.measuredComponents,
    required this.orders30d,
    required this.clicks,
    required this.orders,
    required this.observations,
    required this.commissionPercent,
    required this.isAvailable,
    required this.price,
    required this.shipping,
    required this.components,
  });

  /// Reads one row of `items`.
  factory OpportunityRow.fromRow(Map<String, Object?> row) {
    return OpportunityRow(
      id: ContractValidation.requiredUuid(row, 'id'),
      slug: ContractValidation.nullableString(row, 'slug') ?? '',
      title: ContractValidation.nullableString(row, 'title') ?? '',
      status: ContractValidation.nullableString(row, 'status') ?? '',
      heroImageUrl: ContractValidation.nullableString(row, 'hero_image_url'),
      score: ContractValidation.nullableNumber(row, 'score'),
      measuredComponents:
          ContractValidation.nullableNonNegativeInteger(
            row,
            'measured_components',
          ) ??
          0,
      orders30d: ContractValidation.nullableNonNegativeInteger(
        row,
        'orders_30d',
      ),
      clicks: ContractValidation.nullableNonNegativeInteger(row, 'clicks'),
      orders: ContractValidation.nullableNonNegativeInteger(row, 'orders'),
      observations:
          ContractValidation.nullableNonNegativeInteger(row, 'observations') ??
          0,
      commissionPercent: ContractValidation.nullableNumber(
        row,
        'commission_percent',
      ),
      isAvailable: row['is_available'] is bool
          ? row['is_available']! as bool
          : null,
      price: CurrencyAmount.listFrom(row['price']),
      shipping: CurrencyAmount.listFrom(row['shipping']),
      components: _listOf(row['components'], ScoreComponent.fromRow),
    );
  }

  /// The product's identifier.
  final String id;

  /// The product's slug.
  final String slug;

  /// The product's Arabic title.
  final String title;

  /// Lifecycle status.
  final String status;

  /// The hero image, when the product has media.
  final String? heroImageUrl;

  /// The composite score, or null when no component could be measured.
  final double? score;

  /// How many of the six components carried a value.
  final int measuredComponents;

  /// Provider-reported orders over the last 30 days.
  final int? orders30d;

  /// Outbound taps recorded for the product.
  final int? clicks;

  /// Affiliate orders recorded for the product.
  final int? orders;

  /// Readings this database holds.
  final int observations;

  /// The commission rate the market snapshot recorded.
  ///
  /// Null in every row: `ali-live` inserts `ali_market_snapshots` without
  /// ever setting this column, so no commission rate is stored anywhere in
  /// this database. Kept so the day it is filled the screen already shows it.
  final double? commissionPercent;

  /// Whether the market snapshot found the product available.
  final bool? isAvailable;

  /// The product's price in the requested market, as an array of one.
  final List<CurrencyAmount> price;

  /// Shipping cost in that market, as an array of one.
  final List<CurrencyAmount> shipping;

  /// The six components, always in the same order.
  final List<ScoreComponent> components;

  /// Whether the score rests on every component rather than a subset.
  bool get isFullyMeasured => measuredComponents == components.length;
}

/// One named component of an opportunity score.
class ScoreComponent {
  /// Creates a component.
  const ScoreComponent({
    required this.name,
    required this.value,
    required this.gap,
  });

  /// Reads one row of `components`.
  factory ScoreComponent.fromRow(Map<String, Object?> row) {
    return ScoreComponent(
      name: ScoreComponentName.fromCode(row['name']),
      value: ContractValidation.nullableNumber(row, 'value'),
      gap: AnalyticsGap.fromCode(row['reason']),
    );
  }

  /// Which component this is.
  final ScoreComponentName name;

  /// Its value, or null when it could not be measured.
  final double? value;

  /// Why it could not be measured, when it could not.
  final AnalyticsGap? gap;
}

/// The six components an opportunity score is composed of.
enum ScoreComponentName {
  /// Provider order volume.
  demand('demand'),

  /// Change in that volume.
  momentum('momentum'),

  /// The commission the product pays.
  monetization('monetization'),

  /// Orders per click.
  conversion('conversion'),

  /// Availability and delivery time in the requested market.
  marketFit('market_fit'),

  /// How settled the product's price has been.
  stability('stability'),

  /// A component this build does not know.
  unknown('unknown');

  const ScoreComponentName(this.code);

  /// The name the server sends.
  final String code;

  /// Reads a server component name.
  static ScoreComponentName fromCode(Object? value) {
    return ScoreComponentName.values.firstWhere(
      (component) => component.code == value,
      orElse: () => ScoreComponentName.unknown,
    );
  }
}

/// One product's recorded observations over a window.
class ProductHistory {
  /// Creates a history.
  const ProductHistory({
    required this.windowDays,
    required this.product,
    required this.points,
  });

  /// Reads an `admin_product_history` reply.
  factory ProductHistory.fromJson(Object? value) {
    final json = ContractValidation.object(value, 'admin_product_history');
    return ProductHistory(
      windowDays:
          ContractValidation.nullableNonNegativeInteger(json, 'window_days') ??
          30,
      product: HistoryProduct.fromJson(json['product']),
      points: _listOf(json['points'], HistoryPoint.fromRow),
    );
  }

  /// Trailing window covered, in days.
  final int windowDays;

  /// The product the history is for.
  final HistoryProduct product;

  /// The readings, oldest first.
  final List<HistoryPoint> points;

  /// Whether anything was ever recorded.
  bool get isEmpty => points.isEmpty;
}

/// The product a history belongs to.
class HistoryProduct {
  /// Creates the product header.
  const HistoryProduct({
    required this.id,
    required this.slug,
    required this.title,
    required this.status,
    required this.categoryName,
    required this.parentCategoryName,
    required this.sourceShopName,
    required this.heroImageUrl,
    required this.orders30d,
    required this.price,
    required this.lowestPrice,
    required this.highestPrice,
    required this.latestObservedOrders30d,
  });

  /// Reads the `product` object.
  factory HistoryProduct.fromJson(Object? value) {
    final json = ContractValidation.object(value, 'product');
    return HistoryProduct(
      id: ContractValidation.requiredUuid(json, 'id'),
      slug: ContractValidation.nullableString(json, 'slug') ?? '',
      title: ContractValidation.nullableString(json, 'title') ?? '',
      status: ContractValidation.nullableString(json, 'status') ?? '',
      categoryName: ContractValidation.nullableString(json, 'category_name'),
      parentCategoryName: ContractValidation.nullableString(
        json,
        'parent_category_name',
      ),
      sourceShopName: ContractValidation.nullableString(
        json,
        'source_shop_name',
      ),
      heroImageUrl: ContractValidation.nullableString(json, 'hero_image_url'),
      orders30d: ContractValidation.nullableNonNegativeInteger(
        json,
        'orders_30d',
      ),
      price: CurrencyAmount.listFrom(json['price']),
      lowestPrice: CurrencyAmount.listFrom(json['lowest_price']),
      highestPrice: CurrencyAmount.listFrom(json['highest_price']),
      latestObservedOrders30d: ContractValidation.nullableNonNegativeInteger(
        json,
        'latest_observed_orders_30d',
      ),
    );
  }

  /// The product's identifier.
  final String id;

  /// The product's slug.
  final String slug;

  /// The product's Arabic title.
  final String title;

  /// Lifecycle status.
  final String status;

  /// The category the product is filed under.
  final String? categoryName;

  /// That category's parent.
  final String? parentCategoryName;

  /// The AliExpress shop it came from.
  final String? sourceShopName;

  /// The hero image, when it has media.
  final String? heroImageUrl;

  /// Provider-reported orders over the last 30 days.
  final int? orders30d;

  /// The current price, as an array of one.
  final List<CurrencyAmount> price;

  /// The lowest price ever observed, per currency.
  ///
  /// Empty rather than equal to the current price when nothing was recorded:
  /// a low that is really just today's price would read as a fact.
  final List<CurrencyAmount> lowestPrice;

  /// The highest price ever observed, per currency.
  final List<CurrencyAmount> highestPrice;

  /// The order count in the newest reading that carried one.
  final int? latestObservedOrders30d;
}

/// One reading of a product.
class HistoryPoint {
  /// Creates a point.
  const HistoryPoint({
    required this.observedAt,
    required this.orders30d,
    required this.availability,
    required this.positiveFeedbackPercent,
    required this.price,
  });

  /// Reads one row of `points`.
  factory HistoryPoint.fromRow(Map<String, Object?> row) {
    return HistoryPoint(
      observedAt: ContractValidation.requiredDateTime(row, 'observed_at'),
      orders30d: ContractValidation.nullableNonNegativeInteger(
        row,
        'orders_30d',
      ),
      availability: ContractValidation.nullableString(row, 'availability'),
      positiveFeedbackPercent: ContractValidation.nullableNumber(
        row,
        'positive_feedback_percent',
      ),
      price: CurrencyAmount.listFrom(row['price']),
    );
  }

  /// When the reading was taken.
  final DateTime observedAt;

  /// Orders the provider reported at that moment.
  final int? orders30d;

  /// Availability the provider reported.
  final String? availability;

  /// Positive feedback percentage at that moment.
  final double? positiveFeedbackPercent;

  /// The price at that moment, as an array of one.
  final List<CurrencyAmount> price;
}

/// How much history exists for one product.
///
/// This measures coverage, not quality. A high score means this database has
/// watched the product for a while, and says nothing about whether the
/// product is any good. Every surface that shows it repeats that sentence.
class ProductConfidence {
  /// Creates a confidence reading.
  const ProductConfidence({
    required this.productId,
    required this.snapshotCount,
    required this.historyDays,
    required this.firstObservedAt,
    required this.lastObservedAt,
    required this.score,
    required this.level,
    required this.isStale,
  });

  /// Reads an `admin_product_confidence` reply.
  factory ProductConfidence.fromJson(Object? value) {
    final json = ContractValidation.object(value, 'admin_product_confidence');
    return ProductConfidence(
      productId: ContractValidation.requiredUuid(json, 'product_id'),
      snapshotCount:
          ContractValidation.nullableNonNegativeInteger(
            json,
            'snapshot_count',
          ) ??
          0,
      historyDays:
          ContractValidation.nullableNonNegativeInteger(json, 'history_days') ??
          0,
      firstObservedAt: _nullableDateTime(json['first_observed_at']),
      lastObservedAt: _nullableDateTime(json['last_observed_at']),
      score: ContractValidation.nullableNumber(json, 'score') ?? 0,
      level: ConfidenceLevel.fromCode(json['level']),
      isStale: json['stale'] == true,
    );
  }

  /// The product the reading is for.
  final String productId;

  /// How many readings exist.
  final int snapshotCount;

  /// How many days the readings span.
  final int historyDays;

  /// The oldest reading's timestamp.
  final DateTime? firstObservedAt;

  /// The newest reading's timestamp.
  final DateTime? lastObservedAt;

  /// The coverage score, out of a hundred.
  final double score;

  /// The band that score falls in.
  final ConfidenceLevel level;

  /// Whether the newest reading is over a week old, or absent entirely.
  final bool isStale;
}

/// How much history a product has.
enum ConfidenceLevel {
  /// Nothing has been recorded at all.
  none('none'),

  /// Some readings, but few or close together.
  low('low'),

  /// A useful amount.
  medium('medium'),

  /// Readings across a month or more.
  high('high');

  const ConfidenceLevel(this.code);

  /// The value the server sends.
  final String code;

  /// Reads a server level, defaulting to [none].
  static ConfidenceLevel fromCode(Object? value) {
    return ConfidenceLevel.values.firstWhere(
      (level) => level.code == value,
      orElse: () => ConfidenceLevel.none,
    );
  }
}

/// Reads a nullable timestamp without refusing the whole reply over one.
DateTime? _nullableDateTime(Object? value) {
  if (value is! String || value.isEmpty) return null;
  return DateTime.tryParse(value)?.toLocal();
}

/// Reads a list of objects through [read], skipping anything that is not one.
List<T> _listOf<T>(Object? value, T Function(Map<String, Object?>) read) {
  if (value is! List<Object?>) return List<T>.unmodifiable(const []);
  return List<T>.unmodifiable(
    value.whereType<Map<String, Object?>>().map(read),
  );
}
