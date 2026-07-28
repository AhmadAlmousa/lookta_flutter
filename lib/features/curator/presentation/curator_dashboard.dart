import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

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
                style: Theme.of(
                  context,
                ).textTheme.bodyLarge?.copyWith(color: context.lookta.mutedInk),
              ),
              const SizedBox(height: 22),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  FilledButton.icon(
                    onPressed: () => context.go('/curator/new'),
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
          color: context.lookta.warning.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(context.lookta.cardRadius),
          border: Border.all(color: context.lookta.warning),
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
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: context.lookta.mutedInk),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              WorkspaceMetricCard(
                label: context.l10n.statViews,
                value: '${reach.views}',
                accent: context.lookta.mutedInk,
              ),
              WorkspaceMetricCard(
                label: context.l10n.statSaves,
                value: '${reach.saves}',
                accent: context.lookta.mutedInk,
              ),
              WorkspaceMetricCard(
                label: context.l10n.statClicks,
                value: '${reach.clicks}',
                accent: context.lookta.coral,
              ),
            ],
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
        Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            for (final status in CuratorDashboard._countedStatuses)
              WorkspaceMetricCard(
                label: statusLabel(context, status),
                value: '${workload.count(status)}',
                accent: statusAccent(context, status),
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
            onAction: () => context.go('/curator/new'),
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
