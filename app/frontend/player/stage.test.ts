// @vitest-environment jsdom

// A playable piece on its page: what the stage shows of the piece, what a hand
// does to it, and how it goes on by itself and is handed back.
//
// The piece is hand-made as `openPiece` answers with one: an arrangement of two
// sounds, the library's engine over its mocks, and a rig on it, so a bar is a
// bar of the engine's own. The canvas is a stand-in that keeps what was drawn.

import { afterEach, describe, expect, it, vi } from 'vitest'

import { createEngine, emptyPerformSet, engineStrip, type PerformSet } from '@kieranklaassen/live-mix'
import { asAudioContext, createMockContext } from '@kieranklaassen/live-mix/testing'

import { Arrangement } from '@/pages/live/arrangement'
import { PerformRig, followPiece, soundTrack } from '@/pages/live/perform'
import { createSampleRegion } from '@/pages/live/timeline-model'

import { START_LEAD_SEC } from './bridge'
import type { OpenedPiece } from './piece'
import { HAND_BACK_SECONDS, PRESS_AGAIN, UNPACKS_TO_MOST, beginStage, openStage, type StageOptions, type StageProgress } from './stage'
import { OUT_ALPHA, type FieldPalette } from './view'
import { DRIFT, DRIFT_BARS, STAY_BARS } from './wander'

const START = 100
const BAR = 2
const BED = soundTrack(7)
const BELL = soundTrack(8)

const PALETTE: FieldPalette = {
  ground: 'ground',
  line: 'line',
  playhead: 'playhead',
  strokes: ['one', 'two', 'three', 'four', 'five', 'six', 'none'],
}

/** Two scenes and a cue, each with a name that is not its id. */
function townSet(init: { rules?: boolean; scenes?: boolean } = {}): PerformSet {
  const rule = init.rules ? { follow: { a: 'next', b: 'next', chance: 1, after: { unit: 'bars', value: 2 } } } : {}
  return {
    ...emptyPerformSet(),
    scenes:
      init.scenes === false
        ? []
        : [
            { id: 'scene-1', name: 'Dawn', rides: { [BED]: 1, [BELL]: 0 }, dials: {}, ...(rule as object) },
            { id: 'scene-2', name: 'Night', rides: { [BED]: 0.5, [BELL]: 1 }, dials: {} },
          ],
    cues: [{ id: 'cue-1', name: 'Bell', sample: '8' }],
  }
}

/** Lets everything that is waiting on a promise run. */
const settle = () => new Promise<void>((resolve) => setTimeout(resolve, 0))

interface TownInit {
  set?: PerformSet
  /** The browser lets the sound start when it is asked. False for one that never answers. */
  sound?: boolean
}

