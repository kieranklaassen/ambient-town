// @vitest-environment jsdom
//
// The whole page and Split: Mod+E cuts at the playhead, the strokes selected
// or with none selected every stroke it lies on, as one step of undo; a
// right-click on a stroke has Split here, which cuts under the pointer; and
// a cut that finds nothing says why in a line that passes.
//
// The rules are in pages/live/stroke-split.test.ts, the cut itself in
// timeline-clips.test.ts and the menu's row in stroke-menu-split.test.tsx.
// What is read here is the piece the page keeps in the browser.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { act, cleanup, fireEvent, render, waitFor } from '@testing-library/react'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

import { Arrangement } from '@/pages/live/arrangement'
import { SAVE_DELAY_MS, readStoredArrangement, storeArrangement } from '@/pages/live/arrangement-storage'
import Live from '@/pages/live/index'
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

/** Three strokes of one 10 s sound, each 4 s of it: `a` and `b` over each other from 2 and 4 s, `c` by itself from 20 s. */
const THREE = [testStroke('a', 2), testStroke('b', 4, { row: 8 }), testStroke('c', 20)]

// The field is 800 px wide for its 32 s: 25 px a second.
const FIELD = { width: 800, height: 24 * ROW_PX }
const MOUSE = { pointerType: 'mouse', pointerId: 1, button: 0, buttons: 1 }

