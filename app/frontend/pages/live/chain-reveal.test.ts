// @vitest-environment jsdom

import { renderHook } from '@testing-library/react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { blockSwappedIn, blocksToReveal, revealScroll, useRevealAdded, type Edit } from './chain-reveal'

afterEach(() => {
  vi.restoreAllMocks()
  vi.unstubAllGlobals()
  document.body.replaceChildren()
})

describe('revealScroll', () => {
  it('is nothing for a block that stands whole in the bar', () => {
    // A bar from 240 to 1280.
    expect(revealScroll(240, 1280, 600, 850)).toBe(0)
    expect(revealScroll(240, 1280, 248, 498)).toBe(0)
    expect(revealScroll(240, 1280, 1022, 1272)).toBe(0)
  })

  it('brings a block past the right edge in, with a little room after it', () => {
    expect(revealScroll(240, 1280, 1200, 1450)).toBe(178)
    // Wholly out of sight.
    expect(revealScroll(240, 1280, 1900, 2150)).toBe(878)
  })

  it('brings a block past the left edge back, as a negative', () => {
    expect(revealScroll(240, 1280, 100, 350)).toBe(-148)
  })

  it('puts a block wider than the bar at the bar’s left edge', () => {
    expect(revealScroll(240, 640, 700, 1400)).toBe(452)
    expect(revealScroll(240, 640, 100, 800)).toBe(-148)
  })

  it('puts a block wider than the bar at the bar’s right edge when it is shown by its end', () => {
    // A phone's bar from 0 to 288 and a plate of 290: its last 272 px show, the tools among them.
    expect(revealScroll(0, 288, 300, 590, true)).toBe(310)
    expect(revealScroll(0, 288, -400, -110, true)).toBe(-390)
    // A block that fits is shown the same either way.
    expect(revealScroll(240, 1280, 1200, 1450, true)).toBe(178)
    expect(revealScroll(240, 1280, 100, 350, true)).toBe(-148)
  })

  it('is nothing for a bar with no width: folded, or under the mix', () => {
    expect(revealScroll(0, 0, 0, 0)).toBe(0)
  })
})

describe('blocksToReveal', () => {
  it('is the block that was added: at the end, in the middle, to an empty chain', () => {
    expect(blocksToReveal(['a', 'b'], ['a', 'b', 'c'])).toEqual(['c'])
    expect(blocksToReveal(['a', 'b'], ['a', 'x', 'b'])).toEqual(['x'])
    expect(blocksToReveal([], ['a'])).toEqual(['a'])
  })

  it('is the new effect where the ones after it were drawn anew with it: the master\'s limiter', () => {
    // The limiter was taken down and put up again behind the new effect.
    expect(blocksToReveal(['reverb', 'eq', 'limiter'], ['reverb', 'eq', 'chorus', 'limiter 2'])).toEqual(['chorus'])
    // An undo that brings one back in the middle draws all that follow it anew.
    expect(blocksToReveal(['a', 'c', 'd'], ['a', 'b 2', 'c 2', 'd 2'])).toEqual(['b 2'])
  })

  it('is nothing for a chain loaded whole, an effect swapped where it stands, or one taken out', () => {
    expect(blocksToReveal([], ['a', 'b', 'c'])).toEqual([])
    expect(blocksToReveal(['a'], ['b', 'c', 'd'])).toEqual([])
    expect(blocksToReveal(['a', 'b', 'c'], ['a', 'x', 'c 2'])).toEqual([])
    expect(blocksToReveal(['a', 'b', 'c'], ['a', 'c'])).toEqual([])
    expect(blocksToReveal(['a', 'b'], ['a', 'b'])).toEqual([])
  })

  it('is the block that went to another place in its chain', () => {
    expect(blocksToReveal(['a', 'b', 'c', 'd'], ['b', 'c', 'a', 'd'])).toEqual(['a'])
    expect(blocksToReveal(['a', 'b', 'c', 'd'], ['d', 'a', 'b', 'c'])).toEqual(['d'])
  })

  it('is both of two neighbours that changed places, or the one of them in hand', () => {
    expect(blocksToReveal(['a', 'b', 'c'], ['b', 'a', 'c'])).toEqual(['b', 'a'])
    expect(blocksToReveal(['a', 'b', 'c'], ['b', 'a', 'c'], (block) => block === 'a')).toEqual(['a'])
    // One in hand that is neither of them tells nothing.
    expect(blocksToReveal(['a', 'b', 'c'], ['b', 'a', 'c'], (block) => block === 'c')).toEqual(['b', 'a'])
  })

  it('is nothing for an order that more than one block changed', () => {
    expect(blocksToReveal(['a', 'b', 'c', 'd'], ['d', 'c', 'b', 'a'])).toEqual([])
  })
})

