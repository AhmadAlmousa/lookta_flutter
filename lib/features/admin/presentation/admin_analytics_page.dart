import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/lookta_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/lookta_state_widgets.dart';
import '../application/admin_providers.dart';
import '../domain/earnings_models.dart';
import '../domain/product_analytics.dart';
import 'admin_widgets.dart';

/// Which products are worth merchandising, and what this database can prove.
///
/// Three views over the same catalogue: the filtered product table, the
/// ship-to country breakdown, and the opportunity leaderboard. They are tabs
/// rather than three routes because an administrator comparing them is asking
/// one question, and because only the table carries filters.
///
/// The rule that shapes every figure here: a null is rendered as a named
/// reason, never as a zero. `ali_product_observations` has no rows and no
/// affiliate order has ever been ingested, so most of this screen is
/// unmeasured today — and saying "0" would claim a measurement nobody took.
class AdminAnalyticsPage extends ConsumerStatefulWidget {
  /// Creates the product analytics surface.
  const AdminAnalyticsPage({super.key});

  @override
  ConsumerState<AdminAnalyticsPage> createState() => _AdminAnalyticsPageState();
}

class _AdminAnalyticsPageState extends ConsumerState<AdminAnalyticsPage> {
  _AnalyticsView _view = _AnalyticsView.products;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AdminPage(
      title: l10n.navAnalytics,
      description: l10n.analyticsBody,
      onRefresh: () async {
        ref
          ..invalidate(productAnalyticsProvider)
          ..invalidate(countryAnalyticsProvider)
          ..invalidate(opportunityLeaderboardProvider);
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final option in _AnalyticsView.values)
                ChoiceChip(
                  label: Text(_viewLabel(context, option)),
                  selected: option == _view,
                  onSelected: (_) => setState(() => _view = option),
                ),
            ],
          ),
          const SizedBox(height: 16),
          switch (_view) {
            _AnalyticsView.products => const _ProductsView(),
            _AnalyticsView.countries => const _CountriesView(),
            _AnalyticsView.opportunities => const _OpportunitiesView(),
          },
        ],
      ),
    );
  }

  static String _viewLabel(BuildContext context, _AnalyticsView view) =>
      switch (view) {
        _AnalyticsView.products => context.l10n.analyticsViewProducts,
        _AnalyticsView.countries => context.l10n.analyticsViewCountries,
        _AnalyticsView.opportunities => context.l10n.analyticsViewOpportunities,
      };
}

enum _AnalyticsView { products, countries, opportunities }

