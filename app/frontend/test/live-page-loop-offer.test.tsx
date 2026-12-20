// @vitest-environment jsdom
//
// The whole page with a sound dropped on a loop it is longer than: a window
// in the middle of the dimmed page asks, Extend the loop makes the piece hold
// the whole sound in one undo step, Keep the loop, Esc and a press on the
// dimmed page leave it cut, and a sound that fits is not asked about. The
// keys are the window's while it asks. In focus mode it is the same window.
// The sums are in pages/live/loop-offer.test.ts and the window alone in
// loop-offer-window.test.tsx.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { act, cleanup, fireEvent, render, waitFor } from '@testing-library/react'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

import { FACTORY_SAMPLES, timedDurationSec, type FactorySample } from '@/audio/factory-sounds'
import { DEFAULT_SIGNATURE, setFieldTime } from '@/audio/tempo'
import { Arrangement } from '@/pages/live/arrangement'
import { SAVE_DELAY_MS, readStoredArrangement, storeArrangement } from '@/pages/live/arrangement-storage'
import Live from '@/pages/live/index'
import { SAMPLE_DRAG_MIME, serializeSampleDrag } from '@/pages/live/sample-drag'
import { ROW_PX } from '@/pages/live/timeline-model'
import { FOCUS_STORAGE_KEY, storeSwitch } from '@/pages/live/workstation-layout'

import { undescribedControls } from './info-coverage'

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

const until = (holds: () => void, timeout = 8000) => waitFor(holds, { timeout, interval: 20 })

/** A screen with room for the browser, the bars and the field. */
const SCREEN = { width: 1440, height: 900 }
/** The field as the drop reads it: 800 px wide for the whole loop, 24 rows of 20 px. */
const FIELD = { left: 0, top: 0, width: 800, height: 24 * ROW_PX }

/** The piece the browser kept: empty, two bars of four at 120, so four seconds. */
const BARS = 2
const BPM = 120
const LOOP_SEC = 4

/** A sound that keeps time: its length is known from its recipe, with nothing decoded. */
const timed = (sample: FactorySample) => (sample.sound.bpm === undefined ? undefined : timedDurationSec(sample.id, BPM))
/** One longer than the loop, and one that fits in it. */
const LONG = FACTORY_SAMPLES.find((sample) => (timed(sample) ?? 0) > LOOP_SEC + 1)!
const SHORT = FACTORY_SAMPLES.find((sample) => (timed(sample) ?? Infinity) <= LOOP_SEC)!
const LONG_SEC = timed(LONG)!
/** The first whole bar that holds the long sound from the start of the piece. */
const TO_BARS = Math.ceil(LONG_SEC / 2 - 1e-6)

