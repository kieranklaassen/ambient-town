// How much smaller than its height-given size a chain's plates are drawn so
// that the chain is as wide as its bar (`plateFit`).

import { describe, expect, it } from 'vitest'

import { LEAST_PLATE_ZOOM, plateFit } from '../pages/live/chain-fit'

/** Three plates of the kit's 220 px at the zoom of a bar of eighteen rows, with 300 px of other blocks. */
const chain = { plates: 3 * 264, spare: 0, fit: 1, zoom: 1.2 }

describe('plateFit', () => {
  it('leaves a chain that fits as it is', () => {
    expect(plateFit({ ...chain, room: 1400, needs: 1400, spare: 308 })).toBe(1)
    expect(plateFit({ ...chain, room: 1092, needs: 1092 })).toBe(1)
  })

  it('draws the plates of a chain wider than its bar as much smaller as fits it', () => {
    // 1092 wide in a bar of 960: the plates have 660 of their 792.
    const fit = plateFit({ ...chain, room: 960, needs: 1092 })
    expect(fit).toBe(0.833)
    expect(300 + 792 * fit).toBeLessThanOrEqual(960)
    expect(300 + 792 * fit).toBeGreaterThan(959)
  })

  it('gives the same fit from the fitted chain as from the whole one', () => {
    const fit = plateFit({ ...chain, room: 960, needs: 1092 })
    const again = plateFit({ ...chain, room: 960, needs: 960, plates: 792 * fit, spare: 960 - 300 - 792 * fit, fit })
    expect(again).toBe(fit)
    // Measured a part of a pixel short, a chain that stands in its bar keeps its fit, at the least size too.
    expect(plateFit({ ...chain, room: 960, needs: 960, plates: 792 * fit - 0.6, spare: 0, fit })).toBe(fit)
    expect(plateFit({ ...chain, room: 796, needs: 796, plates: 792 * 0.626 - 0.6, spare: 0, fit: 0.626 })).toBe(0.626)
  })

  it('draws them smaller by as little as a pixel asks for', () => {
    // The fitted chain in a bar two pixels narrower: wider than its bar by two.
    const fit = plateFit({ ...chain, room: 958, needs: 960, plates: 792 * 0.833, fit: 0.833 })
    expect(fit).toBeLessThan(0.833)
    expect(fit).toBeGreaterThan(0.825)
  })

  it('draws them larger again as the bar gets wider, up to their height-given size', () => {
    const fitted = { ...chain, plates: 792 * 0.833, fit: 0.833 }
    // 60 px wider: what the place for a next effect has over its least width goes to the plates.
    expect(plateFit({ ...fitted, room: 1020, needs: 1020, spare: 60 })).toBe(0.908)
    expect(plateFit({ ...fitted, room: 1400, needs: 1400, spare: 440 })).toBe(1)
  })

  it('never draws a plate under the least size it reads at: such a chain scrolls, its plates as large as the bar is tall', () => {
    // 0.626 of 1.2 is just over three quarters of the kit's size; a pixel less room and the chain is left whole.
    expect(plateFit({ ...chain, room: 796, needs: 1092 })).toBe(0.626)
    expect(plateFit({ ...chain, room: 794, needs: 1092 }) * 1.2).toBeGreaterThanOrEqual(LEAST_PLATE_ZOOM)
    expect(plateFit({ ...chain, room: 780, needs: 1092 })).toBe(1)
    expect(plateFit({ ...chain, room: 500, needs: 1092 })).toBe(1)
    // And it stays whole measured from where it scrolls.
    expect(plateFit({ ...chain, room: 500, needs: 1092, fit: 1 })).toBe(1)
  })

  it('has nothing to fit in a chain with no upright plate', () => {
    expect(plateFit({ room: 800, needs: 1200, plates: 0, spare: 0, fit: 1, zoom: 1.2 })).toBe(1)
  })
})
