import { describe, expect, it } from 'vitest'

import {
  DISPLAY_HOST_KEY,
  DISPLAY_SIZES,
  DISPLAY_SIZE_STORAGE_KEY,
  PHONE_SHORT_SIDE_PX,
  applyDisplaySize,
  defaultDisplaySize,
  displaySizeApplies,
  findDisplayHost,
  isDisplaySize,
  readStoredDisplaySize,
  screenFacts,
  storeDisplaySize,
  viewportContent,
} from './display-size'

/** A `localStorage` that holds what it is given, or refuses the way a blocked one does. */
function storage(initial: Record<string, string> = {}, blocked = false) {
  const items = new Map(Object.entries(initial))
  const refuse = () => {
    throw new Error('blocked')
  }
  return {
    items,
    getItem: (key: string) => (blocked ? refuse() : (items.get(key) ?? null)),
    setItem: (key: string, value: string) => {
      if (blocked) refuse()
      items.set(key, value)
    },
    removeItem: (key: string) => void items.delete(key),
  }
}

const phone = { coarse: true, embedded: false, shortSidePx: 393 }
const ipad = { coarse: true, embedded: false, shortSidePx: 820 }
const desktop = { coarse: false, embedded: false, shortSidePx: 900 }

describe('the sizes', () => {
  it('are the page as it is, a quarter larger and half as large again', () => {
    expect([...DISPLAY_SIZES]).toEqual([100, 125, 150])
    expect(DISPLAY_SIZES.every(isDisplaySize)).toBe(true)
    expect([null, undefined, '125', 110, 0, 200].some(isDisplaySize)).toBe(false)
  })

  it('are kept once chosen, and nothing until then', () => {
    const kept = storage()
    expect(readStoredDisplaySize(kept)).toBeNull()
    storeDisplaySize(kept, 150)
    expect(kept.items.get(DISPLAY_SIZE_STORAGE_KEY)).toBe('150')
    expect(readStoredDisplaySize(kept)).toBe(150)
    storeDisplaySize(kept, 100)
    expect(readStoredDisplaySize(kept)).toBe(100)
  })

  it('are nothing on a value that is not one of them, and without storage', () => {
    expect(readStoredDisplaySize(storage({ [DISPLAY_SIZE_STORAGE_KEY]: '110' }))).toBeNull()
    expect(readStoredDisplaySize(storage({ [DISPLAY_SIZE_STORAGE_KEY]: 'large' }))).toBeNull()
    expect(readStoredDisplaySize(storage({ [DISPLAY_SIZE_STORAGE_KEY]: '125' }, true))).toBeNull()
    expect(readStoredDisplaySize(null)).toBeNull()
    expect(() => storeDisplaySize(storage({}, true), 125)).not.toThrow()
    expect(() => storeDisplaySize(null, 125)).not.toThrow()
  })
})

describe('where a size does anything', () => {
  it('is a touch screen whose page is the whole tab', () => {
    expect(displaySizeApplies(phone)).toBe(true)
    expect(displaySizeApplies(ipad)).toBe(true)
    // A desktop browser takes no notice of the viewport,
    expect(displaySizeApplies(desktop)).toBe(false)
    // and a page inside another has none of its own.
    expect(displaySizeApplies({ ...phone, embedded: true })).toBe(false)
  })

  it('is also a touch screen whose page, inside another, has a host to scale it', () => {
    expect(displaySizeApplies({ ...phone, embedded: true, hosted: true })).toBe(true)
    expect(displaySizeApplies({ ...ipad, embedded: true, hosted: true })).toBe(true)
    // A pointer has no need, host or not.
    expect(displaySizeApplies({ ...desktop, embedded: true, hosted: true })).toBe(false)
  })

  it('starts a phone a quarter larger and leaves an iPad as it is', () => {
    expect(defaultDisplaySize(phone)).toBe(125)
    // A phone on its side is the same phone: the short side is what counts.
    expect(defaultDisplaySize({ ...phone, shortSidePx: PHONE_SHORT_SIDE_PX - 1 })).toBe(125)
    expect(defaultDisplaySize({ ...phone, shortSidePx: PHONE_SHORT_SIDE_PX })).toBe(100)
    expect(defaultDisplaySize(ipad)).toBe(100)
    expect(defaultDisplaySize(desktop)).toBe(100)
    expect(defaultDisplaySize({ ...phone, embedded: true })).toBe(100)
  })

  it('leaves a hosted page as it is until the person asks: the host starts it again to draw it larger', () => {
    expect(defaultDisplaySize({ ...phone, embedded: true, hosted: true })).toBe(100)
    expect(defaultDisplaySize({ ...ipad, embedded: true, hosted: true })).toBe(100)
  })
})

