import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../../shared/widgets/lookta_expressive.dart';
import '../../../shared/widgets/lookta_state_widgets.dart';
import '../application/admin_providers.dart';
import '../domain/admin_models.dart';
import 'admin_dashboard.dart';
import 'admin_widgets.dart';

/// Every submission awaiting a decision, longest wait first.
class ReviewQueuePage extends ConsumerWidget {
  /// Creates the review queue.
  const ReviewQueuePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final queue = ref.watch(reviewQueueProvider);
    return AdminPage(
      title: context.l10n.reviewQueueTitle,
      description: context.l10n.reviewQueueBody,
      onRefresh: () async => ref.invalidate(reviewQueueProvider),
      child: AdminAsync<List<AdminProduct>>(
        value: queue,
        onRetry: () => ref.invalidate(reviewQueueProvider),
        builder: (context, value) => value.isEmpty
            ? LooktaEmptyState(
                icon: Icons.inbox_outlined,
                title: context.l10n.reviewQueueEmptyTitle,
                body: context.l10n.reviewQueueEmptyBody,
              )
            : LooktaRowGroup(
                children: [
                  for (final product in value)
                    ReviewQueueTile(product: product),
                ],
              ),
      ),
    );
  }
}
