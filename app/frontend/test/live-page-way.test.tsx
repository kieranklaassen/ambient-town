// @vitest-environment jsdom
//
// The whole page and the way a stroke is played: a press on a way in the
// stroke's menu sets it as one step of undo, once the audio of its different
// passes was asked for; a newer press takes the place of an older one, which
// leaves no step; a way whose audio cannot be made, or whose stroke changed
// meanwhile, sets nothing and a line says which. Again and another one chord
// keep the way and count its passes anew, taking it off in the same step
// where fewer than two are left. Find opens the menu on its Way part. On a
// remote the press is the main station's to carry out.
//
// The rules are in pages/live/stroke-ways.test.ts and the menu's cells in
// stroke-menu-ways.test.tsx. What is read here is the piece the page keeps in
// the browser, the stroke as the field draws it, and the line that passes.
// jsdom has no audio, so no engine starts: the audio of a pass is asked for
// and taken as made, and the tests hold or fail that ask where the page asks
// for it. Which sounds, ways and variants the cases are about is read from
// the model as the tests start, so that a change to the library moves them.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import type { Clip, Score } from '@kieranklaassen/live-mix'
import { act, cleanup, fireEvent, render, waitFor } from '@testing-library/react'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

import { createTestHost, memoryStorage, type TestHost } from '@/agent/testing'
import { FACTORY_SAMPLES } from '@/audio/factory-sounds'
import { factoryShift } from '@/audio/generated-sounds'
import type { LiveEngine } from '@/audio/live-engine'
import { LIVE_MIX_REF } from '@/audio/render-stamp'
import type { SoundLook } from '@/audio/sound-look'
import { DEFAULT_BARS, DEFAULT_BPM, setFieldBars, setFieldTempo } from '@/audio/tempo'
import { Arrangement } from '@/pages/live/arrangement'
import { SAVE_DELAY_MS, readStoredArrangement, storeArrangement } from '@/pages/live/arrangement-storage'
import { leaveMenuPartsOpen } from '@/pages/live/context-menu'
import Live from '@/pages/live/index'
import { DEFAULT_CHORD_PASSES, chordChoices, chordsLine, strokeAudioIds } from '@/pages/live/stroke-chords'
import { stayOf } from '@/pages/live/stroke-passes'
import { DEFAULT_VARY, strokesVariedAgain } from '@/pages/live/stroke-variants'
import {
  MAX_WAY_PASSES,
  strokeWayToJson,
  strokesGivenWay,
  strokesRecounted,
  wayChordsRefusal,
  wayLine,
  wayName,
  wayPassWord,
  wayPassesInUse,
  wayPlaces,
  waySentence,
  waysOffered,
  type WayChoice,
  type WayOff,
} from '@/pages/live/stroke-ways'
import { passesDiffer } from '@/pages/live/timeline-clip'
import { ROW_PX, createSampleRegion, type SampleRegion } from '@/pages/live/timeline-model'
import { createValueStore } from '@/pages/live/value-store'
import { Station } from '@/station/station'
import { STATION_CHOICE_KEY, STATION_PAGE_KEY } from '@/station/station-storage'
import { createTestLine, type TestLine } from '@/station/testing'

// The menu's parts, as a person leaves them who has opened each of them once.
beforeEach(() => leaveMenuPartsOpen(['chords', 'way', 'randomize', 'passes']))

vi.mock('@/audio/instrument-processor?worker&url', () => ({ default: '/instrument-processor.js' }))
vi.mock('@/audio/take-recorder-processor?worker&url', () => ({ default: '/take-recorder-processor.js' }))
vi.mock('@/audio/engine.wasm?url', () => ({ default: '/engine.wasm' }))
vi.mock('@inertiajs/react', () => import('../../../standalone/inertia-stub'))

/** What the page is watched doing, and the one thing about it a test holds: the audio of a pass as it is asked for. */
const seen = vi.hoisted(() => ({
  /** The arrangement the page holds: its history is read from it. */
  piece: null as Arrangement | null,
  /** What went to the main station, in order: the tool and what it was called with. */
  sent: [] as { tool: string; args: Record<string, unknown> }[],
  /** The passes of ways whose audio the page asked for, in order. */
  asked: [] as number[],
  /** Stands between the page and the audio of a pass: what it gives is waited for, and a rejection is audio that cannot be made. */
  making: null as (() => Promise<void>) | null,
}))

// The page's own arrangement, as its hook hands it over.
vi.mock('@/pages/live/use-arrangement', async (original) => {
  const real = await original<typeof import('@/pages/live/use-arrangement')>()
  return {
    ...real,
    useArrangement: (...given: Parameters<typeof real.useArrangement>) => {
      const held = real.useArrangement(...given)
      seen.piece = held.arrangement
      return held
    },
  }
})

// A press whose answer the page waits for is noted where it did go to a main station, and goes on as it was.
vi.mock('@/pages/live/use-remote-presses', async (original) => {
  const real = await original<typeof import('@/pages/live/use-remote-presses')>()
  // The page keeps these functions for its life: each is wrapped once, so it is handed the same one at every render.
  const wrapped = new WeakMap<object, object>()
  const once = <Fn extends object>(fn: Fn, wrap: () => Fn): Fn => {
    if (!wrapped.has(fn)) wrapped.set(fn, wrap())
    return wrapped.get(fn) as Fn
  }
  return {
    ...real,
    useRemotePresses: (options: Parameters<typeof real.useRemotePresses>[0]) => {
      const presses = real.useRemotePresses(options)
      const send: typeof presses.send = once(presses.send, () => (tool, args, press) => {
        const went = presses.send(tool, args, press)
        if (went) seen.sent.push({ tool, args })
        return went
      })
      const answer: typeof presses.answer = once(presses.answer, () => (tool, args, press) => {
        const went = presses.answer(tool, args, press)
        if (went) seen.sent.push({ tool, args })
        return went
      })
      return { ...presses, send, answer }
    },
  }
})

