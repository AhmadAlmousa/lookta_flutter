/// Catalogue governance models.
///
/// These are the shared editorial entities a curator may use but not author:
/// categories, templates and their fields, tags, collections, homepage
/// composition, and the AliExpress source-taxonomy mapping.
library;

/// Turns a display name into a stable slug.
///
/// Slugs are generated from the first name entered and stay editable, so this
/// is a starting point rather than the authority. `private.slug_is_valid`
/// remains the authority, and refuses anything this cannot produce.
String slugify(String value) {
  final lowered = value.toLowerCase().trim();
  final ascii = lowered.replaceAll(RegExp('[^a-z0-9]+'), '-');
  final trimmed = ascii.replaceAll(RegExp('^-+|-+\$'), '');
  return trimmed.isEmpty ? 'item' : trimmed;
}

/// One editorial category.
class CatalogCategory {
  /// Creates a category.
  const CatalogCategory({
    required this.id,
    required this.slug,
    required this.defaultName,
    required this.sortOrder,
    required this.isVisible,
    this.parentId,
    this.emoji,
  });

  /// Reads a `categories` row.
  factory CatalogCategory.fromRow(Map<String, Object?> row) {
    return CatalogCategory(
      id: row['id']! as String,
      slug: row['slug'] as String? ?? '',
      defaultName: row['default_name'] as String? ?? '',
      parentId: row['parent_id'] as String?,
      emoji: row['emoji'] as String?,
      sortOrder: (row['sort_order'] as num?)?.toInt() ?? 0,
      isVisible: row['is_visible'] as bool? ?? true,
    );
  }

  /// Category identifier.
  final String id;

  /// Public slug.
  final String slug;

  /// Name used when no translation exists.
  final String defaultName;

  /// Parent category, or null for a top-level mood.
  final String? parentId;

  /// Decorative emoji shown beside the name.
  final String? emoji;

  /// Position within its level.
  final int sortOrder;

  /// Whether the public catalogue lists it.
  final bool isVisible;
}

/// Categories arranged as top-level entries followed by their children.
///
/// The schema allows arbitrary depth but the product only presents two levels,
/// so anything deeper is listed under its nearest presented ancestor rather
/// than hidden.
List<({CatalogCategory category, int depth})> categoryOutline(
  List<CatalogCategory> categories,
) {
  final byParent = <String?, List<CatalogCategory>>{};
  for (final category in categories) {
    byParent.putIfAbsent(category.parentId, () => []).add(category);
  }
  for (final children in byParent.values) {
    children.sort((a, b) {
      final order = a.sortOrder.compareTo(b.sortOrder);
      return order != 0 ? order : a.defaultName.compareTo(b.defaultName);
    });
  }
  final known = {for (final category in categories) category.id};
  final outline = <({CatalogCategory category, int depth})>[];
  void walk(String? parentId, int depth) {
    for (final child in byParent[parentId] ?? const <CatalogCategory>[]) {
      outline.add((category: child, depth: depth));
      walk(child.id, depth + 1);
    }
  }

  walk(null, 0);
  // A category whose parent is missing from this read would otherwise vanish.
  for (final category in categories) {
    if (category.parentId != null &&
        !known.contains(category.parentId) &&
        !outline.any((entry) => entry.category.id == category.id)) {
      outline.add((category: category, depth: 0));
    }
  }
  return List.unmodifiable(outline);
}

/// Whether reparenting [categoryId] under [parentId] would create a cycle.
bool wouldCycle(
  List<CatalogCategory> categories,
  String categoryId,
  String? parentId,
) {
  if (parentId == null) return false;
  if (parentId == categoryId) return true;
  final parents = {for (final c in categories) c.id: c.parentId};
  var cursor = parentId;
  final seen = <String>{};
  while (seen.add(cursor)) {
    final next = parents[cursor];
    if (next == null) return false;
    if (next == categoryId) return true;
    cursor = next;
  }
  return true;
}

