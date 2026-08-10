import '../../../core/domain/curator_rating.dart';
import '../../../core/domain/media_crop.dart';
import '../../../core/domain/money.dart';
import '../../../core/transport/contract_validation.dart';

/// Kind of gallery item a product carries.
enum ProductMediaKind {
  /// A still image that can be rendered inline.
  image,

  /// An externally hosted video, shown as an explicit link rather than a
  /// player, so the page never implies the video plays locally.
  video,

  /// A media kind this build does not know how to present.
  ///
  /// Unknown kinds are tolerated rather than rejected so a newer server can
  /// add media types without breaking existing installs.
  unknown;

  static ProductMediaKind _parse(String? value) => switch (value) {
    'image' => ProductMediaKind.image,
    'video' => ProductMediaKind.video,
    _ => ProductMediaKind.unknown,
  };
}

/// One gallery entry belonging to a product.
class ProductMedia {
  /// Creates a gallery entry.
  const ProductMedia({
    required this.id,
    required this.kind,
    required this.isHero,
    this.url,
    this.storagePath,
    this.crop,
  });

  /// Parses one `media[]` entry of `product_detail_locale`.
  factory ProductMedia.fromJson(Object? value) {
    final json = ContractValidation.object(value, 'product media');
    return ProductMedia(
      id: ContractValidation.requiredUuid(json, 'id'),
      kind: ProductMediaKind._parse(
        ContractValidation.nullableString(json, 'type'),
      ),
      isHero: json['is_hero'] == true,
      url: ContractValidation.nullableString(json, 'url'),
      storagePath: ContractValidation.nullableString(json, 'storage_path'),
      crop: MediaCrop.fromJson(json['crop']),
    );
  }

  /// Stable media identity.
  final String id;

  /// How this entry should be presented.
  final ProductMediaKind kind;

  /// Whether the curator marked this as the explicit hero image.
  final bool isHero;

  /// Externally hosted media address, when the item is not curator-uploaded.
  ///
  /// For curator uploads this is filled in by the repository with a signed
  /// URL derived from [storagePath].
  final String? url;

  /// Private-bucket object name for curator-uploaded media.
  final String? storagePath;

  /// Curator framing applied when the image is displayed.
  ///
  /// The provider image is never re-encoded, so this travels with the record
  /// and is applied on load rather than baked into a stored file.
  final MediaCrop? crop;

  /// Returns a copy carrying a resolved display [url].
  ProductMedia withUrl(String? value) => ProductMedia(
    id: id,
    kind: kind,
    isHero: isHero,
    url: value,
    storagePath: storagePath,
    crop: crop,
  );

  /// Whether this entry can be shown in the gallery.
  bool get isDisplayable => url != null && kind != ProductMediaKind.unknown;
}

/// A purchasable option of a product.
class ProductVariant {
  /// Creates a product option.
  const ProductVariant({
    required this.id,
    required this.label,
    required this.isAvailable,
    this.imageUrl,
    this.price,
  });

  /// Parses one `variants[]` entry of `product_detail_locale`.
  factory ProductVariant.fromJson(Object? value) {
    final json = ContractValidation.object(value, 'product variant');
    return ProductVariant(
      id: ContractValidation.requiredUuid(json, 'id'),
      label: ContractValidation.requiredNonEmptyString(json, 'label'),
      isAvailable: json['is_available'] != false,
      imageUrl: ContractValidation.nullableString(json, 'image_url'),
      price: _money(json, 'price_amount', 'price_currency'),
    );
  }

  /// Human-readable option label in the active language.
  final String label;

  /// Stable variant identity.
  final String id;

  /// Whether the source still lists this option.
  final bool isAvailable;

  /// Option image, when the source supplies one.
  final String? imageUrl;

  /// Option price in the shopper's display currency, when known.
  final Money? price;
}

