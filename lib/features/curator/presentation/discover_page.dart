import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/lookta_tokens.dart';
import '../../../core/domain/app_failure.dart';
import '../../../core/transport/ali_discover_contract.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/lookta_content_widgets.dart';
import '../../../shared/widgets/lookta_image.dart';
import '../../../shared/widgets/lookta_page.dart';
import '../../../shared/widgets/lookta_state_widgets.dart';
import '../../catalog/application/discovery_providers.dart';
import '../../catalog/domain/discovery_models.dart';
import '../../operations/application/ali_discover_provider.dart';
import '../../operations/application/ali_ingest_provider.dart';
import '../application/curator_providers.dart';
import '../data/curator_repository.dart';
import '../domain/curator_models.dart';
import '../domain/discovery_import.dart';

/// Finds AliExpress candidates and imports up to ten of them as drafts.
///
/// Only the product-query feed is built. The hot-product and promotion feeds
/// the specification also describes are refused for this application key, so
/// the page says so plainly rather than offering two empty tabs.
class DiscoverPage extends ConsumerStatefulWidget {
  /// Creates the discovery surface.
  const DiscoverPage({super.key});

  @override
  ConsumerState<DiscoverPage> createState() => _DiscoverPageState();
}

class _DiscoverPageState extends ConsumerState<DiscoverPage> {
  final _keywords = TextEditingController();
  final _selection = <String>{};
  int? _minimumOrders;
  double? _minimumCommission;
  double? _minimumDiscount;
  var _includeZeroCommission = false;
  DiscoveryQuery? _query;

  @override
  void dispose() {
    _keywords.dispose();
    super.dispose();
  }

  /// Builds the query from the current controls.
  ///
  /// Thresholds are held here rather than inside the query so that clearing
  /// one is expressible: a `copyWith` cannot tell "unchanged" from "removed".
  DiscoveryQuery _queryAt(int page) {
    final base = ref.read(defaultDiscoveryQueryProvider);
    return DiscoveryQuery(
      countryCode: base.countryCode,
      currencyCode: base.currencyCode,
      languageCode: base.languageCode,
      keywords: _keywords.text,
      page: page,
      minimumOrders: _minimumOrders,
      minimumCommissionPercent: _minimumCommission,
      minimumDiscountPercent: _minimumDiscount,
      includeZeroCommission: _includeZeroCommission,
    );
  }

  void _load(int page) {
    setState(() {
      _selection.clear();
      _query = _queryAt(page);
    });
  }

  @override
  Widget build(BuildContext context) {
    final query = _query;
    final results = query == null
        ? null
        : ref.watch(aliDiscoverProvider(query));
    return SingleChildScrollView(
      child: LooktaPage(
        maxWidth: 960,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.l10n.discoverProducts,
              style: Theme.of(context).textTheme.headlineLarge,
            ),
            const SizedBox(height: 10),
            Text(
              context.l10n.discoverBody,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 8),
            Text(
              context.l10n.discoverFeedsUnavailable,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: context.lookta.mutedInk),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _keywords,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                labelText: context.l10n.discoverKeywords,
                prefixIcon: const Icon(Icons.search),
              ),
              onSubmitted: (_) => _load(1),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _Threshold(
                  label: context.l10n.minimumOrders,
                  value: _minimumOrders?.toDouble(),
                  onChanged: (value) => _minimumOrders = value?.round(),
                ),
                _Threshold(
                  label: context.l10n.minimumCommission,
                  value: _minimumCommission,
                  onChanged: (value) => _minimumCommission = value,
                ),
                _Threshold(
                  label: context.l10n.minimumDiscount,
                  value: _minimumDiscount,
                  onChanged: (value) => _minimumDiscount = value,
                ),
              ],
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(context.l10n.includeZeroCommission),
              value: _includeZeroCommission,
              onChanged: (value) =>
                  setState(() => _includeZeroCommission = value),
            ),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: () => _load(1),
              icon: const Icon(Icons.travel_explore),
              label: Text(context.l10n.discoverSearchAction),
            ),
            const SizedBox(height: 24),
            if (results case AsyncData(:final value)) ...[
              if (value.market.isCurrencySubstituted) ...[
                LooktaOperationalText(
                  context.l10n.currencySubstituted(
                    value.market.requestedCurrencyCode,
                    value.market.currencyCode,
                  ),
                ),
                const SizedBox(height: 14),
              ],
              if (value.items.isEmpty)
                LooktaEmptyState(
                  icon: Icons.travel_explore_outlined,
                  title: context.l10n.discoverEmptyTitle,
                  body: context.l10n.discoverEmptyBody,
                )
              else
                _Results(
                  response: value,
                  selection: _selection,
                  onToggle: (productId) => setState(() {
                    final next = toggledSelection(_selection, productId);
                    _selection
                      ..clear()
                      ..addAll(next);
                  }),
                ),
              const SizedBox(height: 20),
              _Paging(page: value.page, onPage: _load),
            ] else if (results case AsyncError(:final error))
              LooktaInlineError(
                message: error is AliIngestException
                    ? error.message
                    : context.l10n.discoverFailed,
                onRetry: () => ref.invalidate(aliDiscoverProvider(query!)),
              )
            else if (results case AsyncLoading())
              const LooktaSkeleton(expand: true, height: 260),
          ],
        ),
      ),
    );
  }
}