describe('the page and Split', () => {
  beforeEach(() => {
    vi.stubGlobal('ResizeObserver', NothingToObserve)
    vi.stubGlobal('CompressionStream', undefined)
    Object.assign(HTMLElement.prototype, {
      setPointerCapture: () => {},
      releasePointerCapture: () => {},
      hasPointerCapture: () => false,
    })
    // jsdom lays nothing out: the field and the ruler over it are 800 px wide for 32 s, and the field 24 rows of 20 px tall.
    vi.spyOn(HTMLElement.prototype, 'clientWidth', 'get').mockReturnValue(FIELD.width)
    vi.spyOn(HTMLElement.prototype, 'clientHeight', 'get').mockReturnValue(FIELD.height)
    vi.spyOn(HTMLElement.prototype, 'getBoundingClientRect').mockImplementation(function (this: HTMLElement) {
      const box = ['timeline-view', 'timeline-surface', 'timeline-ruler'].includes(this.dataset.testid ?? '')
        ? { left: 0, top: 0, ...FIELD }
        : { left: 0, top: 0, width: 0, height: 0 }
      return { ...box, right: box.left + box.width, bottom: box.top + box.height } as DOMRect
    })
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
  const onField = () => clips().map((clip) => clip.dataset.region!)
  const lit = () => clips().filter((clip) => clip.classList.contains('lm-stroke--selected')).map((clip) => clip.dataset.region!)
  const says = () => document.body.textContent ?? ''

  /** A press on a stroke, let go where it came down: it is the one stroke selected. */
  const click = (id: string) =>
    act(async () => {
      fireEvent.pointerDown(drawn(id), { ...MOUSE, clientX: 10, clientY: 10 })
      fireEvent.pointerUp(drawn(id), { ...MOUSE, buttons: 0, clientX: 10, clientY: 10 })
    })
  const key = (init: KeyboardEventInit) => act(async () => void fireEvent.keyDown(window, init))
  const split = () => key({ key: 'e', code: 'KeyE', metaKey: true })
  const undo = () => key({ key: 'z', code: 'KeyZ', metaKey: true })
  const redo = () => key({ key: 'z', code: 'KeyZ', metaKey: true, shiftKey: true })
  /** A click on the ruler puts the playhead there, and leaves the selection as it is. */
  const playheadTo = (sec: number) =>
    act(async () => void fireEvent.click(document.querySelector('[data-testid="timeline-ruler"]')!, { clientX: sec * 25, clientY: 5 }))

  /** The strokes of the piece the browser keeps, once the page has saved what it holds, in the order they play. */
  async function kept(): Promise<SampleRegion[]> {
    await act(async () => void (await new Promise((resolve) => setTimeout(resolve, SAVE_DELAY_MS + 200))))
    const score = readStoredArrangement(window.localStorage)
    if (!score) throw new Error('the browser keeps no piece')
    const read = new Arrangement()
    read.adopt(score)
    return [...read.strokes].sort((a, b) => a.startSec - b.startSec || a.row - b.row)
  }
  const places = async () => (await kept()).map((stroke) => [stroke.id.length === 1 ? stroke.id : 'new', stroke.startSec, stroke.durationSec, stroke.offsetSec])

  async function open() {
    render(<Live samples={[]} />)
    await until(() => expect([...onField()].sort()).toEqual(['a', 'b', 'c']), 8000)
  }

  it('cuts every stroke under the playhead with none selected, as one step of undo, and selects none of them', async () => {
    await open()
    // At the start of the piece no stroke lies under the playhead, and the line says how to put it on one.
    await split()
    await until(() => expect(says()).toContain('No stroke lies under the playhead. A click on the ruler over a stroke puts it there.'))
    expect(onField()).toHaveLength(3)

    // 5 s is on `a` (2 to 6 s) and on `b` (4 to 8 s), which lie on other rows.
    await playheadTo(5)
    await split()
    await until(() => expect(onField()).toHaveLength(5))
    expect(says()).toContain('2 strokes are split at the playhead.')
    // No stroke was selected, and none is: the arrows still move the playhead.
    expect(lit()).toEqual([])
    // Each is two pieces end to end, the second on the part of the sound the stroke had there.
    expect(await places()).toEqual([
      ['a', 2, 3, 0],
      ['b', 4, 1, 0],
      ['new', 5, 1, 3],
      ['new', 5, 3, 1],
      ['c', 20, 4, 0],
    ])

    // One step: undo has the three strokes again, and redo the five.
    await undo()
    await until(() => expect([...onField()].sort()).toEqual(['a', 'b', 'c']))
    expect((await places()).map(([id, , durationSec]) => [id, durationSec])).toEqual([['a', 4], ['b', 4], ['c', 4]])
    await redo()
    await until(() => expect(onField()).toHaveLength(5))

    // At the cut itself there is nothing more to cut: the place only touches the pieces.
    await split()
    await until(() => expect(says()).toContain('No stroke lies under the playhead.'))
    expect(onField()).toHaveLength(5)
  }, 60_000)

  it('cuts only the selected stroke, of two under the playhead, and selects the part after the cut', async () => {
    await open()
    await click('a')
    expect(lit()).toEqual(['a'])
    await playheadTo(5)
    expect(lit()).toEqual(['a'])
    await split()
    await until(() => expect(onField()).toHaveLength(4))
    expect(says()).toContain('"Rain" is split at the playhead.')
    // `b` lies under the playhead too, and was not selected: it is whole.
    expect(await places()).toEqual([
      ['a', 2, 3, 0],
      ['b', 4, 4, 0],
      ['new', 5, 1, 3],
      ['c', 20, 4, 0],
    ])
    // What is selected is the piece after the cut: Delete takes off what was cut away.
    const after = onField().find((id) => id.length > 1)!
    expect(lit()).toEqual([after])
    await key({ key: 'Delete', code: 'Delete' })
    await until(() => expect([...onField()].sort()).toEqual(['a', 'b', 'c']))
    expect((await places())[0]).toEqual(['a', 2, 3, 0])
  }, 60_000)

  it('says the playhead is not on the selected stroke, and cuts nothing', async () => {
    await open()
    await click('c')
    await playheadTo(5)
    await split()
    await until(() => expect(says()).toContain('The playhead is not on the selected stroke.'))
    expect([...onField()].sort()).toEqual(['a', 'b', 'c'])
    // Nothing for undo to take back: the three strokes are as they were.
    await undo()
    expect((await places()).map(([id, , durationSec]) => [id, durationSec])).toEqual([['a', 4], ['b', 4], ['c', 4]])
  }, 60_000)

  it('cuts under the pointer from the stroke\'s menu, wherever the playhead is', async () => {
    await open()
    // 550 px along is 22 s, 2 s into `c`.
    await act(async () => {
      fireEvent(
        drawn('c'),
        new PointerEvent('contextmenu', { bubbles: true, cancelable: true, button: 2, pointerId: 1, pointerType: 'mouse', clientX: 550, clientY: 130 }),
      )
    })
    const row = () => document.querySelector<HTMLButtonElement>('[data-testid="stroke-menu-split"]')!
    await until(() => expect(row()).not.toBeNull())
    expect(row().textContent).toContain('Split here')
    await act(async () => void fireEvent.click(row()))
    await until(() => expect(onField()).toHaveLength(4))
    expect(says()).toContain('"Rain" is split at that place.')
    expect((await places()).slice(2)).toEqual([
      ['c', 20, 2, 0],
      ['new', 22, 2, 2],
    ])
    // The right-click selected `c`, so the piece after the cut is what is selected now.
    expect(lit()).toEqual([onField().find((id) => id.length > 1)!])
  }, 60_000)
})
