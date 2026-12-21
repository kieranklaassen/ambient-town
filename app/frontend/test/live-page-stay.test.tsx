// @vitest-environment jsdom
//
// The whole page, the passes of a stroke and Stay: a right-click on a stroke
// has the passes it is coming to as cells, a press on one hears that pass,
// and Stay keeps the stroke on the picked pass as one step of undo, or lets
// it move again. Find has Stay for the selected stroke, on the pass that
// sounds. On a remote the hearing and the keeping are the main station's.
//
// The rules are in pages/live/stroke-passes.test.ts and the menu's cells in
// stroke-menu-passes.test.tsx. What is read here is the piece the page keeps
// in the browser, the stroke as the field draws it, and the line that passes.
// jsdom has no audio, so no engine starts: a stroke of a take has no audio to
// render before it is kept, and a factory sound's chord is asked for and
// taken as made. What a press plays is read where the page first asks for it.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import type { Clip, Score } from '@kieranklaassen/live-mix'
import { act, cleanup, fireEvent, render, waitFor } from '@testing-library/react'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

import { createTestHost, memoryStorage, type TestHost } from '@/agent/testing'
import { FACTORY_SAMPLES, isFactorySampleId, variantOnChord } from '@/audio/factory-sounds'
import { factoryShift } from '@/audio/generated-sounds'
import type { LiveEngine } from '@/audio/live-engine'
import { strokeSounds } from '@/audio/passes'
import { LIVE_MIX_REF } from '@/audio/render-stamp'
import type { SoundLook } from '@/audio/sound-look'
import { DEFAULT_BARS, DEFAULT_BPM, setFieldBars, setFieldTempo } from '@/audio/tempo'
import { Arrangement } from '@/pages/live/arrangement'
import { SAVE_DELAY_MS, readStoredArrangement, storeArrangement } from '@/pages/live/arrangement-storage'
import { leaveMenuPartsOpen } from '@/pages/live/context-menu'
import Live from '@/pages/live/index'
import { chordChoices, chordNameOf } from '@/pages/live/stroke-chords'
import { stayLine, stayRefusal } from '@/pages/live/stroke-passes'
import { ROW_PX, createSampleRegion, type SampleRegion } from '@/pages/live/timeline-model'
import { createValueStore } from '@/pages/live/value-store'
import { testStroke } from '@/station/piece-testing'
import { Station } from '@/station/station'
import { STATION_CHOICE_KEY, STATION_PAGE_KEY } from '@/station/station-storage'
import { createTestLine, type TestLine } from '@/station/testing'

// The menu's parts, as a person leaves them who has opened each of them once.
beforeEach(() => leaveMenuPartsOpen(['chords', 'way', 'randomize', 'passes']))

vi.mock('@/audio/instrument-processor?worker&url', () => ({ default: '/instrument-processor.js' }))
vi.mock('@/audio/take-recorder-processor?worker&url', () => ({ default: '/take-recorder-processor.js' }))
vi.mock('@/audio/engine.wasm?url', () => ({ default: '/engine.wasm' }))
vi.mock('@inertiajs/react', () => import('../../../standalone/inertia-stub'))