describe('the page with a sound dropped on a loop it is longer than', () => {
  beforeEach(() => {
    vi.stubGlobal('ResizeObserver', NothingToObserve)
    vi.stubGlobal('CompressionStream', undefined)
    Object.assign(HTMLElement.prototype, {
      setPointerCapture: () => {},
      releasePointerCapture: () => {},
      hasPointerCapture: () => false,
    })
    // jsdom lays nothing out: every element says the screen's size, and the field its own box.
    vi.spyOn(HTMLElement.prototype, 'clientWidth', 'get').mockReturnValue(SCREEN.width)
    vi.spyOn(HTMLElement.prototype, 'clientHeight', 'get').mockReturnValue(SCREEN.height)
    vi.spyOn(HTMLElement.prototype, 'getBoundingClientRect').mockImplementation(function (this: HTMLElement) {
      const box =
        this.dataset.testid === 'timeline-view' || this.dataset.testid === 'timeline-surface'
          ? FIELD
          : { left: 0, top: 0, width: 0, height: 0 }
      return { ...box, right: box.left + box.width, bottom: box.top + box.height } as DOMRect
    })
  })

  afterEach(() => {
    cleanup()
    window.localStorage.clear()
    window.sessionStorage.clear()
    vi.unstubAllGlobals()
    vi.restoreAllMocks()
    setFieldTime('time', DEFAULT_SIGNATURE)
  })

  const one = <T extends HTMLElement = HTMLElement>(testId: string) => document.querySelector<T>(`[data-testid="${testId}"]`)
  const clips = () => [...document.querySelectorAll<HTMLElement>('[data-testid="timeline-clip"]')]
  /** What each stroke on the field says of itself: its sound, where it starts and how long it is. */
  const onField = () => clips().map((clip) => clip.getAttribute('title'))
  const says = (sample: FactorySample, startSec: number, durationSec: number) =>
    `${sample.name} @ ${startSec.toFixed(2)}s · ${durationSec.toFixed(2)}s`

  async function open(focus = false) {
    // Said either way: where nothing is kept, a screen that is touched starts in focus mode.
    storeSwitch(window.localStorage, FOCUS_STORAGE_KEY, focus)
    const piece = new Arrangement()
    piece.setTempo(BPM)
    piece.setBars(BARS)
    storeArrangement(window.localStorage, piece.serialize())
    render(<Live samples={[]} />)
    await until(() => expect(one('timeline-surface')).not.toBeNull())
    expect(await bars()).toBe(BARS)
  }

  /** A sound of the browser let go on the field at a time, in its top rows. */
  async function drop(sample: FactorySample, atSec = 0) {
    const dataTransfer = {
      dropEffect: 'none',
      types: [SAMPLE_DRAG_MIME],
      getData: (type: string) =>
        type === SAMPLE_DRAG_MIME ? serializeSampleDrag({ sampleId: sample.id, name: sample.name, url: sample.url }) : '',
    }
    // jsdom has no DragEvent with a pointer: a mouse event of the same name carries one.
    const event = new MouseEvent('drop', {
      bubbles: true,
      cancelable: true,
      clientX: FIELD.left + (atSec / LOOP_SEC) * FIELD.width,
      clientY: FIELD.top + 30,
    })
    Object.defineProperty(event, 'dataTransfer', { value: dataTransfer })
    await act(async () => void one('timeline-surface')!.dispatchEvent(event))
  }

  /** How many bars the piece the browser keeps has, once the page has saved what it holds. */
  async function bars(): Promise<number> {
    await act(async () => void (await new Promise((resolve) => setTimeout(resolve, SAVE_DELAY_MS + 200))))
    const score = readStoredArrangement(window.localStorage)
    if (!score) throw new Error('the browser keeps no piece')
    const read = new Arrangement()
    read.adopt(score)
    return read.bars
  }

  const key = (init: KeyboardEventInit) => act(async () => void fireEvent.keyDown(window, init))

  it('has a sound that keeps time and is longer than the loop to drop, and one that fits', () => {
    expect(LONG_SEC).toBeGreaterThan(LOOP_SEC + 1)
    expect(timed(SHORT)).toBeLessThanOrEqual(LOOP_SEC)
    expect(TO_BARS).toBeGreaterThan(BARS)
  })

  it('asks in a window in the middle of the page, and Extend the loop makes the piece hold the whole sound in one undo step', async () => {
    await open()
    expect(one('loop-offer')).toBeNull()
    await drop(LONG)
    // Cut at the end of the loop, as a drop always was.
    await until(() => expect(onField()).toEqual([says(LONG, 0, LOOP_SEC)]))
    await until(() => expect(one('loop-offer')).not.toBeNull())
    const asks = one('loop-offer')!
    expect(asks.getAttribute('role')).toBe('dialog')
    expect(asks.querySelector('h2')!.textContent).toBe(`${LONG.name} is longer than the loop`)
    // A window over the dimmed page, and no longer a line on the field's foot or among the top bar's notes.
    expect(asks.parentElement).toBe(one('loop-offer-backdrop'))
    expect(asks.closest('.al-field-offer')).toBeNull()
    expect(one('top-bar')!.contains(asks)).toBe(false)
    expect(document.querySelectorAll('[data-testid="loop-offer"]')).toHaveLength(1)
    expect(one('loop-offer-extend')!.dataset.bars).toBe(String(TO_BARS))
    // The window has the keyboard, and Enter is its lit answer.
    expect(document.activeElement).toBe(asks)
    expect(one('loop-offer-extend')!.className.split(' ')).toContain('al-panel__action--main')
    expect(undescribedControls(one('loop-offer-backdrop')!.parentElement!)).toEqual([])

    await act(async () => void fireEvent.keyDown(asks, { key: 'Enter', code: 'Enter' }))
    await until(() => expect(one('loop-offer')).toBeNull())
    expect(onField()).toEqual([says(LONG, 0, LONG_SEC)])
    expect(await bars()).toBe(TO_BARS)

    // One step back: the piece and the stroke as the drop left them, and it is not asked about again.
    await key({ key: 'z', code: 'KeyZ', ctrlKey: true })
    await until(() => expect(onField()).toEqual([says(LONG, 0, LOOP_SEC)]))
    expect(await bars()).toBe(BARS)
    expect(one('loop-offer')).toBeNull()
  })

  it('leaves the piece and the stroke as they are on Keep the loop', async () => {
    await open()
    await drop(LONG, 2)
    await until(() => expect(one('loop-offer')).not.toBeNull())
    expect(onField()).toEqual([says(LONG, 2, LOOP_SEC - 2)])
    // From half way along, the piece that holds it is longer by the two seconds before it.
    expect(one('loop-offer-extend')!.dataset.bars).toBe(String(Math.ceil((2 + LONG_SEC) / 2 - 1e-6)))
    await act(async () => void fireEvent.click(one('loop-offer-keep')!))
    await until(() => expect(one('loop-offer')).toBeNull())
    expect(onField()).toEqual([says(LONG, 2, LOOP_SEC - 2)])
    expect(await bars()).toBe(BARS)
  })

  it('asks nothing for a sound that fits in the loop', async () => {
    await open()
    await drop(SHORT)
    await until(() => expect(onField()).toHaveLength(1))
    expect(one('loop-offer')).toBeNull()
  })

  it('has the keys while it asks, and keeps the loop on Esc', async () => {
    await open()
    await drop(LONG)
    await until(() => expect(one('loop-offer')).not.toBeNull())
    // The stroke that was dropped is selected, and Delete would take it off the field: not while the window asks.
    await key({ key: 'Delete', code: 'Delete' })
    expect(onField()).toEqual([says(LONG, 0, LOOP_SEC)])
    expect(one('loop-offer')).not.toBeNull()
    await key({ key: 'Escape', code: 'Escape' })
    await until(() => expect(one('loop-offer')).toBeNull())
    expect(onField()).toEqual([says(LONG, 0, LOOP_SEC)])
    expect(await bars()).toBe(BARS)
    // The keys are the page's again.
    await key({ key: 'Delete', code: 'Delete' })
    await until(() => expect(onField()).toEqual([]))
  })

  it('keeps the loop on a press on the dimmed page', async () => {
    await open()
    await drop(LONG)
    await until(() => expect(one('loop-offer')).not.toBeNull())
    const page = one('loop-offer-backdrop')!
    await act(async () => {
      fireEvent.pointerDown(page)
      fireEvent.click(page)
    })
    await until(() => expect(one('loop-offer')).toBeNull())
    expect(onField()).toEqual([says(LONG, 0, LOOP_SEC)])
    expect(await bars()).toBe(BARS)
  })

  it('asks in the same window in focus mode', async () => {
    await open(true)
    await drop(LONG)
    await until(() => expect(one('loop-offer')).not.toBeNull())
    const asks = one('loop-offer')!
    expect(document.querySelectorAll('[data-testid="loop-offer"]')).toHaveLength(1)
    expect(asks.parentElement).toBe(one('loop-offer-backdrop'))
    expect(one('focus-strip')!.contains(asks)).toBe(false)
    expect(undescribedControls(one('loop-offer-backdrop')!.parentElement!)).toEqual([])
    await act(async () => void fireEvent.click(one('loop-offer-extend')!))
    await until(() => expect(one('loop-offer')).toBeNull())
    expect(onField()).toEqual([says(LONG, 0, LONG_SEC)])
    expect(await bars()).toBe(TO_BARS)
  })
})
