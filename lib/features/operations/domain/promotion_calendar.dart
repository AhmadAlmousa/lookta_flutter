/// The promotion expiry calendar, from `promotion_expiry_calendar()`.
///
/// One list merging two unrelated sources: the provider's cached coupons in
/// `affiliate_promotions` and this platform's own campaign windows in
/// `product_campaigns`. They share only an end date, which is what the
/// calendar is sorted by and what every countdown here measures.
///
/// Nothing in this library is money. The server publishes no amount at all,
/// so there is no decimal-text rule to honour and no currency total to carry
/// — [PromotionEntry.currencyCode] is a bare code naming the currency a
/// coupon's product is priced in, never a figure.
///
/// Two absences are modelled rather than smoothed over, because both are
/// facts the database does not hold and inventing either would be a lie the
/// screen could not walk back:
///
///   * An entry with no `ends_at` never expires. It has no countdown, so
///     [ExpiryBand.undated] is a band of its own instead of a zero.
///   * A campaign records no currency and no market, and a coupon's product
///     may be gone. Every one of those arrives null.
library;

/// Which table an entry came from, and therefore where tapping it goes.
enum PromotionKind {
  /// A cached provider coupon, which opens its product.
  coupon('coupon'),

  /// A campaign window, which opens the campaigns screen.
  campaign('campaign'),

  /// A kind this build does not recognise.
  unknown('');

  const PromotionKind(this.wireName);

  /// Value the server sends in `kind`.
  final String wireName;

  /// Resolves a wire value, falling back to [unknown].
  ///
  /// An unrecognised kind means the server learned a third source ahead of
  /// this build. The row still describes a real expiry, so it renders plainly
  /// rather than disappearing from a calendar an operator is relying on.
  static PromotionKind fromWire(Object? value) {
    for (final kind in values) {
      if (kind != unknown && kind.wireName == value) return kind;
    }
    return unknown;
  }
}

/// Which authorisation branch inside the RPC produced the list.
enum CalendarScope {
  /// Every coupon and every campaign in the catalogue.
  administrator('administrator'),

  /// Only the caller's own campaigns and their own products' coupons.
  own('own'),

  /// A scope this build does not recognise.
  unknown('');

  const CalendarScope(this.wireName);

  /// Value the server sends in `scope`.
  final String wireName;

  /// Resolves a wire value, falling back to [unknown].
  static CalendarScope fromWire(Object? value) {
    for (final scope in values) {
      if (scope != unknown && scope.wireName == value) return scope;
    }
    return unknown;
  }
}

/// How urgent one entry's expiry is, which is what colours its countdown.
enum ExpiryBand {
  /// The window has already closed.
  expired,

  /// Seven days or fewer remain.
  soon,

  /// More than seven days remain.
  later,

  /// The entry has no end date, so it has no countdown at all.
  undated,
}

/// Which slice of the calendar is on screen.
enum PromotionFilter {
  /// Everything that has not closed yet, including undated entries.
  ///
  /// An entry with no end date is live by definition, so hiding it from the
  /// default view would be the surprising behaviour rather than the safe one.
  upcoming,

  /// Only windows that have already closed.
  expired,

  /// Every entry, in one list.
  all,
}

/// One coupon or campaign window on the calendar.
class PromotionEntry {
  /// Creates a calendar entry.
  const PromotionEntry({
    required this.id,
    required this.kind,
    required this.title,
    this.productId,
    this.slug,
    this.productTitle,
    this.code,
    this.startsAt,
    this.endsAt,
    this.countryCode,
    this.currencyCode,
  });

  /// Reads one `entries` row.
  ///
  /// Tolerant like every other operational read: a missing key becomes null
  /// rather than an exception, because this surface ships before the first
  /// coupon or campaign exists and a parse failure would hide the empty
  /// state that explains why.
  factory PromotionEntry.fromRow(Map<String, Object?> row) {
    return PromotionEntry(
      id: row['id'] as String? ?? '',
      kind: PromotionKind.fromWire(row['kind']),
      title: row['title'] as String? ?? '',
      productId: _text(row['product_id']),
      slug: _text(row['slug']),
      productTitle: _text(row['product_title']),
      code: _text(row['code']),
      startsAt: _time(row['starts_at']),
      endsAt: _time(row['ends_at']),
      countryCode: _text(row['country_code']),
      currencyCode: _text(row['currency_code']),
    );
  }

  /// Row identifier, unique only within its own [kind].
  final String id;

  /// Which source the entry came from.
  final PromotionKind kind;

  /// The coupon's benefit, or the campaign's default title.
  ///
  /// `affiliate_promotions` has no title column at all. `benefit` is its only
  /// human-readable description and is never null, so it is what a coupon
  /// shows here.
  final String title;

  /// Product a coupon was cached against, null for a campaign.
  final String? productId;

  /// Product slug for a coupon, campaign slug for a campaign.
  ///
  /// Null when a coupon outlived its product, in which case the entry has
  /// nowhere to navigate to.
  final String? slug;

  /// Arabic product title for a coupon, null for a campaign.
  final String? productTitle;

  /// Checkout code, null when the offer needs none.
  final String? code;

