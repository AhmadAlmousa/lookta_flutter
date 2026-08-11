import 'block_style.dart';
import 'catalog_item.dart';

/// Supported server-side ordering for public product discovery.
enum CatalogSort {
  /// Products receiving the most current outbound interest.
  trending,

  /// Most recently approved products first.
  newest,

  /// Lowest current editorial price first.
  priceLowToHigh,

  /// Highest current editorial price first.
  priceHighToLow,

  /// Highest Lookta Curator rating first.
  curatorRating,
}

/// Immutable filters defining one public catalog query.
class CatalogFilters {
  /// Creates a filter set.
  const CatalogFilters({
    this.categorySlug,
    this.tagSlug,
    this.sort = CatalogSort.trending,
    this.minimumPrice,
    this.maximumPrice,
    this.minimumCuratorRating,
  });

  /// Restores safe supported values from a public URL.
  factory CatalogFilters.fromQueryParameters(Map<String, String> parameters) {
    final sortName = parameters['sort'];
    return CatalogFilters(
      categorySlug: _canonicalSlug(parameters['category']),
      tagSlug: _canonicalSlug(parameters['tag']),
      sort:
          CatalogSort.values
              .where((value) => value.name == sortName)
              .firstOrNull ??
          CatalogSort.trending,
      minimumPrice: _nonNegativeDouble(parameters['minPrice']),
      maximumPrice: _nonNegativeDouble(parameters['maxPrice']),
      minimumCuratorRating: _rating(parameters['rating']),
    );
  }

  /// Canonical public category slug.
  final String? categorySlug;

  /// Canonical editorial tag slug.
  final String? tagSlug;

  /// Active result ordering.
  final CatalogSort sort;

  /// Minimum amount entered in the selected display currency.
  final double? minimumPrice;

  /// Maximum amount entered in the selected display currency.
  final double? maximumPrice;

  /// Minimum Lookta Curator rating on the zero-to-five scale.
  final double? minimumCuratorRating;

  /// Number of meaningful filters, excluding the default sort.
  int get activeCount => [
    ?categorySlug,
    ?tagSlug,
    ?minimumPrice,
    ?maximumPrice,
    ?minimumCuratorRating,
    if (sort != CatalogSort.trending) sort,
  ].length;

  /// Whether this filter set applies no constraints.
  bool get isEmpty => activeCount == 0;

  /// Produces a changed filter set.
  CatalogFilters copyWith({
    Object? categorySlug = _absent,
    Object? tagSlug = _absent,
    CatalogSort? sort,
    Object? minimumPrice = _absent,
    Object? maximumPrice = _absent,
    Object? minimumCuratorRating = _absent,
  }) {
    return CatalogFilters(
      categorySlug: categorySlug == _absent
          ? this.categorySlug
          : categorySlug as String?,
      tagSlug: tagSlug == _absent ? this.tagSlug : tagSlug as String?,
      sort: sort ?? this.sort,
      minimumPrice: minimumPrice == _absent
          ? this.minimumPrice
          : minimumPrice as double?,
      maximumPrice: maximumPrice == _absent
          ? this.maximumPrice
          : maximumPrice as double?,
      minimumCuratorRating: minimumCuratorRating == _absent
          ? this.minimumCuratorRating
          : minimumCuratorRating as double?,
    );
  }

  /// Removes every active constraint.
  CatalogFilters clear() => const CatalogFilters();

  /// Encodes filters into canonical URL query parameters.
  Map<String, String> toQueryParameters() => <String, String>{
    'category': ?categorySlug,
    'tag': ?tagSlug,
    if (sort != CatalogSort.trending) 'sort': sort.name,
    if (minimumPrice case final value?) 'minPrice': '$value',
    if (maximumPrice case final value?) 'maxPrice': '$value',
    if (minimumCuratorRating case final value?) 'rating': '$value',
  };
}

/// One bounded request for public catalog results.
class CatalogSearchRequest {
  /// Creates a catalog request.
  const CatalogSearchRequest({
    required this.languageCode,
    required this.displayCurrency,
    this.query = '',
    this.filters = const CatalogFilters(),
    this.offset = 0,
    this.limit = 12,
  });

  /// Active interface language.
  final String languageCode;

  /// ISO 4217 display currency defining entered price values.
  final String displayCurrency;

  /// Normalized free-text query.
  final String query;

  /// Active server-side filter constraints.
  final CatalogFilters filters;

  /// Zero-based bounded page offset.
  final int offset;

