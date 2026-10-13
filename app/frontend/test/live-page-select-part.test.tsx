// @vitest-environment jsdom
//
// The whole page and a part of a stroke: a drag from the open field, or with
// Shift along a stroke, selects the time between two places on the strokes it
// crosses, and Copy, Cut, Paste, Delete, Duplicate, Split, Crop, Mute,
// Reverse, the arrows and a drag then work on that part alone. With no part
// and several strokes selected the same keys and the drag are about all of
// them together.
//
// The rules are in pages/live/stroke-range.test.ts and the keys in
// keymap.test.ts. What is read here is the piece the page keeps in the
// browser.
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

/**
 * Three strokes of one 10 s sound, each 4 s of it and two rows deep: `a` from 2 s on the top rows, `b` from 4 s on
 * rows 8 and 9, and `c` by itself from 20 s on the top rows.
 */
const THREE = [testStroke('a', 2), testStroke('b', 4, { row: 8 }), testStroke('c', 20)]

// The field is 800 px wide for its 32 s: 25 px a second, and a row is 20 px.
const FIELD = { width: 800, height: 24 * ROW_PX }
const PX = 25
const MOUSE = { pointerType: 'mouse', pointerId: 1, button: 0, buttons: 1 }
/** The middle of the top two rows, where `a` and `c` lie; of rows 8 and 9, where `b` lies; and a row with no stroke on it. */
const TOP = ROW_PX
const LOW = 9 * ROW_PX
const OPEN = 5 * ROW_PX + 10