describe('blockSwappedIn', () => {
  it('is the block that took another\'s place, the ones after it drawn anew with it', () => {
    expect(blockSwappedIn(['a', 'b', 'c'], ['a', 'x', 'c 2'])).toBe('x')
    expect(blockSwappedIn(['a'], ['x'])).toBe('x')
    expect(blockSwappedIn(['a', 'b', 'c'], ['x', 'b 2', 'c 2'])).toBe('x')
  })

  it('is none where more came than went, or fewer, or nothing came', () => {
    expect(blockSwappedIn(['a', 'b'], ['a', 'b', 'c'])).toBeUndefined()
    expect(blockSwappedIn(['a', 'b', 'c'], ['a', 'x'])).toBeUndefined()
    expect(blockSwappedIn(['a', 'b'], ['b', 'a'])).toBeUndefined()
    expect(blockSwappedIn(['a', 'b'], ['a', 'b'])).toBeUndefined()
  })
})

describe('useRevealAdded', () => {
  const rect = (left: number, right: number) => ({ left, right, top: 0, bottom: 100, width: right - left, height: 100, x: left, y: 0, toJSON: () => ({}) })

  /** A bar from 240 to 1280 on a channel, with a chain in it, and a piece that can be edited. */
  function setup(away = false) {
    const bar = document.createElement('div')
    bar.dataset.chain = 'instrument'
    bar.hidden = away
    const chain = document.createElement('div')
    bar.append(chain)
    document.body.append(bar)
    let box = rect(240, 1280)
    bar.getBoundingClientRect = () => box
    const sized: (() => void)[] = []
    vi.stubGlobal(
      'ResizeObserver',
      class {
        constructor(private readonly heard: () => void) {}
        observe() {
          sized.push(this.heard)
        }
        disconnect() {
          sized.splice(0)
        }
      },
    )
    const heard = new Set<(edit?: Edit) => void>()
    const edits = {
      onChange: (listener: (edit?: Edit) => void) => {
        heard.add(listener)
        return () => void heard.delete(listener)
      },
    }
    const hook = renderHook(() => useRevealAdded({ current: bar }, edits))
    const block = (left: number, right: number) => {
      const item = document.createElement('div')
      item.className = 'lm-chain__item'
      item.getBoundingClientRect = () => rect(left, right)
      return item
    }
    // A MutationObserver hears of a change in a microtask.
    const settle = () => new Promise<void>((done) => setTimeout(done, 0))
    return {
      bar,
      chain,
      block,
      settle,
      hook,
      /** The piece is edited: what the bar does next shows it. An effect is added, unless another operation is named. */
      edit: (type = 'device.add') => heard.forEach((listener) => listener({ entry: { op: { type } } })),
      listening: () => heard.size,
      resize: (left: number, right: number) => {
        box = rect(left, right)
        sized.forEach((entry) => entry())
      },
    }
  }

  it('scrolls to a block added past the bar’s right edge', async () => {
    const { bar, chain, block, settle, edit } = setup()
    edit()
    chain.append(block(1900, 2150))
    await settle()
    expect(bar.scrollLeft).toBe(878)
  })

  it('finds the block inside what was added with it', async () => {
    const { bar, chain, block, settle, edit } = setup()
    const wrap = document.createElement('div')
    wrap.append(block(1200, 1450))
    edit()
    chain.append(wrap)
    await settle()
    expect(bar.scrollLeft).toBe(178)
  })

  it('stays where it is for a block that is in sight, and for what is no block', async () => {
    const { bar, chain, block, settle, edit } = setup()
    bar.scrollLeft = 40
    edit()
    chain.append(block(600, 850))
    chain.append(document.createElement('span'))
    await settle()
    expect(bar.scrollLeft).toBe(40)
  })

  it('stays where it is for blocks that come with no edit of the piece: the bar being drawn', async () => {
    // The page opening on a piece with one effect, or the chain coming back from under the mix.
    const { bar, chain, block, settle } = setup()
    chain.append(block(1900, 2150))
    await settle()
    expect(bar.scrollLeft).toBe(0)
  })

  it('stays where it is when several come at once: a chain loaded whole', async () => {
    const { bar, chain, block, settle, edit } = setup()
    edit()
    chain.append(block(1300, 1550), block(1560, 1810))
    await settle()
    expect(bar.scrollLeft).toBe(0)
  })

  it('shows the new effect when the ones after it are taken down first and put up again with it', async () => {
    // As on the master, where a new effect goes in front of the limiter.
    const { bar, chain, block, settle, edit } = setup()
    const limiter = block(800, 1090)
    chain.append(block(300, 550), limiter)
    await settle()
    edit()
    limiter.remove()
    await settle()
    chain.append(block(1300, 1550), block(1560, 1850))
    await settle()
    // The new one, not the limiter after it.
    expect(bar.scrollLeft).toBe(278)
  })

  it('shows the effect a swap put in, or its undo put back, when it is out of sight', async () => {
    // A swap takes the effect and all after it down, and puts them up again a moment later.
    const { bar, chain, block, settle, edit } = setup()
    const old = [block(-800, -510), block(-500, -210), block(300, 590)]
    chain.append(...old)
    await settle()
    edit('device.replace')
    old.forEach((item) => item.remove())
    await settle()
    chain.append(block(-800, -510), block(-500, -210), block(300, 590))
    await settle()
    // The first of them, where the swap was.
    expect(bar.scrollLeft).toBe(-1048)
  })

  it('stays where it is when another channel comes up after a swap that changed nothing in the bar', async () => {
    const { bar, chain, block, settle, edit } = setup()
    const old = [block(-800, -510), block(-500, -210), block(300, 590)]
    chain.append(...old)
    await settle()
    // A swap on a chain that is not the one in the bar: the agent's, or an undo.
    edit('device.replace')
    bar.dataset.chain = 'master'
    await settle()
    // The other channel's blocks, as many as went.
    old.forEach((item) => item.remove())
    await settle()
    chain.append(block(-800, -510), block(-500, -210), block(300, 590))
    await settle()
    expect(bar.scrollLeft).toBe(0)
  })

  it('stays where it is for a swap that is in sight', async () => {
    const { bar, chain, block, settle, edit } = setup()
    const old = block(300, 590)
    chain.append(old)
    await settle()
    bar.scrollLeft = 40
    edit('device.replace')
    old.remove()
    await settle()
    chain.append(block(300, 590))
    await settle()
    expect(bar.scrollLeft).toBe(40)
  })

  it('stays where it is when as many blocks come as went after an edit that is no swap', async () => {
    // A chain loaded whole over one as long.
    const { bar, chain, block, settle, edit } = setup()
    const old = [block(-800, -510), block(300, 590)]
    chain.append(...old)
    await settle()
    edit('chain.load')
    old.forEach((item) => item.remove())
    await settle()
    chain.append(block(-800, -510), block(300, 590))
    await settle()
    expect(bar.scrollLeft).toBe(0)
  })

  it('shows a swap once: blocks that change places with nothing new after it are not the swap', async () => {
    const { bar, chain, block, settle, edit } = setup()
    const old = block(300, 590)
    chain.append(old)
    await settle()
    edit('device.replace')
    old.remove()
    await settle()
    const put = block(300, 590)
    chain.append(put)
    await settle()
    // Another edit right after: a chain loaded whole over the one effect.
    edit('chain.load')
    put.remove()
    await settle()
    chain.append(block(-800, -510))
    await settle()
    expect(bar.scrollLeft).toBe(0)
  })

  it('shows an effect added while the chain was under the mix, when the chain is drawn again', async () => {
    const { bar, chain, block, settle, edit } = setup()
    chain.append(block(300, 550), block(560, 810))
    await settle()
    // To the mix: the bar is put away and its blocks are not drawn.
    bar.hidden = true
    chain.replaceChildren()
    await settle()
    // Added from the browser, which turns the bar back to the chain: three blocks, all of them new.
    edit()
    bar.hidden = false
    chain.append(block(300, 550), block(560, 810), block(1900, 2150))
    await settle()
    expect(bar.scrollLeft).toBe(878)
  })

  it('shows an effect added while the page was still on the mix it opens with', async () => {
    // The chain was never drawn: the whole of it comes up with the new effect.
    const { bar, chain, block, settle, edit } = setup(true)
    edit()
    bar.hidden = false
    chain.append(block(300, 550), block(1900, 2150))
    await settle()
    expect(bar.scrollLeft).toBe(878)
  })

  it('shows an effect added to a channel that came up under the mix', async () => {
    const { bar, chain, block, settle, edit } = setup()
    chain.append(block(300, 550))
    await settle()
    bar.hidden = true
    chain.replaceChildren()
    await settle()
    // Another channel is picked while the mix shows: none of its blocks are drawn.
    bar.dataset.chain = 'master'
    await settle()
    edit()
    bar.hidden = false
    chain.append(block(300, 550), block(1900, 2150))
    await settle()
    expect(bar.scrollLeft).toBe(878)
  })

  it('stays where it is when a chain is first drawn right after an edit of another kind: a fader moved in the mix', async () => {
    const { bar, chain, block, settle, edit } = setup(true)
    edit('strip.set')
    bar.hidden = false
    chain.append(block(300, 550), block(1900, 2150))
    await settle()
    expect(bar.scrollLeft).toBe(0)
  })

  it('shows an effect of a chain never drawn that took its time to make: the bar turns to the chain once it is there', async () => {
    const { bar, chain, block, settle, edit } = setup(true)
    edit()
    const then = performance.now()
    vi.spyOn(performance, 'now').mockReturnValue(then + 2000)
    bar.hidden = false
    chain.append(block(300, 550), block(1900, 2150))
    await settle()
    expect(bar.scrollLeft).toBe(878)
  })

  it('stays where it is when a chain is first drawn long after an effect was added somewhere', async () => {
    const { bar, chain, block, settle, edit } = setup(true)
    edit()
    const then = performance.now()
    vi.spyOn(performance, 'now').mockReturnValue(then + 60_000)
    bar.hidden = false
    chain.append(block(300, 550), block(1900, 2150))
    await settle()
    expect(bar.scrollLeft).toBe(0)
  })

  it('shows the first effect of a chain that was opened with none, the page having started on the mix', async () => {
    const { bar, chain, block, settle, edit } = setup(true)
    // The chain is opened by hand and has no effects: nothing is drawn, and nothing is waited for.
    bar.hidden = false
    await settle()
    edit()
    chain.append(block(1900, 2150))
    await settle()
    expect(bar.scrollLeft).toBe(878)
  })

  it('tells an effect put in the middle of a chain that was opened by hand from the mix it started on', async () => {
    const { bar, chain, block, settle, edit } = setup(true)
    bar.hidden = false
    const first = block(300, 550)
    const last = block(1900, 2150)
    chain.append(first, last)
    await settle()
    edit()
    first.after(block(2200, 2450))
    await settle()
    // The new one, not the chain's last.
    expect(bar.scrollLeft).toBe(1178)
  })

  it('shows the first effect of a chain with none that was opened right after an effect went onto another', async () => {
    const { bar, chain, block, settle, edit } = setup(true)
    edit()
    bar.hidden = false
    await settle()
    // No block came with it. Long after, the chain gets its first effect.
    const then = performance.now()
    vi.spyOn(performance, 'now').mockReturnValue(then + 60_000)
    edit()
    chain.append(block(1900, 2150))
    await settle()
    expect(bar.scrollLeft).toBe(878)
  })

  it('shows the first effect of a chain that went under the mix with none and came back', async () => {
    const { bar, chain, block, settle, edit } = setup()
    bar.hidden = true
    await settle()
    bar.hidden = false
    await settle()
    edit()
    chain.append(block(1900, 2150))
    await settle()
    expect(bar.scrollLeft).toBe(878)
  })

  it('shows the one in front of the limiter when that chain is the master\'s', async () => {
    const { bar, chain, block, settle, edit } = setup()
    const limiter = (left: number, right: number) => {
      const item = block(left, right)
      const cell = document.createElement('button')
      cell.dataset.effectSwap = 'limiter'
      item.append(cell)
      return item
    }
    chain.append(block(300, 550), limiter(560, 850))
    await settle()
    bar.hidden = true
    chain.replaceChildren()
    await settle()
    edit()
    bar.hidden = false
    chain.append(block(300, 550), block(1300, 1550), limiter(1560, 1850))
    await settle()
    expect(bar.scrollLeft).toBe(278)
  })

  it('stays where it is when the chain comes back from under the mix as it went', async () => {
    const { bar, chain, block, settle, edit } = setup()
    chain.append(block(1900, 2150))
    await settle()
    // A fader of the mix is moved: an edit, and none of this chain.
    bar.hidden = true
    chain.replaceChildren()
    await settle()
    edit()
    bar.hidden = false
    chain.append(block(1900, 2150))
    await settle()
    expect(bar.scrollLeft).toBe(0)
    // And one more with no edit of the piece is the bar being drawn.
    bar.hidden = true
    chain.replaceChildren()
    await settle()
    vi.spyOn(performance, 'now').mockReturnValue(performance.now() + 60_000)
    bar.hidden = false
    chain.append(block(300, 550), block(1900, 2150))
    await settle()
    expect(bar.scrollLeft).toBe(0)
  })

  it('stays where it is when another chain comes up', async () => {
    const { bar, chain, block, settle, edit } = setup()
    edit()
    bar.dataset.chain = 'master'
    chain.append(block(1900, 2150))
    await settle()
    expect(bar.scrollLeft).toBe(0)
    // The next one added to that chain is shown.
    edit()
    chain.append(block(1900, 2150))
    await settle()
    expect(bar.scrollLeft).toBe(878)
  })

  it('follows a block that is moved to another place in its chain', async () => {
    const { bar, chain, block, settle, edit } = setup()
    const first = block(1900, 2150)
    chain.append(first, block(300, 550), block(560, 810))
    await settle()
    edit()
    chain.append(first)
    await settle()
    expect(bar.scrollLeft).toBe(878)
  })

  it('shows the one in hand of two neighbours that changed places', async () => {
    const { bar, chain, block, settle, edit } = setup()
    const moved = block(1300, 1590)
    const plate = document.createElement('div')
    plate.className = 'lm-plate lm-plate--held'
    moved.append(plate)
    const other = block(1000, 1290)
    chain.append(moved, other)
    await settle()
    edit()
    chain.append(moved)
    await settle()
    // The one a finger pressed, whole: 1590 to the bar's 1272.
    expect(bar.scrollLeft).toBe(318)
  })

  it('shows a moved plate that is in hand and wider than the bar by its end, where its tools are', async () => {
    const { bar, chain, block, settle, resize, edit } = setup()
    // A phone: the bar is 288 wide, a plate 290.
    resize(0, 288)
    const moved = block(0, 290)
    const plate = document.createElement('div')
    plate.className = 'lm-plate lm-plate--held'
    moved.append(plate)
    const other = block(300, 590)
    chain.append(moved, other)
    await settle()
    edit()
    // Moved later: it stands where the other one stood.
    moved.getBoundingClientRect = () => rect(300, 590)
    chain.append(moved)
    await settle()
    // Its right edge 8 px inside the bar's: 590 to 280.
    expect(bar.scrollLeft).toBe(310)
  })

  it('shows an added block that is wider than the bar from its start', async () => {
    const { bar, chain, block, settle, resize, edit } = setup()
    resize(0, 288)
    chain.append(block(0, 290))
    await settle()
    edit()
    chain.append(block(300, 590))
    await settle()
    expect(bar.scrollLeft).toBe(292)
  })

  it('shows a block added while the bar had no width once the bar has one', async () => {
    const { bar, chain, block, settle, resize, edit } = setup()
    resize(0, 0)
    edit()
    chain.append(block(1900, 2150))
    await settle()
    expect(bar.scrollLeft).toBe(0)
    resize(240, 1280)
    expect(bar.scrollLeft).toBe(878)
    // Once: a later change of size moves nothing.
    bar.scrollLeft = 0
    resize(240, 1000)
    expect(bar.scrollLeft).toBe(0)
  })

  it('forgets a block that left the chain before the bar had a width', async () => {
    const { bar, chain, block, settle, resize, edit } = setup()
    resize(0, 0)
    const gone = block(1900, 2150)
    edit()
    chain.append(gone)
    await settle()
    gone.remove()
    resize(240, 1280)
    expect(bar.scrollLeft).toBe(0)
  })

  it('lets go of the bar and of the piece when the strip goes', async () => {
    const { bar, chain, block, settle, hook, edit, listening } = setup()
    expect(listening()).toBe(1)
    hook.unmount()
    expect(listening()).toBe(0)
    edit()
    chain.append(block(1900, 2150))
    await settle()
    expect(bar.scrollLeft).toBe(0)
  })

  it('does nothing where there is no piece to hear of', async () => {
    const bar = document.createElement('div')
    document.body.append(bar)
    bar.getBoundingClientRect = () => rect(240, 1280)
    renderHook(() => useRevealAdded({ current: bar }, null))
    const item = document.createElement('div')
    item.className = 'lm-chain__item'
    item.getBoundingClientRect = () => rect(1900, 2150)
    bar.append(item)
    await new Promise<void>((done) => setTimeout(done, 0))
    expect(bar.scrollLeft).toBe(0)
  })
})
