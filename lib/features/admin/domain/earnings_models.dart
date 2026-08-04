/// Affiliate earnings and funnel models.
///
/// Two rules shape everything in this library, and both come from the server
/// rather than from a preference here:
///
/// Money stays a [String] end to end. `affiliate_earnings` and
/// `affiliate_funnel` cast every sum to `text` so a `numeric(16, 2)` never
/// becomes a double, and parsing one here would throw that away at the last
/// step. Format from the string.
///
/// Money is per currency, never global. An order settles in whatever currency
/// the buyer paid, so every amount arrives as a list of [CurrencyAmount] and
/// is rendered one figure per currency — two currencies are two numbers, and
/// summing them would invent a third that means nothing.
library;

import '../../../core/transport/contract_validation.dart';

/// One money figure in the single currency it was settled in.
///
/// A value type, so two readings of the same figure compare equal.
class CurrencyAmount {
  /// Creates an amount in one currency.
  const CurrencyAmount({required this.currencyCode, required this.amount});

  /// Reads one `{currency_code, amount}` object.
  ///
  /// A row with no currency code is kept rather than dropped: an order can
  /// reach the database before the provider names its settlement currency,
  /// and hiding the money would be the larger error.
  ///
  /// An amount that is not text is refused instead. A number means the
  /// server's `text` cast is gone and the value has already lost the cent
  /// `numeric(16, 2)` exists to keep, and a missing amount would have to be
  /// invented; rendering either as though it were exact is the one failure
  /// this model will not pass on silently.
  factory CurrencyAmount.fromRow(Map<String, Object?> row) {
    return CurrencyAmount(
      currencyCode:
          ContractValidation.nullableString(row, 'currency_code') ?? '',
      amount: ContractValidation.requiredNonEmptyString(row, 'amount'),
    );
  }

  /// Reads a list of `{currency_code, amount}` objects.
  static List<CurrencyAmount> listFrom(Object? value) {
    if (value is! List<Object?>) return const <CurrencyAmount>[];
    return List.unmodifiable(
      value.whereType<Map<String, Object?>>().map(CurrencyAmount.fromRow),
    );
  }

  /// ISO currency code the amount settled in, or empty when unknown.
  final String currencyCode;

  /// The amount, exactly as the server formatted it.
  ///
  /// Deliberately a [String]: the server sends `numeric` as text to keep the
  /// cent it stored exactly, and a `double` here would lose it again.
  final String amount;

  @override
  bool operator ==(Object other) =>
      other is CurrencyAmount &&
      other.currencyCode == currencyCode &&
      other.amount == amount;

  @override
  int get hashCode => Object.hash(currencyCode, amount);

  @override
  String toString() => 'CurrencyAmount($amount $currencyCode)';
}

/// Affiliate earnings over a trailing window, from `affiliate_earnings`.
class AffiliateEarnings {
  /// Creates an earnings report.
  const AffiliateEarnings({
    required this.windowDays,
    required this.totals,
    required this.monthly,
    required this.topProducts,
    required this.topCurators,
  });

  /// Reads one `affiliate_earnings` response.
  ///
  /// Tolerant by design, like every other administrator read: a missing key
  /// or an unexpected shape yields the empty answer rather than an exception,
  /// because this screen ships before the first order exists.
  factory AffiliateEarnings.fromJson(Object? value) {
    final json = value is Map<String, Object?>
        ? value
        : const <String, Object?>{};
    return AffiliateEarnings(
      windowDays: (json['window_days'] as num?)?.toInt() ?? 365,
      totals: EarningsTotals.fromJson(json['totals']),
      monthly: _rows(json['monthly'], EarningsMonth.fromRow),
      topProducts: _rows(json['top_products'], EarningsRanking.fromRow),
      topCurators: _rows(json['top_curators'], EarningsRanking.fromRow),
    );
  }

  /// Days the window covers.
  final int windowDays;

  /// Counts and money for the whole window.
  final EarningsTotals totals;

  /// One entry per month, most recent first.
  final List<EarningsMonth> monthly;

  /// The products that produced the most orders, most first.
  final List<EarningsRanking> topProducts;

  /// The curators whose products produced the most orders, most first.
  final List<EarningsRanking> topCurators;

  /// Whether the window recorded no order at all.
  bool get isEmpty => totals.orders == 0 && monthly.isEmpty;

  static List<T> _rows<T>(
    Object? value,
    T Function(Map<String, Object?> row) read,
  ) {
    if (value is! List<Object?>) return List.unmodifiable(const []);
    return List.unmodifiable(value.whereType<Map<String, Object?>>().map(read));
  }
}

/// Window-wide counts and money from `affiliate_earnings`.
class EarningsTotals {
  /// Creates the window totals.
  const EarningsTotals({
    required this.orders,
    required this.settledOrders,
    required this.invalidOrders,
    required this.paidAmount,
    required this.estimatedCommission,
    required this.settledCommission,
  });

  /// Reads the `totals` object.
  factory EarningsTotals.fromJson(Object? value) {
    final json = value is Map<String, Object?>
        ? value
        : const <String, Object?>{};
    return EarningsTotals(
      orders: (json['orders'] as num?)?.toInt() ?? 0,
      settledOrders: (json['settled_orders'] as num?)?.toInt() ?? 0,
      invalidOrders: (json['invalid_orders'] as num?)?.toInt() ?? 0,
      paidAmount: CurrencyAmount.listFrom(json['paid_amount']),
      estimatedCommission: CurrencyAmount.listFrom(
        json['estimated_commission'],
      ),
      settledCommission: CurrencyAmount.listFrom(json['settled_commission']),
    );
  }