// The audio of a pass of a way, as the page asks for it: noted, and held or failed where a test says so.
vi.mock('@/pages/live/use-sample-loader', async (original) => {
  const real = await original<typeof import('@/pages/live/use-sample-loader')>()
  const { isWayTakeSampleId } = await import('@/audio/way-takes')
  const wrapped = new WeakMap<object, object>()
  return {
    ...real,
    useSampleLoader: (options: Parameters<typeof real.useSampleLoader>[0]) => {
      const loading = real.useSampleLoader(options)
      const load = loading.ensureSampleLoaded
      if (!wrapped.has(load)) {
        const held: typeof load = async (sampleId, url) => {
          if (isWayTakeSampleId(sampleId)) {
            seen.asked.push(sampleId)
            await seen.making?.()
          }
          return load(sampleId, url)
        }
        wrapped.set(load, held)
      }
      return { ...loading, ensureSampleLoaded: wrapped.get(load) as typeof load }
    },
  }
})

let line: TestLine
// The page opens the line the desktop app's shell points at: here, an end of the line the test keeps.
vi.mock('@/pages/live/use-station', async (original) => ({
  ...(await original<typeof import('@/pages/live/use-station')>()),
  desktopLine: () => async () => ({ join: (as: string) => line.join(as) }),
}))

/** What the page reads of its surroundings that jsdom does not have. */
class NothingToObserve {
  observe() {}
  unobserve() {}
  disconnect() {}
}

const until = (holds: () => void, timeout = 4000) => waitFor(holds, { timeout, interval: 20 })
/** Long enough for a press that leaves nothing to have left it. */
const aMoment = () => act(async () => void (await new Promise((resolve) => setTimeout(resolve, 150))))

/** The piece's seed: which variant Again gives, and the order Another way goes in, are read from it. */
const SEED = 7
const SOUNDS = { seed: SEED }

type Sound = (typeof FACTORY_SAMPLES)[number]
/** A stroke of a factory sound, 2 to 6 s, as the brush lays one with Vary at nothing. */
const strokeOf = (sound: Sound, id: string, more: Partial<SampleRegion> = {}): SampleRegion => ({
  ...createSampleRegion({ sampleId: sound.id, name: sound.name, url: sound.url, startSec: 2, sourceDurationSec: 8 }),
  id,
  durationSec: 4,
  ...more,
})
/** The ways the menu lists for a stroke, in the order it lists them. */
const listed = (stroke: SampleRegion): WayChoice[] => waysOffered(stroke, SOUNDS).families.flatMap((family) => family.ways)
/** The stroke played a way, as a press on the way's cell leaves it. */
function played(stroke: SampleRegion, way: string): SampleRegion {
  const [given] = strokesGivenWay([stroke], [stroke.id], { way }, SOUNDS).given
  if (!given?.way) throw new Error(`"${stroke.name}" was not given ${way}`)
  return given
}

/** A sound with three ways or more, and another chord to stand on: what most of the tests press. */
const pad = (() => {
  const found = FACTORY_SAMPLES.find((each) => listed(strokeOf(each, 'p')).length >= 3 && chordChoices(each.id).some((step) => step !== 0))
  if (!found) throw new Error('no sound of the library has three ways and a second chord')
  return found
})()
const P = strokeOf(pad, 'p')
const [FIRST, SECOND] = listed(P)

/** A stroke played a way, the variant Again gives it, and what becomes of its way on those notes. */
interface AgainCase {
  from: SampleRegion
  variant: number
  /** The stroke on the new variant, its passes counted anew: with its way, or without where the notes took it off. */
  to: SampleRegion
  off: WayOff | undefined
}
let againCases: { kept: AgainCase; off: AgainCase } | null = null
/**
 * Two strokes Again changes: one whose way has another number of different passes on the next variant, and one
 * whose way has fewer than two there. Looked for among the library's sounds and their ways, on the piece's seed.
 */
function again(): { kept: AgainCase; off: AgainCase } {
  if (againCases) return againCases
  let kept: AgainCase | undefined
  let off: AgainCase | undefined
  for (const sound of FACTORY_SAMPLES) {
    const plain = strokeOf(sound, 'x')
    for (const way of listed(plain)) {
      const from = played(plain, way.id)
      const [varied] = strokesVariedAgain([from], ['x'], SEED, DEFAULT_VARY)
      if (!varied) continue
      const recounted = strokesRecounted([from], [{ ...from, variant: varied.variant }])
      const to = recounted.given[0]
      if (!to) continue
      const found = { from, variant: varied.variant, to, off: recounted.off[0] }
      if (recounted.off.length > 0) off ??= found
      else if (to.way && to.way.takes !== from.way!.takes) kept ??= found
      if (kept && off) return (againCases = { kept, off })
    }
  }
  throw new Error('the library has no stroke whose way Again counts anew, or none whose way it takes off')
}

/**
 * A piece that holds as many passes of ways as it may: the stroke Again would count anew, a second stroke that
 * plays the same notes the same way and so shares its passes, and strokes of other sounds up to the limit.
 */
function full(): { strokes: SampleRegion[]; x: SampleRegion; variant: number } {
  const { from, variant } = again().kept
  const strokes = [from, { ...from, id: 'y', startSec: 10 }]
  let row = 2
  for (const sound of FACTORY_SAMPLES) {
    if (wayPassesInUse(strokes) === MAX_WAY_PASSES) break
    if (sound.id === from.sampleId) continue
    const plain = strokeOf(sound, `f${row}`, { row })
    for (const way of [...listed(plain)].sort((a, b) => b.passes - a.passes)) {
      const now = wayPassesInUse([...strokes, played(plain, way.id)])
      // One short of the limit has no way to fill it: a way has two different passes at the least.
      if (now > MAX_WAY_PASSES || now === MAX_WAY_PASSES - 1) continue
      strokes.push(played(plain, way.id))
      row += 2
      break
    }
  }
  if (wayPassesInUse(strokes) !== MAX_WAY_PASSES) throw new Error('the library cannot fill a piece with passes of ways')
  return { strokes, x: from, variant }
}