/** What `openPiece` answers with, hand-made, and the clock it runs on. */
function town(init: TownInit = {}) {
  const arrangement = new Arrangement()
  arrangement.commit(
    [
      createSampleRegion({ sampleId: 7, name: 'Low hum', url: '/hum.wav', startSec: 0, sourceDurationSec: 4, id: 'a' }),
      createSampleRegion({ sampleId: 8, name: 'Bowl', url: '/bowl.wav', startSec: 4, sourceDurationSec: 4, id: 'b' }),
    ],
    'Paint',
  )
  arrangement.setPerform(init.set ?? townSet(), 'Add scenes')

  const ctx = createMockContext({ sampleRate: 48_000, currentTime: START })
  const engine = createEngine({
    context: asAudioContext(ctx),
    loop: { enabled: true, lengthSec: arrangement.snapshot.bars * BAR },
    setIntervalFn: () => 0 as unknown as ReturnType<typeof setInterval>,
    clearIntervalFn: () => {},
  })
  for (const track of [BED, BELL]) engine.addAudioTrack(track)
  const rig = new PerformRig(arrangement.snapshot.perform, { bpm: () => arrangement.bpm, seed: () => 1 })
  const unfollow = followPiece(rig, arrangement)
  rig.attach({ engine, strip: (track) => engineStrip(engine, track), host: () => {} })

  // The audio context as a page has it: suspended until it is asked from a press.
  let running = false
  let allowed = init.sound !== false
  const watching = new Set<() => void>()
  const context = {
    get currentTime() {
      return ctx.currentTime
    },
    get state() {
      return running ? 'running' : 'suspended'
    },
    resume: () => {
      // A browser that wants a press first never answers.
      if (!allowed) return new Promise<void>(() => {})
      running = true
      for (const listener of [...watching]) listener()
      return Promise.resolve()
    },
    addEventListener: (_type: 'statechange', listener: () => void) => void watching.add(listener),
    removeEventListener: (_type: 'statechange', listener: () => void) => void watching.delete(listener),
  }
  const log = { closed: 0 }
  const piece = {
    name: 'Town',
    arrangement,
    live: { context, engine },
    rig,
    silent: [{ name: 'Rain', why: 'Its audio is not with the piece.' }],
    setVolume: () => {},
    close: async () => {
      log.closed += 1
      unfollow()
      rig.dispose()
    },
  } as unknown as OpenedPiece
  return {
    piece,
    engine,
    rig,
    arrangement,
    log,
    /** The browser lets the sound start from here on, as it does from a press. */
    allow: () => void (allowed = true),
    /** Moves the audio clock in the steps the engine looks ahead by, which is what tells the rig of the time. */
    advance(seconds: number) {
      for (let passed = 0; passed < seconds - 1e-9; passed += 0.05) {
        ctx.advanceClock(0.05)
        engine.scheduler.tick('timer')
      }
    },
  }
}

/** The audio context `openStage` makes before it waits for anything: here only something to close. */
function madeContext() {
  const made = { state: 'suspended', closed: 0, close: async () => void (made.closed += 1) }
  return made
}

async function stageOn(played = town(), init: Partial<StageOptions> = {}) {
  const context = madeContext()
  const told: StageProgress[] = []
  const stage = await openStage({
    url: '/square/town/piece',
    palette: PALETTE,
    context: () => context as unknown as AudioContext,
    fetch: async () => Uint8Array.from([1, 2, 3]).buffer,
    open: async (_bytes, options) => {
      options.progress?.(0, 2)
      options.progress?.(2, 2)
      return played.piece
    },
    random: () => 0,
    progress: (progress) => void told.push(progress),
    ...init,
  })
  const changes = { count: 0 }
  stage.subscribe(() => void (changes.count += 1))
  return { stage, told, context, changes, ...played }
}

/** Starts the piece and lets its first line pass. */
async function playing(played = town(), init: Partial<StageOptions> = {}) {
  const on = await stageOn(played, init)
  await on.stage.play()
  on.advance(START_LEAD_SEC + 0.05)
  await settle()
  return on
}

const dial = (stage: Awaited<ReturnType<typeof stageOn>>['stage'], id: string) =>
  stage.state.dials.find((candidate) => candidate.id === id)!.value

afterEach(() => {
  vi.restoreAllMocks()
  vi.unstubAllGlobals()
  vi.useRealTimers()
})