class _Threshold extends StatelessWidget {
  const _Threshold({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final double? value;
  final ValueChanged<double?> onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 210,
      child: TextFormField(
        initialValue: value == null ? '' : '${value!.round()}',
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(labelText: label),
        onChanged: (text) => onChanged(double.tryParse(text.trim())),
      ),
    );
  }
}

/// Candidate rows with the batch selection and the import action.
class _Results extends ConsumerStatefulWidget {
  const _Results({
    required this.response,
    required this.selection,
    required this.onToggle,
  });

  final AliDiscoverResponse response;
  final Set<String> selection;
  final ValueChanged<String> onToggle;

  @override
  ConsumerState<_Results> createState() => _ResultsState();
}

class _ResultsState extends ConsumerState<_Results> {
  String? _categoryId;
  var _busy = false;
  var _completed = 0;
  List<ImportOutcome>? _outcomes;

  /// Imports each selected candidate, one at a time.
  ///
  /// Every item is re-fetched through `ali-ingest` before its draft is created,
  /// so the draft is built from server-validated source facts rather than from
  /// a discovery row that may already be stale. Sequential rather than
  /// parallel: each item is a provider call, and a partial batch has to report
  /// exactly which items landed.
  Future<void> _import() async {
    final curator = ref.read(curatorRepositoryProvider);
    final categoryId = _categoryId;
    if (curator == null || categoryId == null) {
      return;
    }
    final selected = widget.response.items
        .where((item) => widget.selection.contains(item.productId))
        .toList(growable: false);
    // Read before the first await: the title column cannot be empty, and a
    // localized stand-in is needed for a source the provider left untitled.
    final untitledFallback = context.l10n.draftSourceTitleFallback;
    setState(() {
      _busy = true;
      _completed = 0;
      _outcomes = null;
    });

    final outcomes = <ImportOutcome>[];
    try {
      // Asked once for the whole batch: a product already in the catalogue is
      // skipped before it costs a provider fetch and a refused insert.
      final known = await curator.fetchKnownSourceIds(
        selected.map((item) => item.productId),
      );
      for (final candidate in selected) {
        outcomes.add(
          known.contains(candidate.productId)
              ? ImportOutcome(
                  productId: candidate.productId,
                  status: ImportStatus.skipped,
                )
              : await _importOne(
                  candidate,
                  categoryId,
                  curator,
                  untitledFallback,
                ),
        );
        if (!mounted) {
          return;
        }
        setState(() => _completed = outcomes.length);
      }
    } finally {
      ref.invalidate(ownedProductsProvider);
      if (mounted) {
        setState(() {
          _busy = false;
          _outcomes = outcomes;
        });
      }
    }
  }