  /// Orders recorded in the window, whatever their status.
  final int orders;

  /// Orders that reached settlement.
  final int settledOrders;

  /// Orders the provider marked invalid.
  final int invalidOrders;

  /// Paid merchandise value, excluding invalid orders.
  final List<CurrencyAmount> paidAmount;

  /// Estimated commission, excluding invalid orders.
  final List<CurrencyAmount> estimatedCommission;

  /// Commission on settled orders only.
  final List<CurrencyAmount> settledCommission;
}

/// One month of orders and commission.
class EarningsMonth {
  /// Creates a month row.
  const EarningsMonth({
    required this.month,
    required this.orders,
    required this.commission,
  });

  /// Reads one `monthly` row.
  factory EarningsMonth.fromRow(Map<String, Object?> row) {
    return EarningsMonth(
      month: row['month'] as String? ?? '',
      orders: (row['orders'] as num?)?.toInt() ?? 0,
      commission: CurrencyAmount.listFrom(row['commission']),
    );
  }

  /// The month as `YYYY-MM`.
  final String month;

  /// Orders placed that month.
  final int orders;

  /// Estimated commission that month, one figure per currency.
  final List<CurrencyAmount> commission;
}

/// One ranked product or curator inside an earnings window.
class EarningsRanking {
  /// Creates a ranked row.
  const EarningsRanking({
    required this.id,
    required this.name,
    required this.orders,
    required this.commission,
  });

  /// Reads one `top_products` or `top_curators` row.
  factory EarningsRanking.fromRow(Map<String, Object?> row) {
    return EarningsRanking(
      id: row['id'] as String? ?? '',
      name: row['name'] as String? ?? '',
      orders: (row['orders'] as num?)?.toInt() ?? 0,
      commission: CurrencyAmount.listFrom(row['commission']),
    );
  }

  /// Product or curator identifier.
  final String id;

  /// Product title or curator display name, empty when the row has neither.
  final String name;

  /// Orders attributed to the row.
  final int orders;

  /// Estimated commission, one figure per currency.
  final List<CurrencyAmount> commission;
}

/// The affiliate funnel, from `affiliate_funnel`.
class AffiliateFunnel {
  /// Creates a funnel report.
  const AffiliateFunnel({
    required this.windowDays,
    required this.impressions,
    required this.affiliateClicks,
    required this.orders,
    required this.attributedOrders,
    required this.attributionAvailable,
    required this.attributedCommission,
    required this.settledOrders,
    required this.invalidOrders,
    required this.estimatedPaidCommission,
    required this.estimatedFinishedCommission,
    this.clickThroughRate,
  });

  /// Reads one `affiliate_funnel` response.
  factory AffiliateFunnel.fromJson(Object? value) {
    final json = value is Map<String, Object?>
        ? value
        : const <String, Object?>{};
    return AffiliateFunnel(
      windowDays: (json['window_days'] as num?)?.toInt() ?? 365,
      impressions: (json['impressions'] as num?)?.toInt() ?? 0,
      affiliateClicks: (json['affiliate_clicks'] as num?)?.toInt() ?? 0,
      clickThroughRate: ContractValidation.nullableNumber(
        json,
        'click_through_rate',
        minimum: 0,
      ),
      orders: (json['orders'] as num?)?.toInt() ?? 0,
      attributedOrders: (json['attributed_orders'] as num?)?.toInt() ?? 0,
      attributionAvailable: json['attribution_available'] == true,
      attributedCommission: CurrencyAmount.listFrom(
        json['attributed_commission'],
      ),
      settledOrders: (json['settled_orders'] as num?)?.toInt() ?? 0,
      invalidOrders: (json['invalid_orders'] as num?)?.toInt() ?? 0,
      estimatedPaidCommission: CurrencyAmount.listFrom(
        json['estimated_paid_commission'],
      ),
      estimatedFinishedCommission: CurrencyAmount.listFrom(
        json['estimated_finished_commission'],
      ),
    );
  }

  /// Days the window covers.
  final int windowDays;

  /// Product views in the window.
  final int impressions;

  /// Outbound affiliate link openings in the window.
  final int affiliateClicks;

  /// Clicks per impression, or null with no impressions at all.
  ///
  /// A rate, not an amount, so it is a number rather than a string.
  final double? clickThroughRate;

  /// Orders recorded in the window.
  final int orders;

  /// Orders matched to the click that produced them.
  final int attributedOrders;

  /// Whether per-click attribution measured anything at all.
  ///
  /// False in every window today: `affiliate-link` sends one static tracking
  /// id, so the provider has no per-click identity to return and
  /// [attributedOrders] is zero because nothing was measured — not because
  /// nothing converted. The reader must say so instead of drawing the zero.
  final bool attributionAvailable;

  /// Commission on orders matched to a click.
  final List<CurrencyAmount> attributedCommission;

  /// Orders that reached settlement.
  final int settledOrders;

  /// Orders the provider marked invalid.
  final int invalidOrders;

  /// Estimated commission on paid orders.
  final List<CurrencyAmount> estimatedPaidCommission;

  /// Estimated commission on finished, settled orders.
  final List<CurrencyAmount> estimatedFinishedCommission;

  /// Whether the window recorded nothing at any stage.
  bool get isEmpty => impressions == 0 && affiliateClicks == 0 && orders == 0;
}
