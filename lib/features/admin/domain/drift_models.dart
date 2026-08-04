/// Snapshot drift and affiliate alert models.
///
/// Both surfaces read plain tables under the administrator's row-level
/// policies rather than an RPC, so these parse PostgREST wire rows.
///
/// The behaviour specification describes an `ali_changed` flag and separate
/// `ali_sale_price`/`ali_feedback_pct`/`ali_orders_30d` columns. Neither
/// exists. `ali-sync` sets `products.snapshot_has_drift` and records the move
/// in `products.ali_change_diff`, keyed by the frozen editorial column it
/// belongs to — so accepting a drift writes back to `products` itself.
library;

/// A frozen editorial column `ali-sync` compares against the live listing.
///
/// The three names are the only keys `ali_change_diff` carries besides
/// `syncedAt`, and each is also the column an accepted drift writes to.
enum DriftField {
  /// Snapshot price, in major units of the product's own currency.
  priceAmount('price_amount'),

  /// Seller's positive-feedback percentage, `0`–`100`.
  positiveFeedbackPercent('positive_feedback_percent'),

  /// Orders the listing reported over the trailing 30 days.
  orders30d('orders_30d');

  const DriftField(this.column);

  /// Column on `products`, and the key naming it inside `ali_change_diff`.
  final String column;

  /// Resolves a diff key, or `null` for anything that is not a frozen column.
  ///
  /// Returns `null` rather than throwing so `syncedAt` — and any key a later
  /// sync starts writing — is skipped instead of failing the whole read.
  static DriftField? fromWire(Object? key) {
    for (final field in values) {
      if (field.column == key) return field;
    }
    return null;
  }
}

/// One frozen column's move, as the sync recorded it.
class DriftChange {
  /// Creates a recorded change.
  const DriftChange({required this.field, this.from, this.to});

  /// Column that moved.
  final DriftField field;

  /// Value frozen in the editorial snapshot, or `null` if it was never set.
  final num? from;

  /// Value the live listing reported, or `null` if it no longer reports one.
  final num? to;

  /// Whether this is a price that fell.
  ///
  /// A fall is the movement worth pointing at: it is the one an administrator
  /// most often accepts, and the one a shopper benefits from.
  bool get isPriceDrop {
    if (field != DriftField.priceAmount) return false;
    final (before, after) = (from, to);
    return before != null && after != null && after < before;
  }
}

/// A product whose frozen snapshot no longer matches the live listing.
class DriftedProduct {
  /// Creates a drifted product.
  const DriftedProduct({
    required this.id,
    required this.slug,
    required this.titleAr,
    required this.changes,
    this.priceCurrency,
    this.heroUrl,
    this.syncedAt,
  });

  /// Reads a `products` row selected with its gallery.
  ///
  /// Unparseable or unknown diff entries are dropped, so a diff the sync
  /// widens later renders the fields this build understands instead of
  /// failing the queue.
  factory DriftedProduct.fromRow(Map<String, Object?> row) {
    final diff = row['ali_change_diff'];
    final entries = diff is Map<Object?, Object?>
        ? diff.entries
        : const Iterable<MapEntry<Object?, Object?>>.empty();
    final changes = <DriftChange>[];
    for (final entry in entries) {
      final field = DriftField.fromWire(entry.key);
      final value = entry.value;
      if (field == null || value is! Map<Object?, Object?>) continue;
      changes.add(
        DriftChange(
          field: field,
          from: _number(value['from']),
          to: _number(value['to']),
        ),
      );
    }
    // Presented in column order rather than the order the sync happened to
    // write them, so two cards never disagree about where price sits.
    changes.sort((a, b) => a.field.index.compareTo(b.field.index));
    return DriftedProduct(
      id: row['id']! as String,
      slug: row['slug'] as String? ?? '',
      titleAr: row['title_ar'] as String? ?? '',
      changes: List.unmodifiable(changes),
      priceCurrency: row['price_currency'] as String?,
      heroUrl: _hero(row['product_media']),
      syncedAt: diff is Map<Object?, Object?>
          ? DateTime.tryParse(diff['syncedAt'] as String? ?? '')?.toLocal()
          : null,
    );
  }

  /// Stable product identifier.
  final String id;

  /// Public slug.
  final String slug;

  /// Arabic editorial title.
  final String titleAr;

  /// Every recognised column that moved, in column order.
  final List<DriftChange> changes;

  /// Currency the snapshot price is denominated in.
  final String? priceCurrency;

  /// Hero image source, or `null` when the product has no gallery.
  final String? heroUrl;

  /// When the sync observed the drift, if it recorded a timestamp.
  final DateTime? syncedAt;

  /// The update an Accept writes: each live value, then the cleared flag.
  ///
  /// `editor_revision` is absent on purpose and must stay absent. It is the
  /// curator's edit-conflict token, and none of these columns is one a curator
  /// writes, so bumping it here would refuse their next save for a change they
  /// never made — the same reasoning that keeps the rating override off it.
  /// No trigger bumps it either, so this map is the whole story.
  Map<String, Object?> get acceptPatch => <String, Object?>{
    for (final change in changes) change.field.column: change.to,
    ...dismissPatch,
  };