describe('opening a piece on its stage', () => {
  it('makes the audio context at once, before anything is waited for', () => {
    const made = vi.fn(() => madeContext() as unknown as AudioContext)
    const fetched = vi.fn(() => new Promise<ArrayBuffer>(() => {}))
    void openStage({ url: '/square/town/piece', context: made, fetch: fetched })
    expect(made).toHaveBeenCalledTimes(1)
  })

  it('begins opening a piece ahead of a press, and wakes its sound from the press that comes', async () => {
    const context = { state: 'suspended', resumed: 0, resume: async () => void ((context.resumed += 1), (context.state = 'running')), close: async () => {} }
    const begun = beginStage({
      url: '/square/town/piece',
      context: () => context as unknown as AudioContext,
      fetch: () => new Promise<ArrayBuffer>(() => {}),
    })
    // The piece is still on its way, and nothing has asked the browser for sound.
    expect(context.resumed).toBe(0)
    begun.wake()
    expect(context.resumed).toBe(1)
    // A context that sounds already is left alone.
    begun.wake()
    expect(context.resumed).toBe(1)
  })

  it('leaves the browser alone for a piece begun with no press: the context it makes is not asked to run, nor the phone’s sound taken, until a press', () => {
    const made: Made[] = []
    class Made {
      state = 'suspended'
      resumed = 0
      constructor() {
        made.push(this)
      }
      resume = async () => void ((this.resumed += 1), (this.state = 'running'))
      close = async () => void (this.state = 'closed')
    }
    vi.stubGlobal('AudioContext', Made)
    // Safari's session, as an iPhone has it before anything asks for another.
    const session = { type: 'auto' }
    Object.defineProperty(navigator, 'audioSession', { value: session, configurable: true })
    try {
      const begun = beginStage({ url: '/square/town/piece', fetch: () => new Promise<ArrayBuffer>(() => {}) })
      expect(made).toHaveLength(1)
      expect(made[0]!.resumed).toBe(0)
      expect(session.type).toBe('auto')
      // The press: the phone sounds whatever its ring switch says, and the context is asked to run.
      begun.wake()
      expect(session.type).toBe('playback')
      expect(made[0]!.resumed).toBe(1)
    } finally {
      Reflect.deleteProperty(navigator, 'audioSession')
    }
  })

  it('tells how much of the file has come while it is fetched, and never more than all of it', async () => {
    const parts = [new Uint8Array(400), new Uint8Array(400), new Uint8Array(400)]
    const body = new ReadableStream<Uint8Array>({
      pull(controller) {
        const part = parts.shift()
        if (part) controller.enqueue(part)
        else controller.close()
      },
    })
    // The server said 1,000 bytes and 1,200 came: what a packed answer unpacks to.
    vi.stubGlobal('fetch', async () => new Response(body, { headers: { 'Content-Length': '1000' } }))
    const { told } = await stageOn(town(), { fetch: undefined })
    const file = told.filter((progress) => progress.step === 'file')
    expect(file[0]).toEqual({ step: 'file' })
    expect(file.at(-1)).toEqual({ step: 'file', got: 1000, of: 1000 })
    for (const progress of file) expect(progress.got ?? 0).toBeLessThanOrEqual(1000)
  })

  it('reads a file whose length the server did not say whole, and tells nothing of how much has come', async () => {
    vi.stubGlobal('fetch', async () => new Response(new Uint8Array(300)))
    const { told } = await stageOn(town(), { fetch: undefined })
    expect(told.filter((progress) => progress.step === 'file')).toEqual([{ step: 'file' }])
  })

  it('tells how far it has got: the file, then its sounds as they are made ready', async () => {
    const { told } = await stageOn()
    expect(told).toEqual([
      { step: 'file' },
      { step: 'sounds', ready: 0, of: 2 },
      { step: 'sounds', ready: 2, of: 2 },
    ])
  })

  it('hands the piece its audio context to play on, and how much its file may unpack to', async () => {
    const played = town()
    const open = vi.fn(async () => played.piece)
    const { context } = await stageOn(played, { open })
    expect(open.mock.calls[0]![1]).toMatchObject({ context, most: UNPACKS_TO_MOST })
  })

  it('hands the piece where it is to sound, where a page plays it into a mix of its own', async () => {
    const played = town()
    const open = vi.fn(async () => played.piece)
    const output = {} as AudioNode
    const { context } = await stageOn(played, { open, output })
    expect(open.mock.calls[0]![1]).toMatchObject({ context, output })

    // And nothing of the kind where it sounds by itself.
    const alone = vi.fn(async () => played.piece)
    await stageOn(town(), { open: alone })
    expect('output' in alone.mock.calls[0]![1]).toBe(false)
  })

  it('fetches the file with what the visitor is signed in with, as the site’s own address', async () => {
    const asked = vi.fn(async () => new Response(Uint8Array.from([1, 2, 3])))
    vi.stubGlobal('fetch', asked)
    const played = town()
    const open = vi.fn(async () => played.piece)
    await stageOn(played, { fetch: undefined, open })
    expect(asked).toHaveBeenCalledWith('/square/town/piece', { credentials: 'same-origin' })
    expect([...open.mock.calls[0]![0]]).toEqual([1, 2, 3])
  })

  it('says so when the file cannot be fetched, without its address', async () => {
    vi.stubGlobal('fetch', async () => new Response('', { status: 404 }))
    await expect(stageOn(town(), { fetch: undefined })).rejects.toThrow('The piece could not be fetched (404).')
  })

  it('stands with the piece as composed, by itself, and not playing', async () => {
    const { stage } = await stageOn()
    expect(stage.state).toMatchObject({
      name: 'Town',
      playing: false,
      scenes: [
        { id: 'scene-1', name: 'Dawn' },
        { id: 'scene-2', name: 'Night' },
      ],
      scene: null,
      queued: null,
      cues: [{ id: 'cue-1', name: 'Bell' }],
      byItself: true,
      performing: false,
      silent: [{ name: 'Rain', why: 'Its audio is not with the piece.' }],
      said: null,
    })
    expect(stage.state.dials.map((each) => [each.id, each.value, each.rest])).toEqual([
      ['energy', 1, 1],
      ['space', 0.5, 0.5],
      ['tone', 0.5, 0.5],
    ])
  })

  it('shows each sound in, and in the colour its strokes are drawn in: here the one for a sound with none', async () => {
    const { stage } = await stageOn()
    expect(stage.state.sounds.map((sound) => [sound.id, sound.name, sound.in, sound.held, sound.colour])).toEqual([
      [BED, 'Low hum', true, false, 'none'],
      [BELL, 'Bowl', true, false, 'none'],
    ])
  })

  it('hands out the same state until something changes', async () => {
    const { stage } = await stageOn()
    const before = stage.state
    expect(stage.state).toBe(before)
    stage.dial('tone', 0.2)
    expect(stage.state).not.toBe(before)
  })

  it('says why a piece could not be fetched, and gives the audio context back', async () => {
    const context = madeContext()
    await expect(
      openStage({
        url: '/square/gone/piece',
        context: () => context as unknown as AudioContext,
        fetch: async () => {
          throw new Error('The piece could not be fetched (404).')
        },
      }),
    ).rejects.toThrow('The piece could not be fetched (404).')
    expect(context.closed).toBe(1)
  })

  it('says why a file is not a piece, and gives the audio context back', async () => {
    const context = madeContext()
    await expect(
      openStage({
        url: '/square/town/piece',
        context: () => context as unknown as AudioContext,
        fetch: async () => Uint8Array.from([1]).buffer,
        open: async () => {
          throw new Error('This is not an Ambient piece.')
        },
      }),
    ).rejects.toThrow('This is not an Ambient piece.')
    expect(context.closed).toBe(1)
  })

  it('leaves the audio context open when a piece cannot be opened into a page\u2019s own mix: the context is that page\u2019s', async () => {
    const context = madeContext()
    const lent = { url: '/square/gone/piece', context: () => context as unknown as AudioContext, output: {} as AudioNode }
    const gone = async () => {
      throw new Error('The piece could not be fetched (404).')
    }
    await expect(openStage({ ...lent, fetch: gone })).rejects.toThrow('The piece could not be fetched (404).')
    await expect(
      openStage({
        ...lent,
        fetch: async () => Uint8Array.from([1]).buffer,
        open: async () => {
          throw new Error('This is not an Ambient piece.')
        },
      }),
    ).rejects.toThrow('This is not an Ambient piece.')
    expect(context.closed).toBe(0)
  })
})

