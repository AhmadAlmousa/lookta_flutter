import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/lookta_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/lookta_state_widgets.dart';
import '../application/admin_providers.dart';
import '../domain/csv_export.dart';
import '../domain/earnings_models.dart';
import '../domain/shop_analytics.dart';
import 'admin_widgets.dart';
import 'csv_export_action.dart';

/// Which AliExpress shops this catalogue was sourced from, and how they differ.
///
/// The screen leads with a refusal, deliberately. Decision 12 makes three
/// commission rates the defining content of shop analytics, and none of the
/// three is stored anywhere in this database — so the rates are shown as
/// named absences rather than left out, and rather than printed as 0%. A
/// missing row would let a reader assume the question was never asked; a zero
/// would tell them a shop pays nothing.
///
/// Everything below that refusal is real: twelve shops with real prices and
/// real provider order counts.
class AdminShopAnalyticsPage extends ConsumerWidget {
  /// Creates the shop analytics surface.
  const AdminShopAnalyticsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final analytics = ref.watch(shopAnalyticsProvider);
    return AdminPage(
      title: l10n.navShopAnalytics,
      description: l10n.shopAnalyticsBody,
      onRefresh: () async => ref.invalidate(shopAnalyticsProvider),
      child: AdminAsync<ShopAnalytics>(
        value: analytics,
        onRetry: () => ref.invalidate(shopAnalyticsProvider),
        builder: (context, value) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AnalyticsWindowPicker(),
            _Commission(commission: value.commission),
            const SizedBox(height: 12),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: _ExportShops(analytics: value),
            ),
            const SizedBox(height: 12),
            if (value.isEmpty)
              LooktaEmptyState(
                icon: Icons.storefront_outlined,
                title: l10n.shopAnalyticsEmptyTitle,
                body: l10n.shopAnalyticsEmptyBody,
              )
            else ...[
              _Overview(analytics: value),
              const SizedBox(height: 12),
              for (final shop in value.shops) _ShopCard(shop: shop),
              if (value.truncated) _Note(text: l10n.shopAnalyticsTruncated),
            ],
          ],
        ),
      ),
    );
  }
}

/// The three commission rates, and why none of them has a value.
class _Commission extends StatelessWidget {
  const _Commission({required this.commission});

  final ShopCommission commission;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return AdminCard(
      title: l10n.shopCommissionTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 24,
            runSpacing: 16,
            children: [
              for (final rate in commission.rates)
                AdminMetric(
                  label: _rateLabel(context, rate.name),
                  value: rate.value == null
                      ? l10n.shopCommissionNotStored
                      : '${rate.value!.toStringAsFixed(2)}%',
                  accent: rate.value == null
                      ? Theme.of(context).colorScheme.onSurfaceVariant
                      : Theme.of(context).colorScheme.primary,
                ),
            ],
          ),
          const SizedBox(height: 12),
          // The sentence that keeps this screen honest. Not "no commission
          // yet", which would read as a value time will supply: the column
          // exists and nothing has ever written to it, and nothing will until
          // the affiliate permission is granted.
          Text(
            l10n.shopCommissionExplanation,
            style: theme.textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          // Why they are three figures rather than one: the provider's rules
          // differ for each, and collapsing them would overstate earnings.
          Text(
            l10n.shopCommissionWhyThree,
            style: theme.textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  static String _rateLabel(BuildContext context, CommissionRateName name) =>
      switch (name) {
        CommissionRateName.standard => context.l10n.shopCommissionStandard,
        CommissionRateName.relevantMarket =>
          context.l10n.shopCommissionRelevantMarket,
        CommissionRateName.hotProduct => context.l10n.shopCommissionHotProduct,
        CommissionRateName.unknown => context.l10n.shopCommissionUnknown,
      };
}

/// How many shops there are, and what falls outside them.
class _Overview extends StatelessWidget {
  const _Overview({required this.analytics});

  final ShopAnalytics analytics;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AdminCard(
      title: l10n.shopAnalyticsOverview,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 24,
            runSpacing: 16,
            children: [
              AdminMetric(
                label: l10n.shopAnalyticsShops,
                value: '${analytics.shopCount}',
                accent: Theme.of(context).colorScheme.primary,
              ),
              AdminMetric(
                label: l10n.shopAnalyticsWithoutShop,
                value: '${analytics.productsWithoutShop}',
                accent: analytics.productsWithoutShop > 0
                    ? context.semantics.warning
                    : Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ],
          ),
          if (analytics.productsWithoutShop > 0) ...[
            const SizedBox(height: 8),
            _Note(text: l10n.shopAnalyticsWithoutShopNote),
          ],
        ],
      ),
    );
  }
}