// The field is 800 px wide for its 32 s: 25 px a second.
const FIELD = { width: 800, height: 24 * ROW_PX }
const MOUSE = { pointerType: 'mouse', pointerId: 1, button: 0, buttons: 1 }

/** jsdom lays nothing out: the field and the ruler over it are 800 px wide for 32 s, and the field 24 rows of 20 px tall. */
function layOutTheField() {
  vi.stubGlobal('ResizeObserver', NothingToObserve)
  vi.stubGlobal('CompressionStream', undefined)
  // jsdom has no CSS: the page asks it to quote a stroke's id where it looks the stroke up on the field.
  vi.stubGlobal('CSS', { escape: (text: string) => text })
  Object.assign(HTMLElement.prototype, {
    setPointerCapture: () => {},
    releasePointerCapture: () => {},
    hasPointerCapture: () => false,
  })
  vi.spyOn(HTMLElement.prototype, 'clientWidth', 'get').mockReturnValue(FIELD.width)
  vi.spyOn(HTMLElement.prototype, 'clientHeight', 'get').mockReturnValue(FIELD.height)
  vi.spyOn(HTMLElement.prototype, 'getBoundingClientRect').mockImplementation(function (this: HTMLElement) {
    const box = ['timeline-view', 'timeline-surface', 'timeline-ruler'].includes(this.dataset.testid ?? '')
      ? { left: 0, top: 0, ...FIELD }
      : { left: 0, top: 0, width: 0, height: 0 }
    return { ...box, right: box.left + box.width, bottom: box.top + box.height } as DOMRect
  })
}

const shown = <T extends HTMLElement = HTMLElement>(id: string) => document.querySelector<T>(`[data-testid="${id}"]`)
const clips = () => [...document.querySelectorAll<HTMLElement>('[data-testid="timeline-clip"]')]
const onField = () => clips().map((clip) => clip.dataset.region!)
const drawn = (id: string) => {
  const clip = clips().find((each) => each.dataset.region === id)
  if (!clip) throw new Error(`no stroke ${id} on the field`)
  return clip
}
const press = (id: string) => act(async () => void fireEvent.click(shown(id)!))
const key = (init: KeyboardEventInit) => act(async () => void fireEvent.keyDown(window, init))
const undo = () => key({ key: 'z', code: 'KeyZ', metaKey: true })
/** A press on a stroke, let go where it came down: it is the one stroke selected. */
const click = (id: string) =>
  act(async () => {
    fireEvent.pointerDown(drawn(id), { ...MOUSE, clientX: 10, clientY: 10 })
    fireEvent.pointerUp(drawn(id), { ...MOUSE, buttons: 0, clientX: 10, clientY: 10 })
  })

/** A right-click on a stroke: its menu, with the Way part in it. */
async function menuOf(id: string) {
  await act(async () => {
    fireEvent(
      drawn(id),
      new PointerEvent('contextmenu', { bubbles: true, cancelable: true, button: 2, pointerId: 1, pointerType: 'mouse', clientX: 60, clientY: 30 }),
    )
  })
  await until(() => expect(shown('stroke-menu-way')).not.toBeNull())
}
/** A cell of the Way part: a way by its id, None, Another way, and the cells of How far, Order and Holds. */
const cell = (of: string) => shown<HTMLButtonElement>(`stroke-menu-way-${of}`)
const lit = (of: string) => cell(of)?.getAttribute('aria-checked') === 'true'

/**
 * A line that passes. It is among the top bar's notes where the layout has no status bar, and else where the
 * status bar has its hint: read from whichever is there.
 */
const says = (of: 'way' | 'again' | 'chords') => shown(`${of}-note`)?.textContent ?? shown('tool-hint')?.textContent ?? ''

const WAY_IN_FIND = 'Way the selected stroke is played'
/** Find, with these words typed: the row of it with this title. */
async function findRow(words: string, title: string) {
  await key({ key: 'k', code: 'KeyK', metaKey: true })
  await until(() => expect(shown('command-palette-input')).not.toBeNull())
  await act(async () => void fireEvent.change(shown('command-palette-input')!, { target: { value: words } }))
  const row = [...document.querySelectorAll<HTMLElement>('[data-testid="command-palette-row"]')].find((each) => each.textContent?.includes(title))
  if (!row) throw new Error(`Find has no "${title}"`)
  return row
}
const shutFind = async () => {
  await act(async () => void fireEvent.keyDown(shown('command-palette-input')!, { key: 'Escape' }))
  await until(() => expect(shown('command-palette-input')).toBeNull())
}

/** Escape, where the keyboard is: the stroke's menu shuts. */
const shutMenu = async () => {
  await act(async () => void fireEvent.keyDown(document.activeElement ?? document.body, { key: 'Escape', code: 'Escape' }))
  await until(() => expect(shown('stroke-menu-way')).toBeNull())
}

/** Something a test lets go of when it chooses. */
function held() {
  let letGo = () => {}
  const waits = new Promise<void>((resolve) => {
    letGo = resolve
  })
  return { waits, letGo }
}

function start() {
  layOutTheField()
  seen.piece = null
  seen.sent.length = 0
  seen.asked.length = 0
  seen.making = null
}

function end() {
  cleanup()
  window.localStorage.clear()
  window.sessionStorage.clear()
  vi.unstubAllGlobals()
  vi.restoreAllMocks()
}

