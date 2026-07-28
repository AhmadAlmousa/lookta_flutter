import '../domain/catalog_item.dart';
import '../domain/discovery_models.dart';
import 'demo_catalog_repository.dart';
import 'discovery_repository.dart';

/// Complete deterministic discovery experience used without credentials.
class DemoDiscoveryRepository implements DiscoveryRepository {
  /// Creates demo discovery from the shared fixture catalog.
  DemoDiscoveryRepository({
    this.languageCode = 'en',
    DemoCatalogRepository? catalog,
  }) : _catalog = catalog ?? DemoCatalogRepository();

  final DemoCatalogRepository _catalog;

  /// Active demo interface language.
  final String languageCode;

  @override
  Future<HomeDiscovery> fetchHome() async {
    final products = await _catalog.fetchApprovedProducts();
    final arabic = languageCode == 'ar';
    return HomeDiscovery(
      categories: _categories,
      sections: <DiscoverySection>[
        DiscoverySection(
          id: 'new-in',
          title: arabic ? 'الجديد في المختارات' : 'New in the edit',
          kind: 'new',
          description: arabic
              ? 'اختيارات معتمدة حديثاً ولوجودها سبب واضح.'
              : 'Recently approved finds with a clear reason to exist.',
          products: products,
          destination: '/browse?sort=newest',
        ),
        DiscoverySection(
          id: 'curated',
          title: arabic ? 'نسّقناها لك' : 'Curated for you',
          kind: 'curated',
          description: arabic
              ? 'قطعتان تستحقان نظرة أقرب.'
              : 'A small pair worth a closer look.',
          products: products.take(2).toList(growable: false),
        ),
        DiscoverySection(
          id: 'creator-story',
          title: arabic ? 'حكاية زاوية هادئة' : 'A quiet-corner story',
          kind: 'curator',
          description: arabic
              ? 'أربع قطع ملموسة اختارها استوديو لُقطة.'
              : 'Four tactile pieces selected by the Lookta studio.',
          products: products.reversed.take(3).toList(growable: false),
          destination: '/creator/demo-curator',
        ),
      ],
      trending: products.reversed.toList(growable: false),
    );
  }

  @override
  Future<CatalogPage> search(CatalogSearchRequest request) async {
    final products = await _catalog.fetchApprovedProducts();
    final query = request.query.trim().toLowerCase();
    final categorySlug = request.filters.categorySlug;
    var matches = products
        .where((product) {
          final categoryMatches =
              categorySlug == null ||
              _categorySlug(product.categoryEn) == categorySlug;
          final tagMatches =
              request.filters.tagSlug == null ||
              product.tags.contains(request.filters.tagSlug);
          final amount = product.priceMinorUnits == null
              ? null
              : product.priceMinorUnits! / 100;
          final priceMatches =
              (request.filters.minimumPrice == null ||
                  (amount != null &&
                      amount >= request.filters.minimumPrice!)) &&
              (request.filters.maximumPrice == null ||
                  (amount != null && amount <= request.filters.maximumPrice!));
          final ratingMatches =
              request.filters.minimumCuratorRating == null ||
              (product.curatorRating != null &&
                  product.curatorRating!.value >=
                      request.filters.minimumCuratorRating!);
          final text = <String>[
            product.titleAr,
            product.titleEn,
            product.noteAr,
            product.noteEn,
            product.categoryAr,
            product.categoryEn,
          ].join(' ').toLowerCase();
          return categoryMatches &&
              tagMatches &&
              priceMatches &&
              ratingMatches &&
              (query.isEmpty || text.contains(query));
        })
        .toList(growable: false);
    matches = _sort(matches, request.filters.sort);
    final start = request.offset.clamp(0, matches.length);
    final end = (start + request.limit).clamp(start, matches.length);
    return CatalogPage(
      items: matches.sublist(start, end),
      totalCount: matches.length,
      nextOffset: end < matches.length ? end : null,
    );
  }

