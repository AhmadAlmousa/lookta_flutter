/// The editable shape of a composed Home, and the rules the editor obeys.
///
/// Everything here is data and arithmetic. The overlay that lets an
/// administrator drag these around is presentation; keeping the two apart is
/// what lets the reordering and resizing rules be tested without pumping a
/// widget. See decision 36.
library;

import '../../catalog/domain/block_style.dart';
import '../../catalog/domain/homepage_grid.dart';

/// What a block points at.
///
/// The names are the `source_kind` values `homepage_blocks` accepts. An
/// unrecognised one becomes [unknown] rather than throwing: the vocabulary
/// grows server-side before a client ships, and a console that cannot open a
/// layout containing one new block is worse than one that shows it plainly.
enum BlockSource {
  category,
  collection,
  campaign,
  product,
  curator,
  tag,
  query,
  static,
  unknown;

  /// Reads a server value.
  static BlockSource fromName(String? value) => switch (value) {
    'category' => category,
    'collection' => collection,
    'campaign' => campaign,
    'product' => product,
    'curator' => curator,
    'tag' => tag,
    'query' => query,
    'static' => static,
    _ => unknown,
  };

  /// Whether this source draws products from the catalogue.
  ///
  /// A static block does not: it is artwork and a destination, which is why it
  /// is the only source with no foreign key behind it.
  bool get hasProducts => this != static && this != unknown;

  /// Whether this source is chosen from a table rather than from constants.
  ///
  /// A query names a sort order and a static block names its own artwork;
  /// everything else points at a row somebody else authored.
  bool get needsTarget => switch (this) {
    query || static || unknown => false,
    _ => true,
  };
}

/// How a block draws itself.
enum BlockLook {
  tile,
  rail,
  grid,
  banner,
  spotlight,
  carousel,
  list,
  marquee;

  /// Reads a server value, defaulting to [rail].
  static BlockLook fromName(String? value) => BlockLook.values.firstWhere(
    (look) => look.name == value,
    orElse: () => BlockLook.rail,
  );

  /// Whether this look occupies a whole row at every width.
  bool get isFullWidth => this == rail || this == carousel || this == marquee;

  /// Whether this look draws artwork of its own.
  ///
  /// A rail draws product cards, each with its own photograph, so a focal
  /// point or an overlay on the *block* would have nothing to apply to.
  bool get drawsArtwork => switch (this) {
    tile || banner || spotlight => true,
    _ => false,
  };
}

/// Which looks each source may be rendered as.
///
/// **This is the second copy.** The authority is
/// `private.homepage_presentation_allowed` in the database, which backs a
/// check constraint so a forbidden pair cannot be stored by anything — this
/// console, a script, or a client that never read this comment. Dart cannot
/// call that function to build a picker, so the matrix is repeated here and
/// the two must be changed together. A test holds them to the same shape by
/// asserting every pair this map allows is one the database accepts.
const blockLooksBySource = <BlockSource, List<BlockLook>>{
  BlockSource.category: [
    BlockLook.tile,
    BlockLook.rail,
    BlockLook.grid,
    BlockLook.banner,
    BlockLook.list,
  ],
  BlockSource.collection: [
    BlockLook.tile,
    BlockLook.rail,
    BlockLook.grid,
    BlockLook.banner,
    BlockLook.carousel,
    BlockLook.list,
  ],
  BlockSource.campaign: [
    BlockLook.tile,
    BlockLook.rail,
    BlockLook.grid,
    BlockLook.banner,
    BlockLook.carousel,
    BlockLook.marquee,
  ],
  // A single product cannot be a rail or a grid of itself.
  BlockSource.product: [BlockLook.tile, BlockLook.banner, BlockLook.spotlight],
  BlockSource.curator: [
    BlockLook.tile,
    BlockLook.rail,
    BlockLook.grid,
    BlockLook.banner,
    BlockLook.list,
  ],
  BlockSource.tag: [
    BlockLook.tile,
    BlockLook.rail,
    BlockLook.grid,
    BlockLook.list,
  ],
  // A query has no artwork of its own, so it has no tile and no banner.
  BlockSource.query: [BlockLook.rail, BlockLook.grid, BlockLook.list],
  BlockSource.static: [BlockLook.tile, BlockLook.banner, BlockLook.marquee],
  BlockSource.unknown: <BlockLook>[],
};

/// Sort orders a `query` block may ask the catalogue for.
const queryKeys = <String>[
  'trending',
  'newest',
  'most_saved',
  'biggest_discount',
];

/// Widths the size control offers, as twelve-column spans.
///
/// Named fractions rather than every integer from one to twelve. A layout is
/// read as halves, thirds and quarters, and offering a span of seven invites
/// a row that almost fills and then does not.
const blockWidthChoices = <int>[12, 6, 4, 3];

