/// The rule that turns one authored layout into every screen width.
///
/// A composed Home is authored once against twelve columns. Narrower viewports
/// are *derived* here rather than drawn by hand, which is the whole reason an
/// administrator arranging Home on a phone is editing the same layout a laptop
/// will show. See decision 36.
///
/// This library holds no widgets on purpose. It is pure arithmetic so it can
/// be tested against `contracts/homepage_grid_vectors.json` — the same vectors
/// the React catalogue's implementation will be held to, because the one thing
/// two renderers of one layout must never do is disagree about widths.
library;

/// Column counts the grid is expressed in, widest first.
enum HomeGridBreakpoint {
  /// Twelve columns: spans render exactly as authored.
  desktop(12, 1200),

  /// Eight columns, from 840 up to the desktop measure.
  tablet(8, 840),

  /// Four columns, below the tablet measure.
  phone(4, 0);

  const HomeGridBreakpoint(this.columns, this.minimumWidth);

  /// How many columns this breakpoint divides the row into.
  final int columns;

  /// Narrowest viewport width that still selects this breakpoint.
  final double minimumWidth;

  /// The breakpoint a viewport of [width] logical pixels falls into.
  static HomeGridBreakpoint of(double width) {
    if (width >= desktop.minimumWidth) return desktop;
    if (width >= tablet.minimumWidth) return tablet;
    return phone;
  }
}

/// Columns the grid is authored against, whatever it is later rendered at.
const authoredColumns = 12;

/// Narrowest a block may become on a phone, in phone columns.
///
/// Half a four-column row. Below this a product card has no room for its own
/// title, so a quarter-width tile on a phone would be a picture with a caption
/// nobody can read — which is why the phone rule has two outcomes and not
/// twelve.
const _phoneMinimumSpan = 2;

/// Authored span at or above which a block takes a whole phone row.
const _phoneFullWidthThreshold = 7;

/// Converts an authored twelve-column [span] to [breakpoint]'s columns.
///
/// [fullWidth] forces a whole row at every width. A horizontally scrolling
/// rail sets it: a rail inside a half-width box is a scroll area inside a
/// scroll area, and the shopper loses both.
///
/// The rule, stated once so the prose and the arithmetic cannot drift:
///
/// - **Desktop** renders the span as authored.
/// - **Tablet** scales it, `ceil(span * 8 / 12)`, so 12 stays whole, 6 halves
///   and 4 thirds keep reading as halves and thirds.
/// - **Phone** has two outcomes: seven columns or more takes the whole row,
///   anything narrower takes half. Nothing is ever thinner than half a phone.
int collapsedSpan(
  int span,
  HomeGridBreakpoint breakpoint, {
  bool fullWidth = false,
}) {
  final columns = breakpoint.columns;
  if (fullWidth) return columns;
  final authored = span.clamp(1, authoredColumns);
  return switch (breakpoint) {
    HomeGridBreakpoint.desktop => authored,
    HomeGridBreakpoint.tablet =>
      ((authored * columns + authoredColumns - 1) ~/ authoredColumns).clamp(
        1,
        columns,
      ),
    HomeGridBreakpoint.phone =>
      authored >= _phoneFullWidthThreshold ? columns : _phoneMinimumSpan,
  };
}

/// Width in logical pixels of a block spanning [span] of [breakpoint]'s columns.
///
/// Gaps between columns are part of a spanning block rather than lost at its
/// edges, so two six-column blocks beside each other measure exactly one
/// twelve-column block above them. Getting this wrong is what makes a grid
/// look almost aligned.
double blockWidth({
  required double available,
  required int span,
  required HomeGridBreakpoint breakpoint,
  required double gap,
}) {
  final columns = breakpoint.columns;
  final unit = (available - gap * (columns - 1)) / columns;
  final clamped = span.clamp(1, columns);
  return (unit * clamped + gap * (clamped - 1)).clamp(0.0, available);
}
