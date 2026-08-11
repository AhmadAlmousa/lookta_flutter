import 'package:checks/checks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/features/admin/domain/catalog_governance_models.dart';
import 'package:lookta/features/admin/domain/operations_models.dart';

CatalogCategory _category(String id, {String? parentId, int sortOrder = 0}) =>
    CatalogCategory(
      id: id,
      slug: id,
      defaultName: id,
      parentId: parentId,
      sortOrder: sortOrder,
      isVisible: true,
    );

void main() {
  /// The pattern `private.slug_is_valid` enforces, so a generated slug can be
  /// checked against the authority rather than against an example of it.
  final slugPattern = RegExp(r'^[a-z0-9]+(?:-[a-z0-9]+)*$');

  group('slugify', () {
    test('produces a value private.slug_is_valid accepts', () {
      check(slugify('Warm Brass Desk Lamp')).equals('warm-brass-desk-lamp');
      check(slugify('  Spaces   and --- dashes ')).equals('spaces-and-dashes');
      check(slugify('Café 2026!')).equals('caf-2026');
      // Never empty, because the column refuses an empty slug.
      check(slugify('؟؟؟')).equals('item');
    });

    test('romanizes Arabic instead of reducing it to the fallback', () {
      // Every Arabic name used to produce `item`, so the first category saved
      // and the second violated the unique index — reported to the
      // administrator as "the backend rejected these values", about a name
      // with nothing wrong with it.
      final home = slugify('المنزل');
      final kitchen = slugify('المطبخ');
      check(home).not((it) => it.equals('item'));
      check(kitchen).not((it) => it.equals('item'));
      check(home).not((it) => it.equals(kitchen));
      for (final slug in [home, kitchen, slugify('عروض رمضان ٢٠٢٦')]) {
        check(slugPattern.hasMatch(slug)).isTrue();
      }
    });
  });

  group('uniqueSlug', () {
    test('leaves a free slug alone and numbers a taken one', () {
      check(uniqueSlug('lamps', const ['kitchen'])).equals('lamps');
      check(uniqueSlug('lamps', const ['lamps'])).equals('lamps-2');
      check(uniqueSlug('lamps', const ['lamps', 'lamps-2'])).equals('lamps-3');
    });

    test('still produces something the column accepts', () {
      final slug = uniqueSlug(slugify('؟؟؟'), const ['item']);
      check(slugPattern.hasMatch(slug)).isTrue();
    });
  });

  group('CategoryDependents', () {
    test('blocks only while something still points at the category', () {
      const none = CategoryDependents(
        products: 0,
        templates: 0,
        subcategories: 0,
        homepageSections: 0,
      );
      check(none.isBlocking).isFalse();
      check(none.total).equals(0);

      const some = CategoryDependents(
        products: 3,
        templates: 1,
        subcategories: 0,
        homepageSections: 2,
      );
      check(some.isBlocking).isTrue();
      check(some.total).equals(6);
    });
  });

  group('categoryOutline', () {
    test('nests children under their parent and orders by sort order', () {
      final outline = categoryOutline([
        _category('child-b', parentId: 'top', sortOrder: 2),
        _category('top', sortOrder: 1),
        _category('child-a', parentId: 'top', sortOrder: 1),
        _category('other', sortOrder: 0),
      ]);

      check(
        outline.map((entry) => entry.category.id).toList(),
      ).deepEquals(['other', 'top', 'child-a', 'child-b']);
      check(outline[2].depth).equals(1);
      check(outline[0].depth).equals(0);
    });

    test('a category whose parent is absent is still listed', () {
      final outline = categoryOutline([
        _category('orphan', parentId: 'missing'),
      ]);

      check(outline).length.equals(1);
      check(outline.single.category.id).equals('orphan');
    });
  });

  group('categoryGroups', () {
    test('groups siblings under their own parent, each sorted', () {
      final groups = categoryGroups([
        _category('child-b', parentId: 'top', sortOrder: 2),
        _category('top', sortOrder: 1),
        _category('child-a', parentId: 'top', sortOrder: 1),
        _category('other', sortOrder: 0),
      ]);

      check(
        groups[null]!.map((c) => c.id).toList(),
      ).deepEquals(['other', 'top']);
      check(
        groups['top']!.map((c) => c.id).toList(),
      ).deepEquals(['child-a', 'child-b']);
    });
  });

  group('nextSortOrder', () {
    test('is one past the highest existing value', () {
      check(nextSortOrder([2, 0, 1])).equals(3);
    });

    test('starts a fresh group at zero', () {
      check(nextSortOrder(const <int>[])).equals(0);
    });
  });

  group('reorderedSortOrders', () {
    test(
      'assigns positions in the dragged order, onReorderItem convention',
      () {
        final siblings = [_category('a'), _category('b'), _category('c')];

        // Moving "a" to land after "b": onReorderItem already reports the
        // post-removal index, so no further adjustment happens here.
        final patch = reorderedSortOrders(siblings, 0, 1, (c) => c.id);

        check(patch).deepEquals(<String, int>{'b': 0, 'a': 1, 'c': 2});
      },
    );
  });

  group('CatalogCategory', () {
    test('reads its English translation from the joined row', () {
      final category = CatalogCategory.fromRow(<String, Object?>{
        'id': 'c1',
        'slug': 'lighting',
        'default_name': 'إضاءة',
        'sort_order': 0,
        'is_visible': true,
        'category_translations': <Object?>[
          <String, Object?>{'language_code': 'en', 'name': 'Lighting'},
        ],
      });

      check(category.translations['en']).equals('Lighting');
    });

    test('a category with no translation row reads as empty', () {
      final category = CatalogCategory.fromRow(<String, Object?>{
        'id': 'c1',
        'slug': 'lighting',
        'default_name': 'إضاءة',
        'sort_order': 0,
        'is_visible': true,
      });

      check(category.translations).isEmpty();
    });
  });

  group('CatalogTemplateField', () {
    test('reads its English label and placeholder from the joined row', () {
      final field = CatalogTemplateField.fromRow(<String, Object?>{
        'id': 'f1',
        'template_id': 't1',
        'field_key': 'wattage',
        'default_label': 'القدرة',
        'field_type': 'number',
        'is_required': false,
        'is_filterable': true,
        'is_critical': false,
        'sort_order': 0,
        'template_field_translations': <Object?>[
          <String, Object?>{
            'language_code': 'en',
            'label': 'Wattage',
            'placeholder': 'e.g. 60W',
          },
        ],
      });

      check(field.translations['en']!.label).equals('Wattage');
      check(field.translations['en']!.placeholder).equals('e.g. 60W');
    });
  });

  group('wouldCycle', () {
    final categories = [
      _category('a'),
      _category('b', parentId: 'a'),
      _category('c', parentId: 'b'),
    ];

    test('refuses a direct and an indirect loop', () {
      // The schema only guards `parent_id <> id`, so the deeper loop is the
      // one this has to catch.
      check(wouldCycle(categories, 'a', 'a')).isTrue();
      check(wouldCycle(categories, 'a', 'c')).isTrue();
      check(wouldCycle(categories, 'a', 'b')).isTrue();
    });

    test('allows a move that does not close a loop', () {
      check(wouldCycle(categories, 'c', 'a')).isFalse();
      check(wouldCycle(categories, 'c', null)).isFalse();
    });
  });

  group('HomepageSection', () {
    HomepageSection section(String type, {String? categoryId}) =>
        HomepageSection.fromRow(<String, Object?>{
          'id': 's1',
          'section_type': type,
          'default_title': 'Section',
          'category_id': categoryId,
          'product_limit': 8,
          'sort_order': 0,
          'is_active': false,
        });

    test('a type that needs a reference is incomplete without one', () {
      check(section('category').isComplete).isFalse();
      check(section('category', categoryId: 'c1').isComplete).isTrue();
      // A grid needs neither reference, so it is complete as configured.
      check(section('product_grid').isComplete).isTrue();
    });
  });

  group('CatalogTag', () {
    test('reads the aggregate count PostgREST returns as a nested row', () {
      final tag = CatalogTag.fromRow(<String, Object?>{
        'id': 't1',
        'slug': 'warm',
        'default_name': 'Warm',
        'translations': <String, Object?>{'ar': 'دافئ'},
        'product_tags': <Object?>[
          <String, Object?>{'count': 7},
        ],
      });

      check(tag.productCount).equals(7);
      check(tag.translations['ar']).equals('دافئ');
    });

    test('a tag nothing carries reads as zero', () {
      final tag = CatalogTag.fromRow(<String, Object?>{
        'id': 't1',
        'slug': 'warm',
        'default_name': 'Warm',
        'product_tags': <Object?>[],
      });

      check(tag.productCount).equals(0);
    });
  });

  group('CollectionMember', () {
    test('flags a member the public read will not show', () {
      CollectionMember member(String status) => CollectionMember.fromRow(
        <String, Object?>{
          'product_id': 'p1',
          'sort_order': 0,
          'products': <String, Object?>{'title_ar': 'مصباح', 'status': status},
        },
      );

      check(member('approved').isPubliclyVisible).isTrue();
      check(member('unpublished').isPubliclyVisible).isFalse();
      check(member('pending').isPubliclyVisible).isFalse();
    });
  });

  group('isInternalPath', () {
    test('mirrors private.is_internal_path', () {
      check(isInternalPath('/product/warm-lamp')).isTrue();
      check(isInternalPath('/notifications?tab=all')).isTrue();
      check(isInternalPath('https://evil.test')).isFalse();
      check(isInternalPath('//evil.test')).isFalse();
      check(isInternalPath('/a/../../etc')).isFalse();
      check(isInternalPath('product/warm-lamp')).isFalse();
    });
  });

  group('InterfaceSettings', () {
    const settings = InterfaceSettings(
      supportedLanguages: ['ar', 'en'],
      defaultLanguage: 'ar',
      defaultTheme: 'system',
      savedSearchDigestHours: 24,
    );

    test('refuses a combination the row check would refuse', () {
      check(settings.isValid).isTrue();
      check(settings.copyWith(supportedLanguages: ['en']).isValid).isFalse();
      check(settings.copyWith(savedSearchDigestHours: 0).isValid).isFalse();
      check(settings.copyWith(savedSearchDigestHours: 169).isValid).isFalse();
      check(settings.copyWith(defaultTheme: 'sepia').isValid).isFalse();
      check(settings.copyWith(supportedLanguages: []).isValid).isFalse();
    });

    test('the patch carries only the columns app_settings accepts', () {
      check(settings.toPatch().keys.toList()).deepEquals([
        'supported_languages',
        'default_language',
        'default_theme',
        'saved_search_default_digest_hours',
      ]);
    });
  });

  group('Broadcast enums', () {
    test('an unknown audience never widens who a broadcast reaches', () {
      check(
        BroadcastAudience.fromWire('administrators'),
      ).equals(BroadcastAudience.curators);
      check(
        BroadcastAudience.fromWire('everyone'),
      ).equals(BroadcastAudience.everyone);
    });

    test('an unknown delivery falls back to the least intrusive', () {
      check(BroadcastDelivery.fromWire('sms')).equals(BroadcastDelivery.inApp);
      check(
        BroadcastStatus.fromWire('retrying'),
      ).equals(BroadcastStatus.unknown);
    });
  });
}
