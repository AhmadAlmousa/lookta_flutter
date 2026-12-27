import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/lookta_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/lookta_page.dart';
import '../../../shared/widgets/lookta_state_widgets.dart';
import '../../operations/presentation/role_workspace_page.dart';
import '../application/curator_providers.dart';
import '../domain/curator_models.dart';
import 'curator_widgets.dart';
import 'owned_product_tile.dart';

/// Curator home: the caller's own workload and what it needs next.
class CuratorDashboard extends ConsumerWidget {
  /// Creates the dashboard content.
  const CuratorDashboard({super.key});

  /// Statuses shown as workload counters, in the order a curator works them.
  static const _countedStatuses = <ProductWorkflowStatus>[
    ProductWorkflowStatus.rejected,
    ProductWorkflowStatus.draft,
    ProductWorkflowStatus.pending,
    ProductWorkflowStatus.approved,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final workload = ref.watch(curatorWorkloadProvider);
    return RefreshIndicator(
      onRefresh: () => ref.refresh(ownedProductsProvider.future),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: LooktaPage(
          maxWidth: 920,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.l10n.curatorWorkloadTitle,
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              const SizedBox(height: 10),
              Text(
                context.l10n.curatorWorkloadBody,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 22),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  FilledButton.icon(
                    onPressed: () => context.push('/curator/new'),
                    icon: const Icon(Icons.add),
                    label: Text(context.l10n.newProduct),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => context.go('/curator/discover'),
                    icon: const Icon(Icons.travel_explore_outlined),
                    label: Text(context.l10n.discoverProducts),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => context.go('/curator/products'),
                    icon: const Icon(Icons.inventory_2_outlined),
                    label: Text(context.l10n.myProducts),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              const _SourceDrift(),
              const _Reach(),
              const _Performance(),
              switch (workload) {
                AsyncData(:final value) => _Workload(workload: value),
                AsyncError() => LooktaInlineError(
                  message: context.l10n.curatorWorkloadFailed,
                  onRetry: () => ref.invalidate(ownedProductsProvider),
                ),
                _ => const LooktaSkeleton(expand: true, height: 160),
              },
            ],
          ),
        ),
      ),
    );
  }
}

/// Warns when a provider listing has moved away from its frozen snapshot.
///
/// Renders nothing today: drift detection does not run yet, so no product
/// carries the flag. It is built now because the reading side is the cheap
/// half, and because an administrator resolving the drift clears the banner
/// without the curator having to do anything.
class _SourceDrift extends ConsumerWidget {
  const _SourceDrift();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final drifted =
        ref
            .watch(ownedProductsProvider)
            .asData
            ?.value
            .where((product) => product.hasSourceDrift)
            .length ??
        0;
    if (drifted == 0) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 28),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: context.semantics.warning.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(context.shapes.medium),
          border: Border.all(color: context.semantics.warning),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.l10n.sourceDriftTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Text(
              context.l10n.sourceDriftBody(drifted),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}

/// The curator's own engagement, shown only once there is any.
///
/// Three zeros would read as a measurement of failure rather than an absence
/// of data, so a curator whose products have not been seen yet sees nothing
/// here at all — and neither does a demo build, which has no backend to ask.
class _Reach extends ConsumerWidget {
  const _Reach();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reach = ref.watch(curatorReachProvider).asData?.value;
    if (reach == null || reach.isEmpty) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.curatorStatsTitle,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 6),
          Text(
            context.l10n.curatorStatsBody,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          // Outbound taps lead: it is the only one of the three that is a
          // shopper acting on the curator's judgement rather than passing it.
          WorkspaceMetricBoard(
            lead: WorkspaceMetricCard(
              label: context.l10n.statClicks,
              value: '${reach.clicks}',
              emphasis: WorkspaceMetricEmphasis.lead,
            ),
            cards: [
              WorkspaceMetricCard(
                label: context.l10n.statViews,
                value: '${reach.views}',
              ),
              WorkspaceMetricCard(
                label: context.l10n.statSaves,
                value: '${reach.saves}',
                emphasis: WorkspaceMetricEmphasis.accent,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A 30-day model of what the curator's work earned.
///
/// This panel does the opposite of the one above it: where three zeros mean
/// an absence of engagement worth hiding, an absence of *earnings* is worth
/// stating, because it arrives on a job's schedule rather than the curator's.
/// So it renders either way and names why it is empty.
///
/// Only the clicks are measured. Every figure beside them is modelled from
/// what the provider has reported and is labelled as such, which is the
/// panel's whole purpose rather than a caption on it.
class _Performance extends ConsumerWidget {
  const _Performance();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final performance = ref.watch(curatorPerformanceProvider).asData?.value;
    if (performance == null) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  context.l10n.curatorPerformanceTitle,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              const PerformanceWindowChip(),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            context.l10n.curatorPerformanceBody,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          if (performance.isEmpty)
            LooktaEmptyState(
              icon: Icons.insights_outlined,
              title: context.l10n.curatorPerformanceEmptyTitle,
              body: context.l10n.curatorPerformanceEmptyBody,
            )
          else ...[
            _PerformanceFigures(performance: performance),
            _TopCategories(categories: performance.topCategories),
          ],
        ],
      ),
    );
  }
}

