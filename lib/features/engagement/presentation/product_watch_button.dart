import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../auth/application/auth_controller.dart';
import '../application/engagement_providers.dart';
import '../domain/engagement_models.dart';

/// Adds a product to a watchlist from the product page.
///
/// Watching is a monitoring rule, not a save: it asks the backend to report
/// price, promotion, and availability changes. Saving stays on the sticky
/// action, so the two are never presented as the same gesture.
class ProductWatchButton extends ConsumerWidget {
  /// Creates the watch action for [productId].
  const ProductWatchButton({
    required this.productId,
    required this.returnTo,
    super.key,
  });

  /// Product the rule applies to.
  final String productId;

  /// Destination to resume after a guest signs in.
  final String returnTo;

  bool _isWatched(WidgetRef ref) {
    final grouped =
        ref.watch(watchlistItemsProvider).asData?.value ??
        const <String, List<WatchlistItem>>{};
    return grouped.values.any(
      (items) => items.any((item) => item.productId == productId),
    );
  }

  Future<void> _watch(BuildContext context, WidgetRef ref) async {
    if (ref.read(authControllerProvider).asData?.value == null) {
      await context.push(
        Uri(path: '/login', queryParameters: {'returnTo': returnTo}).toString(),
      );
      return;
    }
    final repository = ref.read(engagementRepositoryProvider);
    if (repository == null) {
      return;
    }

    final defaultListName = context.l10n.watchDefaultListName;
    try {
      final lists = await ref.read(watchlistsProvider.future);
      // A shopper who has never made a list still expects one tap to work, so
      // the first watch creates the default list instead of asking for a name.
      final target = lists.isEmpty
          ? await repository.createWatchlist(defaultListName)
          : lists.first;
      await repository.addWatchlistItem(
        watchlistId: target.id,
        productId: productId,
      );
      ref
        ..invalidate(watchlistsProvider)
        ..invalidate(watchlistItemsProvider);
      if (!context.mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.watchProductAdded(target.name)),
          action: SnackBarAction(
            label: context.l10n.viewAll,
            onPressed: () => context.push('/watchlists'),
          ),
        ),
      );
    } on Object {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.engagementActionFailed)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final watched = _isWatched(ref);
    return IconButton(
      tooltip: watched
          ? context.l10n.watchingProduct
          : context.l10n.watchProduct,
      onPressed: watched ? null : () => _watch(context, ref),
      icon: Icon(
        watched ? Icons.visibility_rounded : Icons.visibility_outlined,
      ),
    );
  }
}
