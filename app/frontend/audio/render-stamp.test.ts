import { describe, expect, it } from 'vitest'

import { LIVE_MIX_REF, RENDER_VERSION, renderPrefix, rendersAreKept } from './render-stamp'

describe('render stamp', () => {
  it('starts every kept render’s key with what made it and at what rate', () => {
    expect(renderPrefix(48000)).toBe(`v${RENDER_VERSION}:${LIVE_MIX_REF}:48000:`)
    expect(renderPrefix(48000)).not.toBe(renderPrefix(44100))
  })

  it('keeps nothing where no build wrote down which live-mix it has', () => {
    // No build here: a test.
    expect(LIVE_MIX_REF).toBe('dev')
    expect(rendersAreKept()).toBe(false)
  })
})