/// One template-driven specification row.
class ProductSpecification {
  /// Creates a specification row.
  const ProductSpecification({
    required this.key,
    required this.label,
    required this.value,
    this.unit,
  });

  /// Parses one `specifications[]` entry of `product_detail_locale`.
  factory ProductSpecification.fromJson(Object? value) {
    final json = ContractValidation.object(value, 'product specification');
    return ProductSpecification(
      key: ContractValidation.requiredNonEmptyString(json, 'key'),
      label: ContractValidation.requiredNonEmptyString(json, 'label'),
      value: json['value'],
      unit: ContractValidation.nullableString(json, 'unit'),
    );
  }

  /// Template field key.
  final String key;

  /// Localized field label.
  final String label;

  /// Canonical stored value, which may be a string, number, or boolean.
  final Object? value;

  /// Unit attached to numeric values, when the template defines one.
  final String? unit;
}

/// An editorial tag applied to a product.
class ProductTag {
  /// Creates a tag reference.
  const ProductTag({required this.slug, required this.name});

  /// Parses one `tags[]` entry of `product_detail_locale`.
  factory ProductTag.fromJson(Object? value) {
    final json = ContractValidation.object(value, 'product tag');
    return ProductTag(
      slug: ContractValidation.requiredNonEmptyString(json, 'slug'),
      name: ContractValidation.requiredNonEmptyString(json, 'name'),
    );
  }

  /// Canonical tag slug used for filtered discovery.
  final String slug;

  /// Localized tag name.
  final String name;
}

/// The curator who authored a product entry.
class CuratorSummary {
  /// Creates a curator reference.
  const CuratorSummary({
    required this.id,
    required this.displayName,
    this.avatarUrl,
  });

  /// Parses the `curator` object of `product_detail_locale`.
  factory CuratorSummary.fromJson(Object? value) {
    final json = ContractValidation.object(value, 'curator');
    return CuratorSummary(
      id: ContractValidation.requiredUuid(json, 'id'),
      displayName: ContractValidation.requiredNonEmptyString(
        json,
        'display_name',
      ),
      avatarUrl: ContractValidation.nullableString(json, 'avatar_url'),
    );
  }

  /// Curator profile identity.
  final String id;

  /// Curator display name.
  final String displayName;

  /// Curator avatar, when set.
  final String? avatarUrl;
}

/// The category a product belongs to.
class ProductCategoryRef {
  /// Creates a category reference.
  const ProductCategoryRef({
    required this.id,
    required this.slug,
    required this.name,
  });

  /// Parses the `category` object of `product_detail_locale`.
  factory ProductCategoryRef.fromJson(Object? value) {
    final json = ContractValidation.object(value, 'category');
    return ProductCategoryRef(
      id: ContractValidation.requiredUuid(json, 'id'),
      slug: ContractValidation.requiredNonEmptyString(json, 'slug'),
      name: ContractValidation.requiredNonEmptyString(json, 'name'),
    );
  }

  /// Stable category identity.
  final String id;

  /// Canonical category slug for breadcrumb navigation.
  final String slug;

  /// Localized category name.
  final String name;
}

/// The complete approved product a shopper reads on the product page.
///
/// This is the parsed shape of the `product_detail_locale` RPC. Live market
/// context is deliberately not part of it: the editorial record must stay
/// useful when live services fail.
class ProductDetail {
  /// Creates a product detail record.
  const ProductDetail({
    required this.id,
    required this.slug,
    required this.title,
    required this.description,
    required this.category,
    required this.curator,
    required this.media,
    required this.variants,
    required this.specifications,
    required this.tags,
    required this.pros,
    required this.cons,
    required this.useCases,
    this.editorialReason,
    this.price,
    this.priceRange,
    this.positiveFeedback,
    this.thirtyDayOrders,
    this.marketplaceRating,
    this.marketplaceReviewCount,
    this.curatorRating,
    this.shopName,
  });

