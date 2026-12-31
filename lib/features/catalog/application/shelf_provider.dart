import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/theme_controller.dart';
import '../domain/catalog_item.dart';
import '../domain/discovery_models.dart';
import 'discovery_providers.dart';

/// What Explore's shelf holds: one ordering, narrowed to a tag or not.
typedef ShelfQuery = ({CatalogSort sort, String? tag});

/// The part of the shelf read so far.
class Shelf {
  /// Creates a shelf.
  const Shelf(this.items, {this.nextOffset, this.failed = false});

  /// Products in shelf order.
  final List<CatalogItem> items;

  /// Where the next page starts, or nothing at the end.
  final int? nextOffset;

  /// Whether the last page could not be read.
  final bool failed;
}

/// Explore's shelf, a page at a time.
///
/// It is separate from Search, whose words and filters are the reader's own
/// and should still be there after a look at the shelf.
final shelfProvider = AsyncNotifierProvider.autoDispose
    .family<ShelfController, Shelf, ShelfQuery>(ShelfController.new);

/// Reads the shelf.
class ShelfController extends AsyncNotifier<Shelf> {
  /// Creates the reader of one [query].
  ShelfController(this.query);

  /// Which ordering, and which tag.
  final ShelfQuery query;

  bool _reading = false;

  @override
  Future<Shelf> build() async {
    ref
      ..watch(discoveryRepositoryProvider)
      ..watch(displayCurrencyControllerProvider)
      ..watch(localeControllerProvider);
    final page = await _page(0);
    return Shelf(page.items, nextOffset: page.nextOffset);
  }

  Future<CatalogPage> _page(int offset) => ref
      .read(discoveryRepositoryProvider)
      .search(
        CatalogSearchRequest(
          languageCode: ref.read(localeControllerProvider).languageCode,
          displayCurrency: ref.read(displayCurrencyControllerProvider),
          filters: CatalogFilters(sort: query.sort, tagSlug: query.tag),
          offset: offset,
        ),
      );

  /// Reads the next page, if there is one and nothing is on its way.
  Future<void> more() async {
    final shelf = state.asData?.value;
    final offset = shelf?.nextOffset;
    if (_reading || shelf == null || offset == null) return;
    _reading = true;
    try {
      final page = await _page(offset);
      // A new language or currency started the shelf again meanwhile.
      if (!ref.mounted || !identical(state.asData?.value, shelf)) return;
      final seen = {for (final item in shelf.items) item.id};
      state = AsyncData(
        Shelf([
          ...shelf.items,
          for (final item in page.items)
            if (!seen.contains(item.id)) item,
        ], nextOffset: page.nextOffset),
      );
    } on Object {
      if (ref.mounted && identical(state.asData?.value, shelf)) {
        state = AsyncData(Shelf(shelf.items, nextOffset: offset, failed: true));
      }
    } finally {
      _reading = false;
    }
  }
}
