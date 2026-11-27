// The stills of the styles (`pages/live/visual-stills.ts`): which style has one that was drawn beforehand, and the
// order the others are drawn in.

import { describe, expect, it, vi } from 'vitest'

import { VISUAL_STYLES } from '@kieranklaassen/live-mix/visuals'

import { stillKey, Stills, styleStill, type StillOf } from '@/pages/live/visual-stills'

const of = (kind: string, variation: 0 | 1 = 0): StillOf => ({ kind, variation, worn: null })
const settle = () => new Promise<void>((done) => setTimeout(done, 0))

/** Draws nothing until it is let: each asking in its order, with what ends it. */
function slowDraw() {
  const asked: string[] = []
  const ends: ((still: string | null) => void)[] = []
  const draw = (what: StillOf) => {
    asked.push(what.kind)
    return new Promise<string | null>((done) => ends.push(done))
  }
  return { asked, ends, draw }
}

describe('the stills that were drawn beforehand', () => {
  it('are there for both variations of every style of this version', () => {
    for (const style of VISUAL_STYLES) {
      expect(styleStill(style.id, 0), style.id).toMatch(/\.webp/)
      expect(styleStill(style.id, 1), style.id).toMatch(/\.webp/)
      expect(styleStill(style.id, 0)).not.toBe(styleStill(style.id, 1))
    }
  })

  it('are none for a bend and for a style of a later day', () => {
    expect(styleStill('mirror', 0)).toBeNull()
    expect(styleStill('of-a-later-day', 0)).toBeNull()
  })
})

describe('the stills that are drawn when they come into sight', () => {
  it('are drawn one at a time, the last asked for first, and each tells who waits', async () => {
    const { asked, ends, draw } = slowDraw()
    const stills = new Stills(draw)
    const tell = vi.fn()
    stills.want(of('a'), tell)
    stills.want(of('b'), tell)
    await settle()
    expect(asked).toEqual(['b'])
    stills.want(of('c'), tell)
    ends[0]('data:b')
    await settle()
    expect(asked).toEqual(['b', 'c'])
    expect(tell).toHaveBeenCalledTimes(1)
    expect(stills.now(stillKey(of('b')))).toBe('data:b')
    expect(stills.now(stillKey(of('a')))).toBeUndefined()
    ends[1]('data:c')
    await settle()
    ends[2]('data:a')
    await settle()
    expect(asked).toEqual(['b', 'c', 'a'])
    expect(tell).toHaveBeenCalledTimes(3)
  })

  it('are not drawn for what nobody waits for any more, and are drawn once however many ask', async () => {
    const { asked, ends, draw } = slowDraw()
    const stills = new Stills(draw)
    stills.want(of('a'), () => {})
    const leave = stills.want(of('b'), () => {})
    const tell = [vi.fn(), vi.fn()]
    stills.want(of('c'), tell[0])
    stills.want(of('c'), tell[1])
    leave()
    await settle()
    expect(asked).toEqual(['c'])
    ends[0]('data:c')
    await settle()
    ends[1]('data:a')
    await settle()
    expect(asked).toEqual(['c', 'a'])
    for (const told of tell) expect(told).toHaveBeenCalledTimes(1)
    // It is there: nothing is asked again.
    stills.want(of('c'), () => {})
    await settle()
    expect(asked).toEqual(['c', 'a'])
  })

  it('leave one that fails without a picture and go on to the next', async () => {
    const said = vi.spyOn(console, 'error').mockImplementation(() => {})
    const stills = new Stills((what) => (what.kind === 'b' ? Promise.reject(new Error('no')) : Promise.resolve(`data:${what.kind}`)))
    stills.want(of('a'), () => {})
    stills.want(of('b'), () => {})
    await settle()
    expect(stills.now(stillKey(of('b')))).toBeNull()
    expect(stills.now(stillKey(of('a')))).toBe('data:a')
    expect(said).toHaveBeenCalledTimes(1)
    said.mockRestore()
  })

  it('know a look from another by what it is and not by its name', () => {
    const look = { variation: 0 as const, world: { light: 0.4 }, size: 0.2 }
    expect(stillKey({ kind: 'melt', variation: 0, worn: look })).toBe(stillKey({ kind: 'melt', variation: 1, worn: { ...look, called: 'Mine' } }))
    expect(stillKey({ kind: 'melt', variation: 0, worn: look })).not.toBe(stillKey({ kind: 'melt', variation: 0, worn: { ...look, world: { light: 0.5 } } }))
  })
})
