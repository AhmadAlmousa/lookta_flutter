import '../domain/catalog_item.dart';

/// Synchronizes account-owned product saves through the authorized backend.
abstract interface class SavedProductsRepository {
  /// Loads product identifiers saved by the current authenticated user.
  Future<Set<String>> fetchSavedProductIds();

  /// Loads every still-approved saved product in the user's chosen locale.
  Future<List<CatalogItem>> fetchSavedProducts();

  /// Adds or removes one product save idempotently.
  Future<void> setSaved(String productId, {required bool saved});

  /// Merges validated guest identifiers into the current account.
  Future<void> mergeGuestSavedProducts(Set<String> productIds);
}
