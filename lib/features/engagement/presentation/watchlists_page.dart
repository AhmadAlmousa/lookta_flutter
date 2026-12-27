import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/lookta_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/lookta_page.dart';
import '../../../shared/widgets/lookta_state_widgets.dart';
import '../../auth/application/auth_controller.dart';
import '../../catalog/application/discovery_providers.dart';
import '../../catalog/domain/discovery_models.dart';
import '../application/engagement_providers.dart';
import '../data/engagement_repository.dart';
import '../domain/engagement_models.dart';
import 'engagement_widgets.dart';

/// Monitors selected products and categories for meaningful market changes.
class WatchlistsPage extends ConsumerWidget {
  /// Creates the watchlists destination.
  const WatchlistsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final signedIn = ref.watch(authControllerProvider).asData?.value != null;
    final watchlists = ref.watch(watchlistsProvider);
    return Scaffold(
      appBar: AppBar(
        leading: const WorkspaceBackButton(fallback: '/profile'),
        title: Text(context.l10n.watchlists),
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(watchlistsProvider.future),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: LooktaPage(
            maxWidth: 760,
            child: !signedIn
                ? const MonitoringSignInCard(returnTo: '/watchlists')
                : watchlists.when(
                    data: (value) => Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const _CreateWatchlistForm(),
                        const SizedBox(height: 24),
                        if (value.isEmpty)
                          LooktaEmptyState(
                            icon: Icons.visibility_outlined,
                            title: context.l10n.watchlistsEmptyTitle,
                            body: context.l10n.watchlistsEmptyBody,
                          )
                        else
                          for (final watchlist in value) ...[
                            _WatchlistCard(watchlist: watchlist),
                            const SizedBox(height: 14),
                          ],
                        const SizedBox(height: 20),
                        const _WatchlistAlertHistory(),
                      ],
                    ),
                    error: (error, stackTrace) => LooktaInlineError(
                      message: context.l10n.watchlistsLoadFailed,
                      onRetry: () => ref.invalidate(watchlistsProvider),
                    ),
                    loading: () => const Column(
                      children: [
                        LooktaSkeleton(height: 96),
                        SizedBox(height: 12),
                        LooktaSkeleton(height: 160),
                      ],
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

class _CreateWatchlistForm extends ConsumerStatefulWidget {
  const _CreateWatchlistForm();

  @override
  ConsumerState<_CreateWatchlistForm> createState() =>
      _CreateWatchlistFormState();
}

class _CreateWatchlistFormState extends ConsumerState<_CreateWatchlistForm> {
  final _controller = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  var _busy = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    final repository = ref.read(engagementRepositoryProvider);
    if (repository == null) {
      return;
    }
    setState(() => _busy = true);
    try {
      await repository.createWatchlist(_controller.text.trim());
      _controller.clear();
    } on Object {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.engagementActionFailed)),
        );
      }
      return;
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
    ref.invalidate(watchlistsProvider);
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: TextFormField(
              controller: _controller,
              maxLength: 120,
              decoration: InputDecoration(
                labelText: context.l10n.watchlistNameLabel,
              ),
              validator: (value) => (value ?? '').trim().isEmpty
                  ? context.l10n.watchlistNameRequired
                  : null,
              onFieldSubmitted: (_) => _create(),
            ),
          ),
          const SizedBox(width: 12),
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: FilledButton(
              onPressed: _busy ? null : _create,
              child: Text(context.l10n.createWatchlist),
            ),
          ),
        ],
      ),
    );
  }
}

class _WatchlistCard extends ConsumerWidget {
  const _WatchlistCard({required this.watchlist});

  final Watchlist watchlist;

