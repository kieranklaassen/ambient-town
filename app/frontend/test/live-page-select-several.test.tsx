// @vitest-environment jsdom
//
// The whole page with several strokes selected: Shift and a press on the
// field adds a stroke, Mod+A selects them all, and the keys that were about
// the one selected stroke (0 to mute, R to reverse, Delete) are then about
// every one of them, each as one step of undo. Mod+J with one stroke selected
// says how a second is selected. In a piece read by BPM, Mod+U puts every one
// of them on the grid.
//
// The field's own part of this is in stroke-select-several.test.tsx, the menu
// in stroke-menu-merge.test.tsx and the merge in use-stroke-merge.test.ts.
// What is read here is the piece the page keeps in the browser.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { act, cleanup, fireEvent, render, waitFor } from '@testing-library/react'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

import { DEFAULT_SIGNATURE, setFieldTime } from '@/audio/tempo'
import { Arrangement } from '@/pages/live/arrangement'
import { SAVE_DELAY_MS, readStoredArrangement, storeArrangement } from '@/pages/live/arrangement-storage'
import Live from '@/pages/live/index'
import { MERGE_NEEDS_TWO } from '@/pages/live/stroke-merge'
import { ROW_PX, type SampleRegion } from '@/pages/live/timeline-model'
import { testStroke } from '@/station/piece-testing'

vi.mock('@/audio/instrument-processor?worker&url', () => ({ default: '/instrument-processor.js' }))
vi.mock('@/audio/take-recorder-processor?worker&url', () => ({ default: '/take-recorder-processor.js' }))
vi.mock('@/audio/engine.wasm?url', () => ({ default: '/engine.wasm' }))
vi.mock('@inertiajs/react', () => import('../../../standalone/inertia-stub'))

/** What the page reads of its surroundings that jsdom does not have. */
class NothingToObserve {
  observe() {}
  unobserve() {}
  disconnect() {}
}

const until = (holds: () => void, timeout = 4000) => waitFor(holds, { timeout, interval: 20 })

/** Three strokes of one sound, clear of each other. */
const THREE = [testStroke('a', 2), testStroke('b', 10), testStroke('c', 20)]

const FIELD = { width: 800, height: 24 * ROW_PX }
const MOUSE = { pointerType: 'mouse', pointerId: 1, button: 0, buttons: 1 }

