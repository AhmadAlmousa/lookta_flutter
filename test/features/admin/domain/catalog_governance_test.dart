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
  group('slugify', () {
    test('produces a value private.slug_is_valid accepts', () {
      check(slugify('Warm Brass Desk Lamp')).equals('warm-brass-desk-lamp');
      check(slugify('  Spaces   and --- dashes ')).equals('spaces-and-dashes');
      check(slugify('Café 2026!')).equals('caf-2026');
      // Never empty, because the column refuses an empty slug.
      check(slugify('؟؟؟')).equals('item');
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
