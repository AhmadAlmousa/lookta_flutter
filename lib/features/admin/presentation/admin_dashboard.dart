import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/lookta_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/lookta_state_widgets.dart';
import '../../curator/domain/curator_models.dart';
import '../../curator/presentation/curator_widgets.dart';
import '../application/admin_providers.dart';
import '../domain/admin_models.dart';
import 'admin_widgets.dart';

/// Catalogue-wide status, governance gaps, and the head of the review queue.
class AdminDashboard extends ConsumerWidget {
  /// Creates the administrator dashboard.
  const AdminDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final overview = ref.watch(adminOverviewProvider);
    final queue = ref.watch(reviewQueueProvider);
    return AdminPage(
      title: context.l10n.adminDashboardTitle,
      description: context.l10n.adminDashboardBody,
      onRefresh: () async {
        ref
          ..invalidate(adminOverviewProvider)
          ..invalidate(reviewQueueProvider);
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AdminAsync<AdminOverview>(
            value: overview,
            onRetry: () => ref.invalidate(adminOverviewProvider),
            builder: (context, value) => _Overview(overview: value),
          ),
          const SizedBox(height: 28),
          Text(
            context.l10n.reviewQueueTitle,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          AdminAsync<List<AdminProduct>>(
            value: queue,
            onRetry: () => ref.invalidate(reviewQueueProvider),
            builder: (context, value) => value.isEmpty
                ? LooktaEmptyState(
                    icon: Icons.inbox_outlined,
                    title: context.l10n.reviewQueueEmptyTitle,
                    body: context.l10n.reviewQueueEmptyBody,
                  )
                : Column(
                    children: [
                      for (final product in value.take(8))
                        ReviewQueueTile(product: product),
                      if (value.length > 8)
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: TextButton(
                            onPressed: () => context.go('/admin/review'),
                            child: Text(
                              context.l10n.reviewQueueMore(value.length - 8),
                            ),
                          ),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _Overview extends StatelessWidget {
  const _Overview({required this.overview});

  final AdminOverview overview;

  @override
  Widget build(BuildContext context) {
    final gaps = <(String, int, String)>[
      (
        context.l10n.gapCategoryWithoutTemplate,
        overview.categoryWithoutTemplateCount,
        '/admin/templates',
      ),
      (
        context.l10n.gapApprovedWithoutHero,
        overview.approvedWithoutHeroCount,
        '/admin/media-health',
      ),
      (
        context.l10n.gapUnmappedSourceCategories,
        overview.unmappedSourceCategoryCount,
        '/admin/source-categories',
      ),
      (
        context.l10n.gapUnacknowledgedAlerts,
        overview.unacknowledgedAlertCount,
        '/admin/products',
      ),
      (
        context.l10n.gapDriftedProducts,
        overview.driftedProductCount,
        '/admin/products',
      ),
      (context.l10n.gapFailedJobs, overview.failedJobCount, '/admin/audit'),
      (
        context.l10n.gapDisabledAccounts,
        overview.disabledAccountCount,
        '/admin/users',
      ),
    ].where((gap) => gap.$2 > 0).toList(growable: false);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            for (final status in ProductWorkflowStatus.values)
              if (status != ProductWorkflowStatus.unknown)
                AdminMetric(
                  label: statusLabel(context, status),
                  value: '${overview.count(status)}',
                  accent: statusAccent(context, status),
                  // Pending is the only figure that represents somebody
                  // waiting, so it is the only one given emphasis.
                  emphasis:
                      status == ProductWorkflowStatus.pending &&
                      overview.count(status) > 0,
                  onTap: () =>
                      context.go('/admin/products?status=${status.wireName}'),
                ),
            AdminMetric(
              label: context.l10n.statusAll,
              value: '${overview.totalProducts}',
              accent: context.lookta.coral,
              onTap: () => context.go('/admin/products'),
            ),
          ],
        ),
        if (overview.oldestPendingAge case final age?) ...[
          const SizedBox(height: 16),
          Text(
            context.l10n.oldestPendingWait(age.inHours),
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ],
        const SizedBox(height: 24),
        AdminCard(
          title: context.l10n.governanceGapsTitle,
          child: gaps.isEmpty
              ? Text(
                  context.l10n.governanceGapsNone,
                  style: Theme.of(context).textTheme.bodyMedium,
                )
              : Column(
                  children: [
                    for (final (label, count, path) in gaps)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(
                          Icons.priority_high_rounded,
                          color: context.lookta.warning,
                        ),
                        title: Text(label),
                        trailing: Text(
                          '$count',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        onTap: () => context.go(path),
                      ),
                  ],
                ),
        ),
        AdminCard(
          title: context.l10n.catalogueShapeTitle,
          child: Wrap(
            spacing: 24,
            runSpacing: 10,
            children: [
              _Figure(
                label: context.l10n.navCategories,
                value: overview.categoryCount,
              ),
              _Figure(
                label: context.l10n.navTemplates,
                value: overview.activeTemplateCount,
              ),
              _Figure(label: context.l10n.navTags, value: overview.tagCount),
              _Figure(
                label: context.l10n.navCollections,
                value: overview.collectionCount,
              ),
              _Figure(
                label: context.l10n.navHomepageSections,
                value: overview.activeHomepageSectionCount,
              ),
              _Figure(
                label: context.l10n.navBroadcasts,
                value: overview.queuedBroadcastCount,
              ),
              for (final entry in overview.activeRoleCounts.entries)
                _Figure(label: entry.key, value: entry.value),
            ],
          ),
        ),
      ],
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure({required this.label, required this.value});

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('$value', style: Theme.of(context).textTheme.titleLarge),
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

/// One pending submission, with who wrote it and how long it has waited.
class ReviewQueueTile extends StatelessWidget {
  /// Creates a queue row.
  const ReviewQueueTile({required this.product, super.key});

  /// Submission awaiting a decision.
  final AdminProduct product;

  @override
  Widget build(BuildContext context) {
    final age = product.waitingFor;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        title: Text(product.titleAr),
        subtitle: Text(
          [
            product.ownerName,
            product.categoryName,
            if (age != null) context.l10n.waitingForHours(age.inHours),
          ].where((part) => part.isNotEmpty).join(' · '),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.go('/admin/review/${product.id}'),
      ),
    );
  }
}
