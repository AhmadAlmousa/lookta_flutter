import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/lookta_tokens.dart';
import '../../../core/foundation/latin_digits.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/lookta_state_widgets.dart';
import '../application/admin_providers.dart';
import '../domain/csv_export.dart';
import '../domain/earnings_models.dart';
import '../domain/product_analytics.dart';
import 'admin_widgets.dart';
import 'csv_export_action.dart';

/// One product's recorded price and demand history.
///
/// The screen leads with how much history exists, because every figure below
/// it is only as good as that number — and today it is zero for every product
/// in the catalogue. A history view that opened with an empty chart would
/// look like a product nobody wants, rather than a product nobody has
/// measured.
class AdminProductAnalyticsPage extends ConsumerWidget {
  /// Creates the product history surface for [productId].
  const AdminProductAnalyticsPage({required this.productId, super.key});

  /// The product whose history is shown.
  final String productId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final history = ref.watch(productHistoryProvider(productId));
    return AdminPage(
      title: l10n.analyticsHistoryTitle,
      description: l10n.analyticsHistoryBody,
      onRefresh: () async {
        ref
          ..invalidate(productHistoryProvider(productId))
          ..invalidate(productConfidenceProvider(productId));
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AnalyticsWindowPicker(),
          _Confidence(productId: productId),
          const SizedBox(height: 12),
          AdminAsync<ProductHistory>(
            value: history,
            onRetry: () => ref.invalidate(productHistoryProvider(productId)),
            builder: (context, value) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _ProductHeader(product: value.product),
                const SizedBox(height: 12),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: _ExportHistory(
                    points: value.points,
                    windowDays: value.windowDays,
                    productSlug: value.product.slug,
                  ),
                ),
                const SizedBox(height: 12),
                if (value.isEmpty)
                  LooktaEmptyState(
                    icon: Icons.timeline_outlined,
                    title: l10n.analyticsHistoryEmptyTitle,
                    body: l10n.analyticsHistoryEmptyBody,
                  )
                else
                  _Points(points: value.points),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// How much history exists, stated as coverage rather than as quality.
class _Confidence extends ConsumerWidget {
  const _Confidence({required this.productId});

  final String productId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final confidence = ref.watch(productConfidenceProvider(productId));
    return AdminAsync<ProductConfidence>(
      value: confidence,
      onRetry: () => ref.invalidate(productConfidenceProvider(productId)),
      builder: (context, value) => AdminCard(
        title: l10n.analyticsConfidence,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 24,
              runSpacing: 16,
              children: [
                AdminMetric(
                  label: l10n.analyticsConfidenceLevel,
                  value: _levelLabel(context, value.level),
                  accent: _accent(
                    context,
                    measured: value.level != ConfidenceLevel.none,
                  ),
                ),
                AdminMetric(
                  label: l10n.analyticsConfidenceReadings,
                  value: '${value.snapshotCount}',
                  accent: _accent(context, measured: value.snapshotCount > 0),
                ),
                AdminMetric(
                  label: l10n.analyticsConfidenceSpan,
                  value: l10n.analyticsDays(value.historyDays),
                  accent: _accent(context, measured: value.historyDays > 0),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Repeated on every surface that shows the score, because the
            // word "confidence" invites exactly the wrong reading: a high
            // score means this database has watched the product for a while,
            // and says nothing about whether the product is any good.
            Text(
              l10n.analyticsConfidenceMeaning,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            if (value.isStale) ...[
              const SizedBox(height: 8),
              Text(
                l10n.analyticsConfidenceStale,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: context.semantics.warning,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  static String _levelLabel(BuildContext context, ConfidenceLevel level) =>
      switch (level) {
        ConfidenceLevel.none => context.l10n.analyticsConfidenceNone,
        ConfidenceLevel.low => context.l10n.analyticsConfidenceLow,
        ConfidenceLevel.medium => context.l10n.analyticsConfidenceMedium,
        ConfidenceLevel.high => context.l10n.analyticsConfidenceHigh,
      };
}

/// The product the history belongs to, and its price range.
class _ProductHeader extends StatelessWidget {
  const _ProductHeader({required this.product});

  final HistoryProduct product;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return AdminCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            product.title.isEmpty ? l10n.analyticsUntitled : product.title,
            style: theme.textTheme.titleLarge,
          ),
          if (product.categoryName case final category?)
            Text(
              category,
              style: theme.textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          if (product.sourceShopName case final shop?)
            Text(
              shop,
              style: theme.textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 24,
            runSpacing: 16,
            children: [
              AdminMetric(
                label: l10n.analyticsPrice,
                value: product.price.isEmpty
                    ? l10n.analyticsNoPrice
                    : _moneyLabel(product.price.first),
                accent: _accent(context, measured: product.price.isNotEmpty),
              ),
              // Absent rather than equal to today's price when nothing was
              // recorded: a low that is really just the current price would
              // read as a fact about the product's price history.
              AdminMetric(
                label: l10n.analyticsLowestPrice,
                value: product.lowestPrice.isEmpty
                    ? l10n.analyticsNotMeasured
                    : _moneyLabel(product.lowestPrice.first),
                accent: _accent(
                  context,
                  measured: product.lowestPrice.isNotEmpty,
                ),
              ),
              AdminMetric(
                label: l10n.analyticsHighestPrice,
                value: product.highestPrice.isEmpty
                    ? l10n.analyticsNotMeasured
                    : _moneyLabel(product.highestPrice.first),
                accent: _accent(
                  context,
                  measured: product.highestPrice.isNotEmpty,
                ),
              ),
              AdminMetric(
                label: l10n.analyticsOrders30d,
                value:
                    product.orders30d?.toString() ?? l10n.analyticsNotMeasured,
                accent: _accent(context, measured: product.orders30d != null),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// The readings themselves, newest first.
class _Points extends StatelessWidget {
  const _Points({required this.points});

  final List<HistoryPoint> points;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).languageCode;
    return AdminCard(
      title: l10n.analyticsReadings,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final point in points.reversed)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      LatinDigits.dateTime(locale, point.observedAt),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    point.price.isEmpty
                        ? l10n.analyticsNoPrice
                        : _moneyLabel(point.price.first),
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    point.orders30d?.toString() ?? l10n.analyticsNotMeasured,
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// One money figure, formatted from the string the server sent.
String _moneyLabel(CurrencyAmount amount) => amount.currencyCode.isEmpty
    ? amount.amount
    : '${amount.amount} ${amount.currencyCode}';

/// The accent an [AdminMetric] carries, which says whether it is a
/// measurement rather than an absence.
Color _accent(BuildContext context, {required bool measured}) => measured
    ? Theme.of(context).colorScheme.primary
    : Theme.of(context).colorScheme.onSurfaceVariant;

/// Exports the product's price and demand history as CSV, newest reading
/// first, matching the order [_Points] renders them on screen.
class _ExportHistory extends StatelessWidget {
  const _ExportHistory({
    required this.points,
    required this.windowDays,
    required this.productSlug,
  });

  final List<HistoryPoint> points;
  final int windowDays;
  final String productSlug;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final price = MoneyColumns(l10n.analyticsPrice, [
      for (final point in points) point.price,
    ]);
    return CsvExportAction(
      header: [
        l10n.csvColumnObservedAt,
        ...price.headers(),
        l10n.analyticsOrders30d,
        l10n.csvColumnAvailability,
        l10n.shopFeedback,
      ],
      rows: [
        for (final point in points.reversed)
          [
            point.observedAt.toIso8601String(),
            ...price.valuesFor(point.price),
            point.orders30d?.toString() ?? '',
            point.availability == null
                ? ''
                : sanitizeForSpreadsheet(point.availability!),
            point.positiveFeedbackPercent?.toStringAsFixed(1) ?? '',
          ],
      ],
      filename: csvExportFilename(
        surface: productSlug.isEmpty
            ? 'product-history'
            : 'product-history-$productSlug',
        windowDays: windowDays,
        exportedAt: DateTime.now(),
      ),
      shareSubject: l10n.csvShareSubjectProductHistory,
    );
  }
}
