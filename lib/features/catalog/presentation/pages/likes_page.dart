import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/lookta_tokens.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/lookta_page.dart';
import '../../../../shared/widgets/lookta_state_widgets.dart';
import '../../application/catalog_providers.dart';
import '../widgets/product_card.dart';

/// Device-local guest shortlist, later merged after authenticated sign-in.
class LikesPage extends ConsumerWidget {
  /// Creates the shortlist page.
  const LikesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalog = ref.watch(approvedCatalogProvider);
    final likes = ref.watch(guestLikesProvider);
    return SingleChildScrollView(
      child: LooktaPage(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.l10n.guestLikesTitle,
              style: Theme.of(context).textTheme.headlineLarge,
            ),
            const SizedBox(height: 10),
            Text(
              context.l10n.guestLikesBody,
              style: Theme.of(
                context,
              ).textTheme.bodyLarge?.copyWith(color: context.lookta.mutedInk),
            ),
            const SizedBox(height: 26),
            switch ((catalog, likes)) {
              (AsyncData(:final value), AsyncData(value: final likedIds))
                  when likedIds.isNotEmpty =>
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: value
                      .where((product) => likedIds.contains(product.id))
                      .length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 16),
                  itemBuilder: (context, index) {
                    final products = value
                        .where((product) => likedIds.contains(product.id))
                        .toList(growable: false);
                    return ProductCard(product: products[index], compact: true);
                  },
                ),
              (AsyncError(), _) || (_, AsyncError()) => LooktaInlineError(
                message: context.l10n.likesLoadFailed,
                onRetry: () {
                  ref
                    ..invalidate(approvedCatalogProvider)
                    ..invalidate(guestLikesProvider);
                },
              ),
              (AsyncLoading(), _) || (_, AsyncLoading()) => const Column(
                children: [
                  LooktaSkeleton(expand: true, height: 132),
                  SizedBox(height: 14),
                  LooktaSkeleton(expand: true, height: 132),
                ],
              ),
              _ => LooktaEmptyState(
                icon: Icons.bookmark_border_rounded,
                title: context.l10n.noLikesTitle,
                body: context.l10n.noLikesBody,
              ),
            },
          ],
        ),
      ),
    );
  }
}
