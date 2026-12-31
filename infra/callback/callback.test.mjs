import assert from 'node:assert/strict'
import test from 'node:test'

import { appLink, codeFrom } from './public/auth/ali/callback.js'

test('the code is read from the address AliExpress returns to', () => {
  assert.equal(codeFrom('?code=3_5000_abcdef&state=x'), '3_5000_abcdef')
  assert.equal(codeFrom('?code=%20abc%20'), 'abc')
})

test('an address without a usable code offers nothing to pass on', () => {
  for (const search of ['', '?code=', '?error=denied', '?code=%3Cscript%3E']) {
    assert.equal(codeFrom(search), null, search)
  }
})

test('the app receives the code intact', () => {
  const link = new URL(appLink('a+b/c='))
  assert.equal(link.searchParams.get('code'), 'a+b/c=')
  assert.equal(`/${link.host}${link.pathname}`, '/auth/ali/callback')
})