  Future<ImportOutcome> _importOne(
    AliDiscoverCandidate candidate,
    String categoryId,
    CuratorRepository curator,
    String untitledFallback,
  ) async {
    try {
      final preview = AliIngestPreview.fromResponse(
        await ref
            .read(aliIngestRepositoryProvider)
            .preview(candidate.productUrl.toString()),
      );
      final sourceTitle = preview.sourceTitle ?? candidate.title;
      await curator.createDraft(
        slug: draftSlug(
          sourceTitle: sourceTitle,
          aliProductId: preview.productId,
        ),
        // Each product goes to the category an administrator mapped its own
        // AliExpress category to; the batch choice is the fallback for a
        // source category nobody has mapped yet. Picking the category also
        // picks the specification template the draft adopts, so a mapped
        // import arrives with the right fields to fill in.
        categoryId: preview.mappedCategoryId ?? categoryId,
        titleAr: sourceTitle?.trim().isNotEmpty ?? false
            ? sourceTitle!.trim()
            : untitledFallback,
        aliProductId: preview.productId,
        sourceUrl: preview.canonicalUrl,
        media: preview.media,
        variants: preview.variants,
        sourcePayload: preview.sourcePayload,
        priceAmount: preview.priceAmount,
        priceCurrency: preview.priceCurrency,
        positiveFeedbackPercent: preview.positiveFeedbackPercent,
        orders30d: preview.orders30d,
        marketplaceRating: preview.marketplaceRating,
        marketplaceReviewCount: preview.marketplaceReviewCount,
      );
      return ImportOutcome(
        productId: candidate.productId,
        status: ImportStatus.imported,
      );
    } on AppFailure catch (failure) {
      return ImportOutcome(
        productId: candidate.productId,
        status: ImportStatus.failed,
        detail: failure.message,
      );
    } on AliIngestException catch (failure) {
      return ImportOutcome(
        productId: candidate.productId,
        status: ImportStatus.failed,
        detail: failure.message,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories =
        ref.watch(homeDiscoveryProvider).asData?.value.categories ??
        const <DiscoveryCategory>[];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final item in widget.response.items)
          _CandidateRow(
            key: ValueKey(item.productId),
            candidate: item,
            selected: widget.selection.contains(item.productId),
            enabled: !_busy,
            onToggle: () => widget.onToggle(item.productId),
          ),
        const SizedBox(height: 20),
        Text(
          context.l10n.selectedForImport(
            widget.selection.length,
            maximumBulkImport,
          ),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        // One Lookta category for the whole batch. Source-category mapping is
        // administrator governance and does not exist yet, so the curator says
        // where these belong instead of the import guessing.
        DropdownButtonFormField<String>(
          initialValue: _categoryId,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: context.l10n.draftCategoryLabel,
            helperText: context.l10n.draftCategoryRequired,
          ),
          items: [
            for (final category in categories)
              DropdownMenuItem(
                value: category.id,
                child: Text(category.name, overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: _busy
              ? null
              : (value) => setState(() => _categoryId = value),
        ),
        const SizedBox(height: 14),
        FilledButton.icon(
          onPressed: _busy || _categoryId == null || widget.selection.isEmpty
              ? null
              : _import,
          icon: const Icon(Icons.download_outlined),
          label: Text(context.l10n.importSelected),
        ),
        if (_busy) ...[
          const SizedBox(height: 12),
          LooktaOperationalText(
            context.l10n.importProgress(_completed, widget.selection.length),
          ),
        ],
        if (_outcomes case final outcomes?) ...[
          const SizedBox(height: 14),
          _ImportReport(outcomes: outcomes),
        ],
      ],
    );
  }
}

/// Imported, skipped, and failed counts, with a reason for each failure.
class _ImportReport extends StatelessWidget {
  const _ImportReport({required this.outcomes});

  final List<ImportOutcome> outcomes;

  @override
  Widget build(BuildContext context) {
    final totals = importTotals(outcomes);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.importTotals(
            totals.imported,
            totals.skipped,
            totals.failed,
          ),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        for (final outcome in outcomes)
          if (outcome.status == ImportStatus.failed)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: LooktaOperationalText(
                '${outcome.productId} · ${outcome.detail ?? ''}',
              ),
            ),
      ],
    );
  }
}

class _CandidateRow extends StatelessWidget {
  const _CandidateRow({
    required this.candidate,
    required this.selected,
    required this.enabled,
    required this.onToggle,
    super.key,
  });

  final AliDiscoverCandidate candidate;
  final bool selected;
  final bool enabled;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Checkbox(
            value: selected,
            onChanged: enabled ? (_) => onToggle() : null,
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 72,
            height: 72,
            child: candidate.imageUrl == null
                ? const LooktaSkeleton(width: 72, height: 72)
                : LooktaImage.network(
                    candidate.imageUrl!.toString(),
                    semanticLabel: candidate.title ?? candidate.productId,
                    borderRadius: BorderRadius.circular(12),
                  ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  candidate.title ?? candidate.productId,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 12,
                  children: [
                    if (candidate.commissionPercent case final commission?)
                      Text(
                        context.l10n.commissionPercent(
                          commission.toStringAsFixed(1),
                        ),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    if (candidate.hotProductCommissionPercent case final hot?)
                      Text(
                        context.l10n.hotProductCommission(
                          hot.toStringAsFixed(1),
                        ),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    if (candidate.orders30d case final orders?)
                      Text(
                        context.l10n.ordersThirtyDays(orders.round()),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    if (candidate.discountPercent case final discount?
                        when discount > 0)
                      Text(
                        context.l10n.discountPercent(
                          discount.toStringAsFixed(0),
                        ),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                  ],
                ),
                if (candidate.priceAmount case final price?) ...[
                  const SizedBox(height: 4),
                  LooktaOperationalText(
                    context.l10n.currencyPrice(
                      price.toStringAsFixed(2),
                      candidate.priceCurrency ?? '',
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Paging extends StatelessWidget {
  const _Paging({required this.page, required this.onPage});

  final AliDiscoverPage page;
  final ValueChanged<int> onPage;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        OutlinedButton.icon(
          onPressed: page.number <= 1 ? null : () => onPage(page.number - 1),
          icon: const Icon(Icons.chevron_left),
          label: Text(context.l10n.previousPage),
        ),
        const SizedBox(width: 12),
        Text(context.l10n.pageNumber(page.number)),
        const SizedBox(width: 12),
        OutlinedButton.icon(
          onPressed: page.hasMore ? () => onPage(page.number + 1) : null,
          icon: const Icon(Icons.chevron_right),
          label: Text(context.l10n.nextPage),
        ),
      ],
    );
  }
}