/// Heights the size control offers, in row units.
const blockHeightChoices = <int>[1, 2, 3, 4];

/// One block of a draft layout, as the editor holds it.
///
/// Immutable, and every edit produces a new instance. That is what makes undo
/// a list of past lists rather than a log of reversible operations, and it is
/// why the controller can offer unlimited undo for free.
class HomepageDraftBlock {
  /// Creates a draft block.
  const HomepageDraftBlock({
    required this.id,
    required this.source,
    required this.look,
    this.columnSpan = 12,
    this.rowSpan = 1,
    this.categoryId,
    this.collectionId,
    this.campaignId,
    this.productId,
    this.curatorId,
    this.tagId,
    this.queryKey,
    this.staticMedia,
    this.title = '',
    this.titleEnglish = '',
    this.productLimit = 8,
    this.isVisible = true,
    this.style = const BlockStyle(),
    this.startsAt,
    this.endsAt,
  });

  /// Reads a `homepage_blocks` row.
  factory HomepageDraftBlock.fromRow(Map<String, Object?> row) {
    final translations = row['translations'];
    final english = translations is Map<String, Object?>
        ? translations['en']
        : null;
    return HomepageDraftBlock(
      id: row['id']! as String,
      source: BlockSource.fromName(row['source_kind'] as String?),
      look: BlockLook.fromName(row['presentation'] as String?),
      columnSpan: (row['column_span'] as num?)?.toInt() ?? 12,
      rowSpan: (row['row_span'] as num?)?.toInt() ?? 1,
      categoryId: row['category_id'] as String?,
      collectionId: row['collection_id'] as String?,
      campaignId: row['campaign_id'] as String?,
      productId: row['product_id'] as String?,
      curatorId: row['curator_id'] as String?,
      tagId: row['tag_id'] as String?,
      queryKey: row['query_key'] as String?,
      staticMedia: row['static_media'] as Map<String, Object?>?,
      title: row['default_title'] as String? ?? '',
      titleEnglish: english is Map<String, Object?>
          ? english['title'] as String? ?? ''
          : '',
      productLimit: (row['product_limit'] as num?)?.toInt() ?? 8,
      isVisible: row['is_visible'] as bool? ?? true,
      style: BlockStyle.fromJson(row['style']),
      startsAt: DateTime.tryParse(row['starts_at'] as String? ?? ''),
      endsAt: DateTime.tryParse(row['ends_at'] as String? ?? ''),
    );
  }

  /// Identity, which is the draft row's own until a block is added on screen.
  ///
  /// A block created in the editor gets a locally generated identifier so the
  /// canvas can key it and the undo stack can tell it apart. The server
  /// discards every identifier on save and rewrites the draft, so this never
  /// has to be a real one.
  final String id;

  /// What the block points at.
  final BlockSource source;

  /// How the block draws itself.
  final BlockLook look;

  /// Authored width in twelve-column units.
  final int columnSpan;

  /// Authored height in row units.
  final int rowSpan;

  final String? categoryId;
  final String? collectionId;
  final String? campaignId;
  final String? productId;
  final String? curatorId;
  final String? tagId;

  /// Sort order for a `query` block.
  final String? queryKey;

  /// Artwork and destination for a `static` block.
  final Map<String, Object?>? staticMedia;

  /// Arabic title, which is the catalogue's primary language.
  final String title;

  /// English title, the only other language this build authors.
  final String titleEnglish;

  /// How many products the block asks the catalogue for.
  final int productLimit;

  /// Whether the block is shown at all.
  final bool isVisible;

  /// How the block was authored to look.
  final BlockStyle style;

  /// When the block starts showing, or null for immediately.
  final DateTime? startsAt;

  /// When it stops, or null for indefinitely.
  final DateTime? endsAt;

  /// Whether the block names the thing it points at.
  ///
  /// A block missing its target composes nothing, so publishing is refused
  /// while one is on the canvas. Saving is not: a half-built block should
  /// survive closing the editor.
  bool get isComplete => switch (source) {
    BlockSource.category => categoryId != null,
    BlockSource.collection => collectionId != null,
    BlockSource.campaign => campaignId != null,
    BlockSource.product => productId != null,
    BlockSource.curator => curatorId != null,
    BlockSource.tag => tagId != null,
    BlockSource.query => queryKey != null,
    BlockSource.static => staticMedia != null,
    BlockSource.unknown => false,
  };

  /// The width this block renders at, once the collapse rule is applied.
  int spanAt(HomeGridBreakpoint breakpoint) =>
      collapsedSpan(columnSpan, breakpoint, fullWidth: look.isFullWidth);

