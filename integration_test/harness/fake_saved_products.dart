import 'package:lookta/features/catalog/data/demo_catalog_repository.dart';
import 'package:lookta/features/catalog/data/saved_products_repository.dart';
import 'package:lookta/features/catalog/domain/catalog_item.dart';

/// The account's own shortlist, held server-side the way the real one is.
///
/// [merges] counts merge calls rather than only their result, because the
/// guest-migration rule is that a shortlist moves across exactly once — a
/// second merge that happens to be idempotent would still be a defect.
class FakeSavedProductsRepository implements SavedProductsRepository {
  /// Product identifiers this account has saved.
  final Set<String> saved = <String>{};

  /// How many times a guest shortlist has been merged into the account.
  int merges = 0;

  @override
  Future<Set<String>> fetchSavedProductIds() async => Set.of(saved);

  @override
  Future<List<CatalogItem>> fetchSavedProducts() async {
    return DemoCatalogRepository.fixtureProducts
        .where((product) => saved.contains(product.id))
        .toList(growable: false);
  }

  @override
  Future<void> setSaved(String productId, {required bool saved}) async {
    if (saved) {
      this.saved.add(productId);
    } else {
      this.saved.remove(productId);
    }
  }

  @override
  Future<void> mergeGuestSavedProducts(Set<String> productIds) async {
    merges++;
    saved.addAll(productIds);
  }
}