/** A piece of these strokes on seed 7, with the sound of each. */
function lay(arrangement: Arrangement, strokes: readonly SampleRegion[]) {
  const sounds = new Map(strokes.map((stroke) => [stroke.sampleId, stroke]))
  let colour = 1
  for (const sound of sounds.values()) arrangement.ensureSound({ sampleId: sound.sampleId, name: sound.name, url: sound.url, colour: colour++ })
  arrangement.setSeed(SEED)
  arrangement.commit([...strokes], 'Paint')
}

describe('the page and the way a stroke is played', () => {
  beforeEach(start)
  afterEach(end)

  /** The page, opened on a piece the browser kept: the strokes given, on seed 7. */
  async function open(strokes: SampleRegion[] = [P]) {
    const stored = new Arrangement()
    lay(stored, strokes)
    storeArrangement(window.localStorage, stored.serialize())
    render(<Live samples={[]} />)
    await until(() => expect([...onField()].sort()).toEqual(strokes.map((stroke) => stroke.id).sort()), 8000)
  }

  /** The piece the browser keeps, as it is written there, once the page has saved what it holds. */
  async function written(): Promise<Score> {
    await act(async () => void (await new Promise((resolve) => setTimeout(resolve, SAVE_DELAY_MS + 200))))
    const score = readStoredArrangement(window.localStorage)
    if (!score) throw new Error('the browser keeps no piece')
    return score
  }
  /** A stroke of that piece as it is written (its clip), and as a page that opens the piece reads it. */
  async function kept(id: string): Promise<{ clip: Clip; stroke: SampleRegion }> {
    const score = await written()
    const read = new Arrangement()
    read.adopt(score)
    const clip = score.tracks.flatMap((track) => (track.kind === 'audio' ? track.clips : [])).find((each) => each.id === id)
    if (!clip) throw new Error(`no clip ${id} in the piece`)
    return { clip, stroke: read.strokes.find((stroke) => stroke.id === id)! }
  }
  const paintOf = (clip: Clip) => clip.meta?.paint as Record<string, unknown>
  /** The page's history: how many steps undo has, and what the last was named. */
  const steps = () => seen.piece!.undoSteps.length
  const lastStep = () => seen.piece!.undoLabel
  /** A stroke as the page holds it: the variant it plays is worked out as a piece is opened, and is read here. */
  const mine = (id: string) => seen.piece!.strokes.find((stroke) => stroke.id === id)!

  it('is about a sound the menu lists three ways or more for, and strokes Again counts anew', () => {
    expect(listed(P).length).toBeGreaterThanOrEqual(3)
    expect(FIRST.passes).toBeGreaterThanOrEqual(2)
    const { kept: counted, off } = again()
    expect(counted.to.way!.takes).toBeGreaterThanOrEqual(2)
    expect(counted.to.way!.takes).not.toBe(counted.from.way!.takes)
    expect(off.to.way).toBeUndefined()
    expect(off.off!.says).toContain(off.from.name)
  })

  it('sets a way from the menu as one step of undo, saved in the stroke\'s paint and said on the stroke', async () => {
    await open()
    expect(drawn('p').dataset.way).toBeUndefined()
    // As written it plays the same every pass: one pip.
    await until(() => expect(drawn('p').dataset.passes).toBe('1'))
    await menuOf('p')
    // With no way None is lit, and no row of How far, Order or Holds is there to press.
    expect(lit('none')).toBe(true)
    expect(cell('order')).toBeNull()
    const before = steps()
    const to = played(P, FIRST.id)

    await press(`stroke-menu-way-${FIRST.id}`)
    await until(() => expect(steps()).toBe(before + 1))
    expect(lastStep()).toBe('Set way')
    // The audio of each different pass was asked for before the stroke took the way.
    expect(new Set(seen.asked).size).toBe(to.way!.takes)
    const said = says('way')
    expect(said).toBe(`"${pad.name}": ${wayLine(to)}.`)
    expect(said).toContain(FIRST.name)
    // The menu is still open, on the way the stroke now has.
    expect(lit(FIRST.id)).toBe(true)
    expect(lit('none')).toBe(false)
    expect(cell('order')).not.toBeNull()
    // The stroke says its way on the field.
    await until(() => expect(drawn('p').dataset.way).toBe(FIRST.name))
    expect(drawn('p').title).toContain(`played ${FIRST.name}`)
    expect(drawn('p').getAttribute('data-lm-info')).toContain(waySentence(to))
    // And its different passes as pips: one for each the order names, the first lit, said in its info text too.
    const named = new Set(wayPlaces(to.way!)!).size
    await until(() => expect(drawn('p').dataset.passes).toBe(String(named)))
    expect(drawn('p').dataset.pass).toBe('1')
    expect(drawn('p').getAttribute('data-lm-info')).toContain(passesDiffer(named))

    const { clip, stroke } = await kept('p')
    expect(stroke.way).toEqual(to.way)
    // As it is saved: one word in the stroke's paint, and the sound it names is the sound as listed.
    expect(paintOf(clip).way).toEqual(strokeWayToJson(to.way!))
    expect(stroke.sampleId).toBe(pad.id)

    // One step: undo has the stroke as it was written, with nothing more to take back.
    await undo()
    await until(() => expect(steps()).toBe(before))
    const back = await kept('p')
    expect(back.stroke.way).toBeUndefined()
    expect(paintOf(back.clip)).not.toHaveProperty('way')
    await until(() => expect(drawn('p').dataset.way).toBeUndefined())
    await until(() => expect(drawn('p').dataset.passes).toBe('1'))
  }, 60_000)

  it('changes the order and the holds of the way a stroke has, each as one step, and takes the way off with None', async () => {
    await open()
    await menuOf('p')
    const before = steps() + 1
    await press(`stroke-menu-way-${FIRST.id}`)
    await until(() => expect(steps()).toBe(before))

    await press('stroke-menu-way-order-dealt')
    await until(() => expect(steps()).toBe(before + 1))
    expect(lastStep()).toBe('Set way')
    await press('stroke-menu-way-holds-4')
    await until(() => expect(steps()).toBe(before + 2))
    const { stroke } = await kept('p')
    expect(stroke.way).toMatchObject({ id: FIRST.id, order: 'dealt', holds: 4 })
    expect(says('way')).toBe(`"${pad.name}": ${wayLine(stroke)}.`)
    expect(lit('order-dealt')).toBe(true)
    expect(lit('holds-4')).toBe(true)

    await press('stroke-menu-way-none')
    await until(() => expect(steps()).toBe(before + 3))
    expect(lastStep()).toBe('Take way off')
    expect(says('way')).toBe(`"${pad.name}": ${wayLine(P)}.`)
    expect((await kept('p')).stroke.way).toBeUndefined()
    expect(lit('none')).toBe(true)

    // None on a stroke with no way has nothing to take off: no step, and nothing said of it.
    const was = says('way')
    await press('stroke-menu-way-none')
    await aMoment()
    expect(steps()).toBe(before + 3)
    expect(says('way')).toBe(was)
  }, 60_000)

  it('keeps a stroke played a way on one of its different passes with Stay: another order leaves it sounding, and None ends the stay', async () => {
    await open()
    await menuOf('p')
    const before = steps() + 1
    await press(`stroke-menu-way-${FIRST.id}`)
    await until(() => expect(steps()).toBe(before))
    const moving = (await kept('p')).stroke
    const second = wayPlaces(moving.way!)![1]

    // The second pass of its lane, picked and kept.
    await press('stroke-menu-pass-2')
    await press('stroke-menu-pass-stay')
    await until(() => expect(steps()).toBe(before + 1))
    expect(lastStep()).toBe('Stay')
    const stayed = await kept('p')
    expect(stayed.stroke.stay).toBe(1)
    expect(paintOf(stayed.clip).stay).toBe(1)
    expect(strokeAudioIds(stayed.stroke)).toEqual([strokeAudioIds(moving)[1]])
    expect(shown('stroke-menu-passes-aside')?.textContent).toBe(`stays on the ${wayPassWord(second)}`)
    // The stroke says what it stays on, beside its way.
    await until(() => expect(drawn('p').textContent).toContain(`the ${wayPassWord(second)} stays`))
    expect(drawn('p').dataset.way).toBe(FIRST.name)
    expect(drawn('p').getAttribute('data-lm-info')).toContain('stays on one of the different passes of its way')
    // While it stays it plays the same every pass: one pip.
    await until(() => expect(drawn('p').dataset.passes).toBe('1'))

    // Another order: the same one of its passes sounds, wherever the new list has it.
    await press('stroke-menu-way-order-dealt')
    await until(() => expect(steps()).toBe(before + 2))
    const dealt = await kept('p')
    expect(dealt.stroke.way).toMatchObject({ order: 'dealt' })
    expect(strokeAudioIds(dealt.stroke)).toEqual(strokeAudioIds(stayed.stroke))
    // It is named by the number its pip has under the new order: where the dealt list first comes to it.
    const dealtAs = [...new Set(wayPlaces(dealt.stroke.way!)!)].indexOf(second)
    expect(shown('stroke-menu-passes-aside')?.textContent).toBe(`stays on the ${wayPassWord(dealtAs)}`)

    // None: nothing moves the stroke any more, so it has no pass to stay on.
    await press('stroke-menu-way-none')
    await until(() => expect(steps()).toBe(before + 3))
    const off = await kept('p')
    expect(stayOf(off.stroke)).toBeUndefined()
    expect(paintOf(off.clip)).not.toHaveProperty('stay')
    expect(shown('stroke-menu-pass-stay')?.getAttribute('aria-checked')).toBe('false')
  }, 60_000)

  it('lets an older press go for a newer one, which alone leaves a step', async () => {
    await open()
    await menuOf('p')
    const before = steps()
    const making = held()
    seen.making = () => making.waits

    await press(`stroke-menu-way-${FIRST.id}`)
    await press(`stroke-menu-way-${SECOND.id}`)
    // Neither has its audio yet: the stroke is as it was, and the menu shows what was asked last.
    expect(steps()).toBe(before)
    expect(lit(SECOND.id)).toBe(true)
    expect(lit(FIRST.id)).toBe(false)

    await act(async () => making.letGo())
    await until(() => expect(steps()).toBe(before + 1))
    await aMoment()
    expect(steps()).toBe(before + 1)
    expect(says('way')).toBe(`"${pad.name}": ${wayLine(played(P, SECOND.id))}.`)
    expect((await kept('p')).stroke.way!.id).toBe(SECOND.id)
    expect(lit(SECOND.id)).toBe(true)

    // The first press left nothing: one undo and the stroke has no way.
    await undo()
    await until(() => expect(steps()).toBe(before))
    expect((await kept('p')).stroke.way).toBeUndefined()
  }, 60_000)

  it('leaves the stroke as it was where the audio of a pass cannot be made, and says so', async () => {
    await open()
    await menuOf('p')
    const before = steps()
    seen.making = () => Promise.reject(new Error('no audio'))

    await press(`stroke-menu-way-${FIRST.id}`)
    await until(() => expect(says('way')).toBe(`The audio of ${FIRST.name} on "${pad.name}" could not be made: its way is as it was.`))
    expect(steps()).toBe(before)
    // The menu goes back to what the stroke has.
    await until(() => expect(lit('none')).toBe(true))
    expect(lit(FIRST.id)).toBe(false)
    expect((await kept('p')).stroke.way).toBeUndefined()
    expect(drawn('p').dataset.way).toBeUndefined()
  }, 60_000)

  it('leaves a stroke that was changed while its passes were made, and says so', async () => {
    await open()
    await menuOf('p')
    const making = held()
    seen.making = () => making.waits
    await press(`stroke-menu-way-${FIRST.id}`)
    const before = steps()

    // Another hand puts the stroke on another chord meanwhile: the passes were counted on the notes it had.
    const step = chordChoices(pad.id).find((each) => each !== 0)!
    await act(async () => {
      seen.piece!.commit(
        seen.piece!.strokes.map((stroke) => ({ ...stroke, chords: { steps: [step], every: 1 } })),
        'Set chords',
      )
    })
    await act(async () => making.letGo())
    await until(() => expect(says('way')).toBe(`"${pad.name}" was changed while its passes were made: its way is as it was.`))
    expect(steps()).toBe(before + 1)
    expect(lastStep()).toBe('Set chords')
    const { stroke } = await kept('p')
    expect(stroke.way).toBeUndefined()
    expect(stroke.chords?.steps).toEqual([step])
  }, 60_000)

  it('keeps the way under Again and counts its passes anew, in one step', async () => {
    const { from, variant, to } = again().kept
    await open([from])
    expect(drawn('x').dataset.way).toBe(wayName(from.way!.id))
    await click('x')
    await menuOf('x')
    expect(lit(from.way!.id)).toBe(true)
    const before = steps()

    await press('stroke-menu-again')
    await until(() => expect(steps()).toBe(before + 1))
    expect(lastStep()).toBe('Vary again')
    expect(mine('x').variant).toBe(variant)
    const { clip, stroke } = await kept('x')
    // The same way, with the passes it has on the new notes: another number of them.
    expect(stroke.way).toEqual(to.way)
    expect(stroke.way!.id).toBe(from.way!.id)
    expect(stroke.way!.takes).not.toBe(from.way!.takes)
    expect(paintOf(clip).way).toEqual(strokeWayToJson(to.way!))
    expect(drawn('x').dataset.way).toBe(wayName(from.way!.id))

    // One step: undo has the variant and the word it had.
    await undo()
    await until(() => expect(steps()).toBe(before))
    expect(mine('x').variant).toBeUndefined()
    expect((await kept('x')).stroke.way).toEqual(from.way)
  }, 60_000)

  it('takes the way off under Again where fewer than two different passes are left, in the same step, and says so', async () => {
    const { from, variant, off } = again().off
    await open([from])
    await click('x')
    await menuOf('x')
    const before = steps()

    await press('stroke-menu-again')
    await until(() => expect(steps()).toBe(before + 1))
    expect(lastStep()).toBe('Vary again')
    expect(says('again')).toBe(off!.says)
    expect(mine('x').variant).toBe(variant)
    const { clip, stroke } = await kept('x')
    expect(stroke.way).toBeUndefined()
    expect(paintOf(clip)).not.toHaveProperty('way')
    await until(() => expect(drawn('x').dataset.way).toBeUndefined())
    // Again shut the menu. Opened again it has no way lit: None is, or where these notes leave no way two
    // different passes the part says so and has no cells.
    await menuOf('x')
    expect(lit(from.way!.id)).toBe(false)
    expect(cell('none') ? lit('none') : shown('stroke-menu-way-held') !== null).toBe(true)

    // The same step: one undo, and the stroke is played its way on the notes it had.
    await undo()
    await until(() => expect(steps()).toBe(before))
    expect(mine('x').variant).toBeUndefined()
    expect((await kept('x')).stroke.way).toEqual(from.way)
  }, 60_000)

  it('refuses Again and a way where the piece holds as many passes of ways as it may, and says so', async () => {
    const { strokes, x, variant } = full()
    const refusal = strokesRecounted(strokes, [{ ...x, variant }]).refused[0]?.why
    expect(refusal).toContain(String(MAX_WAY_PASSES))
    await open(strokes)
    await click('x')
    await menuOf('x')
    const before = steps()

    // Again would give `x` passes of its own, beside the ones the stroke that shares its notes still plays.
    await press('stroke-menu-again')
    await until(() => expect(says('again')).toBe(refusal))
    expect(steps()).toBe(before)
    expect(mine('x').variant).toBeUndefined()
    expect((await kept('x')).stroke.way).toEqual(x.way)

    // So would another way. Again shut the menu: it is opened again.
    const other = listed({ ...x, way: undefined }).find((way) => way.id !== x.way!.id)!
    const why = strokesGivenWay(strokes, ['x'], { way: other.id }, SOUNDS).refused[0]?.why
    expect(why).toContain(String(MAX_WAY_PASSES))
    await menuOf('x')
    await press(`stroke-menu-way-${other.id}`)
    await until(() => expect(says('way')).toBe(why))
    expect(steps()).toBe(before)
    expect(seen.asked).toEqual([])
    // The menu goes back to the way the stroke has.
    await until(() => expect(lit(x.way!.id)).toBe(true))
    expect(lit(other.id)).toBe(false)
  }, 90_000)

  it('holds chords in turn for a stroke played a way, and counts the way anew on another one chord', async () => {
    const from = played(P, FIRST.id)
    await open([from])
    await menuOf('p')
    // Chords in turn or a way: the cell that adds a turn and Random are held, and say which way stands in theirs.
    const held = wayChordsRefusal(from, { steps: [0, 1], every: DEFAULT_CHORD_PASSES })!
    expect(held).toContain(FIRST.name)
    for (const id of ['stroke-menu-turn-add', 'stroke-menu-chords-random']) {
      expect(shown<HTMLButtonElement>(id)!.disabled).toBe(true)
      expect(shown(id)!.title).toBe(held)
    }
    const before = steps()

    // One chord and a way go together.
    const step = chordChoices(pad.id).find((each) => each !== 0)!
    await press(`stroke-menu-chord-${step}`)
    await until(() => expect(steps()).toBe(before + 1))
    expect(lastStep()).toBe('Set chords')
    const said = says('chords')
    const { stroke } = await kept('p')
    expect(stroke.chords?.steps).toEqual([step])
    // The way is counted on the notes of that chord: kept with the passes it has there, or taken off under two.
    const recounted = strokesRecounted([from], [{ ...from, chords: stroke.chords }])
    expect(stroke.way).toEqual(recounted.given[0].way)
    expect(said).toBe(recounted.off[0]?.says ?? `"${pad.name}": ${chordsLine(stroke, factoryShift(seen.piece!.snapshot.key))}.`)

    await undo()
    await until(() => expect(steps()).toBe(before))
    const back = (await kept('p')).stroke
    expect(back.chords).toBeUndefined()
    expect(back.way).toEqual(from.way)
  }, 60_000)

  it('has Find open the selected stroke\'s menu on its Way part, with the keyboard on the lit cell', async () => {
    const other = strokeOf(pad, 'q', { startSec: 12, row: 8 })
    await open([played(P, FIRST.id), other])
    // With no stroke selected the row is there and dim.
    expect((await findRow('way', WAY_IN_FIND)).getAttribute('aria-disabled')).toBe('true')
    await shutFind()

    await click('p')
    const row = await findRow('way', WAY_IN_FIND)
    expect(row.getAttribute('aria-disabled')).toBeNull()
    await act(async () => void fireEvent.click(row))
    await until(() => expect(shown('stroke-menu-way')).not.toBeNull())
    // The keyboard is on the way the stroke has.
    await until(() => expect(document.activeElement).toBe(cell(FIRST.id)))
    expect(lit(FIRST.id)).toBe(true)
    await shutMenu()

    // A stroke with no way: the keyboard is on None.
    await click('q')
    await act(async () => void fireEvent.click(await findRow('way', WAY_IN_FIND)))
    await until(() => expect(shown('stroke-menu-way')).not.toBeNull())
    await until(() => expect(document.activeElement).toBe(cell('none')))
    await shutMenu()

    // The part is about one stroke: with two selected the row is dim again.
    await key({ key: 'a', code: 'KeyA', metaKey: true })
    expect((await findRow('way', WAY_IN_FIND)).getAttribute('aria-disabled')).toBe('true')
  }, 60_000)
})