describe('the page and a part of a stroke', () => {
  beforeEach(() => {
    vi.stubGlobal('ResizeObserver', NothingToObserve)
    vi.stubGlobal('CompressionStream', undefined)
    Object.assign(HTMLElement.prototype, {
      setPointerCapture: () => {},
      releasePointerCapture: () => {},
      hasPointerCapture: () => false,
    })
    // jsdom lays nothing out: the field and the ruler over it are 800 px wide for 32 s, the field 24 rows of 20 px
    // tall, and a stroke is where its own style puts it.
    vi.spyOn(HTMLElement.prototype, 'clientWidth', 'get').mockReturnValue(FIELD.width)
    vi.spyOn(HTMLElement.prototype, 'clientHeight', 'get').mockReturnValue(FIELD.height)
    vi.spyOn(HTMLElement.prototype, 'getBoundingClientRect').mockImplementation(function (this: HTMLElement) {
      const px = (value: string) => Number.parseFloat(value) || 0
      const box = ['timeline-view', 'timeline-surface', 'timeline-ruler'].includes(this.dataset.testid ?? '')
        ? { left: 0, top: 0, ...FIELD }
        : this.dataset.region
          ? { left: px(this.style.left), top: px(this.style.top), width: px(this.style.width), height: px(this.style.height) }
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

  const all = (testid: string) => [...document.querySelectorAll<HTMLElement>(`[data-testid="${testid}"]`)]
  const clips = () => all('timeline-clip')
  const surface = () => document.querySelector<HTMLElement>('[data-testid="timeline-surface"]')!
  const drawn = (id: string) => {
    const clip = clips().find((each) => each.dataset.region === id)
    if (!clip) throw new Error(`no stroke ${id} on the field`)
    return clip
  }
  const onField = () => clips().map((clip) => clip.dataset.region!)
  const lit = () => clips().filter((clip) => clip.classList.contains('lm-stroke--selected')).map((clip) => clip.dataset.region!).sort()
  /** The strokes the selected part is tinted on. */
  const tinted = () => all('range-part').filter((each) => each.dataset.draft === undefined).map((each) => each.dataset.of!).sort()
  const says = () => document.body.textContent ?? ''

  const at = (sec: number, y: number, keys: { shiftKey?: boolean; ctrlKey?: boolean; altKey?: boolean } = {}) => ({
    ...MOUSE,
    ...keys,
    clientX: sec * PX,
    clientY: y,
  })
  /** A press at one place, dragged to another and let go there: on a stroke, or on the open field. */
  const drag = (
    on: () => HTMLElement,
    from: [sec: number, y: number],
    to: [sec: number, y: number],
    keys: { shiftKey?: boolean; ctrlKey?: boolean; altKey?: boolean } = {},
    midway?: () => void,
  ) =>
    (async () => {
      await act(async () => {
        fireEvent.pointerDown(on(), at(from[0], from[1], keys))
        fireEvent.pointerMove(surface(), at((from[0] + to[0]) / 2, (from[1] + to[1]) / 2, keys))
        fireEvent.pointerMove(surface(), at(to[0], to[1], keys))
      })
      // What the field shows before the pointer lifts.
      midway?.()
      await act(async () => void fireEvent.pointerUp(surface(), { ...at(to[0], to[1], keys), buttons: 0 }))
    })()
  /** A press let go where it came down. */
  const click = (on: () => HTMLElement, sec: number, y: number, keys: { shiftKey?: boolean } = {}) =>
    act(async () => {
      fireEvent.pointerDown(on(), at(sec, y, keys))
      fireEvent.pointerUp(on(), { ...at(sec, y, keys), buttons: 0 })
    })
  const key = (init: KeyboardEventInit) => act(async () => void fireEvent.keyDown(window, init))
  const mod = (letter: string, more: KeyboardEventInit = {}) => key({ key: letter, code: `Key${letter.toUpperCase()}`, metaKey: true, ...more })
  const undo = () => mod('z')
  const redo = () => mod('z', { shiftKey: true })
  /** A click on the ruler puts the playhead there, and leaves the selection as it is. */
  const playheadTo = (sec: number) =>
    act(async () => void fireEvent.click(document.querySelector('[data-testid="timeline-ruler"]')!, { clientX: sec * PX, clientY: 5 }))

  /** The strokes of the piece the browser keeps, once the page has saved what it holds, in the order they play. */
  async function kept(): Promise<SampleRegion[]> {
    await act(async () => void (await new Promise((resolve) => setTimeout(resolve, SAVE_DELAY_MS + 200))))
    const score = readStoredArrangement(window.localStorage)
    if (!score) throw new Error('the browser keeps no piece')
    const read = new Arrangement()
    read.adopt(score)
    return [...read.strokes].sort((a, b) => a.startSec - b.startSec || a.row - b.row)
  }
  /** Each stroke as who it is, where it starts, how long it is and where in its sound it starts. */
  const places = async () => (await kept()).map((stroke) => [stroke.id.length === 1 ? stroke.id : 'new', stroke.startSec, stroke.durationSec, stroke.offsetSec])
  const WHOLE = [
    ['a', 2, 4, 0],
    ['b', 4, 4, 0],
    ['c', 20, 4, 0],
  ]

  async function open() {
    render(<Live samples={[]} />)
    await until(() => expect([...onField()].sort()).toEqual(['a', 'b', 'c']), 8000)
  }
  /** Shift and a drag along `c`, from 21 to 23 s: the middle two seconds of it are the part. */
  async function partOfC() {
    await drag(() => drawn('c'), [21, TOP], [23, TOP], { shiftKey: true })
    await until(() => expect(tinted()).toEqual(['c']))
  }

  it('selects the part of every stroke a box from the open field crosses, and Delete takes that part off', async () => {
    await open()
    // From 1 s on the top row, before `a` starts, down to 5 s on the rows of `b`: it crosses `a` up to 5 s and the first second of `b`.
    let whileDragged: string[] = []
    await drag(surface, [1, 10], [5, LOW], {}, () => {
      whileDragged = all('range-part').map((each) => each.dataset.of!).sort()
    })
    // What is drawn while it is dragged is what letting go selects.
    expect(whileDragged).toEqual(['a', 'b'])
    await until(() => expect(tinted()).toEqual(['a', 'b']))
    expect(all('range-box')).toHaveLength(0)
    expect(lit()).toEqual(['a', 'b'])

    await key({ key: 'Delete', code: 'Delete' })
    await until(() => expect(tinted()).toEqual([]))
    // Each stroke keeps what lay after the part, on the part of the sound it played there, and keeps its id.
    expect(await places()).toEqual([
      ['a', 5, 1, 3],
      ['b', 5, 3, 1],
      ['c', 20, 4, 0],
    ])
    expect(lit()).toEqual([])

    await undo()
    expect(await places()).toEqual(WHOLE)
    await redo()
    expect((await places())[0]).toEqual(['a', 5, 1, 3])
  }, 60_000)

  it('selects the strokes, and no part, where the box takes in all of each', async () => {
    await open()
    await drag(surface, [1, OPEN], [9, 10])
    await until(() => expect(lit()).toEqual(['a']))
    expect(tinted()).toEqual([])
    // Delete is then about the stroke.
    await key({ key: 'Delete', code: 'Delete' })
    await until(() => expect([...onField()].sort()).toEqual(['b', 'c']))
  }, 60_000)

  it('selects a part of one stroke with Shift and a drag along it, and copies, pastes, duplicates and crops it', async () => {
    await open()
    await partOfC()
    expect(lit()).toEqual(['c'])

    // Copy leaves the stroke whole; pasted at 28 s it is two seconds of the sound from one second in.
    await mod('c')
    await playheadTo(28)
    await mod('v')
    await until(() => expect(onField()).toHaveLength(4))
    expect(await places()).toEqual([...WHOLE, ['new', 28, 2, 1]])
    // The pasted part is the part selected.
    const pasted = onField().find((id) => id.length > 1)!
    expect(tinted()).toEqual([pasted])
    await undo()
    await until(() => expect(onField()).toHaveLength(3))

    // Duplicate lays the part again right after itself, in place of what the stroke had there.
    await partOfC()
    await mod('d')
    await until(() => expect(says()).not.toBe(''))
    await until(() => expect(onField()).toHaveLength(4))
    expect(await places()).toEqual([
      ['a', 2, 4, 0],
      ['b', 4, 4, 0],
      ['c', 20, 3, 0],
      ['new', 23, 2, 1],
    ])
    await undo()
    expect(await places()).toEqual(WHOLE)

    // Crop keeps the part and takes the rest of the stroke away; the stroke is still `c`.
    await partOfC()
    await mod('J', { shiftKey: true })
    await until(() => expect(says()).toContain('Cropped to 2 s of "Rain".'))
    expect(await places()).toEqual([
      ['a', 2, 4, 0],
      ['b', 4, 4, 0],
      ['c', 21, 2, 1],
    ])
    await undo()
    expect(await places()).toEqual(WHOLE)
  }, 90_000)

  it('cuts, mutes, reverses and splits the part alone', async () => {
    await open()
    await partOfC()
    // Cut: the part is copied and comes off, and the stroke is left with a gap.
    await mod('x')
    await until(() => expect(onField()).toHaveLength(4))
    expect(await places()).toEqual([
      ['a', 2, 4, 0],
      ['b', 4, 4, 0],
      ['c', 20, 1, 0],
      ['new', 23, 1, 3],
    ])
    // And paste puts it back where the playhead is.
    await playheadTo(21)
    await mod('v')
    await until(() => expect(onField()).toHaveLength(5))
    expect((await places()).slice(2)).toEqual([
      ['c', 20, 1, 0],
      ['new', 21, 2, 1],
      ['new', 23, 1, 3],
    ])
    await undo()
    await undo()
    expect(await places()).toEqual(WHOLE)

    // Mute: three pieces end to end, and only the middle one is muted.
    await partOfC()
    await key({ key: '0', code: 'Digit0' })
    await until(() => expect(says()).toContain('Muted 2 s of "Rain".'))
    expect((await kept()).slice(2).map((stroke) => [stroke.startSec, stroke.durationSec, stroke.muted])).toEqual([
      [20, 1, false],
      [21, 2, true],
      [23, 1, false],
    ])
    // The pieces between the ends are still the part: the key again unmutes them.
    await key({ key: '0', code: 'Digit0' })
    await until(() => expect(says()).toContain('Unmuted 2 s of "Rain".'))
    expect((await kept()).every((stroke) => !stroke.muted)).toBe(true)
    await undo()
    await undo()
    expect(await places()).toEqual(WHOLE)

    // Reverse: the middle piece plays the other way, the two beside it as they did.
    await partOfC()
    await key({ key: 'r', code: 'KeyR' })
    await until(() => expect(says()).toContain('Reversed 2 s of "Rain".'))
    expect((await kept()).slice(2).map((stroke) => [stroke.startSec, stroke.durationSec, stroke.reversed])).toEqual([
      [20, 1, false],
      [21, 2, true],
      [23, 1, false],
    ])
    await undo()
    expect(await places()).toEqual(WHOLE)

    // Split: a cut at each end of the part, and nothing taken off.
    await partOfC()
    await mod('e')
    await until(() => expect(onField()).toHaveLength(5))
    expect((await places()).slice(2)).toEqual([
      ['c', 20, 1, 0],
      ['new', 21, 2, 1],
      ['new', 23, 1, 3],
    ])
  }, 120_000)

  it('moves the end of the part with Shift and an arrow or a click, nudges it with the arrows, and lets go of it on Escape', async () => {
    await open()
    await partOfC()
    // Crop says how long the part is: the end goes a step further, and back.
    await key({ key: 'ArrowRight', code: 'ArrowRight', shiftKey: true })
    await mod('J', { shiftKey: true })
    expect((await places())[2]).toEqual(['c', 21, 2.5, 1])
    await undo()
    expect(await places()).toEqual(WHOLE)

    // Shift and a click before the part moves its start there.
    await partOfC()
    await click(() => drawn('c'), 20.5, TOP, { shiftKey: true })
    await mod('J', { shiftKey: true })
    expect((await places())[2]).toEqual(['c', 20.5, 2.5, 0.5])
    await undo()
    expect(await places()).toEqual(WHOLE)

    // An arrow carries the part a step: it comes out of the stroke and lands half a second on.
    await partOfC()
    await key({ key: 'ArrowRight', code: 'ArrowRight' })
    await until(() => expect(onField()).toHaveLength(5))
    expect((await places()).slice(2)).toEqual([
      ['c', 20, 1, 0],
      ['new', 21.5, 2, 1],
      ['new', 23.5, 0.5, 3.5],
    ])
    await undo()
    expect(await places()).toEqual(WHOLE)

    // Escape lets go of the part and leaves its stroke selected: Delete is then about the stroke.
    await partOfC()
    await key({ key: 'Escape', code: 'Escape' })
    await until(() => expect(tinted()).toEqual([]))
    expect(lit()).toEqual(['c'])
    await key({ key: 'Delete', code: 'Delete' })
    await until(() => expect([...onField()].sort()).toEqual(['a', 'b']))
  }, 120_000)

  it('lets go of the part when an undo moves its stroke from under it', async () => {
    await open()
    // The first two seconds of `c`: the piece that is carried keeps the id of `c`.
    await drag(() => drawn('c'), [20, TOP], [22, TOP], { shiftKey: true })
    await until(() => expect(tinted()).toEqual(['c']))
    await key({ key: 'ArrowRight', code: 'ArrowRight' })
    await until(() => expect(onField()).toHaveLength(4))
    expect(tinted()).toEqual(['c'])
    // Undone, `c` is whole from 20 s again: the part, which was half a second on, is not left lying over other audio.
    await undo()
    await until(() => expect(onField()).toHaveLength(3))
    expect(tinted()).toEqual([])
    expect(lit()).toEqual(['c'])
    expect(await places()).toEqual(WHOLE)
    // It is let go of for good: done again, the piece is carried and no part is selected.
    await redo()
    await until(() => expect(onField()).toHaveLength(4))
    expect(tinted()).toEqual([])
    await undo()
    await until(() => expect(onField()).toHaveLength(3))
    // Delete is then about the stroke, as with no part.
    await key({ key: 'Delete', code: 'Delete' })
    await until(() => expect([...onField()].sort()).toEqual(['a', 'b']))
  }, 60_000)

  it('takes Shift and a press that slips a few pixels for a click: the stroke joins the selection, and no part is made', async () => {
    await open()
    await click(() => drawn('a'), 3, TOP)
    await until(() => expect(lit()).toEqual(['a']))
    // 4 px along `b` with Shift held, and Alt so no snap takes the slip up: under what a drag is.
    await drag(() => drawn('b'), [5, LOW], [5 + 4 / PX, LOW], { shiftKey: true, altKey: true })
    await until(() => expect(lit()).toEqual(['a', 'b']))
    expect(tinted()).toEqual([])
    // The same again lets it go, when the pointer lifts and not before.
    await act(async () => void fireEvent.pointerDown(drawn('b'), at(5, LOW, { shiftKey: true })))
    expect(lit()).toEqual(['a', 'b'])
    await act(async () => void fireEvent.pointerUp(surface(), { ...at(5, LOW, { shiftKey: true }), buttons: 0 }))
    await until(() => expect(lit()).toEqual(['a']))
    // A drag that comes to less of the stroke than a stroke can be (40 ms along it, 8 px down) is a click too.
    await drag(() => drawn('b'), [5, LOW], [5.04, LOW + 8], { shiftKey: true, altKey: true })
    await until(() => expect(lit()).toEqual(['a', 'b']))
    expect(tinted()).toEqual([])
    expect(await places()).toEqual(WHOLE)
  }, 60_000)

  it('on a Mac takes Ctrl and a press for the menu: it selects no part and carries none', async () => {
    vi.spyOn(window.navigator, 'userAgent', 'get').mockReturnValue('Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7)')
    await open()
    await partOfC()
    // Inside the part, where a plain drag carries it.
    let ghosts = 0
    await drag(() => drawn('c'), [22, TOP], [26, TOP], { ctrlKey: true }, () => {
      ghosts = all('range-ghost').length
    })
    expect(ghosts).toBe(0)
    // From the open field, where a plain drag draws a box.
    let drafts = 0
    await drag(surface, [1, OPEN], [6, LOW], { ctrlKey: true }, () => {
      drafts = all('range-part').filter((each) => each.dataset.draft !== undefined).length
    })
    expect(drafts).toBe(0)
    expect(await places()).toEqual(WHOLE)

    // On a stroke of the part the press changes no selection: the menu that follows is the menu of the part.
    await partOfC()
    await act(async () => {
      fireEvent.pointerDown(drawn('c'), at(22, TOP, { ctrlKey: true }))
      fireEvent(
        drawn('c'),
        new PointerEvent('contextmenu', { bubbles: true, cancelable: true, button: 0, ctrlKey: true, pointerId: 1, pointerType: 'mouse', clientX: 22 * PX, clientY: TOP }),
      )
    })
    await until(() => expect(document.querySelector('[data-testid="stroke-menu-crop"]')?.textContent).toContain('Crop to the part'))
    expect(tinted()).toEqual(['c'])
  }, 60_000)

  it('carries the part out of its stroke by a drag from inside it, and a copy with the copy key held', async () => {
    await open()
    await partOfC()
    // Pressed inside the part and dragged four seconds on: while it is carried the field shows where it would land, and nothing has moved.
    let ghosts: Array<string | undefined> = []
    let during = 0
    await drag(() => drawn('c'), [22, TOP], [26, TOP], {}, () => {
      ghosts = all('range-ghost').map((each) => each.dataset.copy)
      during = onField().length
    })
    expect(ghosts).toEqual([undefined])
    expect(during).toBe(3)
    await until(() => expect(says()).toContain('Moved 2 s of "Rain".'))
    expect(all('range-ghost')).toHaveLength(0)
    expect((await places()).slice(2)).toEqual([
      ['c', 20, 1, 0],
      ['new', 23, 1, 3],
      ['new', 25, 2, 1],
    ])
    // What was carried is still the part selected, where it landed.
    expect(tinted()).toHaveLength(1)
    // One step of undo.
    await undo()
    expect(await places()).toEqual(WHOLE)

    // With the copy key the stroke stays whole and a copy of the part lands.
    await partOfC()
    await drag(() => drawn('c'), [22, TOP], [26, TOP], { ctrlKey: true }, () => {
      ghosts = all('range-ghost').map((each) => each.dataset.copy)
    })
    expect(ghosts).toEqual([''])
    await until(() => expect(says()).toContain('Copied 2 s of "Rain".'))
    expect(await places()).toEqual([...WHOLE, ['new', 25, 2, 1]])
    await undo()
    expect(await places()).toEqual(WHOLE)

    // A drag that ends where it began changes nothing, and leaves nothing to undo.
    await partOfC()
    await drag(() => drawn('c'), [22, TOP], [22, TOP + 2])
    expect(await places()).toEqual(WHOLE)
  }, 120_000)

  it('has the part in the menu of a stroke it lies on', async () => {
    await open()
    await partOfC()
    await act(async () => {
      fireEvent(
        drawn('c'),
        new PointerEvent('contextmenu', { bubbles: true, cancelable: true, button: 2, pointerId: 1, pointerType: 'mouse', clientX: 22 * PX, clientY: TOP }),
      )
    })
    const row = (name: string) => document.querySelector<HTMLButtonElement>(`[data-testid="stroke-menu-${name}"]`)
    await until(() => expect(row('crop')).not.toBeNull())
    expect(row('crop')!.textContent).toContain('Crop to the part')
    for (const name of ['duplicate-part', 'copy-part', 'cut-part']) expect(row(name), name).not.toBeNull()
    await act(async () => void fireEvent.click(row('crop')!))
    await until(() => expect(says()).toContain('Cropped to 2 s of "Rain".'))
    expect((await places())[2]).toEqual(['c', 21, 2, 1])
  }, 60_000)

  it('says a part of one stroke is not merged, and why Crop does nothing with no part selected', async () => {
    await open()
    await partOfC()
    await mod('j')
    await until(() => expect(says()).toContain('Merge makes one stroke of two or more: a part of one stroke is a stroke of its own once it is split or cropped.'))
    expect(await places()).toEqual(WHOLE)
    // With no part selected Mod+Shift+J is not the app's key: nothing is said and nothing is cropped.
    await key({ key: 'Escape', code: 'Escape' })
    await until(() => expect(tinted()).toEqual([]))
    await mod('J', { shiftKey: true })
    expect(says()).not.toContain('Cropped')
    expect(await places()).toEqual(WHOLE)
  }, 60_000)

  it('moves, nudges, copies and duplicates several selected strokes together', async () => {
    await open()
    await click(() => drawn('a'), 3, TOP)
    await click(() => drawn('b'), 5, LOW, { shiftKey: true })
    expect(lit()).toEqual(['a', 'b'])

    // A drag on one of them moves both, two seconds on.
    await drag(() => drawn('a'), [4, TOP], [6, TOP])
    expect((await places()).slice(0, 2)).toEqual([['a', 4, 4, 0], ['b', 6, 4, 0]])
    expect(lit()).toEqual(['a', 'b'])
    await undo()
    expect(await places()).toEqual(WHOLE)

    // An arrow nudges both a step.
    await key({ key: 'ArrowRight', code: 'ArrowRight' })
    expect((await places()).slice(0, 2)).toEqual([['a', 2.5, 4, 0], ['b', 4.5, 4, 0]])
    await undo()
    expect(await places()).toEqual(WHOLE)

    // Copy and paste lays both down at the playhead, as far from each other as they were.
    await mod('c')
    await playheadTo(10)
    await mod('v')
    await until(() => expect(onField()).toHaveLength(5))
    expect(await places()).toEqual([
      ['a', 2, 4, 0],
      ['b', 4, 4, 0],
      ['new', 10, 4, 0],
      ['new', 12, 4, 0],
      ['c', 20, 4, 0],
    ])
    await undo()
    expect(await places()).toEqual(WHOLE)

    // Duplicate lays both down again after the last of them.
    await click(() => drawn('a'), 3, TOP)
    await click(() => drawn('b'), 5, LOW, { shiftKey: true })
    await mod('d')
    await until(() => expect(onField()).toHaveLength(5))
    expect((await places()).slice(2, 4)).toEqual([
      ['new', 8, 4, 0],
      ['new', 10, 4, 0],
    ])
  }, 120_000)
})
