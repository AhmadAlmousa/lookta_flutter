import 'package:checks/checks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/features/curator/domain/curator_models.dart';

import '../../../../integration_test/harness/fake_curator.dart';

/// A product filed under the wrong category, and what moving it costs.
///
/// The whole point of reclassifying rather than re-importing is that only the
/// category and the specification structure hanging off it move: the copy, the
/// gallery, the options and the revision history are the work, and none of it
/// is a property of the category.
void main() {
  late FakeCuratorRepository curator;
  late String headphones;
  late String kettles;
  late String loudness;
  late String capacity;
  late CuratorProduct product;

  setUp(() async {
    curator = FakeCuratorRepository();
    headphones = curator.addTemplate('category-headphones');
    kettles = curator.addTemplate('category-kettles');
    loudness = curator.addTemplateField(
      templateId: headphones,
      fieldKey: 'loudness',
      label: 'Loudness',
      isRequired: true,
    );
    capacity = curator.addTemplateField(
      templateId: kettles,
      fieldKey: 'capacity',
      label: 'Capacity',
    );
    product = await curator.createDraft(
      slug: 'quiet-headphones-1005',
      categoryId: 'category-headphones',
      titleAr: 'سماعات',
      aliProductId: '1005',
      sourceUrl: 'https://www.aliexpress.com/item/1005.html',
      media: [Uri.parse('https://ae01.alicdn.com/kf/a.jpg')],
    );
    product = await curator.saveDraft(
      productId: product.id,
      expectedRevision: product.editorRevision,
      patch: <String, Object?>{
        'description_ar': 'وصف',
        'specs': [
          <String, Object?>{'field_id': loudness, 'value': 'هادئة'},
        ],
      },
    );
  });

  test('the product moves and adopts the new category’s template', () async {
    final moved = await curator.reclassifyProduct(
      productId: product.id,
      expectedRevision: product.editorRevision,
      categoryId: 'category-kettles',
    );

    check(moved.categoryId).equals('category-kettles');
    check(moved.templateId).equals(kettles);
    final fields = await curator.fetchTemplateFields(moved.categoryId);
    check(fields.single.id).equals(capacity);
  });

  test('answers to the outgoing template are dropped, not stranded', () async {
    // They are unanswerable by the new template and would still reach the
    // public specification read model, which joins every stored value.
    check(await curator.fetchSpecs(product.id)).isNotEmpty();

    await curator.reclassifyProduct(
      productId: product.id,
      expectedRevision: product.editorRevision,
      categoryId: 'category-kettles',
    );

    check(await curator.fetchSpecs(product.id)).isEmpty();
  });

  test('everything that is not the category survives the move', () async {
    final moved = await curator.reclassifyProduct(
      productId: product.id,
      expectedRevision: product.editorRevision,
      categoryId: 'category-kettles',
    );

    check(moved.titleAr).equals('سماعات');
    check(moved.descriptionAr).equals('وصف');
    check(moved.slug).equals('quiet-headphones-1005');
    check(moved.aliProductId).equals('1005');
    check(await curator.fetchMedia(product.id)).isNotEmpty();
    check(await curator.fetchRevisions(product.id)).isNotEmpty();
  });

  test('a stale revision is refused, like any other write', () async {
    await check(
      curator.reclassifyProduct(
        productId: product.id,
        expectedRevision: product.editorRevision - 1,
        categoryId: 'category-kettles',
      ),
    ).throws<Object>();
  });

  test('a category with no live template leaves nothing to answer', () async {
    final moved = await curator.reclassifyProduct(
      productId: product.id,
      expectedRevision: product.editorRevision,
      categoryId: 'category-untemplated',
    );

    check(moved.templateId).isNull();
    check(await curator.fetchTemplateFields(moved.categoryId)).isEmpty();
    check(await curator.fetchSpecs(product.id)).isEmpty();
  });
}