  /// When the window opens, null when the source did not record one.
  final DateTime? startsAt;

  /// When the window closes, null when the entry never expires.
  final DateTime? endsAt;

  /// Market a coupon applies to, null for a campaign.
  final String? countryCode;

  /// Currency a coupon's product is priced in, null for a campaign.
  ///
  /// Neither source table records a currency of its own, so this is the
  /// closest true fact rather than the promotion's own denomination.
  final String? currencyCode;

  /// What is shown beneath the title: the product, or the campaign slug.
  String? get subtitle => switch (kind) {
    PromotionKind.coupon => productTitle ?? slug,
    _ => slug,
  };

  /// Whole days left before [endsAt], rounded up, or null when undated.
  ///
  /// Rounded up so an offer with eleven hours left reads `1d` rather than
  /// `0d`: a countdown that reaches zero while the window is still open
  /// would be read as expired.
  int? daysRemaining(DateTime now) {
    final end = endsAt;
    if (end == null) return null;
    final seconds = end.difference(now).inSeconds;
    return (seconds / Duration.secondsPerDay).ceil();
  }

  /// Which urgency band this entry falls into at [now].
  ExpiryBand band(DateTime now) {
    final end = endsAt;
    if (end == null) return ExpiryBand.undated;
    if (!end.isAfter(now)) return ExpiryBand.expired;
    return (daysRemaining(now) ?? 0) <= urgentDays
        ? ExpiryBand.soon
        : ExpiryBand.later;
  }

  /// Days remaining at or below which an entry counts as urgent.
  static const urgentDays = 7;

  static String? _text(Object? value) {
    if (value is! String || value.isEmpty) return null;
    return value;
  }

  static DateTime? _time(Object? value) {
    if (value is! String) return null;
    return DateTime.tryParse(value)?.toLocal();
  }
}

/// The whole calendar: the entries plus what explains an empty one.
class PromotionCalendar {
  /// Creates a calendar.
  const PromotionCalendar({
    required this.generatedAt,
    required this.scope,
    required this.couponTotal,
    required this.campaignTotal,
    required this.entryLimit,
    required this.truncated,
    required this.entries,
  });

  /// Reads one `promotion_expiry_calendar` response.
  factory PromotionCalendar.fromJson(Object? value) {
    final json = value is Map<String, Object?>
        ? value
        : const <String, Object?>{};
    final rows = json['entries'];
    return PromotionCalendar(
      generatedAt:
          DateTime.tryParse(json['generated_at'] as String? ?? '')?.toLocal() ??
          DateTime.fromMillisecondsSinceEpoch(0),
      scope: CalendarScope.fromWire(json['scope']),
      couponTotal: (json['coupon_total'] as num?)?.toInt() ?? 0,
      campaignTotal: (json['campaign_total'] as num?)?.toInt() ?? 0,
      entryLimit: (json['entry_limit'] as num?)?.toInt() ?? 0,
      truncated: json['truncated'] == true,
      entries: rows is! List<Object?>
          ? const <PromotionEntry>[]
          : List.unmodifiable(
              rows.whereType<Map<String, Object?>>().map(
                PromotionEntry.fromRow,
              ),
            ),
    );
  }

  /// The empty calendar, used when there is no backend to ask.
  static final empty = PromotionCalendar(
    generatedAt: DateTime.fromMillisecondsSinceEpoch(0),
    scope: CalendarScope.unknown,
    couponTotal: 0,
    campaignTotal: 0,
    entryLimit: 0,
    truncated: false,
    entries: const <PromotionEntry>[],
  );

  /// When the server built the answer, and what countdowns measure against.
  final DateTime generatedAt;

  /// Which authorisation branch answered.
  final CalendarScope scope;

  /// Active coupons this caller may see, before the server's own bound.
  ///
  /// Zero is the load-bearing value: it says no coupon has ever been cached,
  /// which is what an empty screen has to explain rather than imply.
  final int couponTotal;

  /// Non-archived campaigns this caller may see, before the server's bound.
  final int campaignTotal;

  /// Most entries the server was willing to return.
  final int entryLimit;

  /// Whether more rows existed than the server would return.
  final bool truncated;

  /// Every entry, soonest expiry first and undated last.
  final List<PromotionEntry> entries;

  /// Whether neither source holds a single row for this caller.
  bool get isEmpty => entries.isEmpty;

  /// Whether no coupon exists at all, however the calendar is filtered.
  ///
  /// True today for every caller, and the reason is a provider limitation
  /// rather than an absence of offers: the promotion API supports no GCC
  /// market, so nothing is ever cached for this product's primary audience.
  bool get hasNoCoupons => couponTotal == 0;

  /// The entries [filter] selects, in the order the server sorted them.
  List<PromotionEntry> visible(PromotionFilter filter, DateTime now) {
    return switch (filter) {
      PromotionFilter.all => entries,
      PromotionFilter.expired =>
        entries
            .where((entry) => entry.band(now) == ExpiryBand.expired)
            .toList(growable: false),
      PromotionFilter.upcoming =>
        entries
            .where((entry) => entry.band(now) != ExpiryBand.expired)
            .toList(growable: false),
    };
  }
}
