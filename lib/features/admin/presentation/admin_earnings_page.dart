import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/lookta_tokens.dart';
import '../../../core/domain/app_failure.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/lookta_state_widgets.dart';
import '../../curator/presentation/curator_widgets.dart';
import '../application/admin_providers.dart';
import '../domain/earnings_models.dart';
import 'admin_widgets.dart';

/// Whether the affiliate catalogue made money, and how far shoppers got.
///
/// Every money figure on this page is a list of per-currency amounts rather
/// than one number: an order settles in whatever currency the buyer paid, so
/// two currencies are two figures and adding them would invent a third.
/// Amounts are also strings the whole way down — the server sends `numeric`
/// as text so the cent survives, and formatting from the string keeps it.
class AdminEarningsPage extends ConsumerWidget {
  /// Creates the affiliate earnings surface.
  const AdminEarningsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final earnings = ref.watch(affiliateEarningsProvider);
    return AdminPage(
      title: context.l10n.navEarnings,
      description: context.l10n.earningsBody,
      onRefresh: () async {
        ref
          ..invalidate(affiliateEarningsProvider)
          ..invalidate(affiliateFunnelProvider);
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AnalyticsWindowPicker(),
          AdminAsync<AffiliateEarnings>(
            value: earnings,
            onRetry: () => ref.invalidate(affiliateEarningsProvider),
            builder: (context, value) => value.isEmpty
                // No zeroes here on purpose: this screen ships before the
                // first order exists, so a row of zeroes would read as a
                // measurement of nothing rather than as nothing measured.
                ? LooktaEmptyState(
                    icon: Icons.payments_outlined,
                    title: context.l10n.earningsEmptyTitle,
                    body: context.l10n.earningsEmptyBody,
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _Totals(totals: value.totals),
                      _Monthly(months: value.monthly),
                      _Ranking(
                        title: context.l10n.earningsTopProducts,
                        emptyBody: context.l10n.earningsTopProductsEmpty,
                        fallbackName: context.l10n.earningsUntitledProduct,
                        rows: value.topProducts,
                      ),
                      _Ranking(
                        title: context.l10n.earningsTopCurators,
                        emptyBody: context.l10n.earningsTopCuratorsEmpty,
                        fallbackName: context.l10n.earningsUnnamedCurator,
                        rows: value.topCurators,
                      ),
                    ],
                  ),
          ),
          const _Funnel(),
          const _PullOrdersButton(),
        ],
      ),
    );
  }
}

/// The six figures the window is judged on.
class _Totals extends StatelessWidget {
  const _Totals({required this.totals});

  final EarningsTotals totals;

  @override
  Widget build(BuildContext context) {
    return AdminCard(
      child: Wrap(
        spacing: 28,
        runSpacing: 18,
        children: [
          _CountFigure(
            label: context.l10n.earningsOrders,
            value: totals.orders,
          ),
          _CountFigure(
            label: context.l10n.earningsSettled,
            value: totals.settledOrders,
          ),
          _CountFigure(
            label: context.l10n.earningsInvalid,
            value: totals.invalidOrders,
          ),
          _MoneyFigure(
            label: context.l10n.earningsPaidGmv,
            amounts: totals.paidAmount,
          ),
          _MoneyFigure(
            label: context.l10n.earningsEstimatedCommission,
            amounts: totals.estimatedCommission,
            accent: true,
          ),
          _MoneyFigure(
            label: context.l10n.earningsSettledCommission,
            amounts: totals.settledCommission,
          ),
        ],
      ),
    );
  }
}

/// One month, its orders, and what they earned in each currency.
class _Monthly extends StatelessWidget {
  const _Monthly({required this.months});

  final List<EarningsMonth> months;

  @override
  Widget build(BuildContext context) {
    return AdminCard(
      title: context.l10n.earningsMonthly,
      child: months.isEmpty
          ? Text(context.l10n.earningsMonthlyEmpty)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final month in months)
                  _Row(
                    name: month.month,
                    orders: month.orders,
                    commission: month.commission,
                  ),
              ],
            ),
    );
  }
}

/// A ranked list of products or curators, most orders first.
class _Ranking extends StatelessWidget {
  const _Ranking({
    required this.title,
    required this.emptyBody,
    required this.fallbackName,
    required this.rows,
  });

  final String title;
  final String emptyBody;
  final String fallbackName;
  final List<EarningsRanking> rows;

  @override
  Widget build(BuildContext context) {
    return AdminCard(
      title: title,
      child: rows.isEmpty
          ? Text(emptyBody)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final row in rows)
                  _Row(
                    name: row.name.isEmpty ? fallbackName : row.name,
                    orders: row.orders,
                    commission: row.commission,
                  ),
              ],
            ),
    );
  }
}

