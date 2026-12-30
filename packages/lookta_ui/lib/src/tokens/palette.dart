import 'package:material_ui/material_ui.dart';

/// A colour for words, borrowed from what they are about.
///
/// Each subject keeps one ink everywhere it appears: its prices, its titles and
/// its section tabs. They colour short words only, never a paragraph.
enum SpotInk {
  /// Yellow-green.
  olive,

  /// Green.
  leaf,

  /// Blue.
  sky,

  /// Warm brown.
  caramel,

  /// Yellow.
  sun,

  /// Blue-green.
  teal,

  /// Purple.
  violet,

  /// Pink.
  rose;

  /// The ink a subject keeps, worked out from its [identifier].
  ///
  /// Subjects are made by the curator, so their inks can't be listed here.
  /// The same identifier gives the same ink on every phone and in both
  /// languages. With more subjects than inks, some share one.
  static SpotInk? forSubject(String identifier) => identifier.isEmpty
      ? null
      : values[identifier.codeUnits.fold(0, (sum, unit) => sum + unit) %
            values.length];
}

/// Every colour Lookta uses, by the job it does.
///
/// Values and their contrast figures are recorded in `upgrade.md`, section 11,
/// and `test/palette_test.dart` recomputes them.
@immutable
class LooktaPalette extends ThemeExtension<LooktaPalette> {
  /// Creates a palette.
  const LooktaPalette({
    required this.paper,
    required this.band,
    required this.raised,
    required this.ink,
    required this.quiet,
    required this.hairline,
    required this.edge,
    required this.action,
    required this.onAction,
    required this.mark,
    required this.curator,
    required this.marketplace,
    required this.feedback,
    required this.orders,
    required this.error,
    required this.spots,
  });

  /// The page itself.
  final Color paper;

  /// A deeper paper, behind every other section so that each one has an edge.
  final Color band;

  /// A surface that floats above the page, such as a sheet.
  final Color raised;

  /// Primary text, icons and filled controls.
  final Color ink;

  /// Secondary text. Still readable as body copy.
  final Color quiet;

  /// Decorative rules between items. Never the only edge of a control.
  final Color hairline;

  /// The edge of a control, which must be visible on its own.
  final Color edge;

  /// Tangerine for text and the one filled action on a screen.
  final Color action;

  /// Text on [action].
  final Color onAction;

  /// Tangerine for the frame mark only. Too bright for text.
  final Color mark;

  /// Lookta's own Curator rating.
  final Color curator;

  /// The marketplace's shopper rating.
  final Color marketplace;

  /// The marketplace's positive-feedback share.
  final Color feedback;

  /// The marketplace's order count over 30 days.
  final Color orders;

  /// Something went wrong.
  final Color error;

  /// One colour for each [SpotInk], in order.
  final List<Color> spots;

  /// The colour of [ink] on this paper, or plain ink without one.
  Color spot(SpotInk? ink) => ink == null ? this.ink : spots[ink.index];

  /// Warm paper under black ink.
  static const light = LooktaPalette(
    paper: Color(0xFFF8F5EF),
    band: Color(0xFFEEE8DC),
    raised: Color(0xFFFFFFFF),
    ink: Color(0xFF201E1A),
    quiet: Color(0xFF625E56),
    hairline: Color(0xFFD9D3C8),
    edge: Color(0xFF8A8478),
    action: Color(0xFFB83B14),
    onAction: Color(0xFFFFFFFF),
    mark: Color(0xFFE8531F),
    curator: Color(0xFF79416D),
    marketplace: Color(0xFF365D87),
    feedback: Color(0xFF28634E),
    orders: Color(0xFF77521B),
    error: Color(0xFFA3202C),
    spots: [
      Color(0xFF5A6212),
      Color(0xFF2A6B35),
      Color(0xFF1F6284),
      Color(0xFF84512A),
      Color(0xFF735800),
      Color(0xFF0F675C),
      Color(0xFF5F48A8),
      Color(0xFF9C2F62),
    ],
  );

  /// The same page after dark: warm black, never blue.
  static const dark = LooktaPalette(
    paper: Color(0xFF151513),
    band: Color(0xFF22211D),
    raised: Color(0xFF22221F),
    ink: Color(0xFFF5F1E9),
    quiet: Color(0xFFBBB6AC),
    hairline: Color(0xFF403E38),
    edge: Color(0xFF7D796F),
    action: Color(0xFFFF9469),
    onAction: Color(0xFF151513),
    mark: Color(0xFFFF9469),
    curator: Color(0xFFE9A9D6),
    marketplace: Color(0xFF9CC9FF),
    feedback: Color(0xFF8DD5B4),
    orders: Color(0xFFE9C27C),
    error: Color(0xFFFFB3AD),
    spots: [
      Color(0xFFC9D36B),
      Color(0xFF86D993),
      Color(0xFF7CC7F2),
      Color(0xFFDDBB96),
      Color(0xFFF2D05E),
      Color(0xFF5FD6C4),
      Color(0xFFC3B0FF),
      Color(0xFFFF9EC4),
    ],
  );

  @override
  LooktaPalette copyWith({Color? paper, Color? ink}) => LooktaPalette(
    paper: paper ?? this.paper,
    band: band,
    raised: raised,
    ink: ink ?? this.ink,
    quiet: quiet,
    hairline: hairline,
    edge: edge,
    action: action,
    onAction: onAction,
    mark: mark,
    curator: curator,
    marketplace: marketplace,
    feedback: feedback,
    orders: orders,
    error: error,
    spots: spots,
  );

  @override
  LooktaPalette lerp(covariant LooktaPalette? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t) ?? b;
    return LooktaPalette(
      paper: mix(paper, other.paper),
      band: mix(band, other.band),
      raised: mix(raised, other.raised),
      ink: mix(ink, other.ink),
      quiet: mix(quiet, other.quiet),
      hairline: mix(hairline, other.hairline),
      edge: mix(edge, other.edge),
      action: mix(action, other.action),
      onAction: mix(onAction, other.onAction),
      mark: mix(mark, other.mark),
      curator: mix(curator, other.curator),
      marketplace: mix(marketplace, other.marketplace),
      feedback: mix(feedback, other.feedback),
      orders: mix(orders, other.orders),
      error: mix(error, other.error),
      spots: [
        for (final (index, ink) in spots.indexed) mix(ink, other.spots[index]),
      ],
    );
  }
}
