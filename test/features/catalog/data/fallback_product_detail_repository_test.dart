import 'package:checks/checks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/features/catalog/data/fallback_product_detail_repository.dart';
import 'package:lookta/features/catalog/data/product_detail_repository.dart';
import 'package:lookta/features/catalog/domain/catalog_item.dart';
import 'package:lookta/features/catalog/domain/product_detail.dart';

void main() {
  test('an authoritative withdrawal reports the unpublished product', () async {
    final withdrawn = <String>[];
    final repository = FallbackProductDetailRepository(
      liveRepository: _StubRepository(),
      fixtureRepository: _StubRepository(),
      onUnpublished: (slug) async => withdrawn.add(slug),
    );

    check(await repository.findBySlug('retired-lamp')).isNull();
    check(withdrawn).deepEquals(<String>['retired-lamp']);
  });

  test('a failed live read keeps cached content and uses fixtures', () async {
    final withdrawn = <String>[];
    final repository = FallbackProductDetailRepository(
      liveRepository: _StubRepository(fails: true),
      fixtureRepository: _StubRepository(),
      onUnpublished: (slug) async => withdrawn.add(slug),
    );

    // The fixture has no such product either, but an outage is not a
    // withdrawal: nothing local may be discarded because of it.
    check(await repository.findBySlug('retired-lamp')).isNull();
    check(withdrawn).isEmpty();
  });
}

class _StubRepository implements ProductDetailRepository {
  _StubRepository({this.fails = false});

  final bool fails;

  @override
  Future<ProductDetail?> findBySlug(String slug) async {
    if (fails) {
      throw StateError('unreachable');
    }
    return null;
  }

  @override
  Future<List<CatalogItem>> fetchRelated(String productId) async =>
      const <CatalogItem>[];
}