  /// The update a Dismiss writes: the flag and the diff, nothing else.
  static const dismissPatch = <String, Object?>{
    'snapshot_has_drift': false,
    'ali_change_diff': null,
  };

  /// Chooses the hero row, falling back to the lowest sort order.
  ///
  /// The gallery is embedded rather than ordered by PostgREST because a
  /// product with no hero flag still has a first image worth showing.
  static String? _hero(Object? media) {
    if (media is! List) return null;
    Map<Object?, Object?>? best;
    for (final entry in media) {
      if (entry is! Map<Object?, Object?>) continue;
      if (entry['source_url'] is! String) continue;
      if (best == null || _outranks(entry, best)) best = entry;
    }
    return best?['source_url'] as String?;
  }

  static bool _outranks(
    Map<Object?, Object?> candidate,
    Map<Object?, Object?> incumbent,
  ) {
    final candidateIsHero = candidate['is_hero'] == true;
    final incumbentIsHero = incumbent['is_hero'] == true;
    if (candidateIsHero != incumbentIsHero) return candidateIsHero;
    final candidateOrder = _number(candidate['sort_order']) ?? 0;
    final incumbentOrder = _number(incumbent['sort_order']) ?? 0;
    return candidateOrder < incumbentOrder;
  }

  static num? _number(Object? value) => switch (value) {
    final num number => number,
    // PostgREST returns `numeric` as a string to keep its precision, the same
    // reason the product parsers accept one.
    final String text => num.tryParse(text),
    _ => null,
  };
}

/// A material change the sync judged worth telling an operator about.
enum AffiliateAlertType {
  /// Price moved by at least the materiality threshold.
  price('price'),

  /// Commission rate fell.
  commission('commission'),

  /// A promotion reached its end date.
  promotionExpiry('promotion_expiry'),

  /// The listing transitioned into or out of being purchasable.
  availability('availability'),

  /// A type this build does not recognise.
  unknown('');

  const AffiliateAlertType(this.wireName);

  /// Value stored in `affiliate_data_alerts.alert_type`.
  final String wireName;

  /// Resolves a stored type, falling back to [unknown].
  ///
  /// The column carries a check constraint, so an unrecognised value means
  /// the constraint widened ahead of this build — worth rendering plainly
  /// rather than hiding the row.
  static AffiliateAlertType fromWire(Object? value) {
    for (final type in values) {
      if (type != unknown && type.wireName == value) return type;
    }
    return unknown;
  }
}

/// One row of the affiliate alert feed, with the product it names.
class AffiliateAlert {
  /// Creates an alert.
  const AffiliateAlert({
    required this.id,
    required this.productId,
    required this.type,
    required this.observedAt,
    required this.productTitle,
    required this.productSlug,
    this.before,
    this.after,
    this.isAcknowledged = false,
  });

  /// Reads an `affiliate_data_alerts` row joined to its product.
  factory AffiliateAlert.fromRow(Map<String, Object?> row) {
    final product = row['products'];
    return AffiliateAlert(
      id: row['id']! as String,
      productId: row['product_id'] as String? ?? '',
      type: AffiliateAlertType.fromWire(row['alert_type']),
      observedAt:
          DateTime.tryParse(row['observed_at'] as String? ?? '')?.toLocal() ??
          DateTime.now(),
      productTitle: product is Map<Object?, Object?>
          ? product['title_ar'] as String? ?? ''
          : '',
      productSlug: product is Map<Object?, Object?>
          ? product['slug'] as String? ?? ''
          : '',
      before: describePayload(row['before_value']),
      after: describePayload(row['after_value']),
      isAcknowledged: row['acknowledged_at'] != null,
    );
  }

  /// Stable alert identifier.
  final String id;

  /// Product the alert is about.
  final String productId;

  /// What kind of change this is.
  final AffiliateAlertType type;

  /// When the sync observed it.
  final DateTime observedAt;

  /// Arabic editorial title of the product.
  final String productTitle;

  /// Public slug, for navigating to the product.
  final String productSlug;

  /// Readable rendering of `before_value`, or `null` when none was recorded.
  final String? before;

  /// Readable rendering of `after_value`, or `null` when none was recorded.
  final String? after;

  /// Whether an administrator has already acknowledged this alert.
  final bool isAcknowledged;

  /// Renders a nullable jsonb payload without assuming its shape.
  ///
  /// Both value columns are free-form jsonb written by `ali-sync`, so the
  /// honest rendering is whatever it recorded. Returns `null` for a null or
  /// empty payload so the surface can say the value was never recorded rather
  /// than showing an empty string.
  static String? describePayload(Object? value) {
    if (value == null) return null;
    if (value is Map<Object?, Object?>) {
      if (value.isEmpty) return null;
      return value.entries
          .map((entry) => '${entry.key}: ${entry.value}')
          .join(', ');
    }
    final text = '$value';
    return text.isEmpty ? null : text;
  }
}
