import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../../shared/widgets/lookta_page.dart';
import '../../../shared/widgets/lookta_state_widgets.dart';
import '../application/curator_providers.dart';
import '../domain/curator_models.dart';
import 'curator_widgets.dart';
import 'owned_product_tile.dart';

/// Every product the curator owns, filtered by lifecycle status and text.
class MyProductsPage extends ConsumerStatefulWidget {
  /// Creates the owned-product list.
  const MyProductsPage({super.key});

  @override
  ConsumerState<MyProductsPage> createState() => _MyProductsPageState();
}

class _MyProductsPageState extends ConsumerState<MyProductsPage> {
  /// `null` means every status.
  ProductWorkflowStatus? _status;
  final _searchController = TextEditingController();
  var _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final products = ref.watch(ownedProductsProvider);
    return RefreshIndicator(
      onRefresh: () => ref.refresh(ownedProductsProvider.future),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: LooktaPage(
          maxWidth: 920,
          child: switch (products) {
            AsyncData(:final value) => _Results(
              products: value,
              status: _status,
              query: _query,
              searchController: _searchController,
              onStatusChanged: (status) => setState(() => _status = status),
              onQueryChanged: (query) => setState(() => _query = query),
            ),
            AsyncError() => LooktaInlineError(
              message: context.l10n.myProductsLoadFailed,
              onRetry: () => ref.invalidate(ownedProductsProvider),
            ),
            _ => const Column(
              children: [
                LooktaSkeleton(height: 56),
                SizedBox(height: 12),
                LooktaSkeleton(height: 140),
              ],
            ),
          },
        ),
      ),
    );
  }
}

class _Results extends StatelessWidget {
  const _Results({
    required this.products,
    required this.status,
    required this.query,
    required this.searchController,
    required this.onStatusChanged,
    required this.onQueryChanged,
  });

  final List<CuratorProduct> products;
  final ProductWorkflowStatus? status;
  final String query;
  final TextEditingController searchController;
  final ValueChanged<ProductWorkflowStatus?> onStatusChanged;
  final ValueChanged<String> onQueryChanged;

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) {
      return LooktaEmptyState(
        icon: Icons.drafts_outlined,
        title: context.l10n.myProductsEmptyTitle,
        body: context.l10n.myProductsEmptyBody,
        actionLabel: context.l10n.newProduct,
        onAction: () => context.push('/curator/new'),
      );
    }
    final counts = CuratorWorkload.of(products);
    final needle = query.trim().toLowerCase();
    final visible = products
        .where((product) => status == null || product.status == status)
        .where(
          (product) =>
              needle.isEmpty ||
              product.titleAr.toLowerCase().contains(needle) ||
              product.slug.contains(needle) ||
              product.aliProductId.contains(needle),
        )
        .toList(growable: false);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: searchController,
          decoration: InputDecoration(
            labelText: context.l10n.myProductsSearch,
            prefixIcon: const Icon(Icons.search),
          ),
          onChanged: onQueryChanged,
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ChoiceChip(
              selected: status == null,
              onSelected: (_) => onStatusChanged(null),
              label: Text('${context.l10n.statusAll} · ${counts.total}'),
            ),
            for (final candidate in ProductWorkflowStatus.values)
              if (counts.count(candidate) > 0)
                ChoiceChip(
                  selected: status == candidate,
                  onSelected: (_) => onStatusChanged(candidate),
                  label: Text(
                    '${statusLabel(context, candidate)} · '
                    '${counts.count(candidate)}',
                  ),
                ),
          ],
        ),
        const SizedBox(height: 20),
        if (visible.isEmpty)
          Text(
            context.l10n.myProductsNoMatch,
            style: Theme.of(context).textTheme.bodyLarge,
          )
        else
          for (final product in visible) OwnedProductTile(product: product),
      ],
    );
  }
}