describe('playing', () => {
  it('starts the piece in its first scene, which is where its way by itself begins', async () => {
    const { stage, engine } = await playing()
    expect(engine.transport.state).toBe('playing')
    expect(stage.state).toMatchObject({ playing: true, scene: 'scene-1', byItself: true, said: null })
  })

  it('starts a piece a hand has taken as the hand left it, in no scene of the stage’s choosing', async () => {
    const { stage } = await stageOn()
    stage.sound(BELL, false)
    await stage.play()
    expect(stage.state).toMatchObject({ playing: true, scene: null, byItself: false })
  })

  it('stops, and plays again from its start', async () => {
    const { stage, engine } = await playing()
    await stage.stop()
    expect(engine.transport.state).toBe('stopped')
    expect(stage.state.playing).toBe(false)
    await stage.play()
    expect(stage.state.playing).toBe(true)
  })

  it('says to press once more when the browser kept the sound off', async () => {
    vi.useFakeTimers()
    const { stage } = await stageOn(town({ sound: false }))
    const asked = stage.play()
    await vi.advanceTimersByTimeAsync(2000)
    await asked
    expect(stage.state).toMatchObject({ playing: false, said: PRESS_AGAIN })
  })

  it('asks the browser for the sound before it waits for anything, so the ask is inside the press', async () => {
    const played = town({ sound: false })
    const { stage } = await stageOn(played)
    const resume = vi.spyOn(played.piece.live.context, 'resume')
    played.allow()
    void stage.play()
    // Nothing has been awaited: the press is still on the stack.
    expect(resume).toHaveBeenCalledTimes(1)
    expect(played.piece.live.context.state).toBe('running')
  })

  it('says nothing of it once a later press starts the piece', async () => {
    vi.useFakeTimers()
    const { stage, allow } = await stageOn(town({ sound: false }))
    const asked = stage.play()
    await vi.advanceTimersByTimeAsync(2000)
    await asked
    expect(stage.state.said).toBe(PRESS_AGAIN)
    allow()
    await stage.play()
    expect(stage.state).toMatchObject({ playing: true, said: null })
  })
})

