import '../../catalog/domain/catalog_item.dart';
import '../../catalog/domain/product_detail.dart';

/// A reader's own named set of finds.
class Board {
  /// Creates a board.
  const Board({
    required this.id,
    required this.name,
    required this.createdAt,
    this.finds = const [],
  });

  /// Stable identity.
  final String id;

  /// The reader's name for it.
  final String name;

  /// When it was made, which orders the boards.
  final DateTime createdAt;

  /// Product identifiers, newest first.
  final List<String> finds;
}

/// Everything the reader keeps on this phone beside their saves.
class Scrapbook {
  /// Creates a scrapbook.
  const Scrapbook({
    this.boards = const [],
    this.notes = const {},
    this.opened = const [],
    this.kept = const {},
  });

  /// Boards, newest first.
  final List<Board> boards;

  /// Private notes by product identifier.
  final Map<String, String> notes;

  /// Recently opened product identifiers, newest first.
  final List<String> opened;

  /// What each find looked like when it was last met.
  final Map<String, CatalogItem> kept;

  /// The board called [id], if it still exists.
  Board? board(String id) =>
      boards.where((board) => board.id == id).firstOrNull;
}

/// Removes what can go out of date before a find is kept on the phone.
extension KeepableFind on CatalogItem {
  /// This find without its price or marketplace figures.
  CatalogItem get timeless => copyWith(
    priceMinorUnits: null,
    positiveFeedback: null,
    thirtyDayOrders: null,
  );
}

/// A product page's record, as the find a board or the history keeps.
extension DetailAsFind on ProductDetail {
  /// This product as a catalogue item.
  CatalogItem get asFind {
    final photo = gallery
        .where((item) => item.kind == ProductMediaKind.image)
        .firstOrNull;
    return CatalogItem(
      id: id,
      slug: slug,
      titleAr: title,
      titleEn: title,
      noteAr: description,
      noteEn: description,
      categoryAr: category.name,
      categoryEn: category.name,
      categoryId: category.id,
      priceMinorUnits: price?.minorUnits,
      currency: price?.currency ?? 'SAR',
      positiveFeedback: positiveFeedback?.round(),
      thirtyDayOrders: thirtyDayOrders,
      curatorRating: curatorRating,
      imageUrl: photo?.url,
      imageStoragePath: photo?.storagePath,
      imageCrop: photo?.crop,
      tags: [for (final tag in tags) tag.slug],
    );
  }
}