/// One reusable catalogue tag.
class CatalogTag {
  /// Creates a tag.
  const CatalogTag({
    required this.id,
    required this.slug,
    required this.defaultName,
    required this.translations,
    required this.productCount,
  });

  /// Reads a `tags` row with its assignment count.
  factory CatalogTag.fromRow(Map<String, Object?> row) {
    final counted = row['product_tags'];
    return CatalogTag(
      id: row['id']! as String,
      slug: row['slug'] as String? ?? '',
      defaultName: row['default_name'] as String? ?? '',
      translations: _stringMap(row['translations']),
      productCount: counted is List<Object?> && counted.isNotEmpty
          ? ((counted.first as Map<Object?, Object?>?)?['count'] as num?)
                    ?.toInt() ??
                0
          : 0,
    );
  }

  /// Tag identifier.
  final String id;

  /// Public slug used as a filter value.
  final String slug;

  /// Name used when no translation exists.
  final String defaultName;

  /// Localized names keyed by language code.
  final Map<String, String> translations;

  /// Products currently carrying the tag.
  final int productCount;
}

/// One category specification template.
class CatalogTemplate {
  /// Creates a template.
  const CatalogTemplate({
    required this.id,
    required this.categoryId,
    required this.categoryName,
    required this.defaultName,
    required this.version,
    required this.isActive,
    required this.fieldCount,
    this.archivedAt,
  });

  /// Reads a `templates` row joined to its category and field count.
  factory CatalogTemplate.fromRow(Map<String, Object?> row) {
    final category = row['categories'];
    final counted = row['template_fields'];
    return CatalogTemplate(
      id: row['id']! as String,
      categoryId: row['category_id'] as String? ?? '',
      categoryName: category is Map<Object?, Object?>
          ? category['default_name'] as String? ?? ''
          : '',
      defaultName: row['default_name'] as String? ?? '',
      version: (row['version'] as num?)?.toInt() ?? 1,
      isActive: row['is_active'] as bool? ?? false,
      archivedAt: DateTime.tryParse(
        row['archived_at'] as String? ?? '',
      )?.toLocal(),
      fieldCount: counted is List<Object?> && counted.isNotEmpty
          ? ((counted.first as Map<Object?, Object?>?)?['count'] as num?)
                    ?.toInt() ??
                0
          : 0,
    );
  }

  /// Template identifier.
  final String id;

  /// Category this template describes.
  final String categoryId;

  /// That category's name.
  final String categoryName;

  /// Template name.
  final String defaultName;

  /// Version within its category.
  final int version;

  /// Whether it drives editor fields and public facets.
  final bool isActive;

  /// When it was archived, if it was.
  final DateTime? archivedAt;

  /// Fields it defines.
  final int fieldCount;

  /// Whether this template is the one a new draft will adopt.
  bool get isLive => isActive && archivedAt == null;
}

/// One field of a specification template.
class CatalogTemplateField {
  /// Creates a template field.
  const CatalogTemplateField({
    required this.id,
    required this.templateId,
    required this.fieldKey,
    required this.defaultLabel,
    required this.fieldType,
    required this.canonicalOptions,
    required this.isRequired,
    required this.isFilterable,
    required this.isCritical,
    required this.sortOrder,
    this.defaultPlaceholder,
    this.unit,
  });

  /// Reads a `template_fields` row.
  factory CatalogTemplateField.fromRow(Map<String, Object?> row) {
    final options = row['canonical_options'];
    return CatalogTemplateField(
      id: row['id']! as String,
      templateId: row['template_id'] as String? ?? '',
      fieldKey: row['field_key'] as String? ?? '',
      defaultLabel: row['default_label'] as String? ?? '',
      defaultPlaceholder: row['default_placeholder'] as String?,
      fieldType: row['field_type'] as String? ?? 'text',
      canonicalOptions: options is List<Object?>
          ? List.unmodifiable(options.whereType<String>())
          : const <String>[],
      unit: row['unit'] as String?,
      isRequired: row['is_required'] as bool? ?? false,
      isFilterable: row['is_filterable'] as bool? ?? false,
      isCritical: row['is_critical'] as bool? ?? false,
      sortOrder: (row['sort_order'] as num?)?.toInt() ?? 0,
    );
  }