describe('a piece by itself', () => {
  it('goes from scene to scene in the order of their row, each for one pass of the loop', async () => {
    const { stage, advance, arrangement } = await playing()
    const stay = Math.min(STAY_BARS.max, Math.max(STAY_BARS.min, arrangement.snapshot.bars))
    // Looked at half a bar before and after each bar line a scene is due on.
    advance((stay - 0.5) * BAR)
    await settle()
    expect(stage.state).toMatchObject({ scene: 'scene-1', queued: null, byItself: true })
    advance(BAR)
    await settle()
    expect(stage.state).toMatchObject({ scene: 'scene-2', queued: null, byItself: true })
    // Every stay is as long as the first: the bar a scene lands on is its first bar there.
    advance((stay - 1) * BAR)
    await settle()
    expect(stage.state).toMatchObject({ scene: 'scene-2', queued: null, byItself: true })
    advance(BAR)
    await settle()
    expect(stage.state).toMatchObject({ scene: 'scene-1', queued: null, byItself: true })
  })

  it('moves the dials no scene sets, a step a bar, and never out of their stretch', async () => {
    // Chance answers 0: each dial heads for the low end of its stretch over the fewest bars.
    const { stage, advance } = await playing()
    advance(BAR)
    await settle()
    expect(dial(stage, 'energy')).toBeLessThan(1)
    expect(dial(stage, 'energy')).toBeGreaterThan(DRIFT.energy!.min)
    advance(DRIFT_BARS.min * BAR)
    await settle()
    expect(dial(stage, 'energy')).toBeCloseTo(DRIFT.energy!.min)
    expect(dial(stage, 'space')).toBeCloseTo(DRIFT.space!.min)
    expect(dial(stage, 'tone')).toBeCloseTo(DRIFT.tone!.min)
    expect(stage.state.byItself).toBe(true)
  })

  it('moves nothing while it is stopped', async () => {
    const { stage, advance } = await stageOn()
    advance(4 * BAR)
    await settle()
    expect(dial(stage, 'energy')).toBe(1)
    expect(stage.state.scene).toBeNull()
  })

  it('follows the rules its maker wrote, and holds each scene once a hand has taken it', async () => {
    const played = town({ set: townSet({ rules: true }) })
    const follow = vi.spyOn(played.rig, 'follow')
    const { stage, advance } = await playing(played)
    expect(follow).toHaveBeenLastCalledWith(true)
    // The rule sends Dawn on to Night after two bars: the wander's own stay is far longer.
    advance(4 * BAR)
    await settle()
    expect(stage.state.scene).toBe('scene-2')
    stage.dial('tone', 0.3)
    expect(follow).toHaveBeenLastCalledWith(false)
    stage.byItself(true)
    expect(follow).toHaveBeenLastCalledWith(true)
  })

  it('never follows rules where the maker wrote none', async () => {
    const played = town()
    const follow = vi.spyOn(played.rig, 'follow')
    await playing(played)
    expect(follow.mock.calls.every(([on]) => on === false)).toBe(true)
  })

  it('still breathes in a piece with no scenes', async () => {
    const { stage, advance } = await playing(town({ set: townSet({ scenes: false }) }))
    expect(stage.state).toMatchObject({ playing: true, scene: null, scenes: [] })
    advance(2 * BAR)
    await settle()
    expect(dial(stage, 'space')).toBeLessThan(0.5)
  })
})

