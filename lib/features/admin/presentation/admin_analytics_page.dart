import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/lookta_tokens.dart';
import '../../../core/foundation/latin_digits.dart';
import '../../../core/transport/ai_contract.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/lookta_state_widgets.dart';
import '../../operations/application/ai_provider.dart';
import '../application/admin_providers.dart';
import '../domain/csv_export.dart';
import '../domain/earnings_models.dart';
import '../domain/product_analytics.dart';
import 'admin_widgets.dart';
import 'csv_export_action.dart';

/// Which products are worth merchandising, and what this database can prove.
///
/// Four views over the same catalogue: the filtered product table, the
/// ship-to country breakdown, the opportunity leaderboard, and the funnel from
/// a product view to a settled commission. They are tabs rather than four
/// routes because an administrator comparing them is asking one question, and
/// because only the table carries filters.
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
          ..invalidate(opportunityLeaderboardProvider)
          ..invalidate(affiliateFunnelProvider);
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
            _AnalyticsView.funnel => const _FunnelView(),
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
        _AnalyticsView.funnel => context.l10n.analyticsViewFunnel,
      };
}

enum _AnalyticsView { products, countries, opportunities, funnel }

/// The filtered product table and its catalogue-wide summary.
class _ProductsView extends ConsumerWidget {
  const _ProductsView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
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
                _ExportBar(
                  note: l10n.csvExportPageOnly,
                  action: _ExportProducts(analytics: value),
                ),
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
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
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
                              color: Theme.of(
                                context,
                              ).colorScheme.onSurfaceVariant,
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
          color: rising
              ? context.semantics.success
              : Theme.of(context).colorScheme.error,
          fontWeight: FontWeight.w700,
        ),
      );
    }
    return Text(
      context.l10n.analyticsNotMeasured,
      style: theme.textTheme.bodySmall?.copyWith(
        color: Theme.of(context).colorScheme.onSurfaceVariant,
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
            _ExportBar(action: _ExportCountries(analytics: value)),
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
            _ExportBar(action: _ExportOpportunities(leaderboard: value)),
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
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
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
              _OpportunityExplanation(
                row: row,
                totalComponents: totalComponents,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Asks the assistant to read one leaderboard row back in prose.
///
/// Opt-in per row rather than on load, for the reason the review panel is:
/// a model call per rendered card, unasked, is not what a leaderboard is for.
/// It is advisory and writes nothing — the score stays the server's, and this
/// only says what the six components already on the card add up to.
class _OpportunityExplanation extends ConsumerStatefulWidget {
  const _OpportunityExplanation({
    required this.row,
    required this.totalComponents,
  });

  final OpportunityRow row;
  final int totalComponents;

  @override
  ConsumerState<_OpportunityExplanation> createState() =>
      _OpportunityExplanationState();
}

class _OpportunityExplanationState
    extends ConsumerState<_OpportunityExplanation> {
  Map<String, Object?>? _result;
  String? _error;
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final result = _result;
    final summary = result == null ? null : aiText(result, 'summary');
    final strengths = result == null
        ? const <String>[]
        : aiTextList(result, 'strengths');
    final risks = result == null
        ? const <String>[]
        : aiTextList(result, 'risks');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 12),
        Row(
          children: [
            TextButton.icon(
              onPressed: _busy ? null : _run,
              icon: const Icon(Icons.auto_awesome_outlined),
              label: Text(
                result == null && _error == null
                    ? l10n.aiOpportunityRun
                    : l10n.aiOpportunityRerun,
              ),
            ),
            if (_busy) ...[
              const SizedBox(width: 16),
              const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ],
          ],
        ),
        if (_error case final message?) ...[
          const SizedBox(height: 8),
          LooktaInlineError(message: message, contentRemainsAvailable: true),
        ],
        if (result != null) ...[
          const SizedBox(height: 8),
          Text(l10n.aiOpportunityTitle, style: theme.textTheme.titleSmall),
          Text(
            l10n.aiAdvisory,
            style: theme.textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          if (summary != null) SelectableText(summary),
          if (strengths.isNotEmpty)
            _ExplanationList(
              title: l10n.aiOpportunityStrengths,
              items: strengths,
            ),
          if (risks.isNotEmpty)
            _ExplanationList(title: l10n.aiOpportunityRisks, items: risks),
          if (summary == null && strengths.isEmpty && risks.isEmpty)
            Text(l10n.aiOpportunityNothing),
        ],
      ],
    );
  }

  Future<void> _run() async {
    // Riverpod rewraps whatever a provider throws, so the demo build's refusal
    // cannot be caught as the `AiException` it started as.
    final AiRepository assistant;
    try {
      assistant = ref.read(aiRepositoryProvider);
    } catch (_) {
      setState(() => _error = context.l10n.aiUnavailable);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final response = await assistant.assist(
        action: 'explain_opportunity',
        productId: widget.row.id,
        input: _facts,
      );
      if (mounted) setState(() => _result = response.result);
    } on AiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// The row as the server scored it, as facts rather than prose.
  ///
  /// An unmeasured component travels as a null beside the reason it is null,
  /// so the model is told what nobody measured instead of reading a zero as a
  /// weakness.
  Map<String, Object?> get _facts {
    final row = widget.row;
    return <String, Object?>{
      'title': row.title,
      'status': row.status,
      'score': row.score,
      'measured_components': row.measuredComponents,
      'total_components': widget.totalComponents,
      'orders_30d': row.orders30d,
      'clicks': row.clicks,
      'orders': row.orders,
      'observations': row.observations,
      'commission_percent': row.commissionPercent,
      'is_available': row.isAvailable,
      'price': [
        for (final amount in row.price)
          <String, Object?>{
            'currency_code': amount.currencyCode,
            'amount': amount.amount,
          },
      ],
      'components': [
        for (final component in row.components)
          <String, Object?>{
            'name': component.name.code,
            'value': component.value,
            'unmeasured_reason': component.gap?.name,
          },
      ],
    };
  }
}

/// A titled list of model-authored lines.
class _ExplanationList extends StatelessWidget {
  const _ExplanationList({required this.title, required this.items});

  final String title;
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.labelSmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          for (final item in items) SelectableText('• $item'),
        ],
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
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          Text(
            component.value?.toStringAsFixed(0) ??
                context.l10n.analyticsNotMeasured,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: measured
                  ? null
                  : Theme.of(context).colorScheme.onSurfaceVariant,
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

/// The path from a product view to a settled commission.
///
/// The same `affiliate_funnel` figures the earnings screen lists, drawn as
/// proportional stages so the drop between two of them is visible rather than
/// arithmetic the reader has to do.
class _FunnelView extends ConsumerWidget {
  const _FunnelView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final funnel = ref.watch(affiliateFunnelProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const AnalyticsWindowPicker(),
        AdminAsync<AffiliateFunnel>(
          value: funnel,
          onRetry: () => ref.invalidate(affiliateFunnelProvider),
          builder: (context, value) => _Funnel(funnel: value),
        ),
      ],
    );
  }
}

