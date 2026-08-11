/// Catalogue governance models.
///
/// These are the shared editorial entities a curator may use but not author:
/// categories, templates and their fields, tags, collections, homepage
/// composition, and the AliExpress source-taxonomy mapping.
library;

/// Arabic letters mapped to the Latin sequence a slug can carry.
///
/// The catalogue is written in Arabic, and `private.slug_is_valid` accepts
/// `[a-z0-9-]` only. Without this every Arabic name reduced to the same empty
/// string: the first category saved as `item`, and the second collided with it
/// on the unique index and came back as "the backend rejected these values" —
/// a refusal about the slug, reported against a name the administrator could
/// see nothing wrong with.
///
/// This is a legibility aid, not a transliteration standard. A slug only has
/// to be unique, stable and typable; it is never read back as Arabic.
const _arabicRomanization = <String, String>{
  'ا': 'a',
  'أ': 'a',
  'إ': 'i',
  'آ': 'a',
  'ب': 'b',
  'ت': 't',
  'ث': 'th',
  'ج': 'j',
  'ح': 'h',
  'خ': 'kh',
  'د': 'd',
  'ذ': 'dh',
  'ر': 'r',
  'ز': 'z',
  'س': 's',
  'ش': 'sh',
  'ص': 's',
  'ض': 'd',
  'ط': 't',
  'ظ': 'z',
  'ع': 'a',
  'غ': 'gh',
  'ف': 'f',
  'ق': 'q',
  'ك': 'k',
  'ل': 'l',
  'م': 'm',
  'ن': 'n',
  'ه': 'h',
  'و': 'w',
  'ي': 'y',
  'ى': 'a',
  'ة': 'h',
  'ء': 'a',
  'ؤ': 'w',
  'ئ': 'y',
  'پ': 'p',
  'چ': 'ch',
  'ژ': 'zh',
  'گ': 'g',
  '٠': '0',
  '١': '1',
  '٢': '2',
  '٣': '3',
  '٤': '4',
  '٥': '5',
  '٦': '6',
  '٧': '7',
  '٨': '8',
  '٩': '9',
};

/// Turns a display name into a stable slug.
///
/// Slugs are generated from the first name entered and stay editable, so this
/// is a starting point rather than the authority. `private.slug_is_valid`
/// remains the authority, and refuses anything this cannot produce.
///
/// Arabic is romanized rather than stripped, so a name written in the
/// catalogue's own language produces a slug of its own instead of the shared
/// fallback every other Arabic name would also land on.
String slugify(String value) {
  final buffer = StringBuffer();
  for (final rune in value.trim().toLowerCase().runes) {
    final character = String.fromCharCode(rune);
    buffer.write(_arabicRomanization[character] ?? character);
  }
  final ascii = buffer.toString().replaceAll(RegExp('[^a-z0-9]+'), '-');
  final trimmed = ascii.replaceAll(RegExp('^-+|-+\$'), '');
  return trimmed.isEmpty ? 'item' : trimmed;
}

/// Makes [slug] unique against [taken], appending `-2`, `-3` and so on.
///
/// The database's unique index is still the authority. This exists so the
/// common collision — two names that romanize the same way, or two names with
/// no Latin characters at all — is resolved before the write rather than
/// reported afterwards as a refusal about values that look correct.
String uniqueSlug(String slug, Iterable<String> taken) {
  final used = taken.toSet();
  if (!used.contains(slug)) return slug;
  for (var suffix = 2; ; suffix++) {
    final candidate = '$slug-$suffix';
    if (!used.contains(candidate)) return candidate;
  }
}

/// What still references a category, and therefore blocks deleting it.
///
/// Every count here comes from a `on delete restrict` foreign key. The server
/// refuses the delete while any of them is above zero, so naming them is the
/// difference between "this cannot be done" and a list of what to clear.
class CategoryDependents {
  /// Creates a dependency summary.
  const CategoryDependents({
    required this.products,
    required this.templates,
    required this.subcategories,
    required this.homepageSections,
  });

  /// Products filed under the category.
  final int products;

  /// Specification templates bound to it.
  final int templates;

  /// Categories naming it as their parent.
  final int subcategories;

  /// Homepage sections composing from it.
  final int homepageSections;

  /// Whether anything at all still depends on the category.
  bool get isBlocking => total > 0;