  /// Copies the block, changing only what is named.
  ///
  /// Targets take a sentinel rather than a nullable parameter because clearing
  /// one and leaving it alone must be expressible separately: changing a
  /// block's source has to null the target it no longer uses, or the database
  /// refuses the row for carrying two.
  HomepageDraftBlock copyWith({
    BlockSource? source,
    BlockLook? look,
    int? columnSpan,
    int? rowSpan,
    Object? categoryId = _keep,
    Object? collectionId = _keep,
    Object? campaignId = _keep,
    Object? productId = _keep,
    Object? curatorId = _keep,
    Object? tagId = _keep,
    Object? queryKey = _keep,
    Object? staticMedia = _keep,
    String? title,
    String? titleEnglish,
    int? productLimit,
    bool? isVisible,
    BlockStyle? style,
    Object? startsAt = _keep,
    Object? endsAt = _keep,
  }) {
    return HomepageDraftBlock(
      id: id,
      source: source ?? this.source,
      look: look ?? this.look,
      columnSpan: columnSpan ?? this.columnSpan,
      rowSpan: rowSpan ?? this.rowSpan,
      categoryId: categoryId == _keep ? this.categoryId : categoryId as String?,
      collectionId: collectionId == _keep
          ? this.collectionId
          : collectionId as String?,
      campaignId: campaignId == _keep ? this.campaignId : campaignId as String?,
      productId: productId == _keep ? this.productId : productId as String?,
      curatorId: curatorId == _keep ? this.curatorId : curatorId as String?,
      tagId: tagId == _keep ? this.tagId : tagId as String?,
      queryKey: queryKey == _keep ? this.queryKey : queryKey as String?,
      staticMedia: staticMedia == _keep
          ? this.staticMedia
          : staticMedia as Map<String, Object?>?,
      title: title ?? this.title,
      titleEnglish: titleEnglish ?? this.titleEnglish,
      productLimit: productLimit ?? this.productLimit,
      isVisible: isVisible ?? this.isVisible,
      style: style ?? this.style,
      startsAt: startsAt == _keep ? this.startsAt : startsAt as DateTime?,
      endsAt: endsAt == _keep ? this.endsAt : endsAt as DateTime?,
    );
  }

  /// Changes the source, clearing whatever target the old one used.
  ///
  /// Every target is cleared rather than only the one that was set, because a
  /// row carrying two is refused by `homepage_blocks_one_target` and the
  /// refusal would name a constraint rather than the tap that caused it. The
  /// look moves to one the new source allows for the same reason.
  HomepageDraftBlock withSource(BlockSource next) {
    final allowed = blockLooksBySource[next] ?? const <BlockLook>[];
    return HomepageDraftBlock(
      id: id,
      source: next,
      look: allowed.contains(look)
          ? look
          : (allowed.isEmpty ? look : allowed.first),
      columnSpan: columnSpan,
      rowSpan: rowSpan,
      title: title,
      titleEnglish: titleEnglish,
      productLimit: productLimit,
      isVisible: isVisible,
      style: style,
      startsAt: startsAt,
      endsAt: endsAt,
    );
  }

  /// The block as `save_homepage_draft` expects it.
  ///
  /// No `sort_order`: position is the array's own order, so the client cannot
  /// send a list whose order and numbering disagree.
  Map<String, Object?> toJson() => <String, Object?>{
    'source_kind': source.name,
    'presentation': look.name,
    'column_span': columnSpan,
    'row_span': rowSpan,
    if (categoryId != null) 'category_id': categoryId,
    if (collectionId != null) 'collection_id': collectionId,
    if (campaignId != null) 'campaign_id': campaignId,
    if (productId != null) 'product_id': productId,
    if (curatorId != null) 'curator_id': curatorId,
    if (tagId != null) 'tag_id': tagId,
    if (queryKey != null) 'query_key': queryKey,
    if (staticMedia != null) 'static_media': staticMedia,
    'default_title': title,
    if (titleEnglish.trim().isNotEmpty)
      'translations': <String, Object?>{
        'en': <String, Object?>{'title': titleEnglish.trim()},
      },
    'product_limit': productLimit,
    'is_visible': isVisible,
    // Only what differs from the default, so the column records decisions
    // rather than the editor's defaults at the time of writing.
    'style': style.toJson(),
    if (startsAt != null) 'starts_at': startsAt!.toUtc().toIso8601String(),
    if (endsAt != null) 'ends_at': endsAt!.toUtc().toIso8601String(),
  };
}

/// One past published layout, offered for restoring.
class HomepageRevision {
  /// Creates a revision.
  const HomepageRevision({
    required this.id,
    required this.label,
    required this.publishedAt,
  });

  /// Reads a `homepage_layouts` row.
  factory HomepageRevision.fromRow(Map<String, Object?> row) =>
      HomepageRevision(
        id: row['id']! as String,
        label: (row['label'] as String?)?.trim() ?? '',
        publishedAt: DateTime.tryParse(row['published_at'] as String? ?? ''),
      );