/// Four stages, and everything the drawing cannot claim.
///
/// Two rules keep it honest. A step whose stage above recorded nothing is not
/// a rate — dividing by zero is not "0%" — and a stage that recorded *more*
/// than the stage above it says the upper stage under-counts rather than that
/// conversion exceeded a hundred percent. The second is the live case here:
/// `page_events` gained its first writer long after `affiliate_clicks` had
/// rows, so views can be the smaller number for windows that span the change.
class _Funnel extends StatelessWidget {
  const _Funnel({required this.funnel});

  final AffiliateFunnel funnel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).languageCode;
    final stages = <(String, int)>[
      (l10n.analyticsFunnelViews, funnel.impressions),
      (l10n.analyticsFunnelTaps, funnel.affiliateClicks),
      (l10n.analyticsFunnelOrders, funnel.orders),
      (l10n.analyticsFunnelSettled, funnel.settledOrders),
    ];
    if (stages.every((stage) => stage.$2 == 0)) {
      return LooktaEmptyState(
        icon: Icons.filter_alt_outlined,
        title: l10n.analyticsFunnelEmptyTitle,
        body: l10n.analyticsFunnelEmptyBody,
      );
    }
    // Widths are relative to the widest stage rather than to the first, so an
    // under-counted top stage cannot squash every stage below it to nothing.
    final widest = stages
        .map((stage) => stage.$2)
        .reduce((a, b) => a > b ? a : b);
    return AdminCard(
      title: l10n.earningsFunnel,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (index, stage) in stages.indexed)
            _FunnelStage(
              label: stage.$1,
              count: stage.$2,
              widest: widest,
              previous: index == 0 ? null : stages[index - 1].$2,
            ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 24,
            runSpacing: 16,
            children: [
              AdminMetric(
                label: l10n.earningsClickThroughRate,
                // Null rather than zero with no views at all: "nobody tapped"
                // and "nobody looked" are different answers, and only the
                // first is a measurement.
                value: funnel.clickThroughRate == null
                    ? l10n.analyticsNotMeasured
                    : LatinDigits.percent(
                        locale,
                        funnel.clickThroughRate!,
                        decimalDigits: 1,
                      ),
                accent: _accent(
                  context,
                  measured: funnel.clickThroughRate != null,
                ),
              ),
              AdminMetric(
                label: l10n.analyticsFunnelInvalid,
                value: LatinDigits.decimal(locale, funnel.invalidOrders),
                accent: _accent(context, measured: funnel.invalidOrders > 0),
              ),
              if (funnel.attributionAvailable)
                AdminMetric(
                  label: l10n.earningsAttributedOrders,
                  value: LatinDigits.decimal(locale, funnel.attributedOrders),
                  accent: _accent(
                    context,
                    measured: funnel.attributedOrders > 0,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          _MoneyFigure(
            label: l10n.earningsEstimatedPaidCommission,
            amounts: funnel.estimatedPaidCommission,
          ),
          const SizedBox(height: 12),
          _MoneyFigure(
            label: l10n.earningsEstimatedFinishedCommission,
            amounts: funnel.estimatedFinishedCommission,
          ),
          const SizedBox(height: 12),
          // The attributed stage is suppressed rather than drawn as zero:
          // `affiliate-link` sends one static tracking id, so no order can be
          // matched to the tap that produced it.
          if (funnel.attributionAvailable)
            _MoneyFigure(
              label: l10n.earningsAttributedCommission,
              amounts: funnel.attributedCommission,
            )
          else
            _Note(text: l10n.analyticsAttributionUnavailable),
          const SizedBox(height: 12),
          _Note(text: l10n.analyticsFunnelSourceNote),
        ],
      ),
    );
  }
}

