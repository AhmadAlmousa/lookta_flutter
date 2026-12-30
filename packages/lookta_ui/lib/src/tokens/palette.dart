import 'package:material_ui/material_ui.dart';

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
    );
  }
}
