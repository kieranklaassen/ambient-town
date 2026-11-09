// @vitest-environment jsdom
//
// An old invite link: an address with the early access code after a #, from the days the
// site asked for one. It opens the page it names, and the code leaves the address bar.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as a page.

import { afterEach, expect, it } from 'vitest'

import { dropCodeFromAddress } from '@/lib/invite-link'

const SITE = window.location.origin

afterEach(() => {
  window.history.replaceState(null, '', '/')
})

it('takes the code out of the address and leaves the page the link named', () => {
  for (const [address, left] of [
    ['/#code=a-code', '/'],
    ['/welcome#code=a%20code%21', '/welcome'],
    ['/square/low-tide?x=1#code=a-code', '/square/low-tide?x=1'],
    ['/download#code=', '/download'],
  ]) {
    window.history.replaceState(null, '', address)
    dropCodeFromAddress()

    expect(window.location.href, address).toBe(`${SITE}${left}`)
  }
})

it('leaves an address that carries no code as it is, # and all', () => {
  for (const address of ['/', '/welcome#features', '/#code', '/#codes=a-code', '/square?code=a-code']) {
    window.history.replaceState(null, '', address)
    dropCodeFromAddress()

    expect(window.location.href, address).toBe(`${SITE}${address}`)
  }
})

it('keeps what the page kept in the browser history for this address', () => {
  window.history.replaceState({ kept: true }, '', '/radio#code=a-code')
  dropCodeFromAddress()

  expect(window.history.state).toEqual({ kept: true })
  expect(window.location.pathname + window.location.hash).toBe('/radio')
})