/// One stage, its bar, and what the step into it can honestly be called.
class _FunnelStage extends StatelessWidget {
  const _FunnelStage({
    required this.label,
    required this.count,
    required this.widest,
    required this.previous,
  });

  final String label;
  final int count;
  final int widest;

  /// The stage above, or null for the first one.
  final int? previous;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final value = LatinDigits.decimal(locale, count);
    final step = _stepText(context, locale);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Semantics(
        // One announcement per stage: a screen reader reading a label, a
        // number, and a rate as three separate nodes loses which belongs to
        // which, and the bar itself says nothing a number does not.
        label: step == null ? '$label: $value' : '$label: $value. $step',
        excludeSemantics: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(label, style: theme.textTheme.bodyMedium)),
                Text(
                  value,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            _StageBar(
              fraction: widest == 0 ? 0 : count / widest,
              measured: count > 0,
            ),
            if (step != null) ...[
              const SizedBox(height: 6),
              Text(
                step,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// The sentence under the bar, or null for the stage nothing precedes.
  String? _stepText(BuildContext context, String locale) {
    final l10n = context.l10n;
    final above = previous;
    if (above == null) {
      return null;
    }
    if (above == 0) {
      return l10n.analyticsFunnelNoRate;
    }
    if (count > above) {
      return l10n.analyticsFunnelUndercount;
    }
    return l10n.analyticsFunnelFromPrevious(
      LatinDigits.percent(locale, count / above, decimalDigits: 1),
    );
  }
}

/// One proportional bar, mirrored with the text direction.
class _StageBar extends StatelessWidget {
  const _StageBar({required this.fraction, required this.measured});

  final double fraction;
  final bool measured;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: Container(
        height: 12,
        width: double.infinity,
        color: Theme.of(context).colorScheme.surfaceContainer,
        child: FractionallySizedBox(
          alignment: AlignmentDirectional.centerStart,
          widthFactor: fraction.clamp(0, 1),
          child: ColoredBox(color: _accent(context, measured: measured)),
        ),
      ),
    );
  }
}

/// One export control, aligned to the end of the row it belongs to.
///
/// The button sits above the data it exports rather than at the top of the
/// page, because each of these views exports a different table and a single
/// page-level control would leave which one ambiguous.
class _ExportBar extends StatelessWidget {
  const _ExportBar({required this.action, this.note});

  final Widget action;

  /// A sentence limiting what the file contains, where one is needed.
  final String? note;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          if (note case final text?) Expanded(child: _Note(text: text)),
          if (note == null) const Spacer(),
          action,
        ],
      ),
    );
  }
}

/// Exports the product table exactly as the page has it loaded.
class _ExportProducts extends StatelessWidget {
  const _ExportProducts({required this.analytics});

