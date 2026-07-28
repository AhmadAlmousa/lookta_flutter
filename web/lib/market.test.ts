import test from 'node:test'
import assert from 'node:assert/strict'

import { defaultMarket, readMarket } from './market.ts'

test('reads a supported market from the cookie', () => {
  assert.deepEqual(readMarket('AED-KW'), { currency: 'AED', country: 'KW' })
})

test('refuses a currency the catalogue cannot convert into', () => {
  assert.equal(readMarket('KWD-KW').currency, defaultMarket.currency)
})

test('refuses anything that is not an offered code', () => {
  for (const value of ['', undefined, 'nonsense', "SAR'; drop--", 'sar-sa']) {
    assert.deepEqual(readMarket(value), defaultMarket)
  }
})