  /// Parses the `product_detail_locale` payload.
  factory ProductDetail.fromJson(Object? value) {
    const requiredFields = <String>{
      'id',
      'slug',
      'title',
      'description',
      'category',
    };
    final json = ContractValidation.object(value, 'product detail');
    ContractValidation.requireFields(json, requiredFields, 'product detail');
    final rating = ContractValidation.nullableNumber(
      json,
      'curator_rating',
      minimum: 0,
      maximum: 5,
    );
    return ProductDetail(
      id: ContractValidation.requiredUuid(json, 'id'),
      slug: ContractValidation.requiredNonEmptyString(json, 'slug'),
      title: ContractValidation.requiredNonEmptyString(json, 'title'),
      description: ContractValidation.requiredString(json, 'description'),
      editorialReason: ContractValidation.nullableString(
        json,
        'editorial_reason',
      ),
      price: _money(json, 'price_amount', 'price_currency'),
      priceRange: _range(json),
      positiveFeedback: ContractValidation.nullableNumber(
        json,
        'positive_feedback_percent',
        minimum: 0,
        maximum: 100,
      ),
      thirtyDayOrders: ContractValidation.nullableNonNegativeInteger(
        json,
        'orders_30d',
      ),
      marketplaceRating: ContractValidation.nullableNumber(
        json,
        'avg_evaluation_rating',
        minimum: 0,
        maximum: 5,
      ),
      marketplaceReviewCount: ContractValidation.nullableNonNegativeInteger(
        json,
        'evaluation_count',
      ),
      curatorRating: rating == null ? null : CuratorRating(rating),
      shopName: ContractValidation.nullableString(json, 'shop_name'),
      category: ProductCategoryRef.fromJson(json['category']),
      curator: json['curator'] == null
          ? null
          : CuratorSummary.fromJson(json['curator']),
      media: _list(json['media'], ProductMedia.fromJson),
      variants: _list(json['variants'], ProductVariant.fromJson),
      specifications: _list(
        json['specifications'],
        ProductSpecification.fromJson,
      ),
      tags: _list(json['tags'], ProductTag.fromJson),
      pros: _strings(json['pros'], 'pros'),
      cons: _strings(json['cons'], 'cons'),
      useCases: _strings(json['use_cases'], 'use_cases'),
    );
  }

  /// Stable product identity.
  final String id;

  /// Canonical product slug.
  final String slug;

  /// Localized product title.
  final String title;

  /// Curator-authored localized description.
  final String description;

  /// Why the product made the edit, when the curator wrote one.
  final String? editorialReason;

  /// Editorial price in the shopper's display currency.
  ///
  /// For a product that sells options this is one number chosen from many —
  /// the lowest by default — so [priceRange] is what says whether that number
  /// is the whole story.
  final Money? price;

  /// The spread this product's options cover, when they differ.
  ///
  /// Null both for a product without options and for one whose options all
  /// cost the same: neither has a range, and rendering equal bounds would
  /// invent a choice the shopper does not have. The server decides this, so
  /// the two clients cannot disagree about what counts as a range.
  final PriceRange? priceRange;

  /// Source positive-feedback percentage. Never rendered as stars.
  final double? positiveFeedback;

  /// Source order volume over the last thirty days. Never called reviews.
  final int? thirtyDayOrders;

  /// AliExpress shopper rating on its own zero-to-five scale.
  ///
  /// Deliberately a plain number rather than a [CuratorRating]: the two share
  /// a scale and nothing else, and a shared type is how a marketplace average
  /// would eventually be rendered as Lookta's own verdict.
  final double? marketplaceRating;

  /// How many AliExpress buyers left a rating.
  ///
  /// This is the only figure on the page that may be described as reviews.
  /// [positiveFeedback] and [thirtyDayOrders] never may.
  final int? marketplaceReviewCount;

  /// Lookta's own zero-to-five editorial evaluation.
  final CuratorRating? curatorRating;

