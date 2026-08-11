import test from 'node:test'
import assert from 'node:assert/strict'
import { readFileSync } from 'node:fs'

import {
  authoredColumns,
  breakpointColumns,
  breakpointMinimumWidth,
  breakpointOf,
  collapsedSpan,
  spanStyle,
  type Breakpoint,
} from './homepage-grid.ts'

/**
 * The same vectors the Flutter implementation is held to.
 *
 * Read from the contract rather than restated here, which is the entire point:
 * two renderers of one authored layout fail the same file or neither does.
 */
const vectors = JSON.parse(
  readFileSync(
    new URL('../../contracts/homepage_grid_vectors.json', import.meta.url),
    'utf8',
  ),
) as {
  authored_columns: number
  breakpoints: Array<{ name: Breakpoint; columns: number; minimum_width: number }>
  breakpoint_selection: Array<{ width: number; expected: Breakpoint }>
  spans: Array<Record<string, number>>
  full_width_spans: Array<Record<string, number>>
  widths: Array<{
    available: number
    gap: number
    breakpoint: Breakpoint
    span: number
    expected: number
  }>
}

const names: Breakpoint[] = ['desktop', 'tablet', 'phone']

test('the contract and the code agree on the grid itself', () => {
  assert.equal(vectors.authored_columns, authoredColumns)
  for (const declared of vectors.breakpoints) {
    assert.equal(breakpointColumns[declared.name], declared.columns)
    assert.equal(breakpointMinimumWidth[declared.name], declared.minimum_width)
  }
})

test('a viewport width falls into the breakpoint the contract names', () => {
  for (const entry of vectors.breakpoint_selection) {
    assert.equal(breakpointOf(entry.width), entry.expected, `width ${entry.width}`)
  }
})

test('every authored span collapses as the contract says', () => {
  for (const entry of vectors.spans) {
    for (const name of names) {
      assert.equal(
        collapsedSpan(entry.authored, name),
        entry[name],
        `span ${entry.authored} at ${name}`,
      )
    }
  }
})

test('a full-width block takes the whole row at every width', () => {
  for (const entry of vectors.full_width_spans) {
    for (const name of names) {
      assert.equal(
        collapsedSpan(entry.authored, name, true),
        entry[name],
        `full-width span ${entry.authored} at ${name}`,
      )
    }
  }
})

test('no collapsed span ever exceeds its breakpoint or falls below one', () => {
  for (const name of names) {
    for (let span = 1; span <= authoredColumns; span += 1) {
      const collapsed = collapsedSpan(span, name)
      assert.ok(collapsed >= 1, `span ${span} at ${name}`)
      assert.ok(collapsed <= breakpointColumns[name], `span ${span} at ${name}`)
    }
  }
})

test('a span outside one to twelve is clamped rather than trusted', () => {
  assert.equal(collapsedSpan(0, 'desktop'), 1)
  assert.equal(collapsedSpan(99, 'desktop'), 12)
  assert.equal(collapsedSpan(-4, 'tablet'), 1)
})

test('collapsing never inverts the order of two spans', () => {
  // A block authored wider than another must never render narrower. This is
  // the property the arithmetic exists to preserve, and it is easy to break by
  // "improving" one branch of the rule in one language and not the other.
  for (const name of names) {
    for (let wide = 2; wide <= authoredColumns; wide += 1) {
      for (let narrow = 1; narrow < wide; narrow += 1) {
        assert.ok(
          collapsedSpan(wide, name) >= collapsedSpan(narrow, name),
          `${wide} vs ${narrow} at ${name}`,
        )
      }
    }
  }
})

test('the style properties carry all three widths', () => {
  // The stylesheet's media queries only choose between these; none of them
  // recomputes the rule, which is what keeps CSS from becoming a third copy.
  const style = spanStyle(6)
  assert.equal(style['--span-desktop'], '6')
  assert.equal(style['--span-tablet'], '4')
  assert.equal(style['--span-phone'], '2')

  const rail = spanStyle(6, true)
  assert.equal(rail['--span-desktop'], '12')
  assert.equal(rail['--span-phone'], '4')
})
