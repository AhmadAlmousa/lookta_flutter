/**
 * The rule that turns one authored layout into every screen width.
 *
 * The second implementation of it. The first is
 * `lib/features/catalog/domain/homepage_grid.dart`, and the one thing two
 * renderers of one authored layout must never do is disagree about how wide a
 * block is — so both are held to `contracts/homepage_grid_vectors.json` rather
 * than to two readings of an English sentence. See decision 36.
 *
 * CSS could express the collapse in media queries on its own, and that is
 * exactly what would drift: the rule would then live in a stylesheet nothing
 * tests. Instead every span is computed here, emitted as three custom
 * properties, and the media queries only choose which one applies.
 */

/** Columns a layout is authored against, whatever it is later rendered at. */
export const authoredColumns = 12

export type Breakpoint = 'desktop' | 'tablet' | 'phone'

/** How many columns each breakpoint divides a row into. */
export const breakpointColumns: Record<Breakpoint, number> = {
  desktop: 12,
  tablet: 8,
  phone: 4,
}

/** Narrowest viewport width that still selects each breakpoint. */
export const breakpointMinimumWidth: Record<Breakpoint, number> = {
  desktop: 1200,
  tablet: 840,
  phone: 0,
}

/** Narrowest a block may become on a phone, in phone columns. */
const phoneMinimumSpan = 2

/** Authored span at or above which a block takes a whole phone row. */
const phoneFullWidthThreshold = 7

/** The breakpoint a viewport of `width` pixels falls into. */
export function breakpointOf(width: number): Breakpoint {
  if (width >= breakpointMinimumWidth.desktop) return 'desktop'
  if (width >= breakpointMinimumWidth.tablet) return 'tablet'
  return 'phone'
}

/**
 * Converts an authored twelve-column span to `breakpoint`'s columns.
 *
 * `fullWidth` forces a whole row at every width. A rail and a carousel both
 * scroll sideways, and a sideways scroller inside a half-width box costs the
 * shopper both axes.
 *
 * - Desktop renders the span as authored.
 * - Tablet scales it, `ceil(span * 8 / 12)`, so halves stay halves.
 * - Phone has two outcomes: seven columns or more takes the whole row,
 *   anything narrower takes half. Nothing is ever thinner than half a phone.
 */
export function collapsedSpan(
  span: number,
  breakpoint: Breakpoint,
  fullWidth = false,
): number {
  const columns = breakpointColumns[breakpoint]
  if (fullWidth) return columns
  const authored = Math.min(Math.max(Math.trunc(span), 1), authoredColumns)
  if (breakpoint === 'desktop') return authored
  if (breakpoint === 'tablet') {
    return Math.min(
      Math.max(Math.ceil((authored * columns) / authoredColumns), 1),
      columns,
    )
  }
  return authored >= phoneFullWidthThreshold ? columns : phoneMinimumSpan
}

/**
 * The three spans one block renders at, as CSS custom properties.
 *
 * Emitted together so the stylesheet never has to know the rule: its media
 * queries pick `--span-phone`, `--span-tablet` or `--span-desktop`, and every
 * one of them was computed by the function above.
 */
export function spanStyle(
  span: number,
  fullWidth = false,
): Record<string, string> {
  return {
    '--span-desktop': `${collapsedSpan(span, 'desktop', fullWidth)}`,
    '--span-tablet': `${collapsedSpan(span, 'tablet', fullWidth)}`,
    '--span-phone': `${collapsedSpan(span, 'phone', fullWidth)}`,
  }
}

/** Presentations that occupy a whole row at every width. */
export const fullWidthPresentations = new Set(['rail', 'carousel', 'marquee'])
