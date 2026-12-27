import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../../shared/widgets/lookta_state_widgets.dart';
import '../application/admin_providers.dart';
import '../domain/admin_models.dart';
import 'admin_widgets.dart';

/// What shoppers did with the catalogue over a trailing window.
///
/// Every figure comes from `admin_stats`, which counts a view, a save, and a
/// click exactly as the curator's own statistics do — so a curator asking why
/// their number differs from an administrator's never has an answer here.
class EngagementPage extends ConsumerWidget {
  /// Creates the engagement statistics surface.
  const EngagementPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(engagementStatsProvider);
    return AdminPage(
      title: context.l10n.navEngagement,
      description: context.l10n.engagementBody,
      onRefresh: () async => ref.invalidate(engagementStatsProvider),
      child: AdminAsync<EngagementStats>(
        value: stats,
        onRetry: () => ref.invalidate(engagementStatsProvider),
        builder: (context, value) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AnalyticsWindowPicker(),
            if (value.isEmpty)
              LooktaEmptyState(
                icon: Icons.query_stats_outlined,
                title: context.l10n.engagementEmptyTitle,
                body: context.l10n.engagementEmptyBody,
              )
            else ...[
              _Totals(stats: value),
              AdminBreakdown(
                title: context.l10n.engagementByCountry,
                counts: value.clicksByCountry,
              ),
              AdminBreakdown(
                title: context.l10n.engagementByPlacement,
                counts: value.clicksByPlacement,
              ),
              _TopProducts(products: value.topProducts),
            ],
          ],
        ),
      ),
    );
  }
}

class _Totals extends StatelessWidget {
  const _Totals({required this.stats});

  final EngagementStats stats;

  @override
  Widget build(BuildContext context) {
    final share = stats.signedInShare;
    return AdminCard(
      child: Wrap(
        spacing: 28,
        runSpacing: 14,
        children: [
          _Figure(label: context.l10n.statViews, value: '${stats.views}'),
          _Figure(label: context.l10n.statSaves, value: '${stats.saves}'),
          _Figure(
            label: context.l10n.statClicks,
            value: '${stats.clicks}',
            accent: Theme.of(context).colorScheme.primary,
          ),
          _Figure(label: context.l10n.statShares, value: '${stats.shares}'),
          _Figure(label: context.l10n.statReach, value: '${stats.reach}'),
          _Figure(
            label: context.l10n.statSignedInShare,
            // Null rather than zero with no events at all: "nobody was signed
            // in" and "nobody came" are different answers.
            value: share == null
                ? context.l10n.notYetMeasured
                : '${(share * 100).round()}%',
          ),
        ],
      ),
    );
  }
}

class _TopProducts extends StatelessWidget {
  const _TopProducts({required this.products});

  final List<ProductEngagement> products;

  @override
  Widget build(BuildContext context) {
    return AdminCard(
      title: context.l10n.engagementTopProducts,
      child: products.isEmpty
          ? Text(context.l10n.engagementNoBreakdown)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final product in products)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          product.title,
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${product.ownerName ?? ''} · '
                          '${context.l10n.statViews} ${product.views} · '
                          '${context.l10n.statSaves} ${product.saves} · '
                          '${context.l10n.statClicks} ${product.clicks}',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurfaceVariant,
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

class _Figure extends StatelessWidget {
  const _Figure({required this.label, required this.value, this.accent});

  final String label;
  final String value;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: Theme.of(
            context,
          ).textTheme.headlineSmall?.copyWith(color: accent),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
