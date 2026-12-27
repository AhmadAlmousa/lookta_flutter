import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/lookta_breakpoints.dart';
import '../../../../app/theme/lookta_tokens.dart';
import '../../../../core/domain/app_failure.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/lookta_image.dart';
import '../../../../shared/widgets/lookta_page.dart';
import '../../../../shared/widgets/lookta_state_widgets.dart';
import '../../application/discovery_providers.dart';
import '../../domain/discovery_models.dart';
import '../widgets/product_grid.dart';

/// Public category, collection, campaign, or curator destination.
class EditorialPage extends ConsumerStatefulWidget {
  /// Creates a real public editorial destination.
  const EditorialPage({
    required this.kind,
    required this.identifier,
    super.key,
  });

  /// Destination kind.
  final EditorialKind kind;

  /// Canonical slug or identifier.
  final String identifier;

  @override
  ConsumerState<EditorialPage> createState() => _EditorialPageState();
}

class _EditorialPageState extends ConsumerState<EditorialPage> {
  late final EditorialKey _key;

  @override
  void initState() {
    super.initState();
    _key = EditorialKey(kind: widget.kind, identifier: widget.identifier);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(ref.read(editorialDestinationsProvider.notifier).load(_key));
    });
  }

  @override
  Widget build(BuildContext context) {
    final destination =
        ref.watch(editorialDestinationsProvider)[_key] ??
        const AsyncLoading<EditorialDestination?>();
    return Scaffold(
      // A shared curator or category link opens straight here, with no shell
      // beneath it, so the leading slot cannot be left to imply itself.
      appBar: AppBar(leading: const WorkspaceBackButton(fallback: '/')),
      body: destination.when(
        data: (value) => value == null
            ? _EditorialUnavailable(kind: widget.kind)
            : _EditorialContent(
                destination: value,
                onRefresh: () => ref
                    .read(editorialDestinationsProvider.notifier)
                    .refresh(_key),
                onLoadMore: value.nextOffset == null
                    ? null
                    : () => ref
                          .read(editorialDestinationsProvider.notifier)
                          .loadMore(_key),
                onFollow: widget.kind == EditorialKind.curator
                    ? _toggleFollow
                    : null,
              ),
        error: (error, stackTrace) => LooktaPage(
          maxWidth: 820,
          child: LooktaInlineError(
            message: context.l10n.catalogLoadFailed,
            onRetry: () =>
                ref.read(editorialDestinationsProvider.notifier).refresh(_key),
          ),
        ),
        loading: () => const _EditorialLoading(),
      ),
    );
  }

  Future<void> _toggleFollow() async {
    try {
      await ref.read(editorialDestinationsProvider.notifier).toggleFollow(_key);
    } on AppFailure catch (failure) {
      if (!mounted) {
        return;
      }
      if (failure.code == AppFailureCode.unauthorized) {
        final returnTo = Uri.encodeQueryComponent(
          '/creator/${widget.identifier}',
        );
        context.push('/login?returnTo=$returnTo');
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.followSyncFailed)));
    }
  }
}

class _EditorialContent extends StatelessWidget {
  const _EditorialContent({
    required this.destination,
    required this.onRefresh,
    this.onLoadMore,
    this.onFollow,
  });

