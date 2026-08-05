/// Shop analytics models (backlog item A8).
///
/// The catalogue grouped by the AliExpress shop each product was sourced
/// from. Money follows the rule the earnings models established: decimal
/// text, per currency, never summed across two.
///
/// The one thing this library exists to get right is the commission block.
/// Decision 12 makes three rates the defining content of this screen, and
/// none of the three is stored anywhere in this database — so
/// [ShopCommission] carries three named rates that are always null, each with
/// the reason `notStored`. That is deliberately not the same as a rate of
/// zero, and not the same as a figure a job will eventually fill.
library;

import '../../../core/transport/contract_validation.dart';
import 'earnings_models.dart';
import 'product_analytics.dart';

/// The catalogue grouped by sourcing shop, busiest shop first.
class ShopAnalytics {
  /// Creates a shop breakdown.
  const ShopAnalytics({
    required this.windowDays,
    required this.shopCount,
    required this.truncated,
    required this.productsWithoutShop,
    required this.commission,
    required this.shops,
  });

  /// Reads a `shop_analytics` reply.
  factory ShopAnalytics.fromJson(Object? value) {
    final json = ContractValidation.object(value, 'shop_analytics');
    return ShopAnalytics(
      windowDays:
          ContractValidation.nullableNonNegativeInteger(json, 'window_days') ??
          30,
      shopCount:
          ContractValidation.nullableNonNegativeInteger(json, 'shop_count') ??
          0,
      truncated: json['truncated'] == true,
      productsWithoutShop:
          ContractValidation.nullableNonNegativeInteger(
            json,
            'products_without_shop',
          ) ??
          0,
      commission: ShopCommission.fromJson(json['commission']),
      shops: _listOf(json['shops'], ShopRow.fromRow),
    );
  }

  /// The window the "added recently" count covers, in days.
  final int windowDays;

  /// How many distinct shops the catalogue was sourced from.
  final int shopCount;

  /// Whether more shops exist than were returned.
  final bool truncated;

  /// Products the provider never named a shop for.
  ///
  /// Counted rather than grouped: they cannot join a shop's figures without
  /// inventing a shop, and hiding them would make the totals disagree with
  /// the catalogue.
  final int productsWithoutShop;

  /// The commission rates, which this database does not store.
  final ShopCommission commission;

  /// One entry per shop.
  final List<ShopRow> shops;

  /// Whether any product carries a shop name at all.
  bool get isEmpty => shops.isEmpty;
}

/// The three commission rates decision 12 names, and why none has a value.
///
/// [available] is false and will stay false until the affiliate permission
/// A1 is blocked on is granted. This is not a figure a running job will fill:
/// `ali-live` inserts `ali_market_snapshots` without ever setting
/// `commission_percent`, and the frozen Dropshipping payload carries no
/// commission field at all.
class ShopCommission {
  /// Creates a commission block.
  const ShopCommission({
    required this.available,
    required this.gap,
    required this.rates,
  });

  /// Reads the `commission` object.
  factory ShopCommission.fromJson(Object? value) {
    final json = ContractValidation.object(value, 'commission');
    return ShopCommission(
      available: json['available'] == true,
      gap: AnalyticsGap.fromCode(json['reason']),
      rates: _listOf(json['rates'], CommissionRate.fromRow),
    );
  }

  /// Whether any rate carries a value.
  final bool available;

  /// Why none does.
  final AnalyticsGap? gap;

  /// The three rates, always in the same order.
  final List<CommissionRate> rates;
}

/// One named commission rate.
class CommissionRate {
  /// Creates a rate.
  const CommissionRate({
    required this.name,
    required this.value,
    required this.gap,
  });

  /// Reads one row of `rates`.
  factory CommissionRate.fromRow(Map<String, Object?> row) {
    return CommissionRate(
      name: CommissionRateName.fromCode(row['name']),
      value: ContractValidation.nullableNumber(row, 'value'),
      gap: AnalyticsGap.fromCode(row['reason']),
    );
  }

  /// Which of the three rates this is.
  final CommissionRateName name;

  /// The rate, or null when it has no source.
  final double? value;

  /// Why it has none.
  final AnalyticsGap? gap;
}

/// The three commission rates the provider distinguishes.
///
/// Kept apart rather than collapsed into one number because the provider's
/// own rules differ for each: the relevant-market rate substitutes for the
/// standard rate in eleven named markets, and the hot-product rate must never
/// be used as the effective rate, because the payload never says whether a
/// record is a hot product and preferring the larger number would overstate
/// what a sale earns.
enum CommissionRateName {
  /// The standard rate.
  standard('commission_rate'),