  /// Requested page size.
  final int limit;
}

/// A bounded public product page.
class CatalogPage {
  /// Creates a product page.
  const CatalogPage({
    required this.items,
    required this.totalCount,
    this.nextOffset,
  });

  /// Products in this page.
  final List<CatalogItem> items;

  /// Total products matching the query.
  final int totalCount;

  /// Offset for the next page, or `null` when complete.
  final int? nextOffset;

  /// Whether another bounded request is available.
  bool get hasMore => nextOffset != null;
}

/// A visible editorial category.
class DiscoveryCategory {
  /// Creates a localized category.
  const DiscoveryCategory({
    required this.id,
    required this.slug,
    required this.name,
    required this.description,
    required this.emoji,
    required this.productCount,
  });

  /// Stable category identifier.
  final String id;

  /// Canonical public slug.
  final String slug;

  /// Localized display name.
  final String name;

  /// Optional localized editorial description.
  final String description;

  /// Optional compact visual marker.
  final String? emoji;

  /// Number of approved public products.
  final int productCount;
}

/// How a composed block draws itself.
///
/// Separate from what the block points at, because the two are independent: a
/// category can be a tile, a rail, a grid or a banner, and choosing between
/// them is a layout decision rather than a data one. Anything unrecognised
/// falls back to [rail], so a presentation added server-side before a client
/// ships renders a section rather than a gap.
enum BlockPresentation {
  /// One image with its title over it, sized by its span.
  tile,

  /// A horizontally scrolling row of product cards. Always full width.
  rail,

  /// Product cards wrapped into the block's own width.
  grid,

  /// A wide image with its title and supporting copy beside or over it.
  banner,

  /// One product, large, with the editorial reason it was chosen.
  spotlight,

  /// A rail that advances itself, one full-width item at a time.
  carousel,

  /// Compact rows: artwork, title, and one line of detail.
  list,

  /// A strip of text, for an announcement rather than a product.
  marquee;

  /// Reads a server value, defaulting to [rail].
  static BlockPresentation fromName(String? value) =>
      BlockPresentation.values.firstWhere(
        (presentation) => presentation.name == value,
        // Every presentation this build has not implemented yet lands here
        // too: a section is better than a gap.
        orElse: () => rail,
      );

  /// Whether this presentation must occupy a whole row at every width.
  ///
  /// A rail and a carousel both scroll sideways, and a sideways scroller
  /// inside a half-width box costs the shopper both axes. A marquee is a strip
  /// of running text, which is not a thing that has a column count.
  bool get isFullWidth => this == rail || this == carousel || this == marquee;
}

class DiscoverySection {
  /// Creates a localized homepage section.
  const DiscoverySection({
    required this.id,
    required this.title,
    required this.kind,
    required this.products,
    this.description = '',
    this.destination,
    this.presentation = BlockPresentation.rail,
    this.columnSpan = 12,
    this.rowSpan = 1,
    this.media,
    this.style = const BlockStyle(),
  });

  /// Stable section identity.
  final String id;

  /// Localized visible title.
  final String title;

  /// What the block points at: `category`, `collection`, `product`, and so on.
  ///
  /// Still called `kind` because that is what every existing client reads, and
  /// what it meant then — the thing the section is about — is what it means
  /// now. How the block *draws* is [presentation].
  final String kind;

  /// Optional localized supporting copy.
  final String description;

  /// Approved products in configured order.
  ///
  /// One entry for a block featuring a single product, so no caller has to
  /// branch on cardinality; empty for a static block, which has no catalogue
  /// query behind it.
  final List<CatalogItem> products;

  /// Optional canonical internal destination.
  final String? destination;

  /// How the block draws itself.
  final BlockPresentation presentation;

  /// Authored width in twelve-column units, before the collapse rule.
  final int columnSpan;

  /// Authored height in row units, before the collapse rule.
  final int rowSpan;

  /// Artwork and destination for a block with no catalogue query behind it.
  final BlockMedia? media;

  /// How the block was authored to look, resolved through the theme.
  final BlockStyle style;

  /// Artwork this block can render, whatever its source.
  ///
  /// A static block carries its own; every other kind borrows the first
  /// product's photograph, which is the catalogue's own evidence rather than
  /// something an administrator had to upload.
  String? get imageUrl =>
      media?.imageUrl ?? (products.isEmpty ? null : products.first.imageUrl);
}

/// Artwork an administrator supplied for a block with no products.
class BlockMedia {
  /// Creates block artwork.
  const BlockMedia({this.imageUrl, this.destination, this.alt});

