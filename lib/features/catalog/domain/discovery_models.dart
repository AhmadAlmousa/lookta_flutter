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

/// A homepage section supplied by editorial configuration or safe fallback.
class DiscoverySection {
  /// Creates a localized homepage section.
  const DiscoverySection({
    required this.id,
    required this.title,
    required this.kind,
    required this.products,
    this.description = '',
    this.destination,
  });

  /// Stable section identity.
  final String id;

  /// Localized visible title.
  final String title;

  /// Stable section type such as `new`, `curated`, or `trending`.
  final String kind;

  /// Optional localized supporting copy.
  final String description;

  /// Approved products in configured order.
  final List<CatalogItem> products;

  /// Optional canonical internal destination.
  final String? destination;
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