/// The stages between a product view and a settled commission.
class _Funnel extends ConsumerWidget {
  const _Funnel();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final funnel = ref.watch(affiliateFunnelProvider);
    return AdminCard(
      title: context.l10n.earningsFunnel,
      child: AdminAsync<AffiliateFunnel>(
        value: funnel,
        onRetry: () => ref.invalidate(affiliateFunnelProvider),
        builder: (context, value) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 28,
              runSpacing: 18,
              children: [
                _CountFigure(
                  label: context.l10n.earningsImpressions,
                  value: value.impressions,
                ),
                _CountFigure(
                  label: context.l10n.earningsAffiliateClicks,
                  value: value.affiliateClicks,
                ),
                _TextFigure(
                  label: context.l10n.earningsClickThroughRate,
                  // Null rather than zero with no impressions at all:
                  // "nobody clicked" and "nobody looked" are different
                  // answers, and only the first is a measurement.
                  value: value.clickThroughRate == null
                      ? context.l10n.notYetMeasured
                      : '${(value.clickThroughRate! * 100).toStringAsFixed(1)}'
                            '%',
                ),
                _CountFigure(
                  label: context.l10n.earningsOrders,
                  value: value.orders,
                ),
                _CountFigure(
                  label: context.l10n.earningsSettled,
                  value: value.settledOrders,
                ),
                _CountFigure(
                  label: context.l10n.earningsInvalid,
                  value: value.invalidOrders,
                ),
                _MoneyFigure(
                  label: context.l10n.earningsEstimatedPaidCommission,
                  amounts: value.estimatedPaidCommission,
                ),
                _MoneyFigure(
                  label: context.l10n.earningsEstimatedFinishedCommission,
                  amounts: value.estimatedFinishedCommission,
                ),
                if (value.attributionAvailable) ...[
                  _CountFigure(
                    label: context.l10n.earningsAttributedOrders,
                    value: value.attributedOrders,
                  ),
                  _MoneyFigure(
                    label: context.l10n.earningsAttributedCommission,
                    amounts: value.attributedCommission,
                  ),
                ],
              ],
            ),
            // The attributed count is suppressed rather than drawn as zero:
            // `affiliate-link` sends one static tracking id, so no order can
            // be matched to the click that produced it, and a zero would
            // report a measurement nobody took.
            if (!value.attributionAvailable) ...[
              const SizedBox(height: 14),
              Text(
                context.l10n.earningsAttributionUnavailable,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: context.lookta.mutedInk),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Runs `ali-orders` once and says what it pulled.
///
/// Independently stateful, like the dashboard's job triggers: this button
/// owns its own busy flag and its own last outcome, so nothing else on the
/// page is disabled while it runs.
class _PullOrdersButton extends ConsumerStatefulWidget {
  const _PullOrdersButton();

  @override
  ConsumerState<_PullOrdersButton> createState() => _PullOrdersButtonState();
}

class _PullOrdersButtonState extends ConsumerState<_PullOrdersButton> {
  var _busy = false;
  String? _outcome;
  var _outcomeFailed = false;

  Future<void> _run() async {
    final repository = ref.read(adminRepositoryProvider);
    if (repository == null) return;
    setState(() => _busy = true);
    try {
      final result = await repository.runAliOrdersSync();
      if (!mounted) return;
      setState(() {
        _outcomeFailed = !result.succeeded;
        _outcome = _outcomeFailed
            ? context.l10n.jobFailed(result.failedCount, result.scannedCount)
            : context.l10n.jobAliOrdersOutcome(
                result.scannedCount,
                result.changedCount,
              );
      });
      if (!_outcomeFailed) {
        ref
          ..invalidate(affiliateEarningsProvider)
          ..invalidate(affiliateFunnelProvider);
      }
    } on AppFailure catch (failure) {
      if (!mounted) return;
      setState(() {
        _outcomeFailed = true;
        _outcome = curatorFailureMessage(context, failure);
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AdminCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FilledButton(
            onPressed: _busy ? null : _run,
            child: _busy
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(context.l10n.earningsPullOrders),
          ),
          if (_outcome case final text?) ...[
            const SizedBox(height: 6),
            Text(
              text,
              style: TextStyle(
                color: _outcomeFailed
                    ? context.lookta.danger
                    : context.lookta.success,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// One line of a monthly or ranked list.
class _Row extends StatelessWidget {
  const _Row({
    required this.name,
    required this.orders,
    required this.commission,
  });

  final String name;
  final int orders;
  final List<CurrencyAmount> commission;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(
      context,
    ).textTheme.bodySmall?.copyWith(color: context.lookta.mutedInk);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(name, style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 4),
          Wrap(
            spacing: 12,
            children: [
              Text(context.l10n.earningsOrderCount(orders), style: muted),
              if (commission.isEmpty)
                Text(context.l10n.earningsAwaitingOrders, style: muted)
              else
                for (final amount in commission)
                  Text(_moneyLabel(amount), style: muted),
            ],
          ),
        ],
      ),
    );
  }
}

/// A whole-number figure, which is always a real count.
class _CountFigure extends StatelessWidget {
  const _CountFigure({required this.label, required this.value});

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) =>
      _TextFigure(label: label, value: '$value');
}

/// A money figure, one line per currency it settled in.
class _MoneyFigure extends StatelessWidget {
  const _MoneyFigure({
    required this.label,
    required this.amounts,
    this.accent = false,
  });

  final String label;
  final List<CurrencyAmount> amounts;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.headlineSmall?.copyWith(
      color: accent ? context.lookta.coral : null,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (amounts.isEmpty)
          // Naming the wait rather than printing 0: nothing has settled yet,
          // which is not the same as having settled at zero.
          Text(
            context.l10n.earningsAwaitingOrders,
            style: Theme.of(
              context,
            ).textTheme.titleSmall?.copyWith(color: context.lookta.mutedInk),
          )
        else
          for (final amount in amounts) Text(_moneyLabel(amount), style: style),
        Text(
          label,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: context.lookta.mutedInk),
        ),
      ],
    );
  }
}

/// A figure whose value is already formatted.
class _TextFigure extends StatelessWidget {
  const _TextFigure({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(value, style: Theme.of(context).textTheme.headlineSmall),
        Text(
          label,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: context.lookta.mutedInk),
        ),
      ],
    );
  }
}

/// Formats an amount without parsing it, so the server's cent survives.
String _moneyLabel(CurrencyAmount amount) => amount.currencyCode.isEmpty
    ? amount.amount
    : '${amount.amount} ${amount.currencyCode}';