/// One shop's slice of the catalogue.
class _ShopCard extends StatelessWidget {
  const _ShopCard({required this.shop});

  final ShopRow shop;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(shop.shopName, style: theme.textTheme.titleMedium),
            const SizedBox(height: 12),
            Wrap(
              spacing: 24,
              runSpacing: 16,
              children: [
                AdminMetric(
                  label: l10n.shopProducts,
                  value: '${shop.productCount}',
                  accent: Theme.of(context).colorScheme.primary,
                ),
                AdminMetric(
                  label: l10n.shopApproved,
                  value: '${shop.approvedCount}',
                  accent: context.semantics.success,
                ),
                // Null when nothing was measured, which is not the same as a
                // shop measured at zero orders — and the label says which.
                AdminMetric(
                  label: l10n.shopOrders30d,
                  value:
                      shop.orders30d?.toString() ?? l10n.shopDemandNotMeasured,
                  accent: shop.hasDemand
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                AdminMetric(
                  label: l10n.shopFeedback,
                  value: shop.feedbackPercent == null
                      ? l10n.shopDemandNotMeasured
                      : '${shop.feedbackPercent!.toStringAsFixed(1)}%',
                  accent: shop.feedbackPercent == null
                      ? Theme.of(context).colorScheme.onSurfaceVariant
                      : context.semantics.success,
                ),
                if (shop.driftCount > 0)
                  AdminMetric(
                    label: l10n.shopDrift,
                    value: '${shop.driftCount}',
                    accent: context.semantics.warning,
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 24,
              runSpacing: 12,
              children: [
                _MoneyFigure(
                  label: l10n.shopLowestPrice,
                  amounts: shop.lowestPrice,
                ),
                _MoneyFigure(
                  label: l10n.shopHighestPrice,
                  amounts: shop.highestPrice,
                ),
                _MoneyFigure(
                  label: l10n.shopCatalogueValue,
                  amounts: shop.catalogueValue,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// A labelled money figure, one line per currency.
class _MoneyFigure extends StatelessWidget {
  const _MoneyFigure({required this.label, required this.amounts});

  final String label;
  final List<CurrencyAmount> amounts;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        if (amounts.isEmpty)
          Text(
            context.l10n.shopNoPrice,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          )
        else
          for (final amount in amounts)
            Text(
              amount.currencyCode.isEmpty
                  ? amount.amount
                  : '${amount.amount} ${amount.currencyCode}',
              style: theme.textTheme.bodyMedium,
            ),
      ],
    );
  }
}

/// A quiet explanatory line.
class _Note extends StatelessWidget {
  const _Note({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context).textTheme.bodySmall?.copyWith(
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    );
  }
}

/// Exports the shop table as CSV — every shop row, one column per currency
/// each money figure actually uses, in the same order the cards above show
/// them.
class _ExportShops extends StatelessWidget {
  const _ExportShops({required this.analytics});

  final ShopAnalytics analytics;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lowestPrice = MoneyColumns(l10n.shopLowestPrice, [
      for (final shop in analytics.shops) shop.lowestPrice,
    ]);
    final highestPrice = MoneyColumns(l10n.shopHighestPrice, [
      for (final shop in analytics.shops) shop.highestPrice,
    ]);
    final catalogueValue = MoneyColumns(l10n.shopCatalogueValue, [
      for (final shop in analytics.shops) shop.catalogueValue,
    ]);
    return CsvExportAction(
      header: [
        l10n.csvColumnShopName,
        l10n.shopProducts,
        l10n.shopApproved,
        l10n.shopOrders30d,
        l10n.shopFeedback,
        l10n.shopDrift,
        ...lowestPrice.headers(),
        ...highestPrice.headers(),
        ...catalogueValue.headers(),
      ],
      rows: [
        for (final shop in analytics.shops)
          [
            sanitizeForSpreadsheet(shop.shopName),
            '${shop.productCount}',
            '${shop.approvedCount}',
            shop.orders30d?.toString() ?? '',
            shop.feedbackPercent?.toStringAsFixed(1) ?? '',
            '${shop.driftCount}',
            ...lowestPrice.valuesFor(shop.lowestPrice),
            ...highestPrice.valuesFor(shop.highestPrice),
            ...catalogueValue.valuesFor(shop.catalogueValue),
          ],
      ],
      filename: csvExportFilename(
        surface: 'shop-analytics',
        windowDays: analytics.windowDays,
        exportedAt: DateTime.now(),
      ),
      shareSubject: l10n.csvShareSubjectShopAnalytics,
    );
  }
}