class _PerformanceFigures extends StatelessWidget {
  const _PerformanceFigures({required this.performance});

  final CuratorPerformance performance;

  @override
  Widget build(BuildContext context) {
    // Settled commission leads: it is the only figure here that is money the
    // curator has actually been credited rather than a model of it.
    return WorkspaceMetricBoard(
      lead: CuratorMoneyCard(
        label: context.l10n.statSettledCommission,
        figures: performance.settledCommission,
        emphasis: WorkspaceMetricEmphasis.lead,
      ),
      cards: [
        WorkspaceMetricCard(
          label: context.l10n.statClicks,
          value: '${performance.clicks}',
          emphasis: WorkspaceMetricEmphasis.accent,
        ),
        WorkspaceMetricCard(
          label: context.l10n.statAttributedOrders,
          value: '${performance.attributedOrders}',
        ),
        WorkspaceMetricCard(
          label: context.l10n.statConversionRate,
          value: conversionRateLabel(context, performance.conversionRate),
        ),
        CuratorMoneyCard(
          label: context.l10n.statAttributedValue,
          figures: performance.attributedGmv,
        ),
        CuratorMoneyCard(
          label: context.l10n.statEstimatedCommission,
          figures: performance.estimatedCommission,
        ),
      ],
    );
  }
}

class _TopCategories extends StatelessWidget {
  const _TopCategories({required this.categories});

  final List<CuratorCategoryClicks> categories;

  @override
  Widget build(BuildContext context) {
    if (categories.isEmpty) {
      return const SizedBox.shrink();
    }
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.curatorPerformanceCategories,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          // One grouped card with hairlines rather than loose lines of text:
          // the boards give a ranked list its own container so the ranking
          // reads as a list rather than as a paragraph.
          Container(
            decoration: BoxDecoration(
              color: scheme.surfaceContainer,
              borderRadius: BorderRadius.circular(context.shapes.extraLarge),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (final (index, category) in categories.indexed) ...[
                  if (index > 0)
                    Divider(height: 1, color: scheme.outlineVariant),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            category.name,
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          context.l10n.categoryClicks(category.clicks),
                          style: Theme.of(context).textTheme.labelLarge
                              ?.copyWith(color: scheme.primary),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Workload extends ConsumerWidget {
  const _Workload({required this.workload});

  final CuratorWorkload workload;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products =
        ref.watch(ownedProductsProvider).asData?.value ??
        const <CuratorProduct>[];
    // Returned work first: a rejection is the only state where the catalogue is
    // waiting on this curator specifically.
    final attention = products.where((product) => product.isEditable).toList()
      ..sort((first, second) {
        final byStatus = _attentionRank(
          first.status,
        ).compareTo(_attentionRank(second.status));
        return byStatus != 0
            ? byStatus
            : second.updatedAt.compareTo(first.updatedAt);
      });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        WorkspaceMetricBoard(
          cards: [
            for (final status in CuratorDashboard._countedStatuses)
              WorkspaceMetricCard(
                label: statusLabel(context, status),
                value: '${workload.count(status)}',
                // Returned work is the only status a curator has to act on,
                // so it is the one the board colours differently.
                emphasis: status == ProductWorkflowStatus.rejected
                    ? WorkspaceMetricEmphasis.accent
                    : WorkspaceMetricEmphasis.ordinary,
              ),
          ],
        ),
        const SizedBox(height: 28),
        if (workload.total == 0)
          LooktaEmptyState(
            icon: Icons.drafts_outlined,
            title: context.l10n.myProductsEmptyTitle,
            body: context.l10n.myProductsEmptyBody,
            actionLabel: context.l10n.newProduct,
            onAction: () => context.push('/curator/new'),
          )
        else if (attention.isNotEmpty) ...[
          Text(
            context.l10n.myProducts,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 12),
          for (final product in attention.take(5))
            OwnedProductTile(product: product),
        ],
      ],
    );
  }
}

int _attentionRank(ProductWorkflowStatus status) =>
    status == ProductWorkflowStatus.rejected ? 0 : 1;