describe('a hand on the piece', () => {
  it('takes it by going to a scene, which then stays', async () => {
    const { stage, advance, arrangement } = await playing()
    stage.go('scene-2')
    expect(stage.state).toMatchObject({ byItself: false, queued: 'scene-2' })
    advance(2 * BAR)
    await settle()
    expect(stage.state).toMatchObject({ scene: 'scene-2', queued: null })
    advance((arrangement.snapshot.bars + STAY_BARS.max + 2) * BAR)
    await settle()
    expect(stage.state).toMatchObject({ scene: 'scene-2', byItself: false })
  })

  it('takes it by moving a dial, which then stays where it was put', async () => {
    const { stage, advance } = await playing()
    // The other dials stay where the piece had drifted them to by then.
    const space = dial(stage, 'space')
    stage.dial('energy', 0.9)
    expect(stage.state.byItself).toBe(false)
    advance(6 * BAR)
    await settle()
    expect(dial(stage, 'energy')).toBe(0.9)
    expect(dial(stage, 'space')).toBe(space)
  })

  it('takes a sound out and brings it back, on the bar while the piece plays', async () => {
    const { stage, advance } = await playing()
    stage.sound(BED, false)
    expect(stage.state.byItself).toBe(false)
    advance(2 * BAR)
    await settle()
    expect(stage.state.sounds.find((sound) => sound.id === BED)!.in).toBe(false)
    stage.sound(BED, true)
    advance(2 * BAR)
    await settle()
    expect(stage.state.sounds.find((sound) => sound.id === BED)!.in).toBe(true)
  })

  it('moves a stopped piece at once: a scene, and a sound', async () => {
    const { stage } = await stageOn()
    stage.go('scene-2')
    expect(stage.state).toMatchObject({ scene: 'scene-2', queued: null, byItself: false })
    stage.sound(BELL, false)
    expect(stage.state.sounds.find((sound) => sound.id === BELL)!.in).toBe(false)
  })

  it('shows a sound the Energy dial holds down, though it is in', async () => {
    const { stage } = await stageOn()
    stage.dial('energy', 0)
    const held = stage.state.sounds.filter((sound) => sound.held)
    expect(held.length).toBeGreaterThan(0)
    expect(held.every((sound) => sound.in)).toBe(true)
    // The first sound of a piece is never held down: Energy always leaves something to hear.
    expect(stage.state.sounds.some((sound) => !sound.held)).toBe(true)
  })

  it('plays a cue without taking the piece', async () => {
    const played = town()
    const cue = vi.spyOn(played.rig, 'cue')
    const { stage } = await playing(played)
    stage.cue('cue-1')
    expect(cue).toHaveBeenCalledWith('cue-1')
    expect(stage.state.byItself).toBe(true)
  })

  it('resets the piece to as composed, and leaves it in no hand’s care nor its own', async () => {
    const { stage, advance } = await playing()
    advance(3 * BAR)
    await settle()
    expect(stage.state.performing).toBe(true)
    stage.reset()
    advance(3 * BAR)
    await settle()
    expect(stage.state).toMatchObject({ byItself: false, performing: false, scene: null })
    expect(dial(stage, 'energy')).toBe(1)
  })
})

