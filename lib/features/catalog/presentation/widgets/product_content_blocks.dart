import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/lookta_tokens.dart';
import '../../../../core/foundation/latin_digits.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/lookta_content_widgets.dart';
import '../../../../shared/widgets/lookta_image.dart';
import '../../domain/product_detail.dart';

/// Home → Category → Product trail above the gallery.
class ProductBreadcrumb extends StatelessWidget {
  /// Creates a breadcrumb for [product].
  const ProductBreadcrumb({required this.product, super.key});

  /// Product being displayed.
  final ProductDetail product;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).textTheme.labelLarge?.copyWith(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
    return Row(
      children: [
        _Crumb(
          label: context.l10n.breadcrumbHome,
          onTap: () => context.go('/'),
          style: muted,
        ),
        _CrumbSeparator(style: muted),
        _Crumb(
          label: product.category.name,
          onTap: () => context.push('/category/${product.category.slug}'),
          style: muted,
        ),
        _CrumbSeparator(style: muted),
        // The product title truncates rather than the ancestors, so the trail
        // stays navigable while the current page stays identifiable.
        Flexible(
          child: Text(
            product.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelLarge,
          ),
        ),
      ],
    );
  }
}

class _Crumb extends StatelessWidget {
  const _Crumb({required this.label, required this.onTap, this.style});

  final String label;
  final VoidCallback onTap;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Text(label, style: style),
      ),
    );
  }
}

class _CrumbSeparator extends StatelessWidget {
  const _CrumbSeparator({this.style});

  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: Icon(
          Directionality.of(context) == TextDirection.rtl
              ? Icons.chevron_left_rounded
              : Icons.chevron_right_rounded,
          size: 16,
          color: style?.color,
        ),
      ),
    );
  }
}

/// Separate positive-feedback, order-volume, marketplace-rating, and
/// Curator-rating cards.
///
/// The values are never combined or averaged: three describe the source
/// listing and one is Lookta's own evaluation. The marketplace rating and the
/// Curator rating share a zero-to-five scale and nothing else, so they are
/// given different hues, different icons, and — because a Wrap can put them
/// side by side on a wide screen — a label each that names whose rating it is.
class ProductTrustSignals extends StatelessWidget {
  /// Creates the trust block for [product].
  const ProductTrustSignals({required this.product, super.key});

  /// Product being displayed.
  final ProductDetail product;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final marketplace = _marketplaceLabel(context);
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        if (product.positiveFeedback case final feedback?)
          LooktaTrustSignal(
            kind: LooktaTrustSignalKind.positiveFeedback,
            label: l10n.positiveFeedback(feedback.round()),
          ),
        if (product.thirtyDayOrders case final orders?)
          LooktaTrustSignal(
            kind: LooktaTrustSignalKind.orderVolume,
            label: l10n.ordersThirtyDays(orders),
          ),
        if (marketplace case final label?)
          LooktaTrustSignal(
            kind: LooktaTrustSignalKind.marketplaceRating,
            label: label,
          ),
        if (product.curatorRating case final rating?)
          LooktaTrustSignal(
            kind: LooktaTrustSignalKind.curatorRating,
            label: l10n.curatorRating(rating.value.toString()),
          ),
      ],
    );
  }

  /// The AliExpress rating and its sample size as one label, or null.
  ///
  /// One signal rather than two, because an average without the number of
  /// buyers behind it is the form of this figure that misleads: 5.0 from two
  /// buyers and 4.6 from nine thousand are not comparable, and separate chips
  /// would let a Wrap put them on different lines.
  String? _marketplaceLabel(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final rating = product.marketplaceRating;
    final count = product.marketplaceReviewCount;
    final reviews = count == null ? null : LatinDigits.decimal(locale, count);
    return switch ((rating, reviews)) {
      (final value?, final total?) => l10n.marketplaceRatingWithReviews(
        LatinDigits.decimal(locale, value),
        total,
      ),
      (final value?, null) => l10n.marketplaceRatingOnly(
        LatinDigits.decimal(locale, value),
      ),
      (null, final total?) => l10n.marketplaceReviewsOnly(total),
      (null, null) => null,
    };
  }
}

/// Editorial tag chips that open filtered discovery.
class ProductTagChips extends StatelessWidget {
  /// Creates the tag block.
  const ProductTagChips({required this.tags, super.key});

  /// Tags applied to the product.
  final List<ProductTag> tags;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: tags
          .map(
            (tag) => ActionChip(
              label: Text(tag.name),
              onPressed: () => context.go('/browse?tag=${tag.slug}'),
            ),
          )
          .toList(growable: false),
    );
  }
}

/// Up to three curator use cases, falling back to pros when absent.
class ProductHighlights extends StatelessWidget {
  /// Creates the highlights block.
  const ProductHighlights({required this.product, super.key});

  /// Product being displayed.
  final ProductDetail product;

  @override
  Widget build(BuildContext context) {
    final items = product.useCases.isNotEmpty ? product.useCases : product.pros;
    if (items.isEmpty) {
      return const SizedBox.shrink();
    }
    return _TitledBlock(
      title: context.l10n.highlights,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: items
            .take(3)
            .map((item) => _BulletRow(icon: Icons.check_rounded, label: item))
            .toList(growable: false),
      ),
    );
  }
}