  final ProductAnalytics analytics;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).languageCode;
    final rows = analytics.items;
    final price = MoneyColumns(l10n.analyticsPrice, [
      for (final row in rows) row.price,
    ]);
    final estimated = MoneyColumns(l10n.analyticsEstimatedValue, [
      for (final row in rows) row.estimatedValue,
    ]);
    return CsvExportAction(
      header: [
        l10n.csvColumnProduct,
        l10n.csvColumnStatus,
        l10n.csvColumnCategory,
        l10n.csvColumnShop,
        l10n.analyticsOrders30d,
        l10n.csvColumnGrowth,
        l10n.analyticsObservations,
        l10n.csvColumnLastReading,
        ...price.headers(),
        ...estimated.headers(),
        l10n.csvColumnCountry,
      ],
      rows: [
        for (final row in rows)
          [
            sanitizeForSpreadsheet(row.title),
            row.status,
            sanitizeForSpreadsheet(row.categoryName ?? ''),
            sanitizeForSpreadsheet(row.sourceShopName ?? ''),
            row.orders30d?.toString() ?? '',
            // Empty, never "0": a growth nobody could measure is not a
            // product that did not grow, and a spreadsheet cannot carry the
            // sentence the screen shows instead.
            row.growthPercent?.toStringAsFixed(1) ?? '',
            '${row.observations}',
            row.lastObservedAt == null
                ? ''
                : LatinDigits.dateTime24(locale, row.lastObservedAt!),
            ...price.valuesFor(row.price),
            ...estimated.valuesFor(row.estimatedValue),
            row.topShipToCountry ?? '',
          ],
      ],
      filename: csvExportFilename(
        surface: 'product-analytics',
        windowDays: analytics.windowDays,
        exportedAt: DateTime.now(),
      ),
      shareSubject: l10n.csvShareSubjectProductAnalytics,
    );
  }
}

/// Exports the ship-to country breakdown.
class _ExportCountries extends StatelessWidget {
  const _ExportCountries({required this.analytics});

  final CountryAnalytics analytics;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final rows = analytics.countries;
    final gmv = MoneyColumns(l10n.analyticsGmv, [
      for (final row in rows) row.gmv,
    ]);
    return CsvExportAction(
      header: [
        l10n.csvColumnCountry,
        l10n.analyticsOrders,
        l10n.analyticsUnits,
        l10n.analyticsProducts,
        ...gmv.headers(),
      ],
      rows: [
        for (final row in rows)
          [
            row.countryCode ?? '',
            '${row.orders}',
            '${row.units}',
            '${row.productCount}',
            ...gmv.valuesFor(row.gmv),
          ],
      ],
      filename: csvExportFilename(
        surface: 'country-analytics',
        windowDays: analytics.windowDays,
        exportedAt: DateTime.now(),
      ),
      shareSubject: l10n.csvShareSubjectCountryAnalytics,
    );
  }
}

/// Exports the leaderboard with one column per score component.
///
/// A component nobody could measure exports as an empty cell rather than as
/// a zero, for the same reason the chip on the card names its gap: a zero
/// here would rank a product that was never measured below one that was.
class _ExportOpportunities extends ConsumerWidget {
  const _ExportOpportunities({required this.leaderboard});

  final OpportunityLeaderboard leaderboard;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final rows = leaderboard.items;
    final price = MoneyColumns(l10n.analyticsPrice, [
      for (final row in rows) row.price,
    ]);
    // A fixed column set in the enum's own order, so two rows that measured
    // different components still line up under the same headings.
    final componentNames = [
      for (final name in ScoreComponentName.values)
        if (rows.any((row) => row.components.any((c) => c.name == name))) name,
    ];
    return CsvExportAction(
      header: [
        l10n.csvColumnProduct,
        l10n.csvColumnStatus,
        l10n.csvColumnScore,
        l10n.csvColumnMeasuredComponents,
        l10n.analyticsOrders30d,
        l10n.csvColumnClicks,
        l10n.analyticsOrders,
        l10n.analyticsObservations,
        l10n.csvColumnCommission,
        l10n.csvColumnAvailability,
        ...price.headers(),
        for (final name in componentNames)
          _ComponentChip._componentLabel(context, name),
      ],
      rows: [
        for (final row in rows)
          [
            sanitizeForSpreadsheet(row.title),
            row.status,
            row.score?.toStringAsFixed(1) ?? '',
            '${row.measuredComponents}',
            row.orders30d?.toString() ?? '',
            row.clicks?.toString() ?? '',
            row.orders?.toString() ?? '',
            '${row.observations}',
            row.commissionPercent?.toStringAsFixed(2) ?? '',
            row.isAvailable?.toString() ?? '',
            ...price.valuesFor(row.price),
            for (final name in componentNames)
              row.components
                      .where((component) => component.name == name)
                      .firstOrNull
                      ?.value
                      ?.toStringAsFixed(0) ??
                  '',
          ],
      ],
      filename: csvExportFilename(
        surface: 'opportunity-leaderboard',
        windowDays: ref.watch(analyticsWindowProvider),
        exportedAt: DateTime.now(),
      ),
      shareSubject: l10n.csvShareSubjectOpportunities,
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
            context.l10n.analyticsNotMeasured,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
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
Color _accent(BuildContext context, {required bool measured}) => measured
    ? Theme.of(context).colorScheme.primary
    : Theme.of(context).colorScheme.onSurfaceVariant;