  /// Field identifier.
  final String id;

  /// Template it belongs to.
  final String templateId;

  /// Stable machine key.
  final String fieldKey;

  /// Label used when no translation exists.
  final String defaultLabel;

  /// Placeholder used when no translation exists.
  final String? defaultPlaceholder;

  /// Server value of `public.template_field_type`.
  ///
  /// Held as text rather than an enum so an unrecognized server type is listed
  /// instead of crashing the governance screen.
  final String fieldType;

  /// Permitted values for a select field.
  final List<String> canonicalOptions;

  /// Unit shown beside a number.
  final String? unit;

  /// Whether submission is blocked without an answer.
  final bool isRequired;

  /// Whether the value becomes a public facet.
  final bool isFilterable;

  /// Whether the value is critical to the product's comparability.
  final bool isCritical;

  /// Position within the template.
  final int sortOrder;

  /// Whether this type carries a list of permitted values.
  bool get isSelect => isSelectType(fieldType);

  /// Whether [type] carries a list of permitted values.
  ///
  /// Answered from a bare type so a field being authored, or one an assistant
  /// proposed, is judged by the same rule as one already stored.
  static bool isSelectType(String type) =>
      type == 'single_select' || type == 'multi_select';

  /// Field types this build can author.
  static const authorableTypes = [
    'text',
    'number',
    'boolean',
    'single_select',
    'multi_select',
  ];
}

/// One editorial collection.
class CatalogCollection {
  /// Creates a collection.
  const CatalogCollection({
    required this.id,
    required this.slug,
    required this.defaultTitle,
    required this.defaultDescription,
    required this.isActive,
    required this.memberCount,
    this.startsAt,
    this.endsAt,
  });

  /// Reads a `collections` row with its membership count.
  factory CatalogCollection.fromRow(Map<String, Object?> row) {
    final counted = row['collection_products'];
    return CatalogCollection(
      id: row['id']! as String,
      slug: row['slug'] as String? ?? '',
      defaultTitle: row['default_title'] as String? ?? '',
      defaultDescription: row['default_description'] as String? ?? '',
      isActive: row['is_active'] as bool? ?? false,
      startsAt: DateTime.tryParse(row['starts_at'] as String? ?? '')?.toLocal(),
      endsAt: DateTime.tryParse(row['ends_at'] as String? ?? '')?.toLocal(),
      memberCount: counted is List<Object?> && counted.isNotEmpty
          ? ((counted.first as Map<Object?, Object?>?)?['count'] as num?)
                    ?.toInt() ??
                0
          : 0,
    );
  }

  /// Collection identifier.
  final String id;

  /// Public slug.
  final String slug;

  /// Title used when no translation exists.
  final String defaultTitle;

  /// Description used when no translation exists.
  final String defaultDescription;

  /// Whether the public catalogue lists it.
  final bool isActive;

  /// When it starts appearing.
  final DateTime? startsAt;

  /// When it stops appearing.
  final DateTime? endsAt;

  /// Products placed in it.
  final int memberCount;
}

/// One product placed in a collection.
class CollectionMember {
  /// Creates a placed product.
  const CollectionMember({
    required this.productId,
    required this.title,
    required this.status,
    required this.sortOrder,
  });

  /// Reads a `collection_products` row joined to its product.
  factory CollectionMember.fromRow(Map<String, Object?> row) {
    final product = row['products'];
    return CollectionMember(
      productId: row['product_id']! as String,
      title: product is Map<Object?, Object?>
          ? product['title_ar'] as String? ?? ''
          : '',
      status: product is Map<Object?, Object?>
          ? product['status'] as String? ?? ''
          : '',
      sortOrder: (row['sort_order'] as num?)?.toInt() ?? 0,
    );
  }