  /// Every dependent row, across all four kinds.
  int get total => products + templates + subcategories + homepageSections;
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
    this.translations = const <String, String>{},
  });

  /// Reads a `categories` row, optionally joined to `category_translations`.
  factory CatalogCategory.fromRow(Map<String, Object?> row) {
    return CatalogCategory(
      id: row['id']! as String,
      slug: row['slug'] as String? ?? '',
      defaultName: row['default_name'] as String? ?? '',
      parentId: row['parent_id'] as String?,
      emoji: row['emoji'] as String?,
      sortOrder: (row['sort_order'] as num?)?.toInt() ?? 0,
      isVisible: row['is_visible'] as bool? ?? true,
      translations: _translationMap(row['category_translations'], 'name'),
    );
  }

  /// Category identifier.
  final String id;

  /// Public slug.
  final String slug;

  /// Name used when no translation exists.
  ///
  /// Written in Arabic by convention, the same way `products.title_ar` is: it
  /// is the catalogue's primary language, and `translations['en']` is the
  /// only other one this build authors.
  final String defaultName;

  /// Parent category, or null for a top-level mood.
  final String? parentId;

  /// Decorative emoji shown beside the name.
  final String? emoji;

  /// Position within its level.
  final int sortOrder;

  /// Whether the public catalogue lists it.
  final bool isVisible;

  /// Names from `category_translations`, keyed by language code.
  final Map<String, String> translations;
}

/// Categories grouped by parent, each group sorted by its own sort order.
///
/// This is the grouping the reorderable category tree drags within: a group
/// is exactly one set of siblings, so a drag inside it can only ever change
/// positions the same `sort_order` batch already governs.
Map<String?, List<CatalogCategory>> categoryGroups(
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
  return byParent;
}

/// Categories arranged as top-level entries followed by their children.
///
/// The schema allows arbitrary depth but the product only presents two levels,
/// so anything deeper is listed under its nearest presented ancestor rather
/// than hidden.
List<({CatalogCategory category, int depth})> categoryOutline(
  List<CatalogCategory> categories,
) {
  final byParent = categoryGroups(categories);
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

/// The sort order a newly created sibling should take: after every existing
/// one.
///
/// A new row appended at the end rather than at `0` is why adding a category
/// or a field never silently reshuffles what an operator was just looking at.
int nextSortOrder(Iterable<int> existingSortOrders) {
  var next = -1;
  for (final value in existingSortOrders) {
    if (value > next) next = value;
  }
  return next + 1;
}

/// The `sort_order` patch produced by dragging one sibling within [siblings].
///
/// Takes [oldIndex] and [newIndex] exactly as
/// `ReorderableListView.onReorderItem` reports them: [newIndex] already
/// accounts for the moved item's removal, so no further adjustment is needed
/// here.
Map<String, int> reorderedSortOrders<T>(
  List<T> siblings,
  int oldIndex,
  int newIndex,
  String Function(T) idOf,
) {
  final reordered = List<T>.of(siblings);
  final moved = reordered.removeAt(oldIndex);
  reordered.insert(newIndex, moved);
  return <String, int>{
    for (var i = 0; i < reordered.length; i++) idOf(reordered[i]): i,
  };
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
    this.translations = const <String, FieldTranslation>{},
  });

  /// Reads a `template_fields` row, optionally joined to
  /// `template_field_translations`.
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
      translations: _fieldTranslationMap(row['template_field_translations']),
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

  /// Labels and placeholders from `template_field_translations`, keyed by
  /// language code.
  ///
  /// [defaultLabel] and [defaultPlaceholder] are written in Arabic by
  /// convention; `translations['en']` is the only other language this build
  /// authors.
  final Map<String, FieldTranslation> translations;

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

/// One language's label and placeholder for a template field.
class FieldTranslation {
  /// Creates a field translation.
  const FieldTranslation({required this.label, this.placeholder});

  /// Translated label.
  final String label;

  /// Translated placeholder, when one was given.
  final String? placeholder;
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

/// Reads a `*_translations` join — a list of rows keyed by `language_code` —
/// into a map from language code to the single text column [field] names.
Map<String, String> _translationMap(Object? value, String field) {
  if (value is! List<Object?>) return const <String, String>{};
  return <String, String>{
    for (final row in value)
      if (row is Map<Object?, Object?> &&
          row['language_code'] is String &&
          row[field] is String)
        row['language_code']! as String: row[field]! as String,
  };
}

/// Reads a `template_field_translations` join into a map keyed by language
/// code, the same shape [_translationMap] reads but with two text columns
/// instead of one.
Map<String, FieldTranslation> _fieldTranslationMap(Object? value) {
  if (value is! List<Object?>) return const <String, FieldTranslation>{};
  final result = <String, FieldTranslation>{};
  for (final row in value) {
    if (row is! Map<Object?, Object?>) continue;
    final language = row['language_code'];
    final label = row['label'];
    if (language is! String || label is! String) continue;
    result[language] = FieldTranslation(
      label: label,
      placeholder: row['placeholder'] as String?,
    );
  }
  return Map.unmodifiable(result);
}