const MAIN = 'Studio'

/** Enough of an engine for the tools that only ask that audio has started. */
const STARTED = { context: { sampleRate: 48_000 } } as unknown as LiveEngine

/** A shell with someone signed in, as the desktop app has: the page is a station of that account. */
function signedInShell() {
  const status = { server: 'test', available: true, account: { email: 'someone@example.test' } }
  vi.stubGlobal('ambientLiveDesktop', {
    account: {
      status: async () => status,
      look: async () => status,
      signIn: async () => null,
      signOut: async () => null,
      request: async () => ({ status: 200, type: 'application/json', body: new TextEncoder().encode('[]') }),
      cable: async () => 'ws://test/cable',
    },
  })
}

/** A main station over the tools' test page, on the line the tests keep, saying what changes of its status. */
function startMain(host: TestHost) {
  const session = memoryStorage()
  session.setItem(STATION_PAGE_KEY, JSON.stringify({ id: 'a', claimedAt: null, seenAt: null, choice: null }))
  const main = new Station({
    line: { join: (as) => line.join(as) },
    arrangement: host.arrangement,
    host: () => host,
    looks: createValueStore<ReadonlyMap<number, SoundLook>>(new Map()),
    about: { name: MAIN, kind: 'app', build: LIVE_MIX_REF, engineReady: true, packs: [], library: false },
    local: memoryStorage(),
    session,
    wakes: () => () => {},
    transport: () => ({ state: host.page.transport, elapsedSec: host.page.elapsedSec, pass: host.page.pass, rate: host.page.tapeSpeed, loop: true }),
    page: {
      ready: async () => {},
      own: () => ({ piece: host.arrangement.serialize(), link: null, saved: true }),
      swap: (place) => place(),
      restore: () => {},
    },
  })
  main.start()
  // As a page does after every render: what changed of its status is said.
  const saying = setInterval(() => main.changed(), 20)
  return { main, saying }
}