  /// Product identifier.
  final String productId;

  /// Arabic editorial title.
  final String title;

  /// Workflow status of the product itself.
  final String status;

  /// Position within the collection.
  final int sortOrder;

  /// Whether the public collection read will actually show this member.
  ///
  /// Public reads exclude non-approved products even when membership remains,
  /// so a member that has since been withdrawn is flagged rather than removed.
  bool get isPubliclyVisible => status == 'approved';
}

/// One homepage composition section.
class HomepageSection {
  /// Creates a homepage section.
  const HomepageSection({
    required this.id,
    required this.sectionType,
    required this.defaultTitle,
    required this.productLimit,
    required this.sortOrder,
    required this.isActive,
    this.categoryId,
    this.collectionId,
  });

  /// Reads a `homepage_sections` row.
  factory HomepageSection.fromRow(Map<String, Object?> row) {
    return HomepageSection(
      id: row['id']! as String,
      sectionType: row['section_type'] as String? ?? 'product_grid',
      defaultTitle: row['default_title'] as String? ?? '',
      categoryId: row['category_id'] as String?,
      collectionId: row['collection_id'] as String?,
      productLimit: (row['product_limit'] as num?)?.toInt() ?? 8,
      sortOrder: (row['sort_order'] as num?)?.toInt() ?? 0,
      isActive: row['is_active'] as bool? ?? false,
    );
  }

  /// Section identifier.
  final String id;

  /// One of `hero`, `category`, `collection`, `product_grid`, or `curator`.
  final String sectionType;

  /// Title used when no translation exists.
  final String defaultTitle;

  /// Category the section draws from, where the type requires one.
  final String? categoryId;

  /// Collection the section draws from, where the type requires one.
  final String? collectionId;

  /// Products the section shows.
  final int productLimit;

  /// Position on the public Home.
  final int sortOrder;

  /// Whether the public Home composes it.
  final bool isActive;

  /// Section types this build can author.
  static const types = [
    'hero',
    'category',
    'collection',
    'product_grid',
    'curator',
  ];

  /// Whether [type] must name a category.
  static bool needsCategory(String type) => type == 'category';

  /// Whether [type] must name a collection.
  static bool needsCollection(String type) => type == 'collection';

  /// Whether this section can be activated as configured.
  bool get isComplete =>
      (!needsCategory(sectionType) || categoryId != null) &&
      (!needsCollection(sectionType) || collectionId != null);
}

/// One AliExpress source category and its Lookta mapping.
class SourceCategoryMapping {
  /// Creates a source-category row.
  const SourceCategoryMapping({
    required this.id,
    required this.sourceCategoryId,
    required this.sourceName,
    required this.lastSeenAt,
    this.categoryId,
  });

  /// Reads an `ali_source_categories` row.
  factory SourceCategoryMapping.fromRow(Map<String, Object?> row) {
    return SourceCategoryMapping(
      id: (row['id'] as num).toInt(),
      sourceCategoryId: row['source_category_id'] as String? ?? '',
      sourceName: row['source_name'] as String? ?? '',
      categoryId: row['category_id'] as String?,
      lastSeenAt:
          DateTime.tryParse(row['last_seen_at'] as String? ?? '')?.toLocal() ??
          DateTime.now(),
    );
  }

  /// Row identifier.
  final int id;

  /// Provider's own category identifier.
  final String sourceCategoryId;

  /// Provider's own category label.
  final String sourceName;

  /// Lookta category it maps to, or null while unmapped.
  final String? categoryId;

  /// When the importer last saw this source category.
  final DateTime lastSeenAt;

  /// Whether an import can suggest a destination for this source category.
  bool get isMapped => categoryId != null;
}

Map<String, String> _stringMap(Object? value) {
  if (value is! Map<Object?, Object?>) return const <String, String>{};
  return <String, String>{
    for (final entry in value.entries)
      if (entry.key is String && entry.value is String)
        entry.key! as String: entry.value! as String,
  };
}
