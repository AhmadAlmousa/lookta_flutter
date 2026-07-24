/// An opaque server cursor used to request the next page without client offsets.
class PaginationCursor {
  /// Creates a cursor from the server response.
  const PaginationCursor(this.value);

  /// Opaque value returned to the server unchanged.
  final String value;
}

/// A cursor-based page with an optional next request cursor.
class Page<T> {
  /// Creates an immutable page.
  const Page({required this.items, this.nextCursor});

  /// Page contents.
  final List<T> items;

  /// Cursor for the following page, or `null` when the collection is complete.
  final PaginationCursor? nextCursor;

  /// Whether the server has more data available.
  bool get hasNextPage => nextCursor != null;
}