/** What the page is watched doing, with nothing about it changed. */
const seen = vi.hoisted(() => ({
  /** The arrangement the page holds: its history is read from it. */
  piece: null as Arrangement | null,
  /** The sounds the page set out to play beside the piece, by sample id, in order. */
  auditioned: [] as number[],
  /** What went to the main station, in order: the tool and what it was called with. */
  sent: [] as { tool: string; args: Record<string, unknown> }[],
  /** Stops what the page auditions on a main station, as the page does when it stops what it plays beside the piece. */
  stopAudition: null as (() => boolean) | null,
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

// A sound the page plays beside the piece is asked of the main station first, and played here where there is none:
// that ask is noted, and so is every press that did go to a main station. Both go on as they were.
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
      const audition: typeof presses.audition = once(presses.audition, () => (soundId) => {
        seen.auditioned.push(soundId)
        return presses.audition(soundId)
      })
      const send: typeof presses.send = once(presses.send, () => (tool, args, press) => {
        const went = presses.send(tool, args, press)
        if (went) seen.sent.push({ tool, args })
        return went
      })
      // A pass heard on the main station is a press sent there too, kept so that what stops an audition stops it.
      const auditionPass: typeof presses.auditionPass = once(presses.auditionPass, () => (strokeId, pass) => {
        const went = presses.auditionPass(strokeId, pass)
        if (went) seen.sent.push({ tool: 'play_stroke_pass', args: { strokeId, pass } })
        return went
      })
      seen.stopAudition = presses.stopAudition
      return { ...presses, audition, auditionPass, send }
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

/** The piece's seed: what a stroke left to chance sounds on is read from it. */
const SEED = 7
/** A take: audio, with no chords to take, and nothing to render before a stroke of it is kept on a pass. */
const RAIN = 7
/**
 * Two strokes of the take, each left to chance on every other pass. On seed 7 `a` sounds on pass 1, where a stopped
 * piece is, and `b` sits passes 1, 3 and 4 out and sounds on 2 and 5.
 */
const TAKES = [testStroke('a', 2, { chance: 0.5 }), testStroke('b', 12, { row: 8, chance: 0.5 })]
/** A sound of the library that can be put a third up from its own chord. */
const pad = FACTORY_SAMPLES.find((each) => chordChoices(each.id).includes(2)) ?? FACTORY_SAMPLES[0]
/** A stroke of it that takes its own chord and the third above in turn, a pass each. */
const TURNS: SampleRegion = {
  ...createSampleRegion({ sampleId: pad.id, name: pad.name, url: pad.url, startSec: 2, sourceDurationSec: 8 }),
  id: 'p',
  durationSec: 4,
  chords: { steps: [0, 2], every: 1 },
}

// The field is 800 px wide for its 32 s: 25 px a second.
const FIELD = { width: 800, height: 24 * ROW_PX }
const MOUSE = { pointerType: 'mouse', pointerId: 1, button: 0, buttons: 1 }

/** jsdom lays nothing out: the field and the ruler over it are 800 px wide for 32 s, and the field 24 rows of 20 px tall. */
function layOutTheField() {
  vi.stubGlobal('ResizeObserver', NothingToObserve)
  vi.stubGlobal('CompressionStream', undefined)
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
/** A press on a stroke, let go where it came down: it is the one stroke selected. */
const click = (id: string) =>
  act(async () => {
    fireEvent.pointerDown(drawn(id), { ...MOUSE, clientX: 10, clientY: 10 })
    fireEvent.pointerUp(drawn(id), { ...MOUSE, buttons: 0, clientX: 10, clientY: 10 })
  })

/** A right-click on a stroke: its menu, with the passes at its foot. */
async function menuOf(id: string) {
  await act(async () => {
    fireEvent(
      drawn(id),
      new PointerEvent('contextmenu', { bubbles: true, cancelable: true, button: 2, pointerId: 1, pointerType: 'mouse', clientX: 60, clientY: 30 }),
    )
  })
  await until(() => expect(shown('stroke-menu-passes')).not.toBeNull())
}
/** The cells of the passes, as each says its passes and what the stroke plays there. */
const cells = () => [...shown('stroke-menu-pass-cells')!.querySelectorAll('button')].map((each) => each.textContent)
/** The cells that are picked, by the first pass of each as the screen numbers it. */
const picked = () =>
  [...shown('stroke-menu-pass-cells')!.querySelectorAll('button')]
    .filter((each) => each.getAttribute('aria-checked') === 'true')
    .map((each) => Number(each.dataset.testid!.replace('stroke-menu-pass-', '')))
const stay = () => shown<HTMLButtonElement>('stroke-menu-pass-stay')!
const lit = () => stay().getAttribute('aria-checked') === 'true'

/**
 * The line that passes after Stay. It is among the top bar's notes where the layout has no status bar, and else
 * where the status bar has its hint: read from whichever is there.
 */
const says = () => shown('stay-note')?.textContent ?? shown('tool-hint')?.textContent ?? ''

/** Find, and the row of it with this title pressed. */
async function find(words: string, title: string) {
  await key({ key: 'k', code: 'KeyK', metaKey: true })
  await until(() => expect(shown('command-palette-input')).not.toBeNull())
  await act(async () => void fireEvent.change(shown('command-palette-input')!, { target: { value: words } }))
  const row = [...document.querySelectorAll<HTMLElement>('[data-testid="command-palette-row"]')].find((each) => each.textContent?.includes(title))
  if (!row) throw new Error(`Find has no "${title}"`)
  await act(async () => void fireEvent.click(row))
}
const STAY_IN_FIND = 'Stay: keep the selected stroke on the pass that sounds, or let it move'

describe('the page, the passes of a stroke and Stay', () => {
  beforeEach(() => {
    layOutTheField()
    seen.piece = null
    seen.auditioned.length = 0
    seen.sent.length = 0
  })

  afterEach(() => {
    cleanup()
    window.localStorage.clear()
    window.sessionStorage.clear()
    vi.unstubAllGlobals()
    vi.restoreAllMocks()
  })

  /** The page, opened on a piece the browser kept: the strokes given, of the take and of the factory sound, on seed 7. */
  async function open(strokes: SampleRegion[] = TAKES) {
    const stored = new Arrangement()
    stored.ensureSound({ sampleId: RAIN, name: 'Rain', url: '/rain.wav', colour: 1 })
    stored.ensureSound({ sampleId: pad.id, name: pad.name, url: pad.url, colour: 2 })
    stored.setSeed(SEED)
    stored.commit(strokes, 'Paint')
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
  const clipIn = (score: Score, id: string): Clip => {
    const clip = score.tracks.flatMap((track) => (track.kind === 'audio' ? track.clips : [])).find((each) => each.id === id)
    if (!clip) throw new Error(`no clip ${id} in the piece`)
    return clip
  }
  /** A stroke of that piece as it is written (its clip), and as a page that opens the piece reads it. */
  async function kept(id: string): Promise<{ clip: Clip; stroke: SampleRegion }> {
    const score = await written()
    const read = new Arrangement()
    read.adopt(score)
    return { clip: clipIn(score, id), stroke: read.strokes.find((stroke) => stroke.id === id)! }
  }
  const paintOf = (clip: Clip) => clip.meta?.paint as Record<string, unknown>
  /** The page's history: how many steps undo has, and what the last was named. */
  const steps = () => seen.piece!.undoSteps.length
  const lastStep = () => seen.piece!.undoLabel

  it('is about strokes the seed has sound on pass 1 and sit it out, and a factory sound with a chord a third up', () => {
    const sounds = (id: string) => Array.from({ length: 5 }, (_, pass) => strokeSounds({ id, chance: 0.5 }, pass, SEED))
    expect(sounds('a')[0]).toBe(true)
    expect(sounds('b')).toEqual([false, true, false, false, true])
    expect(isFactorySampleId(RAIN)).toBe(false)
    expect(isFactorySampleId(pad.id)).toBe(true)
    expect(chordNameOf(pad.id, 2, 0)).not.toBe(chordNameOf(pad.id, 0, 0))
  })

  it('keeps a stroke left to chance on a pass it sounds on, as one step of undo, with its chance kept for when it moves', async () => {
    await open()
    await menuOf('b')
    // The passes it is coming to, from the one the stopped piece is on: passes in a row that play the same are one cell.
    expect(cells().slice(0, 4)).toEqual(['1 sits out', '2 plays', '3–4 sits out', '5 plays'])
    // With no cell pressed the picked one is the pass that sounds now, which `b` sits out: Stay is held, and says why.
    expect(picked()).toEqual([1])
    expect(stay().disabled).toBe(true)
    expect(stay().title).toBe(stayRefusal(TAKES[1], 0, SEED))

    const before = steps()
    await press('stroke-menu-pass-2')
    // The pass is heard: the take itself, which is all a stroke with no chords plays.
    expect(seen.auditioned).toEqual([RAIN])
    expect(picked()).toEqual([2])
    expect(stay().disabled).toBe(false)
    expect(lit()).toBe(false)
    // Hearing it changed nothing.
    expect(steps()).toBe(before)

    await press('stroke-menu-pass-stay')
    await until(() => expect(steps()).toBe(before + 1))
    expect(lastStep()).toBe('Stay')
    // The line goes after a moment: it is read now, and held to the stroke the browser keeps below.
    const said = says()
    const { clip, stroke } = await kept('b')
    // A stroke with no chords plays the same whenever it sounds: the pass it keeps is 0.
    expect(stroke.stay).toBe(0)
    expect(stroke.chance).toBe(0.5)
    // As it is saved: the stroke as it moves, its chance on the clip, and one word more in its paint.
    expect(clip.chance).toBe(0.5)
    expect(paintOf(clip).stay).toBe(0)
    expect(paintOf(clip)).not.toHaveProperty('chance')
    // The other stroke is as it was.
    expect((await kept('a')).stroke.stay).toBeUndefined()
    expect(said).toBe(`"Rain" ${stayLine(stroke, 0)}.`)
    expect(said).toContain('stays: it sounds on every pass')
    // The menu is still open, and Stay is lit: the stroke stays on the picked cell.
    expect(lit()).toBe(true)

    // One step: undo has the stroke moving again, with nothing more to take back.
    await key({ key: 'z', code: 'KeyZ', metaKey: true })
    await until(() => expect(steps()).toBe(before))
    expect((await kept('b')).stroke.stay).toBeUndefined()
  }, 60_000)

  it('draws a stroke that stays as sounding on a pass its seed has it sit out, and tags it stays', async () => {
    await open()
    // The piece is stopped on pass 1: `a` sounds there and `b` sits it out, and is drawn so.
    expect(drawn('a').dataset.sitsOut).toBeUndefined()
    expect(drawn('b').dataset.sitsOut).toBe('true')
    expect(drawn('b').dataset.chord).toBeUndefined()
    expect(drawn('b').title).toContain('sits this pass out')

    await menuOf('b')
    await press('stroke-menu-pass-2')
    await press('stroke-menu-pass-stay')
    // Still on pass 1, which the seed leaves it silent on: it sounds on every pass now, and says that it stays.
    await until(() => expect(drawn('b').dataset.chord).toBe('stays'))
    expect(drawn('b').dataset.sitsOut).toBeUndefined()
    expect(drawn('b').title).toContain('stays')
    expect(drawn('b').title).not.toContain('sits this pass out')
    // The heading of the passes says so too.
    expect(shown('stroke-menu-passes')!.textContent).toContain('stays')
    // `a` moves as it did.
    expect(drawn('a').dataset.chord).toBeUndefined()
  }, 60_000)

  it('lets the stroke move again when Stay is pressed while it is lit', async () => {
    await open()
    await menuOf('b')
    await press('stroke-menu-pass-2')
    await press('stroke-menu-pass-stay')
    await until(() => expect(lit()).toBe(true))
    const before = steps()

    await press('stroke-menu-pass-stay')
    await until(() => expect(steps()).toBe(before + 1))
    expect(lastStep()).toBe('Let it move')
    expect(lit()).toBe(false)
    const said = says()
    const { clip, stroke } = await kept('b')
    expect(stroke.stay).toBeUndefined()
    expect(paintOf(clip)).not.toHaveProperty('stay')
    // It has the chance it had before it stayed.
    expect(stroke.chance).toBe(0.5)
    expect(clip.chance).toBe(0.5)
    expect(said).toBe(`"Rain" ${stayLine(stroke, 0)}.`)
    expect(said).toContain('moves again from pass to pass')
    // And sits pass 1 out again, with no word of staying.
    expect(drawn('b').dataset.sitsOut).toBe('true')
    expect(drawn('b').dataset.chord).toBeUndefined()
  }, 60_000)

  it('refuses Stay from Find on a pass the selected stroke sits out, and says why', async () => {
    await open()
    await click('b')
    const before = steps()
    const was = (await kept('b')).clip
    await find('stay', STAY_IN_FIND)
    await until(() => expect(says()).toBe('"Rain" sits pass 1 out: Stay keeps a pass it sounds on.'))
    expect(says()).toBe(stayRefusal(TAKES[1], 0, SEED))
    // Nothing for undo to take back, and the stroke is written as it was.
    expect(steps()).toBe(before)
    expect((await kept('b')).clip).toEqual(was)
    expect(drawn('b').dataset.sitsOut).toBe('true')
    expect(drawn('b').dataset.chord).toBeUndefined()
  }, 60_000)

  it('keeps the selected stroke on the pass that sounds from Find, and lets it move from there again', async () => {
    await open()
    await click('a')
    const before = steps()
    await find('stay', STAY_IN_FIND)
    await until(() => expect(steps()).toBe(before + 1))
    expect(lastStep()).toBe('Stay')
    expect(says()).toContain('stays: it sounds on every pass')
    expect(drawn('a').dataset.chord).toBe('stays')
    expect((await kept('a')).stroke.stay).toBe(0)

    // The same command on a stroke that stays is Stay pressed while lit.
    await find('stay', STAY_IN_FIND)
    await until(() => expect(steps()).toBe(before + 2))
    expect(lastStep()).toBe('Let it move')
    expect(says()).toContain('moves again from pass to pass')
    expect((await kept('a')).stroke.stay).toBeUndefined()
  }, 60_000)

  it('plays nothing and changes nothing under a press on a cell that sits out', async () => {
    await open()
    await menuOf('b')
    const before = steps()
    const was = (await kept('b')).clip
    // A cell that sounds is heard, or this test says nothing.
    await press('stroke-menu-pass-5')
    expect(seen.auditioned).toEqual([RAIN])

    await press('stroke-menu-pass-3')
    await press('stroke-menu-pass-1')
    // Each press picked its cell, and no sound was asked for.
    expect(picked()).toEqual([1])
    expect(seen.auditioned).toEqual([RAIN])
    // Stay is held for it, so there is nothing to keep either.
    expect(stay().disabled).toBe(true)
    expect(steps()).toBe(before)
    expect((await kept('b')).clip).toEqual(was)
    expect(drawn('b').dataset.chord).toBeUndefined()
  }, 60_000)

  it('tags a factory stroke kept on its second chord with the chord and stays', async () => {
    await open([TURNS])
    // The chords are named in the key of the piece.
    const shift = factoryShift(seen.piece!.snapshot.key)
    const [own, third] = [chordNameOf(pad.id, 0, shift)!, chordNameOf(pad.id, 2, shift)!]
    // On pass 1 it is on the first of its two chords, and says which.
    expect(drawn('p').dataset.chord).toBe(`${own} 1/2`)

    await menuOf('p')
    expect(cells()).toEqual([`1 ${own}`, `2 ${third}`])
    const before = steps()
    await press('stroke-menu-pass-2')
    // What is heard is the sound put on that chord, which is other audio than the sound as listed.
    expect(seen.auditioned).toEqual([variantOnChord(pad.id, undefined, 2)])
    await press('stroke-menu-pass-stay')
    await until(() => expect(drawn('p').dataset.chord).toBe(`${third} stays`))
    expect(steps()).toBe(before + 1)
    expect(lastStep()).toBe('Stay')
    expect(says()).toBe(`"${pad.name}" stays on ${third}, on every pass.`)

    const { clip, stroke } = await kept('p')
    // The pass kept is counted inside one round of its chords, and the chords are kept for when it moves.
    expect(stroke.stay).toBe(1)
    expect(stroke.chords).toEqual(TURNS.chords)
    expect(paintOf(clip).stay).toBe(1)
  }, 60_000)
})

const MAIN = 'Studio'

/** Enough of an engine for the tools that only ask that audio has started; the test host keeps what is auditioned. */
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

describe('the page as a remote, the passes of a stroke and Stay', () => {
  let host: TestHost
  let main: Station
  let saying: ReturnType<typeof setInterval>

  beforeEach(async () => {
    layOutTheField()
    seen.piece = null
    seen.auditioned.length = 0
    seen.sent.length = 0
    signedInShell()
    // This browser was made a remote before: it is one again as soon as it sees a main station.
    window.localStorage.setItem(STATION_CHOICE_KEY, 'control')

    line = createTestLine({ seed: 7 })
    line.set({ delayMs: 5 })
    host = createTestHost({ engine: STARTED })
    // The main station's piece: the stroke that sits pass 1 out and sounds on pass 2, on seed 7.
    host.arrangement.ensureSound({ sampleId: RAIN, name: 'Rain', url: '/rain.wav', colour: 1 })
    host.arrangement.setSeed(SEED)
    host.arrangement.commit([TAKES[1]], 'Paint')
    ;({ main, saying } = startMain(host))

    render(<Live samples={[]} />)
    // The page is a remote once it has the main station's piece on its field.
    await until(() => expect(shown('sounds-on-main')).not.toBeNull(), 8000)
    await until(() => expect(onField()).toEqual(['b']), 8000)
    // What the page sent as it became a remote is not what is read here: only what the presses below send.
    seen.sent.length = 0
  })

  afterEach(() => {
    cleanup()
    clearInterval(saying)
    main.close()
    window.localStorage.clear()
    window.sessionStorage.clear()
    vi.unstubAllGlobals()
    vi.restoreAllMocks()
    setFieldTempo(DEFAULT_BPM)
    setFieldBars(DEFAULT_BARS)
  })

  /** The stroke as the main station holds it. */
  const theirs = () => host.arrangement.strokes.find((stroke) => stroke.id === 'b')!

  it('sends a press on a cell and Stay to the main station, with the pass as the screen numbers it', async () => {
    await menuOf('b')
    expect(cells().slice(0, 2)).toEqual(['1 sits out', '2 plays'])
    const before = host.arrangement.undoSteps.length

    // A cell that sits out has nothing to hear there either: nothing is sent.
    await press('stroke-menu-pass-1')
    expect(seen.sent).toEqual([])

    // The hearing is the main station's: the pass goes there by its number on the screen, and is played there.
    await press('stroke-menu-pass-2')
    expect(seen.sent).toEqual([{ tool: 'play_stroke_pass', args: { strokeId: 'b', pass: 2 } }])
    await until(() => expect(host.page.playingSampleId).toBe(RAIN))
    // This page played nothing itself.
    expect(seen.auditioned).toEqual([])
    expect(host.arrangement.undoSteps).toHaveLength(before)

    // So is the keeping: one stroke by its id, on that pass.
    await press('stroke-menu-pass-stay')
    expect(seen.sent[1]).toEqual({ tool: 'set_stroke_stay', args: { strokeIds: ['b'], pass: 2 } })
    await until(() => expect(theirs().stay).toBe(0))
    expect(host.arrangement.undoSteps).toHaveLength(before + 1)
    expect(host.arrangement.undoLabel).toBe('Stay')
    // The stroke on this field says it stays once the main station's word of it is here, and Stay is lit.
    await until(() => expect(drawn('b').dataset.chord).toBe('stays'))
    expect(drawn('b').dataset.sitsOut).toBeUndefined()
    await until(() => expect(lit()).toBe(true))

    // Pressed while lit, the stroke is let move there, with no pass said.
    await press('stroke-menu-pass-stay')
    expect(seen.sent[2]).toEqual({ tool: 'set_stroke_stay', args: { strokeIds: ['b'], stay: false } })
    expect(seen.sent).toHaveLength(3)
    await until(() => expect(theirs().stay).toBeUndefined())
    expect(host.arrangement.undoLabel).toBe('Let it move')
    expect(theirs().chance).toBe(0.5)
    await until(() => expect(drawn('b').dataset.chord).toBeUndefined())
  }, 60_000)
  it('has a pass that is heard on the main station stopped by what stops an audition there', async () => {
    // Nothing of this page's is heard there yet.
    expect(seen.stopAudition!()).toBe(false)
    await menuOf('b')
    await press('stroke-menu-pass-2')
    await until(() => expect(host.page.playingSampleId).toBe(RAIN))

    // The pass is this page's to stop, as a sound it auditions is: once.
    await act(async () => void expect(seen.stopAudition!()).toBe(true))
    await until(() => expect(host.page.playingSampleId).toBeNull())
    expect(seen.stopAudition!()).toBe(false)
  }, 60_000)

  it('says why from Find where the selected stroke sits the pass out, and sends nothing', async () => {
    await click('b')
    await find('stay', STAY_IN_FIND)
    await until(() => expect(says()).toBe('"Rain" sits pass 1 out: Stay keeps a pass it sounds on.'))
    expect(seen.sent).toEqual([])
    expect(theirs().stay).toBeUndefined()
  }, 60_000)

})