describe('handing the piece back', () => {
  it('lets go of what the hand did, and goes on from the scene it was in', async () => {
    const played = town()
    const reset = vi.spyOn(played.rig, 'reset')
    const { stage, advance } = await playing(played)
    stage.go('scene-2')
    stage.sound(BED, false)
    advance(2 * BAR)
    await settle()
    stage.byItself(true)
    expect(reset).toHaveBeenLastCalledWith(HAND_BACK_SECONDS)
    expect(stage.state.byItself).toBe(true)
    advance(2 * BAR)
    await settle()
    expect(stage.state.scene).toBe('scene-2')
    expect(stage.state.sounds.find((sound) => sound.id === BED)!.in).toBe(true)
  })

  it('keeps out what its scene has out while it comes back, in the middle of a bar', async () => {
    const { stage, advance } = await playing()
    const bell = () => stage.state.sounds.find((sound) => sound.id === BELL)!
    advance(2 * BAR)
    await settle()
    expect(stage.state.scene).toBe('scene-1')
    expect(bell().in).toBe(false)
    stage.dial('tone', 0.2)
    advance(BAR / 2)
    stage.byItself(true)
    // The scene is gone back to at once: waiting for the bar would bring the bell in until then.
    expect(stage.state).toMatchObject({ scene: 'scene-1', queued: null, byItself: true })
    expect(bell().in).toBe(false)
    advance(BAR / 4)
    await settle()
    expect(bell().in).toBe(false)
  })

  it('stays as long in that scene as in any, counted from the hand-back', async () => {
    const { stage, advance, arrangement } = await playing()
    const stay = Math.min(STAY_BARS.max, Math.max(STAY_BARS.min, arrangement.snapshot.bars))
    advance((stay - 2) * BAR)
    await settle()
    stage.go('scene-2')
    advance(BAR)
    stage.byItself(true)
    advance((stay - 2) * BAR)
    await settle()
    expect(stage.state.scene).toBe('scene-2')
    advance(5 * BAR)
    await settle()
    expect(stage.state.scene).toBe('scene-1')
  })

  it('is taken again by pressing By itself off, and changes nothing when asked for what it is', async () => {
    const { stage, changes } = await playing()
    const before = changes.count
    stage.byItself(true)
    expect(changes.count).toBe(before)
    stage.byItself(false)
    expect(stage.state.byItself).toBe(false)
    expect(changes.count).toBe(before + 1)
  })

  it('puts a stopped piece back at once, in its first scene when it was in none', async () => {
    const played = town()
    const reset = vi.spyOn(played.rig, 'reset')
    const { stage } = await stageOn(played)
    stage.dial('tone', 0.1)
    stage.byItself(true)
    expect(reset).toHaveBeenLastCalledWith(0)
    expect(stage.state).toMatchObject({ byItself: true, scene: 'scene-1' })
    expect(dial(stage, 'tone')).toBe(0.5)
  })
})

/** A canvas that keeps what was drawn on it, 200 by 100, at the page's top left. */
function fieldCanvas() {
  const strokes: { fill: string; alpha: number; at: number[] }[] = []
  const lines: { fill: string; at: number[] }[] = []
  let path: number[] | null = null
  const surface = {
    fillStyle: '',
    globalAlpha: 1,
    setTransform: () => {},
    clearRect: () => {
      strokes.length = 0
      lines.length = 0
    },
    fillRect: (...at: number[]) => void lines.push({ fill: surface.fillStyle, at }),
    beginPath: () => {
      path = null
    },
    roundRect: (x: number, y: number, w: number, h: number) => {
      path = [x, y, w, h]
    },
    fill: () => {
      if (path) strokes.push({ fill: surface.fillStyle, alpha: surface.globalAlpha, at: path })
    },
  }
  const canvas = document.createElement('canvas')
  Object.defineProperty(canvas, 'clientWidth', { value: 200 })
  Object.defineProperty(canvas, 'clientHeight', { value: 100 })
  canvas.getContext = (() => surface) as unknown as HTMLCanvasElement['getContext']
  canvas.getBoundingClientRect = () => ({ left: 0, top: 0, width: 200, height: 100 }) as DOMRect
  const press = (x: number, y: number) =>
    canvas.dispatchEvent(new MouseEvent('click', { clientX: x, clientY: y, bubbles: true }))
  return { canvas, strokes, lines, press }
}

