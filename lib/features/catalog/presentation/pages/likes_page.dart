import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/lookta_page.dart';
import '../../../../shared/widgets/lookta_state_widgets.dart';
import '../../../auth/application/auth_controller.dart';
import '../../application/catalog_providers.dart';
import '../widgets/product_grid.dart';

/// Guest-local and account-synchronized product shortlist.
class LikesPage extends ConsumerWidget {
  /// Creates the shortlist page.
  const LikesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final likes = ref.watch(guestLikesProvider);
    final savedCatalog = ref.watch(savedCatalogProvider);
    final signedIn = ref.watch(authControllerProvider).asData?.value != null;
    return RefreshIndicator(
      onRefresh: () async {
        ref
          ..invalidate(savedCatalogProvider)
          ..invalidate(guestLikesProvider);
        await ref.read(savedCatalogProvider.future);
      },
      child: SingleChildScrollView(
        key: const PageStorageKey<String>('likes-scroll'),
        physics: const AlwaysScrollableScrollPhysics(),
        child: LooktaPage(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.l10n.yourEdit,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    Icons.bookmarks_rounded,
                    size: 34,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      context.l10n.guestLikesTitle,
                      style: Theme.of(context).textTheme.headlineLarge,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                signedIn
                    ? context.l10n.accountLikesBody
                    : context.l10n.guestLikesBody,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 26),
              switch ((savedCatalog, likes)) {
                (AsyncData(:final value), AsyncData(value: final likedIds))
                    when likedIds.isNotEmpty && value.isNotEmpty =>
                  ProductGrid(products: value, placement: 'likes'),
                (AsyncData(), AsyncData(value: final likedIds))
                    when likedIds.isNotEmpty =>
                  LooktaEmptyState(
                    icon: Icons.inventory_2_outlined,
                    title: context.l10n.savedProductsUnavailableTitle,
                    body: context.l10n.savedProductsUnavailableBody,
                  ),
                (AsyncError(), _) || (_, AsyncError()) => LooktaInlineError(
                  message: context.l10n.likesLoadFailed,
                  onRetry: () {
                    ref
                      ..invalidate(savedCatalogProvider)
                      ..invalidate(guestLikesProvider);
                  },
                ),
                (AsyncLoading(), _) ||
                (_, AsyncLoading()) => const ProductGridSkeleton(),
                _ => LooktaEmptyState(
                  icon: Icons.bookmark_border_rounded,
                  title: context.l10n.noLikesTitle,
                  body: context.l10n.noLikesBody,
                ),
              },
            ],
          ),
        ),
      ),
    );
  }
}
