import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/lookta_tokens.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/lookta_page.dart';
import '../../../../shared/widgets/lookta_state_widgets.dart';
import '../../application/catalog_providers.dart';
import '../widgets/product_grid.dart';

/// Responsive discovery grid for approved products.
class BrowsePage extends ConsumerWidget {
  /// Creates the discovery page.
  const BrowsePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalog = ref.watch(approvedCatalogProvider);
    return SingleChildScrollView(
      child: LooktaPage(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 12),
            Text(
              context.l10n.browseTitle,
              style: Theme.of(context).textTheme.headlineLarge,
            ),
            const SizedBox(height: 10),
            Text(
              context.l10n.browseBody,
              style: Theme.of(
                context,
              ).textTheme.bodyLarge?.copyWith(color: context.lookta.mutedInk),
            ),
            const SizedBox(height: 20),
            TextField(
              readOnly: true,
              onTap: () => context.push('/search'),
              decoration: InputDecoration(
                hintText: context.l10n.searchHint,
                prefixIcon: const Icon(Icons.search_rounded),
              ),
            ),
            const SizedBox(height: 24),
            catalog.when(
              data: (products) => products.isEmpty
                  ? LooktaEmptyState(
                      icon: Icons.inventory_2_outlined,
                      title: context.l10n.catalogEmptyTitle,
                      body: context.l10n.catalogEmptyBody,
                    )
                  : ProductGrid(products: products),
              error: (error, stackTrace) => LooktaInlineError(
                message: context.l10n.catalogLoadFailed,
                onRetry: () => ref.invalidate(approvedCatalogProvider),
              ),
              loading: () => const ProductGridSkeleton(),
            ),
          ],
        ),
      ),
    );
  }
}