  /// The rate that substitutes for the standard one in eleven markets.
  relevantMarket('relevant_market_commission_rate'),

  /// The promotional rate, reported but never used as the effective one.
  hotProduct('hot_product_commission_rate'),

  /// A rate this build does not know.
  unknown('unknown');

  const CommissionRateName(this.code);

  /// The name the server sends.
  final String code;

  /// Reads a server rate name.
  static CommissionRateName fromCode(Object? value) {
    return CommissionRateName.values.firstWhere(
      (rate) => rate.code == value,
      orElse: () => CommissionRateName.unknown,
    );
  }
}

/// One shop's slice of the catalogue.
class ShopRow {
  /// Creates a shop row.
  const ShopRow({
    required this.shopName,
    required this.productCount,
    required this.approvedCount,
    required this.addedInWindow,
    required this.driftCount,
    required this.orders30d,
    required this.productsWithOrders,
    required this.demandGap,
    required this.feedbackPercent,
    required this.feedbackGap,
    required this.lowestPrice,
    required this.highestPrice,
    required this.catalogueValue,
  });

  /// Reads one row of `shops`.
  factory ShopRow.fromRow(Map<String, Object?> row) {
    return ShopRow(
      shopName: ContractValidation.nullableString(row, 'shop_name') ?? '',
      productCount:
          ContractValidation.nullableNonNegativeInteger(row, 'product_count') ??
          0,
      approvedCount:
          ContractValidation.nullableNonNegativeInteger(
            row,
            'approved_count',
          ) ??
          0,
      addedInWindow:
          ContractValidation.nullableNonNegativeInteger(
            row,
            'added_in_window',
          ) ??
          0,
      driftCount:
          ContractValidation.nullableNonNegativeInteger(row, 'drift_count') ??
          0,
      orders30d: ContractValidation.nullableNonNegativeInteger(
        row,
        'orders_30d',
      ),
      productsWithOrders:
          ContractValidation.nullableNonNegativeInteger(
            row,
            'products_with_orders',
          ) ??
          0,
      demandGap: AnalyticsGap.fromCode(row['demand_reason']),
      feedbackPercent: ContractValidation.nullableNumber(
        row,
        'feedback_percent',
      ),
      feedbackGap: AnalyticsGap.fromCode(row['feedback_reason']),
      lowestPrice: CurrencyAmount.listFrom(row['lowest_price']),
      highestPrice: CurrencyAmount.listFrom(row['highest_price']),
      catalogueValue: CurrencyAmount.listFrom(row['catalogue_value']),
    );
  }

  /// The shop's name, as AliExpress reported it.
  final String shopName;

  /// Products sourced from it.
  final int productCount;

  /// How many of those are approved.
  final int approvedCount;

  /// How many were added inside the window.
  final int addedInWindow;

  /// How many have drifted from their frozen snapshot.
  final int driftCount;

  /// Provider-reported orders across the shop's products.
  ///
  /// Null when no product carries a reading at all, with [demandGap] saying
  /// so. A shop measured at zero orders and a shop nobody has measured are
  /// different facts, and this keeps them apart.
  final int? orders30d;

  /// How many of the shop's products carry an order reading.
  final int productsWithOrders;

  /// Why [orders30d] is absent, when it is.
  final AnalyticsGap? demandGap;

  /// Mean positive feedback across the shop's products.
  final double? feedbackPercent;

  /// Why [feedbackPercent] is absent, when it is.
  final AnalyticsGap? feedbackGap;

  /// The cheapest product, per currency.
  final List<CurrencyAmount> lowestPrice;

  /// The dearest product, per currency.
  final List<CurrencyAmount> highestPrice;

  /// Every product's price added up, per currency.
  ///
  /// A shelf value, not money anyone earned: it is what the shop's products
  /// would fetch if each sold exactly once.
  final List<CurrencyAmount> catalogueValue;

  /// Whether demand was measured for this shop.
  bool get hasDemand => orders30d != null;
}

/// Reads a list of objects through [read], skipping anything that is not one.
List<T> _listOf<T>(Object? value, T Function(Map<String, Object?>) read) {
  if (value is! List<Object?>) return List<T>.unmodifiable(const []);
  return List<T>.unmodifiable(
    value.whereType<Map<String, Object?>>().map(read),
  );
}