  Future<void> _mutate(
    BuildContext context,
    WidgetRef ref,
    Future<void> Function(EngagementRepository repository) action,
  ) async {
    final repository = ref.read(engagementRepositoryProvider);
    if (repository == null) {
      return;
    }
    try {
      await action(repository);
    } on Object {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.engagementActionFailed)),
        );
      }
      return;
    }
    ref
      ..invalidate(watchlistsProvider)
      ..invalidate(watchlistItemsProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items =
        ref.watch(watchlistItemsProvider).asData?.value[watchlist.id] ??
        const <WatchlistItem>[];
    final products =
        ref.watch(watchedProductsProvider).asData?.value ??
        const <String, WatchedProduct>{};
    final categories =
        ref.watch(homeDiscoveryProvider).asData?.value.categories ??
        const <DiscoveryCategory>[];
    final theme = Theme.of(context);

    // The card is a Material rather than a coloured Container because the
    // rows inside it are tappable: ink painted on the nearest Material would
    // otherwise be hidden behind the card's own background.
    return Material(
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(context.shapes.medium),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(context.shapes.medium),
          border: Border.all(
            color: Theme.of(context).colorScheme.outlineVariant,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    watchlist.name,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                Text(
                  watchlist.isActive
                      ? context.l10n.activeStatus
                      : context.l10n.pausedStatus,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: watchlist.isActive
                        ? Theme.of(context).colorScheme.onSurfaceVariant
                        : Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              watchlist.lastCheckedAt == null
                  ? context.l10n.watchlistNeverChecked
                  : context.l10n.observedAt(
                      relativeTime(context, watchlist.lastCheckedAt!),
                    ),
              style: theme.textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 14),
            if (items.isEmpty)
              Text(
                context.l10n.watchlistItemsEmpty,
                style: theme.textTheme.bodyMedium,
              )
            else
              for (final item in items)
                _WatchlistItemTile(
                  item: item,
                  product: item.productId == null
                      ? null
                      : products[item.productId],
                  categoryName: _categoryName(categories, item.categoryId),
                  onRemove: () => _mutate(
                    context,
                    ref,
                    (repository) => repository.removeWatchlistItem(item.id),
                  ),
                ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                TextButton.icon(
                  onPressed: () => _addWatchedCategory(context, ref, watchlist),
                  icon: const Icon(Icons.category_outlined, size: 18),
                  label: Text(context.l10n.watchlistAddCategory),
                ),
                TextButton.icon(
                  onPressed: () => _mutate(
                    context,
                    ref,
                    (repository) => repository.setWatchlistActive(
                      watchlist.id,
                      isActive: !watchlist.isActive,
                    ),
                  ),
                  icon: Icon(
                    watchlist.isActive
                        ? Icons.pause_circle_outline
                        : Icons.play_circle_outline,
                    size: 18,
                  ),
                  label: Text(
                    watchlist.isActive
                        ? context.l10n.pauseAction
                        : context.l10n.resumeAction,
                  ),
                ),
                TextButton.icon(
                  onPressed: () async {
                    final confirmed = await confirmDestructiveAction(
                      context,
                      title: watchlist.name,
                      message: context.l10n.watchlistDeleteConfirm,
                    );
                    if (!confirmed || !context.mounted) {
                      return;
                    }
                    await _mutate(
                      context,
                      ref,
                      (repository) => repository.deleteWatchlist(watchlist.id),
                    );
                  },
                  icon: const Icon(Icons.delete_outline_rounded, size: 18),
                  label: Text(
                    MaterialLocalizations.of(context).deleteButtonTooltip,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// Opens a category picker and adds the chosen category to the watchlist.
Future<void> _addWatchedCategory(
  BuildContext context,
  WidgetRef ref,
  Watchlist watchlist,
) async {
  final categories =
      ref.read(homeDiscoveryProvider).asData?.value.categories ??
      const <DiscoveryCategory>[];
  if (categories.isEmpty) {
    return;
  }
  final categoryId = await showModalBottomSheet<String>(
    context: context,
    useSafeArea: true,
    builder: (context) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final category in categories)
              ActionChip(
                label: Text(category.name),
                onPressed: () => Navigator.of(context).pop(category.id),
              ),
          ],
        ),
      ),
    ),
  );
  final repository = ref.read(engagementRepositoryProvider);
  if (categoryId == null || repository == null) {
    return;
  }
  try {
    await repository.addWatchlistItem(
      watchlistId: watchlist.id,
      categoryId: categoryId,
    );
  } on Object {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.engagementActionFailed)),
      );
    }
    return;
  }
  ref.invalidate(watchlistItemsProvider);
}

class _WatchlistItemTile extends StatelessWidget {
  const _WatchlistItemTile({
    required this.item,
    required this.product,
    required this.categoryName,
    required this.onRemove,
  });

  final WatchlistItem item;
  final WatchedProduct? product;
  final String? categoryName;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final isProduct = item.productId != null;
    // A watched product whose title has not resolved is still a real rule, so
    // it is listed with its identifier rather than silently dropped.
    final label = isProduct
        ? product?.title ?? item.productId!
        : categoryName ?? item.categoryId!;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        isProduct ? Icons.inventory_2_outlined : Icons.category_outlined,
      ),
      title: Text(label),
      onTap: product == null
          ? null
          : () => context.push('/product/${product!.slug}'),
      trailing: IconButton(
        tooltip: MaterialLocalizations.of(context).deleteButtonTooltip,
        onPressed: onRemove,
        icon: const Icon(Icons.close_rounded),
      ),
    );
  }
}

class _WatchlistAlertHistory extends ConsumerWidget {
  const _WatchlistAlertHistory();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final alerts = ref.watch(watchlistAlertsProvider).asData?.value;
    if (alerts == null) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.watchlistAlerts,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 10),
        if (alerts.isEmpty)
          Text(
            context.l10n.watchlistAlertsEmpty,
            style: Theme.of(context).textTheme.bodyMedium,
          )
        else
          for (final alert in alerts)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.change_history_rounded),
              title: Text(_changeLabel(context, alert.changeKey)),
              subtitle: Text(relativeTime(context, alert.deliveredAt)),
            ),
      ],
    );
  }
}

String? _categoryName(List<DiscoveryCategory> categories, String? id) {
  if (id == null) {
    return null;
  }
  return categories.where((category) => category.id == id).firstOrNull?.name;
}

String _changeLabel(BuildContext context, String changeKey) =>
    switch (changeKey) {
      'price' => context.l10n.changeKeyPrice,
      'promotion' => context.l10n.changeKeyPromotion,
      'availability' => context.l10n.changeKeyAvailability,
      'new_product' => context.l10n.changeKeyNewProduct,
      _ => changeKey,
    };