describe('the field', () => {
  it('is drawn when it is shown: every stroke, in its sound’s colour', async () => {
    const { stage } = await stageOn()
    const { canvas, strokes } = fieldCanvas()
    const leave = stage.show(canvas)
    expect(strokes).toHaveLength(2)
    expect(strokes.every((stroke) => stroke.alpha > OUT_ALPHA)).toBe(true)
    expect(canvas.width).toBe(200 * Math.min(2, window.devicePixelRatio || 1))
    leave()
  })

  it('takes a sound out when its stroke is pressed, draws it faint, and brings it back on another press', async () => {
    const { stage } = await stageOn()
    const { canvas, strokes, press } = fieldCanvas()
    stage.show(canvas)
    const [first] = strokes
    const middle = [first!.at[0]! + first!.at[2]! / 2, first!.at[1]! + first!.at[3]! / 2] as const
    press(...middle)
    expect(stage.state.sounds.find((sound) => sound.id === BED)).toMatchObject({ in: false })
    expect(stage.state.byItself).toBe(false)
    expect(strokes[0]!.alpha).toBe(OUT_ALPHA)
    expect(strokes[1]!.alpha).toBeGreaterThan(OUT_ALPHA)
    press(...middle)
    expect(stage.state.sounds.find((sound) => sound.id === BED)).toMatchObject({ in: true })
    expect(strokes[0]!.alpha).toBeGreaterThan(OUT_ALPHA)
  })

  it('does nothing on a press beside every stroke', async () => {
    const { stage } = await stageOn()
    const { canvas, press } = fieldCanvas()
    stage.show(canvas)
    press(199, 99)
    expect(stage.state.byItself).toBe(true)
    expect(stage.state.sounds.every((sound) => sound.in)).toBe(true)
  })

  it('draws faint a sound the Energy dial holds down', async () => {
    const { stage } = await stageOn()
    const { canvas, strokes } = fieldCanvas()
    stage.show(canvas)
    stage.dial('energy', 0)
    expect(strokes.some((stroke) => stroke.alpha === OUT_ALPHA)).toBe(true)
  })

  it('is let go of: a press does nothing more, and nothing more is drawn', async () => {
    const { stage } = await stageOn()
    const { canvas, strokes, press } = fieldCanvas()
    const leave = stage.show(canvas)
    leave()
    strokes.length = 0
    press(10, 10)
    stage.dial('tone', 0.2)
    expect(strokes).toHaveLength(0)
    expect(stage.state.sounds.every((sound) => sound.in)).toBe(true)
  })
})

describe('the beats of a piece', () => {
  it('are told as they fall while the piece plays, by the engine\u2019s own clock, and not once the listener has let go', async () => {
    const { stage, advance } = await playing()
    let beats = 0
    const leave = stage.onBeat(() => void (beats += 1))

    // A bar of the piece is two seconds, and four beats.
    advance(BAR)
    await settle()
    expect(beats).toBeGreaterThanOrEqual(3)
    expect(beats).toBeLessThanOrEqual(5)

    leave()
    const heard = beats
    advance(BAR)
    await settle()
    expect(beats).toBe(heard)
  })

  it('are told to nobody once the stage is closed', async () => {
    const { stage, advance } = await playing()
    let beats = 0
    stage.onBeat(() => void (beats += 1))
    await stage.close()
    advance(2 * BAR)
    await settle()
    expect(beats).toBe(0)
  })

  it('are not told while the piece is stopped', async () => {
    const { stage, advance } = await stageOn()
    let beats = 0
    stage.onBeat(() => void (beats += 1))
    advance(2 * BAR)
    await settle()
    expect(beats).toBe(0)
  })
})

describe('a stage that is done with', () => {
  it('stops the piece, closes it once, and tells nobody anything more', async () => {
    const { stage, log, changes, advance } = await playing()
    const before = changes.count
    await stage.close()
    await stage.close()
    expect(log.closed).toBe(1)
    advance(4 * BAR)
    await settle()
    expect(changes.count).toBe(before)
  })
})