  /// Layout identifier, passed to `restore_homepage_layout`.
  final String id;

  /// What an administrator called this publish, if anything.
  final String label;

  /// When it went live.
  final DateTime? publishedAt;
}

/// Markets a layout may be authored for.
///
/// The default is null and every unauthored market falls back to it, so this
/// list is the set of markets worth composing a distinct Home for rather than
/// every country the catalogue ships to.
const homepageMarkets = <String?>[null, 'SA', 'AE', 'KW', 'QA', 'BH', 'OM'];

/// One thing a block may point at, as the picker needs it.
class BlockTargetOption {
  /// Creates an option.
  const BlockTargetOption({
    required this.id,
    required this.label,
    this.sublabel,
  });

  /// Reads whichever row shape [source] came from.
  ///
  /// Six tables name their display column six different ways, and this is the
  /// one place that knows which. A row with no usable name falls back to its
  /// slug rather than rendering an empty chip nobody can pick deliberately.
  factory BlockTargetOption.fromRow(
    BlockSource source,
    Map<String, Object?> row,
  ) {
    final slug = row['slug'] as String?;
    final label = switch (source) {
      BlockSource.collection ||
      BlockSource.campaign => row['default_title'] as String?,
      BlockSource.product => row['title_ar'] as String?,
      BlockSource.curator => row['display_name'] as String?,
      _ => row['default_name'] as String?,
    };
    final resolved = (label ?? '').trim();
    return BlockTargetOption(
      id: row['id']!.toString(),
      label: resolved.isEmpty ? (slug ?? row['id']!.toString()) : resolved,
      sublabel: slug,
    );
  }

  /// Identifier written to the block's target column.
  final String id;

  /// What the picker shows.
  final String label;

  /// The public slug, where the thing has one.
  final String? sublabel;
}

/// Sentinel separating "leave this alone" from "set this to null".
const _keep = Object();

/// Moves the block at [from] so it sits at [to].
///
/// Remove-then-insert, the convention `onReorderItem` already reports indices
/// in, so the editor and the category tree agree about what a drop means.
/// Out-of-range indices return the list unchanged rather than throwing: a drop
/// that raced a rebuild is a no-op, not a crash.
List<HomepageDraftBlock> reorderedBlocks(
  List<HomepageDraftBlock> blocks,
  int from,
  int to,
) {
  if (from < 0 || from >= blocks.length || to < 0 || to >= blocks.length) {
    return blocks;
  }
  if (from == to) return blocks;
  final next = [...blocks];
  next.insert(to, next.removeAt(from));
  return List.unmodifiable(next);
}

/// The next width up or down from [span], among the offered choices.
///
/// Used by the keyboard path and by the resize grip's snapping, so widening a
/// block with an arrow key and dragging it produce the same set of widths.
int adjacentWidth(int span, {required bool wider}) {
  final ordered = [...blockWidthChoices]..sort();
  if (wider) {
    for (final choice in ordered) {
      if (choice > span) return choice;
    }
    return ordered.last;
  }
  for (final choice in ordered.reversed) {
    if (choice < span) return choice;
  }
  return ordered.first;
}

/// The offered width nearest to [span], for snapping a dragged edge.
///
/// A tie resolves to the **wider** choice — a span of five is equally far from
/// four and six and becomes six. Stated rather than left to the iteration
/// order it happens to fall out of: dragging outward that lands exactly
/// between two stops should commit to the direction of the drag, and a
/// reordering of [blockWidthChoices] must not silently reverse that.
int nearestWidth(int span) {
  var best = blockWidthChoices.first;
  for (final choice in blockWidthChoices) {
    final distance = (choice - span).abs();
    final bestDistance = (best - span).abs();
    if (distance < bestDistance ||
        (distance == bestDistance && choice > best)) {
      best = choice;
    }
  }
  return best;
}

/// What a publish would change, compared with what is live.
class LayoutChangeSummary {
  /// Creates a summary.
  const LayoutChangeSummary({
    required this.added,
    required this.removed,
    required this.unchanged,
  });

  /// Reads the object `publish_homepage_layout` answers with.
  factory LayoutChangeSummary.fromJson(Object? value) {
    final json = value is Map<String, Object?>
        ? value
        : const <String, Object?>{};
    return LayoutChangeSummary(
      added: (json['added'] as num?)?.toInt() ?? 0,
      removed: (json['removed'] as num?)?.toInt() ?? 0,
      unchanged: (json['unchanged'] as num?)?.toInt() ?? 0,
    );
  }

  /// Blocks the published layout did not have.
  final int added;

  /// Blocks the published layout had and the draft does not.
  final int removed;

  /// Blocks that kept their place, source and look.
  final int unchanged;
}