describe('the page with several strokes selected', () => {
  beforeEach(() => {
    vi.stubGlobal('ResizeObserver', NothingToObserve)
    vi.stubGlobal('CompressionStream', undefined)
    Object.assign(HTMLElement.prototype, {
      setPointerCapture: () => {},
      releasePointerCapture: () => {},
      hasPointerCapture: () => false,
    })
    // jsdom lays nothing out: the field is 800 px wide for its 32 s, and 24 rows of 20 px tall.
    vi.spyOn(HTMLElement.prototype, 'clientWidth', 'get').mockReturnValue(FIELD.width)
    vi.spyOn(HTMLElement.prototype, 'clientHeight', 'get').mockReturnValue(FIELD.height)
    vi.spyOn(HTMLElement.prototype, 'getBoundingClientRect').mockImplementation(function (this: HTMLElement) {
      const box =
        this.dataset.testid === 'timeline-view' || this.dataset.testid === 'timeline-surface'
          ? { left: 0, top: 0, ...FIELD }
          : { left: 0, top: 0, width: 0, height: 0 }
      return { ...box, right: box.left + box.width, bottom: box.top + box.height } as DOMRect
    })
    // The browser kept a piece with the three strokes on its field.
    const kept = new Arrangement()
    kept.ensureSound({ sampleId: 7, name: 'Rain', url: '/rain.wav', colour: 1 })
    kept.commit(THREE, 'Paint')
    storeArrangement(window.localStorage, kept.serialize())
  })

  afterEach(() => {
    cleanup()
    window.localStorage.clear()
    window.sessionStorage.clear()
    vi.unstubAllGlobals()
    vi.restoreAllMocks()
  })

  const clips = () => [...document.querySelectorAll<HTMLElement>('[data-testid="timeline-clip"]')]
  const drawn = (id: string) => {
    const clip = clips().find((each) => each.dataset.region === id)
    if (!clip) throw new Error(`no stroke ${id} on the field`)
    return clip
  }
  const onField = () => clips().map((clip) => clip.dataset.region)
  const lit = () => clips().filter((clip) => clip.classList.contains('lm-stroke--selected')).map((clip) => clip.dataset.region)
  const muted = () => clips().filter((clip) => clip.classList.contains('lm-stroke--muted')).map((clip) => clip.dataset.region)

  /** Shift and a press on a stroke, let go where it came down. */
  const shiftClick = (id: string) =>
    act(async () => {
      fireEvent.pointerDown(drawn(id), { ...MOUSE, shiftKey: true, clientX: 10, clientY: 10 })
      fireEvent.pointerUp(drawn(id), { ...MOUSE, buttons: 0, shiftKey: true, clientX: 10, clientY: 10 })
    })
  const key = (init: KeyboardEventInit) => act(async () => void fireEvent.keyDown(window, init))

  /** The strokes of the piece the browser keeps, once the page has saved what it holds. */
  async function kept(): Promise<readonly SampleRegion[]> {
    await act(async () => void (await new Promise((resolve) => setTimeout(resolve, SAVE_DELAY_MS + 200))))
    const score = readStoredArrangement(window.localStorage)
    if (!score) throw new Error('the browser keeps no piece')
    const read = new Arrangement()
    read.adopt(score)
    return read.strokes
  }

  async function open() {
    render(<Live samples={[]} />)
    await until(() => expect(onField()).toEqual(['a', 'b', 'c']), 8000)
  }

  it('adds strokes with Shift, and mutes, reverses and deletes all of them, each as one step of undo', async () => {
    await open()
    expect(lit()).toEqual([])
    await shiftClick('a')
    await shiftClick('c')
    expect(lit()).toEqual(['a', 'c'])

    // 0 mutes the two, and leaves the third.
    await key({ key: '0', code: 'Digit0' })
    expect(muted()).toEqual(['a', 'c'])
    expect(lit()).toEqual(['a', 'c'])
    // One step: undo has both sounding again.
    await key({ key: 'z', code: 'KeyZ', metaKey: true })
    expect(muted()).toEqual([])
    await key({ key: 'z', code: 'KeyZ', metaKey: true, shiftKey: true })
    expect(muted()).toEqual(['a', 'c'])
    // 0 again unmutes the two together.
    await key({ key: '0', code: 'Digit0' })
    expect(muted()).toEqual([])

    // R turns each of the two round.
    await key({ key: 'r', code: 'KeyR' })
    expect((await kept()).map((stroke) => [stroke.id, stroke.reversed === true])).toEqual([
      ['a', true],
      ['b', false],
      ['c', true],
    ])
    await key({ key: 'z', code: 'KeyZ', metaKey: true })
    expect((await kept()).some((stroke) => stroke.reversed)).toBe(false)

    // Delete takes both off the field, and undo puts both back.
    await key({ key: 'Delete', code: 'Delete' })
    expect(onField()).toEqual(['b'])
    expect(lit()).toEqual([])
    await key({ key: 'z', code: 'KeyZ', metaKey: true })
    expect([...onField()].sort()).toEqual(['a', 'b', 'c'])
  }, 60_000)

  it('goes by the stroke that was right-clicked, of several selected, and keeps them all selected', async () => {
    await open()
    // `a` is muted by itself, then `c` is added: `c` is the one picked last, and it sounds.
    await shiftClick('a')
    await key({ key: '0', code: 'Digit0' })
    expect(muted()).toEqual(['a'])
    await shiftClick('c')
    expect(lit()).toEqual(['a', 'c'])

    // The menu of `a`, which is muted: it unmutes, and says so of both.
    await act(async () => {
      fireEvent(
        drawn('a'),
        new PointerEvent('contextmenu', { bubbles: true, cancelable: true, button: 2, pointerId: 1, pointerType: 'mouse', clientX: 60, clientY: 130 }),
      )
    })
    const row = (id: string) => document.querySelector<HTMLButtonElement>(`[data-testid="stroke-menu-${id}"]`)!
    await until(() => expect(row('mute')).not.toBeNull())
    expect(lit()).toEqual(['a', 'c'])
    expect(row('mute').textContent).toContain('Unmute 2 strokes')
    expect(row('merge').textContent).toContain('Merge 2 strokes')
    expect(row('merge').disabled).toBe(false)
    await act(async () => void fireEvent.click(row('mute')))
    // Both sound: what the row said is what it did.
    expect(muted()).toEqual([])
    expect(lit()).toEqual(['a', 'c'])

    // And the key now goes by `a` as well, the stroke that was pressed: both are muted together.
    await key({ key: '0', code: 'Digit0' })
    expect(muted()).toEqual(['a', 'c'])
  }, 60_000)

  it('goes by the stroke picked before when the one picked last leaves the field under an undo', async () => {
    await open()
    // A copy of `a` is laid, and then `a` is picked with it: the copy first, `a` last.
    await shiftClick('a')
    await key({ key: 'd', code: 'KeyD', metaKey: true })
    await until(() => expect(onField()).toHaveLength(4))
    const copy = onField().find((id) => !['a', 'b', 'c'].includes(id!))!
    expect(lit()).toEqual([copy])
    await shiftClick('a')
    // The copy is taken out and put back, so it is the one picked last.
    await shiftClick(copy)
    await shiftClick(copy)
    expect([...lit()].sort()).toEqual(['a', copy].sort())

    // Undo takes the copy off the field. `a` is still selected, and is now the one stroke the page is about:
    await key({ key: 'z', code: 'KeyZ', metaKey: true })
    await until(() => expect(onField()).toHaveLength(3))
    expect(lit()).toEqual(['a'])
    // Copy and Paste are about it, as they are about a stroke selected by itself.
    await key({ key: 'c', code: 'KeyC', metaKey: true })
    await key({ key: 'v', code: 'KeyV', metaKey: true })
    await until(() => expect(onField()).toHaveLength(4))
  }, 60_000)

  it('selects every stroke on Mod+A, and lets one go again with Shift', async () => {
    await open()
    await key({ key: 'a', code: 'KeyA', metaKey: true })
    expect(lit()).toEqual(['a', 'b', 'c'])
    await shiftClick('b')
    expect(lit()).toEqual(['a', 'c'])
    await key({ key: 'Delete', code: 'Delete' })
    expect(onField()).toEqual(['b'])
  }, 60_000)

  it('says how to select a second stroke where Mod+J finds one', async () => {
    await open()
    await shiftClick('b')
    expect(lit()).toEqual(['b'])
    await key({ key: 'j', code: 'KeyJ', metaKey: true })
    await until(() => expect(document.body.textContent).toContain(MERGE_NEEDS_TWO))
    expect(onField()).toEqual(['a', 'b', 'c'])
  }, 60_000)

  it('puts every selected stroke on the grid with Mod+U, in a piece read by BPM, as one step of undo', async () => {
    // The browser kept a piece read by BPM, with its strokes a little off the beat: a beat is half a second.
    const piece = new Arrangement()
    piece.ensureSound({ sampleId: 7, name: 'Rain', url: '/rain.wav', colour: 1 })
    piece.commit([testStroke('a', 2.1), testStroke('b', 10.2), testStroke('c', 20.2)], 'Paint')
    piece.setTimeBase('bpm')
    storeArrangement(window.localStorage, piece.serialize())
    try {
      await open()
      await shiftClick('a')
      await shiftClick('c')
      expect(lit()).toEqual(['a', 'c'])
      const places = async () => (await kept()).map((stroke) => [stroke.id, stroke.startSec, stroke.durationSec])

      await key({ key: 'u', code: 'KeyU', metaKey: true })
      // The two selected are on the beat, start and end; the third stays where it was.
      expect(await places()).toEqual([
        ['a', 2, 4],
        ['b', 10.2, 4],
        ['c', 20, 4],
      ])
      expect(lit()).toEqual(['a', 'c'])
      // One step: undo has both back off the beat.
      await key({ key: 'z', code: 'KeyZ', metaKey: true })
      expect(await places()).toEqual([
        ['a', 2.1, 4],
        ['b', 10.2, 4],
        ['c', 20.2, 4],
      ])

      // The menu of one of them says it of both, and does it to both.
      await act(async () => {
        fireEvent(
          drawn('a'),
          new PointerEvent('contextmenu', { bubbles: true, cancelable: true, button: 2, pointerId: 1, pointerType: 'mouse', clientX: 60, clientY: 130 }),
        )
      })
      const row = () => document.querySelector<HTMLButtonElement>('[data-testid="stroke-menu-quantize"]')!
      await until(() => expect(row()).not.toBeNull())
      expect(row().textContent).toContain('Quantize 2 strokes')
      expect(row().disabled).toBe(false)
      await act(async () => void fireEvent.click(row()))
      expect((await places()).map(([id, startSec]) => [id, startSec])).toEqual([
        ['a', 2],
        ['b', 10.2],
        ['c', 20],
      ])
    } finally {
      // How a piece is read is the field's own, outside any one page: the next test's piece is read by time.
      setFieldTime('time', DEFAULT_SIGNATURE)
    }
  }, 60_000)
})