describe('viewportContent', () => {
  it('is the screen\'s own width at 100', () => {
    expect(viewportContent(100)).toBe('width=device-width,initial-scale=1,maximum-scale=1,viewport-fit=cover')
  })

  it('gives only a held scale when larger, so the page is laid out narrower, upright and on its side', () => {
    expect(viewportContent(125)).toBe('initial-scale=1.25,minimum-scale=1.25,maximum-scale=1.25,viewport-fit=cover')
    expect(viewportContent(150)).toBe('initial-scale=1.5,minimum-scale=1.5,maximum-scale=1.5,viewport-fit=cover')
    for (const size of DISPLAY_SIZES) {
      // The page always reaches the screen's edges, and a field's focus never zooms it.
      expect(viewportContent(size)).toContain('viewport-fit=cover')
      expect(viewportContent(size)).toMatch(/maximum-scale=/)
    }
  })
})

describe('screenFacts', () => {
  const win = (over: Record<string, unknown>) =>
    ({
      matchMedia: (query: string) => ({ matches: query === '(pointer: coarse)' }),
      screen: { width: 393, height: 852 },
      ...over,
    }) as unknown as Window

  it('reads the pointer, the short side and whether the page is the whole tab', () => {
    const top = {} as Window
    expect(screenFacts(win({ self: top, top }))).toEqual({
      coarse: true,
      embedded: false,
      hosted: false,
      shortSidePx: 393,
    })
    expect(screenFacts(win({ self: {}, top: {} })).embedded).toBe(true)
    expect(screenFacts(win({ self: top, top, matchMedia: () => ({ matches: false }) })).coarse).toBe(false)
    expect(screenFacts(win({ self: top, top, screen: { width: 1180, height: 820 } })).shortSidePx).toBe(820)
  })

  it('counts a page that may not look at its top as inside another', () => {
    const framed = win({ self: {} })
    Object.defineProperty(framed, 'top', {
      get: () => {
        throw new Error('cross-origin')
      },
    })
    expect(screenFacts(framed).embedded).toBe(true)
  })

  it('is no touch screen where the browser cannot say', () => {
    const top = {} as Window
    expect(screenFacts({ self: top, top } as unknown as Window)).toEqual({
      coarse: false,
      embedded: false,
      hosted: false,
      shortSidePx: Infinity,
    })
  })

  it('finds the host that was left on the page\'s own window', () => {
    const host = { setSize: () => {} }
    const hosted = win({ self: {}, top: {}, [DISPLAY_HOST_KEY]: host })
    expect(findDisplayHost(hosted)).toBe(host)
    expect(screenFacts(hosted)).toMatchObject({ embedded: true, hosted: true })
    expect(findDisplayHost(win({ self: {}, top: {} }))).toBeNull()
  })
})

describe('applyDisplaySize', () => {
  const doc = (meta: { content: string | null } | null) =>
    ({
      querySelector: () =>
        meta && {
          getAttribute: () => meta.content,
          setAttribute: (_name: string, value: string) => {
            meta.content = value
          },
        },
    }) as unknown as Document

  it('tells the page\'s viewport the size', () => {
    const meta = { content: 'width=device-width' }
    expect(applyDisplaySize(doc(meta), 125)).toBe(true)
    expect(meta.content).toBe(viewportContent(125))
    expect(applyDisplaySize(doc(meta), 100)).toBe(true)
    expect(meta.content).toBe(viewportContent(100))
  })

  it('says so when the page has no viewport to tell', () => {
    expect(applyDisplaySize(doc(null), 125)).toBe(false)
  })
})