describe('the page as a remote and the way a stroke is played', () => {
  let host: TestHost
  let main: Station
  let saying: ReturnType<typeof setInterval>

  beforeEach(() => {
    start()
    signedInShell()
    // This browser was made a remote before: it is one again as soon as it sees a main station.
    window.localStorage.setItem(STATION_CHOICE_KEY, 'control')
    line = createTestLine({ seed: 7 })
    line.set({ delayMs: 5 })
    host = createTestHost({ engine: STARTED })
  })

  afterEach(() => {
    clearInterval(saying)
    main.close()
    end()
    setFieldTempo(DEFAULT_BPM)
    setFieldBars(DEFAULT_BARS)
  })

  /** The page as a remote of a main station whose piece has these strokes, on seed 7. */
  async function remote(strokes: SampleRegion[] = [P]) {
    lay(host.arrangement, strokes)
    ;({ main, saying } = startMain(host))
    render(<Live samples={[]} />)
    // The page is a remote once it has the main station's piece on its field.
    await until(() => expect(shown('sounds-on-main')).not.toBeNull(), 8000)
    await until(() => expect([...onField()].sort()).toEqual(strokes.map((stroke) => stroke.id).sort()), 8000)
    // What the page sent as it became a remote is not what is read here: only what the presses below send.
    seen.sent.length = 0
  }

  /** A stroke as the main station holds it. */
  const theirs = (id = 'p') => host.arrangement.strokes.find((stroke) => stroke.id === id)!

  it('sends a press on a way to the main station, which sets it there as one step', async () => {
    await remote()
    await menuOf('p')
    const before = host.arrangement.undoSteps.length

    await press(`stroke-menu-way-${FIRST.id}`)
    expect(seen.sent).toEqual([{ tool: 'set_stroke_way', args: { strokeIds: ['p'], way: FIRST.id } }])
    await until(() => expect(theirs().way?.id).toBe(FIRST.id))
    expect(theirs().way).toEqual(played(P, FIRST.id).way)
    expect(host.arrangement.undoSteps).toHaveLength(before + 1)
    expect(host.arrangement.undoLabel).toBe('Set way')
    // This page asked for no audio: the passes are the main station's to make.
    expect(seen.asked).toEqual([])
    // The stroke on this field says its way once the main station's word of it is here, and its cell is lit.
    await until(() => expect(drawn('p').dataset.way).toBe(FIRST.name))
    await until(() => expect(lit(FIRST.id)).toBe(true))

    // What changes the way it has goes there with only what was pressed, and None by its word.
    await press('stroke-menu-way-holds-2')
    expect(seen.sent[1]).toEqual({ tool: 'set_stroke_way', args: { strokeIds: ['p'], holds: 2 } })
    await until(() => expect(theirs().way?.holds).toBe(2))
    await until(() => expect(lit('holds-2')).toBe(true))
    await press('stroke-menu-way-none')
    expect(seen.sent[2]).toEqual({ tool: 'set_stroke_way', args: { strokeIds: ['p'], way: 'none' } })
    expect(seen.sent).toHaveLength(3)
    await until(() => expect(theirs().way).toBeUndefined())
    expect(host.arrangement.undoLabel).toBe('Take way off')
    await until(() => expect(drawn('p').dataset.way).toBeUndefined())
  }, 60_000)

  it('has the main station do the presses on one stroke\'s way one after the other, so the stroke ends on the way pressed last', async () => {
    await remote()
    await menuOf('p')
    const before = host.arrangement.undoSteps.length
    const third = listed(P)[2]
    // The main station takes a moment over the audio of each pass, as it does over a long sound.
    const load = host.loadSample
    host.loadSample = async (...given) => {
      await new Promise((resolve) => setTimeout(resolve, 60))
      return load(...given)
    }

    // Three presses before the main station has answered the first.
    await act(async () => {
      fireEvent.click(cell(FIRST.id)!)
      fireEvent.click(cell(SECOND.id)!)
      fireEvent.click(cell(third.id)!)
    })
    expect(seen.sent.map((press) => press.args.way)).toEqual([FIRST.id, SECOND.id, third.id])
    // The first went at once; the last waited for its answer and took the place of the one between, which never went.
    await until(() => expect(theirs().way?.id).toBe(third.id))
    expect(theirs().way).toEqual(played(played(P, FIRST.id), third.id).way)
    expect(host.arrangement.undoSteps).toHaveLength(before + 2)
    // Nothing was refused, so no line says the stroke was left as it was.
    expect(says('way')).not.toContain('changed')
    await until(() => expect(drawn('p').dataset.way).toBe(third.name))
    await until(() => expect(lit(third.id)).toBe(true))
    expect(host.arrangement.undoSteps).toHaveLength(before + 2)
  }, 60_000)

  it('says why and sends nothing where the piece has no room for the passes', async () => {
    const { strokes, x } = full()
    // A stroke of the same sound with no way: any way but the one its neighbours play asks for passes of its own.
    const z = { ...x, id: 'z', startSec: 20, way: undefined }
    const other = listed(z).find((way) => way.id !== x.way!.id)!
    const why = strokesGivenWay([...strokes, z], ['z'], { way: other.id }, SOUNDS).refused[0]?.why
    expect(why).toContain(String(MAX_WAY_PASSES))
    await remote([...strokes, z])
    await menuOf('z')

    await press(`stroke-menu-way-${other.id}`)
    await until(() => expect(says('way')).toBe(why))
    expect(seen.sent).toEqual([])
    expect(theirs('z').way).toBeUndefined()
    await until(() => expect(lit('none')).toBe(true))
    expect(lit(other.id)).toBe(false)
  }, 90_000)

  it('shows the main station\'s reason where it left the stroke as it was, and lights no cell the stroke did not take', async () => {
    await remote()
    await menuOf('p')
    const before = host.arrangement.undoSteps.length
    const step = chordChoices(pad.id).find((each) => each !== 0)!

    // The main station's stroke takes chords in turn a moment before the press: this page has not heard of it yet.
    await act(async () => {
      host.arrangement.commit(
        host.arrangement.strokes.map((stroke) => ({ ...stroke, chords: { steps: [0, step], every: 1 } })),
        'Set chords',
      )
      fireEvent.click(cell(FIRST.id)!)
    })
    expect(seen.sent).toEqual([{ tool: 'set_stroke_way', args: { strokeIds: ['p'], way: FIRST.id } }])
    const why = wayChordsRefusal({ name: pad.name, way: played(P, FIRST.id).way }, { steps: [0, step], every: 1 })
    await until(() => expect(says('way')).toContain('has chords in turn'))
    expect(says('way')).toContain(pad.name)
    expect(why).not.toBeNull()
    // Nothing was set there but the chords.
    expect(theirs().way).toBeUndefined()
    expect(host.arrangement.undoSteps).toHaveLength(before + 1)
    // The menu has no way lit: once the chords are known here the part says why there is no way to pick.
    await until(() => expect(shown('stroke-menu-way-held')).not.toBeNull())
    expect(lit(FIRST.id)).toBe(false)
    expect(drawn('p').dataset.way).toBeUndefined()
  }, 60_000)
})