  @override
  Future<EditorialDestination?> fetchEditorial(
    EditorialKey key, {
    int offset = 0,
    int limit = 12,
  }) async {
    final all = await _catalog.fetchApprovedProducts();
    final metadata = switch (key.kind) {
      EditorialKind.category => _categoryMetadata(key.identifier),
      EditorialKind.collection when key.identifier == 'quiet-corners' => (
        title: 'Quiet corners',
        description:
            'Warm light, gentle scent, and useful objects for a pause.',
        products: all,
      ),
      EditorialKind.campaign when key.identifier == 'summer-calm' => (
        title: 'A calmer summer',
        description: 'An active editorial campaign with breathable color.',
        products: all.reversed.toList(growable: false),
      ),
      EditorialKind.curator when key.identifier == 'demo-curator' => (
        title: 'Lookta Studio',
        description: 'Useful objects chosen for context, restraint, and form.',
        products: all,
      ),
      _ => null,
    };
    if (metadata == null) {
      return null;
    }
    final products = metadata.products;
    final start = offset.clamp(0, products.length);
    final end = (start + limit).clamp(start, products.length);
    return EditorialDestination(
      key: key,
      title: metadata.title,
      description: metadata.description,
      products: products.sublist(start, end),
      totalCount: products.length,
      nextOffset: end < products.length ? end : null,
    );
  }

  /// Always empty: fixtures have no follow graph to draw a feed from.
  @override
  Future<List<CatalogItem>> fetchFollowingFeed({int limit = 12}) async {
    return const <CatalogItem>[];
  }

  @override
  Future<void> setCuratorFollowed(
    String curatorId, {
    required bool followed,
  }) async {}

  ({String title, String description, List<CatalogItem> products})?
  _categoryMetadata(String slug) {
    final product = switch (slug) {
      'lighting' => _catalogProducts[0],
      'audio' => _catalogProducts[1],
      'home-ritual' => _catalogProducts[2],
      'accessories' => _catalogProducts[3],
      _ => null,
    };
    final category = _categories.where((item) => item.slug == slug).firstOrNull;
    if (product == null || category == null) {
      return null;
    }
    return (
      title: category.name,
      description: category.description,
      products: <CatalogItem>[product],
    );
  }

  List<CatalogItem> get _catalogProducts =>
      DemoCatalogRepository.fixtureProducts;

  List<DiscoveryCategory> get _categories {
    final arabic = languageCode == 'ar';
    return <DiscoveryCategory>[
      DiscoveryCategory(
        id: 'demo-lighting',
        slug: 'lighting',
        name: arabic ? 'إضاءة' : 'Lighting',
        description: arabic
            ? 'ضوء دافئ ونافع بلا ازدحام بصري.'
            : 'Warm, useful light without visual noise.',
        emoji: '◌',
        productCount: 1,
      ),
      DiscoveryCategory(
        id: 'demo-audio',
        slug: 'audio',
        name: arabic ? 'صوت' : 'Audio',
        description: arabic
            ? 'أدوات هادئة للاستماع.'
            : 'Calm tools for listening.',
        emoji: '♫',
        productCount: 1,
      ),
      DiscoveryCategory(
        id: 'demo-home-ritual',
        slug: 'home-ritual',
        name: arabic ? 'عناية منزلية' : 'Home ritual',
        description: arabic
            ? 'طقوس صغيرة تجعل الغرفة أكثر عناية.'
            : 'Small rituals that make a room feel considered.',
        emoji: '✦',
        productCount: 1,
      ),
      DiscoveryCategory(
        id: 'demo-accessories',
        slug: 'accessories',
        name: arabic ? 'إكسسوارات' : 'Accessories',
        description: arabic
            ? 'تفاصيل نافعة بقليل من اللون.'
            : 'Useful details with a little color.',
        emoji: '◇',
        productCount: 1,
      ),
    ];
  }

  List<CatalogItem> _sort(List<CatalogItem> products, CatalogSort sort) {
    final result = List<CatalogItem>.of(products);
    int compareNullable(num? left, num? right) =>
        (left ?? -1).compareTo(right ?? -1);
    result.sort(
      (left, right) => switch (sort) {
        CatalogSort.trending =>
          right.thirtyDayOrders?.compareTo(left.thirtyDayOrders ?? -1) ?? -1,
        CatalogSort.newest => right.discoveryScore.compareTo(
          left.discoveryScore,
        ),
        CatalogSort.priceLowToHigh => compareNullable(
          left.priceMinorUnits,
          right.priceMinorUnits,
        ),
        CatalogSort.priceHighToLow => compareNullable(
          right.priceMinorUnits,
          left.priceMinorUnits,
        ),
        CatalogSort.curatorRating => compareNullable(
          right.curatorRating?.value,
          left.curatorRating?.value,
        ),
      },
    );
    return result;
  }

  String _categorySlug(String value) => value
      .trim()
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
      .replaceAll(RegExp(r'^-|-$'), '');
}