  final EditorialDestination destination;
  final Future<void> Function() onRefresh;
  final Future<void> Function()? onLoadMore;
  final Future<void> Function()? onFollow;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: SingleChildScrollView(
        key: PageStorageKey<String>(
          '${destination.key.kind.name}-${destination.key.identifier}',
        ),
        physics: const AlwaysScrollableScrollPhysics(),
        child: LooktaPage(
          maxWidth: 1120,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (destination.key.kind == EditorialKind.curator)
                _CuratorHeader(destination: destination, onFollow: onFollow)
              else
                _EditorialHeader(destination: destination),
              const SizedBox(height: 30),
              _DestinationControls(destination: destination),
              const SizedBox(height: 22),
              if (destination.products.isEmpty)
                _DestinationEmpty(kind: destination.key.kind)
              else ...[
                ProductGrid(
                  products: destination.products,
                  placement: destination.key.kind.name,
                  // The outbound action attributes a click to the campaign
                  // identifier, not the public slug, so a campaign without one
                  // carries placement alone.
                  campaignId: destination.key.kind == EditorialKind.campaign
                      ? destination.id
                      : null,
                ),
                if (onLoadMore case final loadMore?) ...[
                  const SizedBox(height: 24),
                  Center(
                    child: OutlinedButton.icon(
                      onPressed: destination.isLoadingMore ? null : loadMore,
                      icon: destination.isLoadingMore
                          ? const SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.expand_more_rounded),
                      label: Text(context.l10n.loadMore),
                    ),
                  ),
                ],
                if (destination.paginationFailed) ...[
                  const SizedBox(height: 18),
                  LooktaInlineError(
                    message: context.l10n.moreResultsFailed,
                    contentRemainsAvailable: true,
                    onRetry: onLoadMore,
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _EditorialHeader extends StatelessWidget {
  const _EditorialHeader({required this.destination});

  final EditorialDestination destination;

  @override
  Widget build(BuildContext context) {
    final wide =
        MediaQuery.sizeOf(context).width >= LooktaBreakpoints.expanded &&
        MediaQuery.textScalerOf(context).scale(1) < 1.6;
    final copy = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          _kindLabel(context, destination.key.kind),
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: Theme.of(context).colorScheme.primary,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 12),
        Semantics(
          header: true,
          child: Text(
            destination.title,
            style: Theme.of(context).textTheme.headlineLarge,
          ),
        ),
        if (destination.description.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text(
            destination.description,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
    final art = AspectRatio(
      aspectRatio: wide ? 1.35 : 1.7,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(32),
          boxShadow: context.elevation.level1,
        ),
        child: LooktaImage.asset(
          'assets/images/lookta_folio_hero.png',
          semanticLabel: destination.title,
          fit: BoxFit.cover,
          borderRadius: BorderRadius.circular(32),
        ),
      ),
    );
    if (!wide) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [copy, const SizedBox(height: 24), art],
      );
    }
    return Row(
      children: [
        Expanded(child: copy),
        const SizedBox(width: 36),
        Expanded(child: art),
      ],
    );
  }
}

class _CuratorHeader extends StatelessWidget {
  const _CuratorHeader({required this.destination, required this.onFollow});

  final EditorialDestination destination;
  final Future<void> Function()? onFollow;

  @override
  Widget build(BuildContext context) {
    final initial = destination.title.trim().isEmpty
        ? 'L'
        : destination.title.characters.first.toUpperCase();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(26),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
        boxShadow: context.elevation.level1,
      ),
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 22,
        runSpacing: 18,
        children: [
          CircleAvatar(
            radius: 42,
            backgroundColor: Theme.of(context).colorScheme.tertiary,
            backgroundImage: destination.avatarUrl == null
                ? null
                : NetworkImage(destination.avatarUrl!),
            child: destination.avatarUrl == null
                ? Text(
                    initial,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: const Color(0xFF1D2410),
                    ),
                  )
                : null,
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.publicCurator,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  destination.title,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                if (destination.description.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(destination.description),
                ],
                const SizedBox(height: 12),
                Text(context.l10n.productCount(destination.totalCount)),
              ],
            ),
          ),
          FilledButton.tonalIcon(
            onPressed: onFollow,
            icon: Icon(
              destination.isFollowing
                  ? Icons.person_remove_outlined
                  : Icons.person_add_outlined,
            ),
            label: Text(
              destination.isFollowing
                  ? context.l10n.following
                  : context.l10n.follow,
            ),
          ),
        ],
      ),
    );
  }
}

class _DestinationControls extends StatelessWidget {
  const _DestinationControls({required this.destination});

  final EditorialDestination destination;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 12,
      runSpacing: 10,
      children: [
        Text(
          context.l10n.productCount(destination.totalCount),
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        if (destination.key.kind == EditorialKind.category)
          OutlinedButton.icon(
            onPressed: () => context.push(
              Uri(
                path: '/search',
                queryParameters: <String, String>{
                  'category': destination.key.identifier,
                  'filters': 'open',
                },
              ).toString(),
            ),
            icon: const Icon(Icons.tune_rounded),
            label: Text(context.l10n.categoryFilters),
          ),
      ],
    );
  }
}

class _DestinationEmpty extends StatelessWidget {
  const _DestinationEmpty({required this.kind});

  final EditorialKind kind;

  @override
  Widget build(BuildContext context) {
    return LooktaEmptyState(
      icon: switch (kind) {
        EditorialKind.category => Icons.category_outlined,
        EditorialKind.collection => Icons.collections_bookmark_outlined,
        EditorialKind.campaign => Icons.campaign_outlined,
        EditorialKind.curator => Icons.person_search_outlined,
      },
      title: context.l10n.editorialEmptyTitle,
      body: switch (kind) {
        EditorialKind.category => context.l10n.categoryEmptyBody,
        EditorialKind.collection => context.l10n.collectionEmptyBody,
        EditorialKind.campaign => context.l10n.campaignEmptyBody,
        EditorialKind.curator => context.l10n.curatorEmptyBody,
      },
      actionLabel: context.l10n.explore,
      onAction: () => context.go('/browse'),
    );
  }
}

class _EditorialUnavailable extends StatelessWidget {
  const _EditorialUnavailable({required this.kind});

  final EditorialKind kind;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: LooktaPage(
        maxWidth: 680,
        child: LooktaEmptyState(
          icon: Icons.explore_off_outlined,
          title: context.l10n.unavailableTitle,
          body: kind == EditorialKind.campaign
              ? context.l10n.campaignUnavailableBody
              : context.l10n.unavailableBody,
          actionLabel: context.l10n.backHome,
          onAction: () => context.go('/'),
        ),
      ),
    );
  }
}

class _EditorialLoading extends StatelessWidget {
  const _EditorialLoading();

  @override
  Widget build(BuildContext context) {
    return const SingleChildScrollView(
      child: LooktaPage(
        maxWidth: 1120,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LooktaSkeleton(width: 120, height: 22),
            SizedBox(height: 14),
            LooktaSkeleton(width: 360, height: 52),
            SizedBox(height: 24),
            LooktaSkeleton(expand: true, height: 300),
            SizedBox(height: 30),
            ProductGridSkeleton(),
          ],
        ),
      ),
    );
  }
}

String _kindLabel(BuildContext context, EditorialKind kind) => switch (kind) {
  EditorialKind.category => context.l10n.category,
  EditorialKind.collection => context.l10n.collection,
  EditorialKind.campaign => context.l10n.campaign,
  EditorialKind.curator => context.l10n.publicCurator,
};