  /// Source shop name, shown as "Sold by".
  final String? shopName;

  /// Category this product belongs to.
  final ProductCategoryRef category;

  /// Curator who authored this entry, when their profile is public.
  ///
  /// Absent when the owner's profile is not publicly readable. The product
  /// still belongs in the catalogue; only the attribution is withheld.
  final CuratorSummary? curator;

  /// Gallery entries in curator-defined order.
  final List<ProductMedia> media;

  /// Purchasable options.
  final List<ProductVariant> variants;

  /// Template-ordered specification rows.
  final List<ProductSpecification> specifications;

  /// Editorial theme tags.
  final List<ProductTag> tags;

  /// Curator-authored positives.
  final List<String> pros;

  /// Curator-authored drawbacks. An empty list is not "no downsides".
  final List<String> cons;

  /// Curator-authored use cases, preferred over pros for highlights.
  final List<String> useCases;

  /// Displayable gallery entries, hero first, then curator order.
  ///
  /// When no explicit hero is set the first active item is the fallback, as
  /// the curator media order already encodes intent.
  List<ProductMedia> get gallery {
    final displayable = media.where((item) => item.isDisplayable).toList();
    final heroIndex = displayable.indexWhere((item) => item.isHero);
    if (heroIndex <= 0) {
      return List.unmodifiable(displayable);
    }
    final hero = displayable.removeAt(heroIndex);
    return List.unmodifiable([hero, ...displayable]);
  }

  /// Returns a copy whose media entries carry resolved display URLs.
  ProductDetail withMedia(List<ProductMedia> resolved) => ProductDetail(
    id: id,
    slug: slug,
    title: title,
    description: description,
    editorialReason: editorialReason,
    price: price,
    priceRange: priceRange,
    positiveFeedback: positiveFeedback,
    thirtyDayOrders: thirtyDayOrders,
    marketplaceRating: marketplaceRating,
    marketplaceReviewCount: marketplaceReviewCount,
    curatorRating: curatorRating,
    shopName: shopName,
    category: category,
    curator: curator,
    media: resolved,
    variants: variants,
    specifications: specifications,
    tags: tags,
    pros: pros,
    cons: cons,
    useCases: useCases,
  );
}

/// The lowest and highest an option costs, when the server published both.
///
/// Both bounds share the headline's currency, so this reads it once rather
/// than carrying a currency per bound: a range whose ends were quoted in
/// different currencies would not be a range.
PriceRange? _range(Map<String, Object?> json) {
  final low = _money(json, 'price_low', 'price_currency');
  final high = _money(json, 'price_high', 'price_currency');
  if (low == null || high == null || low.minorUnits >= high.minorUnits) {
    return null;
  }
  return PriceRange(low: low, high: high);
}

Money? _money(
  Map<String, Object?> json,
  String amountField,
  String currencyField,
) {
  final amount = ContractValidation.nullableNumber(
    json,
    amountField,
    minimum: 0,
  );
  final currency = ContractValidation.nullableString(json, currencyField);
  if (amount == null || currency == null) {
    return null;
  }
  ContractValidation.currencyCode(currency, currencyField);
  return Money(minorUnits: (amount * 100).round(), currency: currency);
}

List<T> _list<T>(Object? value, T Function(Object?) parse) {
  if (value == null) {
    return const [];
  }
  if (value is! List<Object?>) {
    throw const FormatException('Expected an array.');
  }
  return List.unmodifiable(value.map(parse));
}

List<String> _strings(Object? value, String fieldName) {
  if (value == null) {
    return const [];
  }
  if (value is! List<Object?>) {
    throw FormatException('Expected "$fieldName" to be an array.');
  }
  return List.unmodifiable(
    value.map((item) {
      if (item is! String) {
        throw FormatException('Expected "$fieldName" to hold strings.');
      }
      return item;
    }),
  );
}