  /// Reads the `media` object the read function returns, if it carries one.
  static BlockMedia? fromJson(Object? value) {
    if (value is! Map<String, Object?>) return null;
    final image = value['image_url'];
    final destination = value['destination'];
    final alt = value['alt'];
    if (image is! String && destination is! String) return null;
    return BlockMedia(
      imageUrl: image is String && image.isNotEmpty ? image : null,
      destination: destination is String && destination.isNotEmpty
          ? destination
          : null,
      alt: alt is String && alt.isNotEmpty ? alt : null,
    );
  }

  /// Address of the supplied image.
  final String? imageUrl;

  /// Where tapping the block goes.
  final String? destination;

  /// Spoken description, since a supplied image has no product title behind it.
  final String? alt;
}

/// Complete bounded content for the public Home and Explore surfaces.
class HomeDiscovery {
  /// Creates a discovery composition.
  const HomeDiscovery({
    required this.categories,
    required this.sections,
    required this.trending,
  });

  /// Visible mood/category rail.
  final List<DiscoveryCategory> categories;

  /// Active editorial homepage sections.
  final List<DiscoverySection> sections;

  /// Products ranked by outbound interest, not quality or total sales.
  final List<CatalogItem> trending;
}

/// Supported public editorial destinations.
enum EditorialKind { category, collection, campaign, curator }

/// Stable identity for a public editorial route.
class EditorialKey {
  /// Creates a route key.
  const EditorialKey({required this.kind, required this.identifier});

  /// Destination kind.
  final EditorialKind kind;

  /// Canonical slug or identifier.
  final String identifier;

  @override
  bool operator ==(Object other) =>
      other is EditorialKey &&
      other.kind == kind &&
      other.identifier == identifier;

  @override
  int get hashCode => Object.hash(kind, identifier);
}

/// Public metadata and paged approved products for an editorial destination.
class EditorialDestination {
  /// Creates a public destination.
  const EditorialDestination({
    required this.key,
    required this.title,
    required this.description,
    required this.products,
    required this.totalCount,
    this.id,
    this.nextOffset,
    this.avatarUrl,
    this.isFollowing = false,
    this.isLoadingMore = false,
    this.paginationFailed = false,
  });

  /// Route identity.
  final EditorialKey key;

  /// Backend identifier, when the read model exposes one.
  ///
  /// A campaign publishes it so a product opened from the campaign can carry
  /// that attribution into the outbound action, which accepts the identifier
  /// rather than the public slug.
  final String? id;

  /// Localized title or curator display name.
  final String title;

  /// Optional localized explanation or biography.
  final String description;

  /// Approved products in stable order.
  final List<CatalogItem> products;

  /// Total matching public products.
  final int totalCount;

  /// Offset for the next page.
  final int? nextOffset;

  /// Optional public curator avatar.
  final String? avatarUrl;

  /// Current user's follow state, when authenticated.
  final bool isFollowing;

  /// Whether a bounded next page is currently loading.
  final bool isLoadingMore;

  /// Whether the last next-page request failed while preserving current data.
  final bool paginationFailed;

  /// Produces a changed destination.
  EditorialDestination copyWith({
    List<CatalogItem>? products,
    int? totalCount,
    Object? nextOffset = _absent,
    bool? isFollowing,
    bool? isLoadingMore,
    bool? paginationFailed,
  }) {
    return EditorialDestination(
      key: key,
      id: id,
      title: title,
      description: description,
      products: products ?? this.products,
      totalCount: totalCount ?? this.totalCount,
      nextOffset: nextOffset == _absent ? this.nextOffset : nextOffset as int?,
      avatarUrl: avatarUrl,
      isFollowing: isFollowing ?? this.isFollowing,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      paginationFailed: paginationFailed ?? this.paginationFailed,
    );
  }
}

const Object _absent = Object();

String? _canonicalSlug(String? value) {
  final normalized = value?.trim().toLowerCase();
  if (normalized == null ||
      !RegExp(r'^[a-z0-9]+(?:-[a-z0-9]+)*$').hasMatch(normalized)) {
    return null;
  }
  return normalized;
}

double? _nonNegativeDouble(String? value) {
  final parsed = double.tryParse(value ?? '');
  return parsed != null && parsed >= 0 ? parsed : null;
}

double? _rating(String? value) {
  final parsed = _nonNegativeDouble(value);
  return parsed != null && parsed <= 5 ? parsed : null;
}
