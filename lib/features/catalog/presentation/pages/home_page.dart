import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/lookta_breakpoints.dart';
import '../../../../app/theme/lookta_tokens.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/lookta_image.dart';
import '../../../../shared/widgets/lookta_page.dart';
import '../../../../shared/widgets/lookta_state_widgets.dart';
import '../../../../shared/widgets/lookta_wordmark.dart';
import '../../application/catalog_providers.dart';
import '../widgets/product_grid.dart';

/// Arabic-first editorial landing page.
class HomePage extends ConsumerWidget {
  /// Creates the landing page.
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalog = ref.watch(approvedCatalogProvider);
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final content = LooktaPage(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _HomeHeader(),
          const SizedBox(height: 24),
          const _SearchPill(),
          const SizedBox(height: 20),
          const _EditorialHero(),
          const SizedBox(height: 40),
          LooktaSection(
            title: context.l10n.todayEdit,
            body: context.l10n.todayEditBody,
            actionLabel: context.l10n.viewAll,
            onAction: () => context.go('/browse'),
            child: catalog.when(
              data: (products) => products.isEmpty
                  ? LooktaEmptyState(
                      icon: Icons.inventory_2_outlined,
                      title: context.l10n.catalogEmptyTitle,
                      body: context.l10n.catalogEmptyBody,
                      actionLabel: context.l10n.browseEditAction,
                      onAction: () => context.go('/browse'),
                    )
                  : ProductGrid(products: products),
              error: (error, stackTrace) => LooktaInlineError(
                message: context.l10n.catalogLoadFailed,
                onRetry: () => ref.invalidate(approvedCatalogProvider),
              ),
              loading: () => const ProductGridSkeleton(),
            ),
          ),
        ],
      ),
    );

    return RefreshIndicator(
      onRefresh: () async => ref.refresh(approvedCatalogProvider.future),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: disableAnimations
            ? content
            : content
                  .animate()
                  .fadeIn(duration: 450.ms)
                  .slideY(begin: 0.025, end: 0, curve: Curves.easeOutCubic),
      ),
    );
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader();

  @override
  Widget build(BuildContext context) {
    final isWide =
        MediaQuery.sizeOf(context).width >= LooktaBreakpoints.wideNavigation &&
        MediaQuery.textScalerOf(context).scale(1) < 1.8;
    if (isWide) {
      return const SizedBox.shrink();
    }
    return Row(
      children: [
        const Expanded(child: LooktaWordmark()),
        IconButton(
          tooltip: context.l10n.search,
          onPressed: () => context.push('/search'),
          icon: const Icon(Icons.search_rounded),
        ),
        IconButton(
          tooltip: context.l10n.profile,
          onPressed: () => context.go('/profile'),
          icon: const Icon(Icons.person_outline_rounded),
        ),
      ],
    );
  }
}

class _SearchPill extends StatelessWidget {
  const _SearchPill();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: context.l10n.search,
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: () => context.push('/search'),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          decoration: BoxDecoration(
            color: Theme.of(context).cardTheme.color,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: context.lookta.mutedInk.withValues(alpha: 0.18),
            ),
          ),
          child: Row(
            children: [
              Icon(Icons.search_rounded, color: context.lookta.coral),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  context.l10n.searchHint,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: context.lookta.mutedInk,
                  ),
                ),
              ),
              const Icon(Icons.arrow_forward_rounded, size: 19),
            ],
          ),
        ),
      ),
    );
  }
}

class _EditorialHero extends StatelessWidget {
  const _EditorialHero();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 760;
        final textScale = MediaQuery.textScalerOf(context).scale(1);
        final extraHeight = ((textScale - 1).clamp(0, 2) * 150).toDouble();
        final useFullTextWidth = textScale >= 1.35;
        return Container(
          height: (wide ? 510.0 : 520.0) + extraHeight,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(36),
            boxShadow: context.lookta.deepShadow,
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              LooktaImage.asset(
                'assets/images/lookta_folio_hero.png',
                semanticLabel: context.l10n.todayEditBody,
                fit: BoxFit.cover,
                alignment: wide ? Alignment.center : const Alignment(0.57, 0.1),
              ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: AlignmentDirectional.topStart,
                    end: AlignmentDirectional.bottomEnd,
                    colors: [
                      Color(0xC71B1813),
                      Color(0x421B1813),
                      Color(0x001B1813),
                    ],
                    stops: [0, 0.56, 1],
                  ),
                ),
              ),
              PositionedDirectional(
                start: wide ? 44 : 24,
                top: wide ? 46 : 28,
                end: wide && !useFullTextWidth
                    ? constraints.maxWidth * 0.43
                    : 24,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.heroEyebrow,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: context.lookta.lime,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      context.l10n.heroTitle,
                      style: Theme.of(context).textTheme.displayLarge?.copyWith(
                        color: const Color(0xFFFFFAF1),
                        fontSize: wide ? 60 : 43,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      context.l10n.heroBody,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: const Color(0xFFEDE4D8),
                      ),
                    ),
                    const SizedBox(height: 24),
                    FilledButton.icon(
                      onPressed: () => context.go('/browse'),
                      icon: const Icon(Icons.auto_awesome_outlined),
                      label: Text(context.l10n.exploreEdit),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
