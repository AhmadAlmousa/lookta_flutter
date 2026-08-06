import test from 'node:test'
import assert from 'node:assert/strict'
import { readdirSync, readFileSync, statSync } from 'node:fs'
import { join } from 'node:path'

import { formatCount, formatDate, formatPrice } from './format.ts'

/** Any digit that is not `0`–`9`. */
const nonLatinDigit = /[٠-٩۰-۹]/

/**
 * Locales that render Arabic-Indic digits under `Intl` today.
 *
 * `ar` does not, which is why it is a poor test on its own: the rule it
 * satisfies is the default rather than the one this file holds. `ar-SA` is the
 * shortest input that proves the pin actually does something — and it is the
 * realistic one, since `SA` is the catalogue's default shipping country.
 */
const arabicIndicLocales = ['ar-SA', 'ar-EG', 'fa']

const locales = ['ar', 'en', ...arabicIndicLocales]

test('every formatter renders Latin digits', () => {
  for (const locale of locales) {
    const rendered = [
      formatCount(locale, 1234567),
      formatPrice(locale, 1234.5, 'SAR'),
      formatDate(locale, new Date(Date.UTC(2026, 7, 6))),
    ]
    for (const value of rendered) {
      assert.ok(
        value !== null && !nonLatinDigit.test(value),
        `a non-Latin digit reached the catalogue for ${locale}: ${value}`,
      )
    }
  }
})

test('the pin is doing real work', () => {
  // Without this the test above would pass on a build where the pin was
  // dropped, because `ar` alone is Latin by default.
  for (const locale of arabicIndicLocales) {
    const raw = new Intl.NumberFormat(locale).format(1234567)
    assert.ok(
      nonLatinDigit.test(raw),
      `${locale} no longer needs pinning; pick another guard`,
    )
    assert.equal(formatCount(locale, 1234567), '1,234,567')
  }
})

test('an absent amount or currency is not a zero', () => {
  // A price of `0` is a real price; a missing one must stay distinguishable
  // from it, which is why these answer null rather than formatting a fallback.
  assert.equal(formatPrice('ar', null, 'SAR'), null)
  assert.equal(formatPrice('ar', 12, null), null)
  assert.equal(formatPrice('ar', undefined, 'SAR'), null)
  assert.notEqual(formatPrice('ar', 0, 'SAR'), null)
})

test('an already-extended locale is left alone', () => {
  assert.equal(formatCount('ar-u-nu-latn', 1234567), '1,234,567')
})

test('no route or component formats outside this helper', () => {
  // The rule is only as good as its coverage: a new `Intl.NumberFormat`
  // anywhere in the catalogue is a surface that silently opts out of Latin
  // digits, and it would pass every other test in this file.
  const offenders: string[] = []
  const walk = (directory: string) => {
    for (const entry of readdirSync(directory)) {
      if (entry === 'node_modules' || entry.startsWith('.')) continue
      const path = join(directory, entry)
      if (statSync(path).isDirectory()) {
        walk(path)
        continue
      }
      if (!/\.tsx?$/.test(path)) continue
      if (path.endsWith('format.ts') || path.endsWith('format.test.ts')) {
        continue
      }
      const source = readFileSync(path, 'utf8')
      if (/Intl\.(NumberFormat|DateTimeFormat)/.test(source)) {
        offenders.push(path)
      }
    }
  }
  for (const root of ['app', 'components', 'lib']) walk(join('.', root))
  assert.deepEqual(
    offenders,
    [],
    'these format outside lib/format.ts, so their digits follow the locale ' +
      'instead of the product decision',
  )
})