/// The filtered product table and its catalogue-wide summary.
class _ProductsView extends ConsumerWidget {
  const _ProductsView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final analytics = ref.watch(productAnalyticsProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const AnalyticsWindowPicker(),
        const _ProductFilters(),
        AdminAsync<ProductAnalytics>(
          value: analytics,
          onRetry: () => ref.invalidate(productAnalyticsProvider),
          builder: (context, value) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Summary(
                summary: value.summary,
                growthPeriod: value.growthPeriod,
              ),
              const SizedBox(height: 16),
              if (value.isEmpty)
                _EmptyTable(
                  isNarrowed: ref
                      .watch(productAnalyticsFilterProvider)
                      .isNarrowed,
                )
              else ...[
                for (final row in value.items) _ProductRow(row: row),
                _Pager(total: value.total),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// The empty state, which says which of two things happened.
///
/// A filtered-out table and an empty catalogue are different problems with
/// different next actions, and one sentence cannot serve both.
class _EmptyTable extends ConsumerWidget {
  const _EmptyTable({required this.isNarrowed});

  final bool isNarrowed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    if (!isNarrowed) {
      return LooktaEmptyState(
        icon: Icons.inventory_2_outlined,
        title: l10n.analyticsEmptyTitle,
        body: l10n.analyticsEmptyBody,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LooktaEmptyState(
          icon: Icons.filter_alt_off_outlined,
          title: l10n.analyticsFilteredEmptyTitle,
          body: l10n.analyticsFilteredEmptyBody,
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: () =>
              ref.read(productAnalyticsFilterProvider.notifier).clear(),
          child: Text(l10n.analyticsClearFilters),
        ),
      ],
    );
  }
}

/// The filters the table can be narrowed by.
class _ProductFilters extends ConsumerWidget {
  const _ProductFilters();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final filter = ref.watch(productAnalyticsFilterProvider);
    final controller = ref.read(productAnalyticsFilterProvider.notifier);
    return AdminCard(
      title: l10n.analyticsFilters,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              DropdownMenu<ProductAnalyticsSort>(
                initialSelection: filter.sort,
                label: Text(l10n.analyticsSort),
                onSelected: (sort) => sort == null
                    ? null
                    : controller.replace(filter.copyWith(sort: sort)),
                dropdownMenuEntries: [
                  for (final sort in ProductAnalyticsSort.values)
                    DropdownMenuEntry(
                      value: sort,
                      label: _sortLabel(context, sort),
                    ),
                ],
              ),
              DropdownMenu<GrowthPeriod>(
                initialSelection: filter.growthPeriod,
                label: Text(l10n.analyticsGrowthPeriod),
                onSelected: (period) => period == null
                    ? null
                    : controller.replace(filter.copyWith(growthPeriod: period)),
                dropdownMenuEntries: [
                  for (final period in GrowthPeriod.values)
                    DropdownMenuEntry(
                      value: period,
                      label: _periodLabel(context, period),
                    ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _NumberFilter(
                label: l10n.analyticsMinPrice,
                value: filter.minPrice,
                onChanged: (value) =>
                    controller.replace(filter.copyWith(minPrice: value)),
              ),
              _NumberFilter(
                label: l10n.analyticsMaxPrice,
                value: filter.maxPrice,
                onChanged: (value) =>
                    controller.replace(filter.copyWith(maxPrice: value)),
              ),
              _NumberFilter(
                label: l10n.analyticsMinOrders,
                value: filter.minOrders?.toDouble(),
                onChanged: (value) => controller.replace(
                  filter.copyWith(minOrders: value?.round()),
                ),
              ),
              _NumberFilter(
                label: l10n.analyticsMinGrowth,
                value: filter.minGrowth,
                onChanged: (value) =>
                    controller.replace(filter.copyWith(minGrowth: value)),
              ),
            ],
          ),
          if (filter.isNarrowed) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                // A minimum growth is the one filter that can silently empty
                // the table, because no product has a measurable growth
                // figure until the sync has run twice. Said here rather than
                // left for the reader to deduce from an empty result.
                if (filter.minGrowth != null)
                  Expanded(
                    child: Text(
                      l10n.analyticsMinGrowthWarning,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: context.lookta.mutedInk,
                      ),
                    ),
                  ),
                TextButton(
                  onPressed: controller.clear,
                  child: Text(l10n.analyticsClearFilters),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  static String _sortLabel(BuildContext context, ProductAnalyticsSort sort) =>
      switch (sort) {
        ProductAnalyticsSort.orders30d => context.l10n.analyticsSortOrders,
        ProductAnalyticsSort.growth => context.l10n.analyticsSortGrowth,
        ProductAnalyticsSort.estimatedValue =>
          context.l10n.analyticsSortEstimatedValue,
        ProductAnalyticsSort.priceLow => context.l10n.analyticsSortPriceLow,
        ProductAnalyticsSort.priceHigh => context.l10n.analyticsSortPriceHigh,
      };

  static String _periodLabel(BuildContext context, GrowthPeriod period) =>
      switch (period) {
        GrowthPeriod.week => context.l10n.analyticsPeriodWeek,
        GrowthPeriod.month => context.l10n.analyticsPeriodMonth,
        GrowthPeriod.year => context.l10n.analyticsPeriodYear,
      };
}

/// One numeric filter, which reports null for an empty or unparseable field.
class _NumberFilter extends StatefulWidget {
  const _NumberFilter({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final double? value;
  final ValueChanged<double?> onChanged;

  @override
  State<_NumberFilter> createState() => _NumberFilterState();
}

class _NumberFilterState extends State<_NumberFilter> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.value?.toString() ?? '',
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 160,
      child: TextField(
        controller: _controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(labelText: widget.label),
        // Applied on submit rather than on every keystroke: each change is a
        // round trip to an aggregate, and filtering while a number is still
        // half-typed would issue a request for a value nobody asked for.
        onSubmitted: (text) => widget.onChanged(
          text.trim().isEmpty ? null : double.tryParse(text),
        ),
      ),
    );
  }
}

/// The catalogue-wide figures for the current filters.
class _Summary extends StatelessWidget {
  const _Summary({required this.summary, required this.growthPeriod});

  final ProductAnalyticsSummary summary;
  final GrowthPeriod growthPeriod;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AdminCard(
      title: l10n.analyticsSummary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 24,
            runSpacing: 16,
            children: [
              AdminMetric(
                label: l10n.analyticsTrackedProducts,
                value: '${summary.trackedProducts}',
                accent: _accent(context, measured: true),
              ),
              AdminMetric(
                label: l10n.analyticsOrders30d,
                value:
                    summary.orders30d?.toString() ?? l10n.analyticsNotMeasured,
                accent: _accent(context, measured: summary.orders30d != null),
              ),
              AdminMetric(
                label: l10n.analyticsProductsWithOrders,
                value: '${summary.productsWithOrders}',
                accent: _accent(
                  context,
                  measured: summary.productsWithOrders > 0,
                ),
              ),
              AdminMetric(
                label: l10n.analyticsObservations,
                value: '${summary.observationCount}',
                accent: _accent(
                  context,
                  measured: summary.observationCount > 0,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _MoneyFigure(
            label: l10n.analyticsEstimatedValue,
            amounts: summary.estimatedValue,
          ),
          // Named an estimate wherever it appears: it multiplies a current
          // price by a provider order count, and none of that money settled.
          _Note(text: l10n.analyticsEstimatedValueNote),
          const SizedBox(height: 12),
          if (summary.attributionAvailable)
            _MoneyFigure(
              label: l10n.analyticsAttributedGmv,
              amounts: summary.attributedGmv,
            )
          else
            _Note(text: l10n.analyticsAttributionUnavailable),
          const SizedBox(height: 12),
          if (!summary.growthAvailable)
            _Note(
              text: _growthGapText(context, summary.growthGap, growthPeriod),
            ),
        ],
      ),
    );
  }
}

/// One product row.
class _ProductRow extends StatelessWidget {
  const _ProductRow({required this.row});

  final ProductAnalyticsRow row;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: () => context.push('/admin/analytics/${row.id}'),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          row.title.isEmpty
                              ? l10n.analyticsUntitled
                              : row.title,
                          style: theme.textTheme.titleMedium,
                        ),
                        if (row.categoryName case final category?)
                          Text(
                            category,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: context.lookta.mutedInk,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  _Growth(row: row),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 24,
                runSpacing: 8,
                children: [
                  AdminMetric(
                    label: l10n.analyticsOrders30d,
                    value:
                        row.orders30d?.toString() ?? l10n.analyticsNotMeasured,
                    accent: _accent(context, measured: row.orders30d != null),
                  ),
                  AdminMetric(
                    label: l10n.analyticsPrice,
                    value: row.price.isEmpty
                        ? l10n.analyticsNoPrice
                        : _moneyLabel(row.price.first),
                    accent: _accent(context, measured: row.price.isNotEmpty),
                  ),
                  AdminMetric(
                    label: l10n.analyticsObservations,
                    value: '${row.observations}',
                    accent: _accent(context, measured: row.observations > 0),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The growth figure, or the reason there is not one.
class _Growth extends StatelessWidget {
  const _Growth({required this.row});

  final ProductAnalyticsRow row;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (row.growthPercent case final growth?) {
      final rising = growth >= 0;
      return Text(
        '${rising ? '+' : ''}${growth.toStringAsFixed(1)}%',
        style: theme.textTheme.titleSmall?.copyWith(
          color: rising ? context.lookta.success : context.lookta.danger,
          fontWeight: FontWeight.w700,
        ),
      );
    }
    return Text(
      context.l10n.analyticsNotMeasured,
      style: theme.textTheme.bodySmall?.copyWith(
        color: context.lookta.mutedInk,
      ),
    );
  }
}

/// Moves between pages of the table.
class _Pager extends ConsumerWidget {
  const _Pager({required this.total});

  final int total;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(productAnalyticsFilterProvider);
    final controller = ref.read(productAnalyticsFilterProvider.notifier);
    const size = ProductAnalyticsFilter.pageSize;
    final hasPrevious = filter.offset > 0;
    final hasNext = filter.offset + size < total;
    if (!hasPrevious && !hasNext) return const SizedBox.shrink();
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        TextButton(
          onPressed: hasPrevious
              ? () => controller.showPage(filter.offset - size)
              : null,
          child: Text(context.l10n.analyticsPrevious),
        ),
        Text(
          context.l10n.analyticsPageOf(
            filter.offset + 1,
            (filter.offset + size).clamp(0, total),
            total,
          ),
          style: Theme.of(context).textTheme.bodySmall,
        ),
        TextButton(
          onPressed: hasNext
              ? () => controller.showPage(filter.offset + size)
              : null,
          child: Text(context.l10n.analyticsNext),
        ),
      ],
    );
  }
}

/// Attributed orders grouped by the country they shipped to.
class _CountriesView extends ConsumerWidget {
  const _CountriesView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final countries = ref.watch(countryAnalyticsProvider);
    return AdminAsync<CountryAnalytics>(
      value: countries,
      onRetry: () => ref.invalidate(countryAnalyticsProvider),
      builder: (context, value) {
        // False in every window today. The reason is a job that has never
        // run, not a market that never bought, and the screen says which.
        if (!value.ordersAvailable) {
          return LooktaEmptyState(
            icon: Icons.public_off_outlined,
            title: l10n.analyticsCountriesEmptyTitle,
            body: l10n.analyticsCountriesEmptyBody,
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AdminCard(
              title: l10n.analyticsCountryTotals,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 24,
                    runSpacing: 16,
                    children: [
                      AdminMetric(
                        label: l10n.analyticsOrders,
                        value: '${value.totals.orders}',
                        accent: _accent(context, measured: true),
                      ),
                      AdminMetric(
                        label: l10n.analyticsUnits,
                        value: '${value.totals.units}',
                        accent: _accent(context, measured: true),
                      ),
                      AdminMetric(
                        label: l10n.analyticsProducts,
                        value: '${value.totals.productCount}',
                        accent: _accent(context, measured: true),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _MoneyFigure(
                    label: l10n.analyticsGmv,
                    amounts: value.totals.gmv,
                  ),
                  const SizedBox(height: 12),
                  _MoneyFigure(
                    label: l10n.analyticsCommission,
                    amounts: value.totals.commission,
                  ),
                ],
              ),
            ),
            for (final country in value.countries)
              Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  title: Text(
                    country.countryCode ?? l10n.analyticsCountryUnknown,
                  ),
                  subtitle: Text(
                    l10n.analyticsCountrySubtitle(
                      country.orders,
                      country.units,
                      country.productCount,
                    ),
                  ),
                  trailing: country.gmv.isEmpty
                      ? null
                      : Text(_moneyLabel(country.gmv.first)),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Products ranked by a six-component opportunity score.
class _OpportunitiesView extends ConsumerWidget {
  const _OpportunitiesView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final leaderboard = ref.watch(opportunityLeaderboardProvider);
    return AdminAsync<OpportunityLeaderboard>(
      value: leaderboard,
      onRetry: () => ref.invalidate(opportunityLeaderboardProvider),
      builder: (context, value) {
        if (value.items.isEmpty) {
          return LooktaEmptyState(
            icon: Icons.leaderboard_outlined,
            title: l10n.analyticsOpportunityEmptyTitle,
            body: l10n.analyticsOpportunityEmptyBody,
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Note(
              text: l10n.analyticsOpportunityMarket(
                value.countryCode,
                value.currencyCode,
              ),
            ),
            const SizedBox(height: 12),
            for (final row in value.items)
              _OpportunityCard(
                row: row,
                totalComponents: value.totalComponents,
              ),
          ],
        );
      },
    );
  }
}

/// One leaderboard entry, with every component it could and could not measure.
class _OpportunityCard extends StatelessWidget {
  const _OpportunityCard({required this.row, required this.totalComponents});

  final OpportunityRow row;
  final int totalComponents;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: () => context.push('/admin/analytics/${row.id}'),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      row.title.isEmpty ? l10n.analyticsUntitled : row.title,
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  Text(
                    row.score?.toStringAsFixed(1) ?? l10n.analyticsNotMeasured,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              // A score out of six components where only two could be
              // measured is not the same claim as a score out of six, and the
              // number is meaningless without this line beside it.
              Text(
                l10n.analyticsMeasuredComponents(
                  row.measuredComponents,
                  totalComponents,
                ),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: context.lookta.mutedInk,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 16,
                runSpacing: 8,
                children: [
                  for (final component in row.components)
                    _ComponentChip(component: component),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One score component, showing its value or naming why it has none.
class _ComponentChip extends StatelessWidget {
  const _ComponentChip({required this.component});

  final ScoreComponent component;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final measured = component.value != null;
    return Tooltip(
      message: measured ? '' : _gapText(context, component.gap),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            _componentLabel(context, component.name),
            style: theme.textTheme.labelSmall?.copyWith(
              color: context.lookta.mutedInk,
            ),
          ),
          Text(
            component.value?.toStringAsFixed(0) ??
                context.l10n.analyticsNotMeasured,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: measured ? null : context.lookta.mutedInk,
            ),
          ),
        ],
      ),
    );
  }

  static String _componentLabel(
    BuildContext context,
    ScoreComponentName name,
  ) => switch (name) {
    ScoreComponentName.demand => context.l10n.analyticsComponentDemand,
    ScoreComponentName.momentum => context.l10n.analyticsComponentMomentum,
    ScoreComponentName.monetization =>
      context.l10n.analyticsComponentMonetization,
    ScoreComponentName.conversion => context.l10n.analyticsComponentConversion,
    ScoreComponentName.marketFit => context.l10n.analyticsComponentMarketFit,
    ScoreComponentName.stability => context.l10n.analyticsComponentStability,
    ScoreComponentName.unknown => context.l10n.analyticsComponentUnknown,
  };
}

/// A quiet explanatory line.
class _Note extends StatelessWidget {
  const _Note({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(
        context,
      ).textTheme.bodySmall?.copyWith(color: context.lookta.mutedInk),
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
            color: context.lookta.mutedInk,
          ),
        ),
        if (amounts.isEmpty)
          Text(
            context.l10n.analyticsNotMeasured,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: context.lookta.mutedInk,
            ),
          )
        else
          for (final amount in amounts)
            Text(_moneyLabel(amount), style: theme.textTheme.titleMedium),
      ],
    );
  }
}

/// The sentence explaining why growth could not be measured.
String _growthGapText(
  BuildContext context,
  AnalyticsGap? gap,
  GrowthPeriod period,
) {
  final l10n = context.l10n;
  return switch (gap) {
    AnalyticsGap.noObservations => l10n.analyticsGrowthNoObservations,
    AnalyticsGap.insufficientHistory => l10n.analyticsGrowthInsufficient,
    _ => l10n.analyticsGrowthUnavailable,
  };
}

/// The sentence explaining why one component could not be measured.
String _gapText(BuildContext context, AnalyticsGap? gap) {
  final l10n = context.l10n;
  return switch (gap) {
    AnalyticsGap.noObservations => l10n.analyticsGapNoObservations,
    AnalyticsGap.insufficientHistory ||
    AnalyticsGap.singleObservation ||
    AnalyticsGap.needsTwoObservations ||
    AnalyticsGap.noBaseline => l10n.analyticsGapInsufficient,
    AnalyticsGap.noOrderReadings ||
    AnalyticsGap.noOrderReading => l10n.analyticsGapNoOrderReadings,
    AnalyticsGap.zeroBaseline => l10n.analyticsGapZeroBaseline,
    AnalyticsGap.noDemandCeiling => l10n.analyticsGapNoDemandCeiling,
    AnalyticsGap.noClicks => l10n.analyticsGapNoClicks,
    AnalyticsGap.noMarketSnapshot => l10n.analyticsGapNoMarketSnapshot,
    // The two that no job will ever close, kept apart from the rest.
    AnalyticsGap.noCommissionSource ||
    AnalyticsGap.notStored => l10n.analyticsGapNotStored,
    _ => l10n.analyticsNotMeasured,
  };
}

/// One money figure, formatted from the string the server sent.
String _moneyLabel(CurrencyAmount amount) => amount.currencyCode.isEmpty
    ? amount.amount
    : '${amount.amount} ${amount.currencyCode}';

/// The accent an [AdminMetric] carries, which says whether it is a
/// measurement.
///
/// A muted figure is one nobody has measured, and reads differently from a
/// measured figure that happens to be small.
Color _accent(BuildContext context, {required bool measured}) =>
    measured ? context.lookta.coral : context.lookta.mutedInk;