/// Two clearly separated pros and cons groups.
class ProductProsAndCons extends StatelessWidget {
  /// Creates the pros and cons block.
  const ProductProsAndCons({required this.product, super.key});

  /// Product being displayed.
  final ProductDetail product;

  @override
  Widget build(BuildContext context) {
    if (product.pros.isEmpty && product.cons.isEmpty) {
      return const SizedBox.shrink();
    }
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (product.pros.isNotEmpty)
          _TitledBlock(
            title: l10n.prosTitle,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: product.pros
                  .map(
                    (item) => _BulletRow(icon: Icons.add_rounded, label: item),
                  )
                  .toList(growable: false),
            ),
          ),
        if (product.pros.isNotEmpty && product.cons.isNotEmpty)
          const SizedBox(height: 22),
        _TitledBlock(
          title: l10n.consTitle,
          // An empty list is stated plainly. Rewording it as "no downsides"
          // would turn missing curator input into a product claim.
          child: product.cons.isEmpty
              ? Text(
                  l10n.consAbsent,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: product.cons
                      .map(
                        (item) =>
                            _BulletRow(icon: Icons.remove_rounded, label: item),
                      )
                      .toList(growable: false),
                ),
        ),
      ],
    );
  }
}

/// Horizontal option cards with a destination-variance note.
class ProductVariants extends StatelessWidget {
  /// Creates the options block.
  const ProductVariants({required this.variants, super.key});

  /// Options offered by the source listing.
  final List<ProductVariant> variants;

  @override
  Widget build(BuildContext context) {
    if (variants.isEmpty) {
      return const SizedBox.shrink();
    }
    final l10n = context.l10n;
    return _TitledBlock(
      title: l10n.optionsTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 168,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: variants.length,
              separatorBuilder: (context, index) => const SizedBox(width: 12),
              itemBuilder: (context, index) =>
                  _VariantCard(variant: variants[index]),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            l10n.optionsNote,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _VariantCard extends StatelessWidget {
  const _VariantCard({required this.variant});

  final ProductVariant variant;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 138,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (variant.imageUrl case final image?)
            SizedBox(
              height: 92,
              width: 138,
              child: LooktaImage.network(
                image,
                semanticLabel: variant.label,
                fit: BoxFit.cover,
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          const SizedBox(height: 8),
          Text(
            variant.label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelLarge,
          ),
          if (variant.price case final price?)
            LooktaCurrencyText(
              money: price,
              style: Theme.of(context).textTheme.labelMedium,
            ),
          if (!variant.isAvailable)
            Text(
              context.l10n.optionUnavailable,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
        ],
      ),
    );
  }
}

/// Template-ordered specification rows with alternating surfaces.
class ProductSpecifications extends StatelessWidget {
  /// Creates the specifications block.
  const ProductSpecifications({required this.specifications, super.key});

  /// Rows in template order.
  final List<ProductSpecification> specifications;

  @override
  Widget build(BuildContext context) {
    if (specifications.isEmpty) {
      return const SizedBox.shrink();
    }
    return _TitledBlock(
      title: context.l10n.specificationsTitle,
      child: Column(
        children: [
          for (final (index, row) in specifications.indexed)
            _SpecificationRow(row: row, isAlternate: index.isOdd),
        ],
      ),
    );
  }
}

class _SpecificationRow extends StatelessWidget {
  const _SpecificationRow({required this.row, required this.isAlternate});

  final ProductSpecification row;
  final bool isAlternate;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: isAlternate
          ? Theme.of(context).colorScheme.surfaceContainer
          : null,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 4,
            child: Text(
              row.label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 5,
            child: Text(
              _format(context),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }

  /// Renders booleans as localized words and keeps units attached to numbers.
  String _format(BuildContext context) {
    final value = row.value;
    final text = switch (value) {
      final bool flag =>
        flag ? context.l10n.specificationYes : context.l10n.specificationNo,
      null => '—',
      _ => value.toString(),
    };
    if (value is bool || value == null) {
      return text;
    }
    return row.unit == null ? text : '$text ${row.unit}';
  }
}

/// Curator attribution linking to the public profile.
class ProductCuratorCard extends StatelessWidget {
  /// Creates the curator block.
  const ProductCuratorCard({required this.curator, super.key});

  /// Curator who authored the entry.
  final CuratorSummary curator;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    // A tile rather than a titled block: whose judgement this is now sits
    // directly under the product's own title, where a section heading above it
    // would read as the start of a new part of the page.
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(context.shapes.largeIncreased),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: scheme.primary,
            foregroundColor: scheme.onPrimary,
            foregroundImage: curator.avatarUrl == null
                ? null
                : NetworkImage(curator.avatarUrl!),
            child: Text(
              curator.displayName.characters.first,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(color: scheme.onPrimary),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  curator.displayName,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                Text(
                  context.l10n.curatorSectionTitle,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          OutlinedButton(
            onPressed: () => context.push('/creator/${curator.id}'),
            child: Text(context.l10n.viewCuratorProfile),
          ),
        ],
      ),
    );
  }
}

class _TitledBlock extends StatelessWidget {
  const _TitledBlock({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(title, style: Theme.of(context).textTheme.titleLarge),
        ),
        const SizedBox(height: 10),
        child,
      ],
    );
  }
}

class _BulletRow extends StatelessWidget {
  const _BulletRow({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(label, style: Theme.of(context).textTheme.bodyLarge),
          ),
        ],
      ),
    );
  }
}
