// Performing a piece: the names a scene knows a sound by, the three dials
// every piece has, and the rig, with no sound on and on the library's engine
// over its recording mocks. 120 BPM in four: a beat is 0.5 s and a bar 2 s.
// The engine's loop is 8 bars (16 s) and its audio clock starts at 100.

import { describe, expect, it, vi } from 'vitest'

import {
  DEFAULT_DIAL_GLIDE_SECONDS,
  DIAL_RIDE_LAYER,
  MAX_RIDE,
  RIDE_ARRIVAL_TIME_CONSTANT,
  SCENE_RIDE_LAYER,
  createEngine,
  emptyPerformSet,
  engineStrip,
  type PerformDial,
  type PerformEvent,
  type PerformScene,
  type PerformSet,
} from '@kieranklaassen/live-mix'
import {
  MockAudioBuffer,
  asAudioContext,
  createMockContext,
  type MockAudioParam,
  type MockGainNode,
} from '@kieranklaassen/live-mix/testing'

import { Arrangement } from './arrangement'
import {
  DialMacro,
  ENERGY_DIAL,
  ENERGY_OVERLAP,
  KEYS_TRACK,
  PERFORM_DIALS,
  PerformRig,
  SPACE_DIAL,
  TONE_DIAL,
  energyOf,
  followPiece,
  isIn,
  ladderOf,
  playOnceRead,
  playableSet,
  soundTrack,
  standardDials,
  storableSet,
  trackSound,
  type MainPerformance,
  type PerformedPiece,
  type RigEngine,
} from './perform'
import { createSampleRegion } from './timeline-model'
import { createValueStore } from './value-store'

const START = 100
const BAR = 2

// Three painted sounds, in the order they were first used: the bed never leaves under Energy.
const BED = soundTrack(7)
const BELL = soundTrack(8)
const WIND = soundTrack(9)
const TRACKS = [BED, BELL, WIND]
const REST = { energy: 1, space: 0.5, tone: 0.5 }

function scene(id: string, overrides: Partial<PerformScene> = {}): PerformScene {
  return { id, name: id, rides: {}, dials: {}, ...overrides }
}

function twoScenes(): PerformSet {
  return {
    ...emptyPerformSet(),
    scenes: [
      scene('dawn', { rides: { [BED]: 1, [BELL]: 0 } }),
      scene('night', { rides: { [BED]: 0.5, [BELL]: 1 } }),
    ],
  }
}

/** A dial of another name, as a game or an agent gives a piece one. */
const GLOW: PerformDial = { id: 'glow', name: 'Glow', value: 0.2, targets: [{ kind: 'host', id: 'glow' }] }

/** A rig on a piece of three sounds, with no sound on. */
function rigOf(set: PerformSet = twoScenes(), tracks: readonly string[] = TRACKS, tempo: () => number = () => 120) {
  const rig = new PerformRig(set, { bpm: tempo, seed: () => 1 })
  rig.setPiece(set, tracks)
  return rig
}

/** What a ride was told the last time it was moved: its approach, then its arrival when it has one. */
function lastWord(param: MockAudioParam | null) {
  const events = param?.events ?? []
  const from = events.map((event) => event.method).lastIndexOf('cancelScheduledValues')
  return events.slice(from + 1).filter((event) => event.method === 'setTargetAtTime')
}

/** An engine with a track for each sound, and what a rig plays on of it. */
function sound(tracks: readonly string[] = TRACKS) {
  const ctx = createMockContext({ sampleRate: 48_000, currentTime: START })
  const engine = createEngine({
    context: asAudioContext(ctx),
    loop: { enabled: true, lengthSec: 8 * BAR },
    setIntervalFn: () => 0 as unknown as ReturnType<typeof setInterval>,
    clearIntervalFn: () => {},
  })
  for (const track of tracks) engine.addAudioTrack(track)
  // What Space and Tone were handed: [dial, value, seconds].
  const hosted: [string, number, number][] = []
  const host: RigEngine = {
    engine,
    strip: (track) => engineStrip(engine, track),
    host: (id, value, glide) => hosted.push([id, value, glide.seconds]),
  }
  const ride = (track: string, layer: string = SCENE_RIDE_LAYER): MockAudioParam | null => {
    const node = engine.track(track).strip.rideNode(layer) as unknown as MockGainNode | null
    return node?.gain ?? null
  }
  return {
    ctx,
    engine,
    host,
    hosted,
    /** Move the audio clock and run one scheduler pass, which is what tells the rig of the time. */
    advance: (sec: number) => {
      ctx.advanceClock(sec)
      engine.scheduler.tick('timer')
    },
    /** A track's ride on a layer, as the graph was told. */
    ride,
    /** The last approach a ride was given: [value, at, timeConstant]. */
    approach: (track: string, layer?: string) => lastWord(ride(track, layer))[0]?.args,
    /** The short approach that closes it when its morph ends, when it has one: [value, at, timeConstant]. */
    arrival: (track: string, layer?: string) => lastWord(ride(track, layer))[1]?.args,
  }
}

/** A rig with the sound on. */
function liveRig(set: PerformSet = twoScenes(), tracks: readonly string[] = TRACKS) {
  const rig = rigOf(set, tracks)
  const made = sound(tracks)
  rig.attach(made.host)
  const events: PerformEvent[] = []
  rig.onEvent((event) => events.push(event))
  return { rig, events, ...made }
}

const tone = () => new MockAudioBuffer(1, 48_000, 48_000) as unknown as AudioBuffer

describe('the name a scene knows a sound by', () => {
  it('is the track the sound plays through, and reads back as the sound', () => {
    expect(soundTrack(7)).toBe('brush-7')
    expect(trackSound(soundTrack(1_000_000_123))).toBe(1_000_000_123)
    expect(trackSound(soundTrack(0))).toBe(0)
  })

  it('is no sound for the keys, nor for a track that is not a painted sound’s', () => {
    expect(KEYS_TRACK).toBe('synth')
    expect(trackSound(KEYS_TRACK)).toBeNull()
    expect(trackSound('clips')).toBeNull()
    expect(trackSound('brush-')).toBeNull()
    expect(trackSound('brush-x')).toBeNull()
    // Only the name the app itself would give the track.
    expect(trackSound('brush-07')).toBeNull()
    expect(trackSound('brush-1.5')).toBeNull()
  })
})

describe('the three dials every piece has', () => {
  it('are Energy all the way up, and Space and Tone in the middle', () => {
    expect(PERFORM_DIALS.map((dial) => [dial.id, dial.name, dial.rest])).toEqual([
      ['energy', 'Energy', 1],
      ['space', 'Space', 0.5],
      ['tone', 'Tone', 0.5],
    ])
    expect([ENERGY_DIAL, SPACE_DIAL, TONE_DIAL]).toEqual(['energy', 'space', 'tone'])
    // As a set plays them, they start where they rest.
    expect(standardDials(TRACKS).map((dial) => [dial.id, dial.name, dial.value])).toEqual(
      PERFORM_DIALS.map((dial) => [dial.id, dial.name, dial.rest]),
    )
  })

  it('climbs Energy through the sounds in the order they were first used, and leaves the first alone', () => {
    const [energy] = standardDials(TRACKS)
    expect(energy.targets).toEqual([
      { kind: 'ride', track: BELL, input: { min: 0, max: 0.75 }, curve: 's' },
      { kind: 'ride', track: WIND, input: { min: 0.5, max: 1 }, curve: 's' },
    ])
    // Another order of the sounds is another ladder.
    const reordered = standardDials([WIND, BED, BELL])[0].targets
    expect(reordered.map((target) => target.kind === 'ride' && target.track)).toEqual([BED, BELL])
  })

  it('has nothing for Energy to move in a piece of one sound or none', () => {
    expect(standardDials([])[0].targets).toEqual([])
    expect(standardDials([BED])[0].targets).toEqual([])
  })

  it('hands Space and Tone to whatever plays the set', () => {
    const [, space, toneDial] = standardDials(TRACKS)
    expect(space.targets).toEqual([{ kind: 'host', id: 'space' }])
    expect(toneDial.targets).toEqual([{ kind: 'host', id: 'tone' }])
  })
})

describe('the set as it plays and as the piece keeps it', () => {
  it('plays with the three dials first, worked out from the sounds the piece has now', () => {
    const stored = { ...twoScenes(), dials: [GLOW] }
    const playable = playableSet(stored, TRACKS)
    expect(playable.dials.map((dial) => dial.id)).toEqual(['energy', 'space', 'tone', 'glow'])
    expect(playable.dials[0]).toEqual(standardDials(TRACKS)[0])
    expect(playable.dials[3]).toBe(GLOW)
    // Everything else is the piece's own, and the piece's set is left as it was.
    expect(playable.scenes).toBe(stored.scenes)
    expect({ ...playable, dials: [] }).toEqual({ ...stored, dials: [] })
    expect(stored.dials).toEqual([GLOW])
  })

  it('does not play a dial the piece kept under the name of one of the three', () => {
    const stale: PerformDial = { id: 'energy', name: 'Old energy', value: 0.3, targets: [] }
    const playable = playableSet({ ...emptyPerformSet(), dials: [stale, GLOW] }, [BED, BELL])
    expect(playable.dials.map((dial) => dial.name)).toEqual(['Energy', 'Space', 'Tone', 'Glow'])
    expect(playable.dials[0].value).toBe(1)
  })

  it('is kept without the three dials, and with every other one', () => {
    const stored = { ...twoScenes(), dials: [GLOW] }
    expect(storableSet(playableSet(stored, TRACKS))).toEqual(stored)
    expect(storableSet(playableSet(emptyPerformSet(), TRACKS))).toEqual(emptyPerformSet())
    // A scene still says where the three stand: only the dials themselves are left out.
    const kept = storableSet(playableSet({ ...stored, scenes: [scene('low', { dials: { energy: 0.2 } })] }, TRACKS))
    expect(kept.scenes[0].dials).toEqual({ energy: 0.2 })
  })
})

describe('in and out', () => {
  it('counts anything a listener would hear as in', () => {
    expect(isIn(1)).toBe(true)
    expect(isIn(MAX_RIDE)).toBe(true)
    expect(isIn(0.01)).toBe(true)
    expect(isIn(0.001)).toBe(false)
    expect(isIn(0)).toBe(false)
  })
})

describe('what Energy lets through', () => {
  const set = playableSet(emptyPerformSet(), TRACKS)
  const at = (energy: number, track: string) => energyOf(set, { energy }, track)

  it('is everything with the dial all the way up, and the first sound alone with it all the way down', () => {
    expect(TRACKS.map((track) => at(1, track))).toEqual([1, 1, 1])
    expect(TRACKS.map((track) => at(0, track))).toEqual([1, 0, 0])
  })

  it('brings the sounds in one after another, each still rising as the next begins', () => {
    expect(ENERGY_OVERLAP).toBe(0.5)
    // The second sound has the first three quarters of the travel, the third the last half.
    expect(at(0.375, BELL)).toBeCloseTo(0.5)
    expect(at(0.375, WIND)).toBe(0)
    expect(at(0.5, WIND)).toBe(0)
    expect(at(0.75, BELL)).toBe(1)
    expect(at(0.75, WIND)).toBeCloseTo(0.5)
    // Between a half and three quarters both are on their way.
    expect(at(0.6, BELL)).toBeGreaterThan(at(0.6, WIND))
    expect(at(0.6, BELL)).toBeLessThan(1)
    expect(at(0.6, WIND)).toBeGreaterThan(0)
  })

  it('never takes a sound down as the dial goes up', () => {
    for (const track of TRACKS) {
      let last = -1
      for (let step = 0; step <= 100; step += 1) {
        const now = at(step / 100, track)
        expect(now, `${track} at ${step}`).toBeGreaterThanOrEqual(last)
        last = now
      }
    }
  })

  it('is the dial at rest where nobody says where it stands, and all of a track the dial does not move', () => {
    expect(energyOf(set, {}, WIND)).toBe(1)
    expect(at(0, KEYS_TRACK)).toBe(1)
    expect(at(0, soundTrack(404))).toBe(1)
    // A set with no Energy dial holds nothing down.
    expect(energyOf(emptyPerformSet(), { energy: 0 }, WIND)).toBe(1)
  })

  it('climbs through the painted sounds that have a stroke, first used first', () => {
    expect(
      ladderOf([
        { sampleId: 9, strokes: 2 },
        { sampleId: 7, strokes: 0 },
        { sampleId: 8, strokes: 1 },
      ]),
    ).toEqual([WIND, BELL])
    expect(ladderOf([])).toEqual([])
  })
})

describe('a rig before the sound is on', () => {
  it('stands on the piece as composed: no scene, nothing ridden, every dial at rest', () => {
    const rig = rigOf()
    expect(rig.snapshot).toMatchObject({
      scene: null,
      queued: null,
      rides: {},
      queuedRides: {},
      dials: REST,
      following: false,
      performing: false,
      live: false,
    })
    expect(rig.snapshot.set).toEqual(playableSet(twoScenes(), TRACKS))
    expect(rig.clock.get()).toEqual({ queuedInBeats: null, followInBeats: null })
    expect(rig.rideOf(BED)).toBe(1)
    expect(rig.headingOf(BED)).toBe(1)
  })

  it('follows its rules from the start when the set says so', () => {
    const rig = new PerformRig({ ...twoScenes(), follow: true }, { bpm: () => 120, seed: () => 1 })
    expect(rig.snapshot.following).toBe(true)
  })

  it('is in a scene the moment it is asked for, with nothing to wait for', () => {
    const rig = rigOf()
    expect(rig.go('night')).toBe(true)
    expect(rig.snapshot).toMatchObject({
      scene: 'night',
      queued: null,
      rides: { [BED]: 0.5, [BELL]: 1 },
      performing: true,
    })
    expect(rig.rideOf(BED)).toBe(0.5)
    // The line and the morph it was asked with are for an engine: here it stands at once all the same.
    expect(rig.go('dawn', { quantize: 4, morphBars: 8 })).toBe(true)
    expect(rig.snapshot.rides).toEqual({ [BED]: 1, [BELL]: 0 })
  })

  it('says no to a scene the set does not have, and nothing changes', () => {
    const rig = rigOf()
    const before = rig.snapshot
    const told = vi.fn()
    rig.subscribe(told)
    expect(rig.go('dusk')).toBe(false)
    expect(rig.snapshot).toBe(before)
    expect(told).not.toHaveBeenCalled()
  })

  it('leaves a sound the scene does not name where it was', () => {
    const rig = rigOf()
    rig.ride(WIND, 0)
    rig.go('night')
    expect(rig.snapshot.rides).toEqual({ [BED]: 0.5, [BELL]: 1, [WIND]: 0 })
  })

  it('puts the dials a scene names where it has them, and leaves the others', () => {
    const set = twoScenes()
    set.scenes[0].dials = { energy: 0.4, ghost: 0.9 }
    const rig = rigOf(set)
    rig.dial('tone', 0.3)
    rig.go('dawn')
    // A dial the set no longer has is not brought back by a scene that still names it.
    expect(rig.snapshot.dials).toEqual({ energy: 0.4, space: 0.5, tone: 0.3 })
  })

  it('rides one sound anywhere from out to pushed forward', () => {
    const rig = rigOf()
    rig.ride(BELL, 0.25)
    expect(rig.rideOf(BELL)).toBe(0.25)
    rig.ride(BELL, 5)
    expect(rig.rideOf(BELL)).toBe(MAX_RIDE)
    rig.ride(BELL, -1)
    expect(rig.rideOf(BELL)).toBe(0)
    rig.ride(BELL, Number.NaN)
    expect(rig.rideOf(BELL)).toBe(0)
    expect(rig.snapshot.scene).toBeNull()
  })

  it('toggles a sound out and in again, and says where it is going', () => {
    const rig = rigOf()
    expect(rig.toggle(BELL)).toBe(0)
    expect(rig.rideOf(BELL)).toBe(0)
    expect(rig.headingOf(BELL)).toBe(0)
    expect(rig.toggle(BELL)).toBe(1)
    expect(rig.rideOf(BELL)).toBe(1)
    // A sound a scene holds halfway is in: a press takes it out, and the next brings it back whole.
    rig.go('night')
    expect(rig.toggle(BED)).toBe(0)
    expect(rig.toggle(BED)).toBe(1)
    expect(rig.rideOf(BED)).toBe(1)
    // One too quiet to hear counts as out.
    rig.ride(WIND, 0.001)
    expect(rig.toggle(WIND)).toBe(1)
  })

  it('puts a dial between its ends, and says no to one the set does not have', () => {
    const rig = rigOf({ ...twoScenes(), dials: [GLOW] })
    expect(rig.dial('energy', 0.3)).toBe(true)
    expect(rig.dial('glow', 0.9)).toBe(true)
    expect(rig.snapshot.dials).toEqual({ energy: 0.3, space: 0.5, tone: 0.5, glow: 0.9 })
    expect(rig.dial('space', 7)).toBe(true)
    expect(rig.dial('tone', -7)).toBe(true)
    expect(rig.snapshot.dials).toMatchObject({ space: 1, tone: 0 })
    expect(rig.dial('nothing', 0.5)).toBe(false)
    expect(rig.snapshot.dials).not.toHaveProperty('nothing')
  })

  it('tells nobody of a dial put where it already stands', () => {
    const rig = rigOf()
    rig.dial('energy', 0.3)
    const told = vi.fn()
    rig.subscribe(told)
    expect(rig.dial('energy', 0.3)).toBe(true)
    expect(told).not.toHaveBeenCalled()
  })

  it('does not count a dial at rest or a sound as composed as performing', () => {
    const rig = rigOf()
    rig.dial('energy', 1)
    rig.dial('space', 0.5)
    rig.ride(BELL, 1)
    expect(rig.snapshot.performing).toBe(false)
    expect(rig.snapshot.rides).toEqual({ [BELL]: 1 })

    rig.dial('space', 0.6)
    expect(rig.snapshot.performing).toBe(true)
    rig.dial('space', 0.5)
    expect(rig.snapshot.performing).toBe(false)

    rig.ride(BELL, 0.9)
    expect(rig.snapshot.performing).toBe(true)
    rig.ride(BELL, 1)
    expect(rig.snapshot.performing).toBe(false)
  })

  it('is performing while a scene is in play, even one that leaves everything as composed', () => {
    const rig = rigOf({ ...emptyPerformSet(), scenes: [scene('all', { rides: { [BED]: 1, [BELL]: 1 } })] })
    rig.go('all')
    expect(rig.snapshot.performing).toBe(true)
  })

  it('has no cue to play and no scene waiting to call off', () => {
    const rig = rigOf({ ...twoScenes(), cues: [{ id: 'bell', name: 'Bell', sample: '8' }] })
    const told = vi.fn()
    rig.subscribe(told)
    expect(rig.cue('bell')).toBeNull()
    expect(rig.fire(8)).toBeNull()
    rig.cancel()
    rig.refresh()
    expect(told).not.toHaveBeenCalled()
  })

  it('captures what stands as a scene: every sound of the piece and every dial', () => {
    const rig = rigOf()
    rig.ride(BELL, 0)
    rig.dial('tone', 0.2)
    const kept = rig.capture({ id: 'kept', name: 'Kept' })
    expect(kept).toEqual({
      id: 'kept',
      name: 'Kept',
      rides: { [BED]: 1, [BELL]: 0, [WIND]: 1 },
      dials: { energy: 1, space: 0.5, tone: 0.2 },
    })
    // It is the caller's to write into the piece: the set has not changed, and the rig is in no scene.
    expect(rig.snapshot.set.scenes.map((each) => each.id)).toEqual(['dawn', 'night'])
    expect(rig.snapshot.scene).toBeNull()
    // And it is a copy: a dial turned afterwards does not reach into it.
    rig.dial('tone', 0.9)
    expect(kept.dials.tone).toBe(0.2)
  })

  it('captures a sound that is ridden though the piece no longer has it', () => {
    const rig = rigOf()
    rig.ride(soundTrack(404), 0.5)
    expect(rig.capture({ id: 'kept', name: 'Kept' }).rides).toEqual({
      [BED]: 1,
      [BELL]: 1,
      [WIND]: 1,
      [soundTrack(404)]: 0.5,
    })
  })

  it('resets to the piece as composed', () => {
    const rig = rigOf({ ...twoScenes(), dials: [GLOW] })
    rig.go('night')
    rig.ride(WIND, 0)
    rig.dial('energy', 0.2)
    rig.dial('glow', 1)
    rig.reset()
    expect(rig.snapshot).toMatchObject({
      scene: null,
      rides: {},
      dials: { ...REST, glow: 0.2 },
      performing: false,
    })
    expect(rig.rideOf(WIND)).toBe(1)
  })

  it('switches its follow rules on and off whatever the set says', () => {
    const rig = rigOf()
    const told = vi.fn()
    rig.subscribe(told)
    rig.follow(true)
    expect(rig.snapshot.following).toBe(true)
    rig.follow(true)
    expect(told).toHaveBeenCalledTimes(1)
    rig.follow(false)
    expect(rig.snapshot.following).toBe(false)
    // Following is no change to the music: the piece is still as composed, and a reset leaves the switch alone.
    rig.follow(true)
    expect(rig.snapshot.performing).toBe(false)
    rig.reset()
    expect(rig.snapshot.following).toBe(true)
  })
})

describe('where a rig stands, for whoever reads it', () => {
  it('is the same object until something in it changes', () => {
    const rig = rigOf()
    const first = rig.snapshot
    expect(rig.snapshot).toBe(first)
    rig.dial('tone', 0.2)
    const second = rig.snapshot
    expect(second).not.toBe(first)
    expect(rig.snapshot).toBe(second)
    // What the change did not touch is the very same too.
    expect(second.rides).toBe(first.rides)
    expect(second.queuedRides).toBe(first.queuedRides)
    expect(second.set).toBe(first.set)
    expect(second.dials).not.toBe(first.dials)
    rig.ride(BELL, 0)
    expect(rig.snapshot.dials).toBe(second.dials)
    expect(rig.snapshot.rides).not.toBe(second.rides)
  })

  it('tells whoever listens after each change, until they stop', () => {
    const rig = rigOf()
    const seen: (string | null)[] = []
    const stop = rig.subscribe(() => seen.push(rig.snapshot.scene))
    rig.go('night')
    rig.ride(WIND, 0)
    rig.dial('energy', 0.5)
    rig.reset()
    // Each is told once, with the change already to be read.
    expect(seen).toEqual(['night', 'night', 'night', null])
    stop()
    rig.go('dawn')
    expect(seen).toHaveLength(4)
  })

  it('does not tell a listener that left while the others were being told', () => {
    const rig = rigOf()
    const late = vi.fn()
    let stopLate = () => {}
    rig.subscribe(() => stopLate())
    stopLate = rig.subscribe(late)
    rig.go('night')
    expect(late).not.toHaveBeenCalled()
  })
})

describe('a rig when the sound comes on', () => {
  it('plays what stood until then on the engine, at once', () => {
    const rig = rigOf()
    rig.go('dawn')
    rig.ride(WIND, 0.5)
    rig.dial('energy', 0)
    rig.dial('space', 0.8)
    rig.follow(true)
    const before = rig.snapshot
    const told = vi.fn()
    rig.subscribe(told)
    const { host, hosted, approach, ride } = sound()
    rig.attach(host)

    expect(told).toHaveBeenCalled()
    expect(rig.snapshot).toMatchObject({ ...before, live: true })
    // The scene's rides and the hand's, with no morph: it is where the music already was.
    expect(approach(BED)).toEqual([1, START, 0.005])
    expect(approach(BELL)).toEqual([0, START, 0.005])
    expect(approach(WIND)).toEqual([0.5, START, 0.005])
    // Energy all the way down holds every sound but the first, on a layer of its own.
    expect(approach(BELL, DIAL_RIDE_LAYER)).toEqual([0, START, 0.005])
    expect(approach(WIND, DIAL_RIDE_LAYER)).toEqual([0, START, 0.005])
    expect(ride(BED, DIAL_RIDE_LAYER)).toBeNull()
    // Space and Tone are handed over where they stood.
    expect(hosted.slice(-2)).toEqual([
      ['space', 0.8, 0],
      ['tone', 0.5, 0],
    ])
  })

  it('touches no strip for a piece that is as composed', () => {
    const { rig, ride, hosted } = liveRig()
    expect(rig.snapshot).toMatchObject({ live: true, performing: false, scene: null, rides: {}, dials: REST })
    for (const track of TRACKS) {
      expect(ride(track)).toBeNull()
      expect(ride(track, DIAL_RIDE_LAYER)).toBeNull()
    }
    // The engine's Space and Tone are told where the dials rest.
    expect(new Set(hosted.map(([id, value]) => `${id} ${value}`))).toEqual(new Set(['space 0.5', 'tone 0.5']))
  })

  it('goes to a scene at once while the transport stands still, over the set’s morph', () => {
    const { rig, approach, events } = liveRig()
    expect(rig.go('night')).toBe(true)
    // Two bars at 120 are 4 s, approached over four time constants.
    expect(approach(BED)).toEqual([0.5, START, 1])
    expect(approach(BELL)).toEqual([1, START, 1])
    expect(rig.snapshot).toMatchObject({ scene: 'night', queued: null, rides: { [BED]: 0.5, [BELL]: 1 } })
    expect(events.filter((event) => event.type === 'scene')).toEqual([{ type: 'scene', scene: 'night', at: START, seconds: 4 }])
    expect(rig.go('dusk')).toBe(false)
  })

  it('waits for the bar while the piece plays, and says what waits', () => {
    const { rig, engine, advance, approach, ride } = liveRig()
    engine.transport.start()
    advance(0.5)
    rig.go('night')
    expect(rig.snapshot).toMatchObject({ scene: null, queued: 'night', rides: {}, performing: false })
    expect(rig.clock.get().queuedInBeats).toBe(3)
    expect(ride(BED)).toBeNull()
    advance(1.3) // 1.8: the line at 2 s is still outside the lookahead
    expect(ride(BED)).toBeNull()
    advance(0.15)
    expect(approach(BED)).toEqual([0.5, START + 2, 1])
    expect(rig.snapshot).toMatchObject({ scene: 'night', queued: null, performing: true })
    expect(rig.clock.get().queuedInBeats).toBeNull()
  })

  it('takes the line and the morph a move is asked with', () => {
    const { rig, engine, advance, approach } = liveRig()
    engine.transport.start()
    advance(0.7)
    // With no line and no morph it is there now, in the 5 ms nothing steps in.
    rig.go('night', { quantize: 'none', morphBars: 0 })
    expect(approach(BED)?.[0]).toBe(0.5)
    expect(approach(BED)?.[1]).toBeCloseTo(START + 0.7)
    expect(approach(BED)?.[2]).toBe(0.005)
    expect(rig.snapshot.scene).toBe('night')

    // On the beat, over one bar.
    rig.go('dawn', { quantize: 'beat', morphBars: 1 })
    expect(rig.snapshot.queued).toBe('dawn')
    advance(0.25)
    expect(approach(BELL)?.[0]).toBe(0)
    expect(approach(BELL)?.[1]).toBeCloseTo(START + 1)
    expect(approach(BELL)?.[2]).toBeCloseTo(0.5)

    // One sound, on the beat, over half a bar.
    advance(0.15)
    rig.ride(WIND, 0, { quantize: 'beat', morphBars: 0.5 })
    expect(rig.snapshot.queuedRides).toEqual({ [WIND]: 0 })
    advance(0.3)
    expect(approach(WIND)?.[0]).toBe(0)
    expect(approach(WIND)?.[1]).toBeCloseTo(START + 1.5)
    expect(approach(WIND)?.[2]).toBeCloseTo(0.25)
  })

  it('takes a scene’s own morph, and a set’s own line', () => {
    const set = twoScenes()
    set.quantize = 'beat'
    set.scenes[1].morphBars = 4
    const { rig, engine, advance, approach } = liveRig(set)
    engine.transport.start()
    advance(0.2)
    rig.go('night')
    advance(0.2)
    expect(approach(BED)?.[1]).toBeCloseTo(START + 0.5)
    expect(approach(BED)?.[2]).toBeCloseTo(2)
  })

  it('calls off a scene that waits', () => {
    const { rig, engine, advance, ride } = liveRig()
    engine.transport.start()
    advance(0.5)
    rig.go('dawn')
    rig.cancel()
    expect(rig.snapshot.queued).toBeNull()
    expect(rig.clock.get().queuedInBeats).toBeNull()
    advance(1.5)
    expect(ride(BELL)).toBeNull()
    expect(rig.snapshot.scene).toBeNull()
  })

  it('toggles a sound on the bar, and a second press before the bar takes the first back', () => {
    const { rig, engine, advance, approach, ride } = liveRig()
    engine.transport.start()
    advance(0.5)
    expect(rig.toggle(BELL)).toBe(0)
    // It is still in until the line, and heading out.
    expect(rig.rideOf(BELL)).toBe(1)
    expect(rig.headingOf(BELL)).toBe(0)
    expect(rig.snapshot.queuedRides).toEqual({ [BELL]: 0 })
    expect(rig.toggle(BELL)).toBe(1)
    expect(rig.headingOf(BELL)).toBe(1)
    advance(1.45)
    expect(approach(BELL)).toEqual([1, START + 2, 1])

    // Past the line, the next press is for the bar after.
    advance(0.1)
    expect(rig.toggle(BELL)).toBe(0)
    advance(1.9)
    expect(approach(BELL)).toEqual([0, START + 4, 1])
    expect(rig.rideOf(BELL)).toBe(0)
    expect(rig.snapshot.queuedRides).toEqual({})
    // The others were never told anything.
    expect(ride(BED)).toBeNull()
  })

  it('turns Energy on the sounds it climbs through, at once, on a layer of its own', () => {
    const { rig, approach, ride } = liveRig()
    rig.go('night')
    const sceneMoves = ride(BELL)?.events.length
    expect(rig.dial('energy', 0.375)).toBe(true)
    // 80 ms unless the caller says: a dial is turned, not launched.
    expect(approach(BELL, DIAL_RIDE_LAYER)?.[0]).toBeCloseTo(0.5)
    expect(approach(BELL, DIAL_RIDE_LAYER)?.slice(1)).toEqual([START, 0.02])
    expect(approach(WIND, DIAL_RIDE_LAYER)).toEqual([0, START, 0.02])
    expect(ride(BED, DIAL_RIDE_LAYER)).toBeNull()
    // The scene's own approach goes on as it was.
    expect(ride(BELL)?.events.length).toBe(sceneMoves)

    rig.dial('energy', 0, { seconds: 2 })
    expect(approach(BELL, DIAL_RIDE_LAYER)).toEqual([0, START, 0.5])
    expect(rig.snapshot.dials.energy).toBe(0)
    expect(rig.snapshot.performing).toBe(true)
  })

  it('hands Space and Tone to the engine with where they were put and how long to take', () => {
    const { rig, hosted } = liveRig()
    const before = hosted.length
    expect(rig.dial('space', 0.9)).toBe(true)
    expect(rig.dial('tone', 0.1, { seconds: 1.5 })).toBe(true)
    expect(rig.dial('tone', -3)).toBe(true)
    expect(hosted.slice(before)).toEqual([
      ['space', 0.9, 0.08],
      ['tone', 0.1, 1.5],
      ['tone', 0, 0.08],
    ])
    // Where it already stands, and a dial the set does not have: nothing is handed over.
    expect(rig.dial('space', 0.9)).toBe(true)
    expect(rig.dial('nothing', 1)).toBe(false)
    expect(hosted).toHaveLength(before + 3)
    expect(rig.snapshot.dials).toEqual({ energy: 1, space: 0.9, tone: 0 })
  })

  it('plays a cue of the set on the next beat, or on the line it is asked with', async () => {
    const set = { ...twoScenes(), cues: [{ id: 'bell', name: 'Bell', sample: '8' }] }
    const { rig, ctx, engine, advance, events } = liveRig(set)
    await engine.samples.load('8', tone())
    engine.transport.start()
    advance(0.3)
    expect(rig.cue('bell')).toBeCloseTo(START + 0.5)
    expect(ctx.sources).toHaveLength(1)
    expect(ctx.sources[0].startCalls.last?.[0]).toBeCloseTo(START + 0.5)
    expect(events.at(-1)).toMatchObject({ type: 'cue', cue: 'bell' })
    expect(rig.cue('bell', { quantize: 'none' })).toBeCloseTo(START + 0.3)
    expect(rig.cue('bell', { quantize: 'bar' })).toBeCloseTo(START + 2)
    // Each press is a voice of its own.
    expect(ctx.sources).toHaveLength(3)
    // A cue is something that happens: the piece is still as composed.
    expect(rig.snapshot.performing).toBe(false)
  })

  it('plays nothing for a cue the set does not have, or one whose sound is not loaded', () => {
    const set = { ...twoScenes(), cues: [{ id: 'bell', name: 'Bell', sample: '8' }] }
    const { rig, ctx, events } = liveRig(set)
    expect(rig.cue('bell')).toBeNull()
    expect(rig.cue('nothing')).toBeNull()
    expect(rig.fire(8)).toBeNull()
    expect(ctx.sources).toHaveLength(0)
    expect(events.filter((event) => event.type === 'cue')).toEqual([])
  })

  it('fires any sound that is loaded as a cue of the moment, on the cue grid', async () => {
    const { rig, ctx, engine, advance, events } = liveRig()
    await engine.samples.load('9', tone())
    // At once while the transport stands still.
    expect(rig.fire(9)).toBe(START)
    engine.transport.start()
    advance(0.3)
    expect(rig.fire(9)).toBeCloseTo(START + 0.5)
    expect(rig.fire(9, { quantize: 'none' })).toBeCloseTo(START + 0.3)
    expect(ctx.sources).toHaveLength(3)
    expect(ctx.sources[0].loop).toBe(false)
    expect(events.filter((event) => event.type === 'cue').map((event) => event.cue)).toEqual([
      'sound-9',
      'sound-9',
      'sound-9',
    ])
    expect(rig.fire(10)).toBeNull()
  })

  it('captures what is sounding, a sound that waits for its line where it is going', () => {
    const { rig, engine, advance } = liveRig()
    rig.go('night')
    rig.dial('energy', 0.6)
    engine.transport.start()
    advance(0.5)
    rig.ride(BELL, 0)
    expect(rig.capture({ id: 'kept', name: 'Kept' })).toEqual({
      id: 'kept',
      name: 'Kept',
      rides: { [BED]: 0.5, [BELL]: 0, [WIND]: 1 },
      dials: { energy: 0.6, space: 0.5, tone: 0.5 },
    })
  })

  it('resets to the piece as composed, in the time it is given', () => {
    const { rig, approach, hosted, events } = liveRig()
    rig.go('dawn')
    rig.dial('energy', 0.2)
    rig.dial('space', 1)
    rig.reset(2)
    expect(approach(BED)).toEqual([1, START, 0.5])
    expect(approach(BELL)).toEqual([1, START, 0.5])
    expect(approach(BELL, DIAL_RIDE_LAYER)).toEqual([1, START, 0.5])
    expect(hosted.slice(-2)).toEqual([
      ['space', 0.5, 2],
      ['tone', 0.5, 2],
    ])
    expect(rig.snapshot).toMatchObject({ scene: null, queued: null, rides: {}, dials: REST, performing: false })
    expect(events.at(-1)).toEqual({ type: 'scene', scene: null, at: START, seconds: 2 })

    // Half a second unless told, and at once for a piece that is being put away.
    rig.go('dawn')
    rig.reset()
    expect(approach(BELL)).toEqual([1, START, 0.125])
    rig.go('dawn')
    rig.reset(0)
    expect(approach(BELL)).toEqual([1, START, 0.005])
  })

  it('drops a scene and a sound that wait when it is reset', () => {
    const { rig, engine, advance, ride } = liveRig()
    engine.transport.start()
    advance(0.5)
    rig.go('night')
    rig.ride(WIND, 0)
    rig.reset()
    expect(rig.snapshot).toMatchObject({ queued: null, queuedRides: {} })
    advance(1.5)
    expect(ride(WIND)).toBeNull()
    expect(rig.snapshot.scene).toBeNull()
  })

  it('hands over by a scene’s rule once following is on, on the bar the rule names', () => {
    const set = twoScenes()
    set.scenes[0].follow = { a: 'next', b: 'stay', chance: 1, after: { unit: 'bars', value: 2 } }
    const { rig, engine, advance } = liveRig(set)
    rig.go('dawn')
    engine.transport.start()
    advance(5)
    // The set does not follow its rules, so nothing has.
    expect(rig.snapshot).toMatchObject({ scene: 'dawn', following: false })
    expect(rig.clock.get().followInBeats).toBeNull()
    rig.follow(true)
    expect(rig.snapshot.following).toBe(true)
    expect(rig.clock.get().followInBeats).toBe(8)
    advance(3.95)
    expect(rig.snapshot.scene).toBe('night')
    // Night has no rule: the set rests there.
    expect(rig.clock.get().followInBeats).toBeNull()
  })

  it('draws its rules from the piece’s seed: the same seed is the same evening', () => {
    const evening = (seed: number): string[] => {
      const set = { ...twoScenes(), follow: true }
      set.scenes.push(scene('noon'), scene('dusk'))
      for (const each of set.scenes) {
        each.follow = { a: 'other', b: 'stay', chance: 0.8, after: { unit: 'bars', value: 1 } }
      }
      const rig = new PerformRig(set, { bpm: () => 120, seed: () => seed })
      const { host, engine, advance } = sound()
      rig.attach(host)
      const scenes: string[] = []
      rig.onEvent((event) => {
        if (event.type === 'scene' && event.scene) scenes.push(event.scene)
      })
      rig.go('dawn')
      engine.transport.start()
      for (let pass = 0; pass < 400; pass += 1) advance(0.1)
      return scenes
    }
    const first = evening(7)
    expect(first.length).toBeGreaterThan(10)
    expect(evening(7)).toEqual(first)
    expect(evening(8)).not.toEqual(first)
  })

  it('reads the field’s tempo whenever a line is looked for', () => {
    let bpm = 60
    const rig = rigOf(twoScenes(), TRACKS, () => bpm)
    const { host, engine, advance, approach, arrival } = sound()
    rig.attach(host)
    engine.transport.start()
    advance(0.5)
    rig.go('night')
    // At 60 a bar is 4 s, and the two bars of the morph are 8.
    expect(rig.clock.get().queuedInBeats).toBe(4)
    advance(3.4)
    expect(approach(BED)).toEqual([0.5, START + 4, 2])
    // When the morph ends the sound is where the scene has it, not 2% short of it.
    expect(arrival(BED)).toEqual([0.5, START + 12, RIDE_ARRIVAL_TIME_CONSTANT])

    // The tempo doubles: the next bar line is two seconds on from this one, at 4 beats to the 2 s.
    bpm = 120
    advance(0.6)
    rig.go('dawn')
    advance(1.4)
    expect(approach(BELL)?.[1]).toBeCloseTo(START + 6)
    expect(approach(BELL)?.[2]).toBeCloseTo(1)
  })
})

describe('a scene that names a sound the piece no longer has', () => {
  const set: PerformSet = {
    ...emptyPerformSet(),
    scenes: [scene('thin', { rides: { [BED]: 0.5, [soundTrack(404)]: 0 } })],
  }

  it('is gone to all the same, and rides the sounds there are', () => {
    const { rig, approach } = liveRig(set)
    expect(rig.go('thin')).toBe(true)
    expect(approach(BED)?.[0]).toBe(0.5)
    expect(rig.snapshot).toMatchObject({ scene: 'thin', rides: { [BED]: 0.5, [soundTrack(404)]: 0 } })
    // Turned by hand it is still nothing to stumble over.
    expect(rig.toggle(soundTrack(404))).toBe(1)
    expect(() => rig.reset()).not.toThrow()
  })

  it('is ridden as the scene has it once it has a track', () => {
    const { rig, engine } = liveRig(set)
    rig.go('thin')
    const late = engine.addAudioTrack(soundTrack(404))
    expect(late.strip.rideNode(SCENE_RIDE_LAYER)).toBeNull()
    rig.refresh()
    const gain = (late.strip.rideNode(SCENE_RIDE_LAYER) as unknown as MockGainNode).gain
    expect(gain.lastEvent('setTargetAtTime')?.args[0]).toBe(0)
  })
})

describe('a rig whose engine goes and comes', () => {
  it('keeps the performance when the engine goes, and lets every strip go', () => {
    const { rig, approach, hosted, engine, advance } = liveRig()
    rig.go('dawn')
    rig.ride(WIND, 0.25)
    rig.dial('energy', 0.375)
    rig.dial('space', 0.9)
    rig.follow(true)
    const before = rig.snapshot
    const told = vi.fn()
    rig.subscribe(told)
    rig.detach()

    expect(told).toHaveBeenCalled()
    expect(rig.snapshot).toMatchObject({ ...before, live: false })
    for (const track of TRACKS) expect(approach(track)?.[0], track).toBe(1)
    expect(approach(BELL, DIAL_RIDE_LAYER)?.[0]).toBe(1)
    // The engine's Space and Tone are given back where the dials rest.
    expect(hosted.slice(-2)).toEqual([
      ['space', 0.5, 0.08],
      ['tone', 0.5, 0.08],
    ])
    expect(rig.clock.get()).toEqual({ queuedInBeats: null, followInBeats: null })

    // The engine it left is not listened to any more.
    told.mockClear()
    engine.transport.start()
    advance(3)
    expect(told).not.toHaveBeenCalled()
    // And with no engine a move stands at once again.
    rig.go('night')
    expect(rig.snapshot).toMatchObject({ scene: 'night', rides: { [BED]: 0.5, [BELL]: 1, [WIND]: 0.25 } })
  })

  it('goes without its engine twice over and nobody is told the second time', () => {
    const { rig } = liveRig()
    rig.detach()
    const told = vi.fn()
    rig.subscribe(told)
    rig.detach()
    expect(told).not.toHaveBeenCalled()
  })

  it('keeps the performance when its engine was closed before it let go', () => {
    const { rig, engine } = liveRig()
    rig.go('dawn')
    rig.dial('energy', 0.2)
    engine.dispose()
    expect(() => rig.detach()).not.toThrow()
    expect(rig.snapshot).toMatchObject({
      live: false,
      scene: 'dawn',
      rides: { [BED]: 1, [BELL]: 0 },
      dials: { energy: 0.2 },
    })
    // And it goes on from there with no engine.
    expect(rig.go('night')).toBe(true)
  })

  it('drops what was waiting for its line when the engine goes', () => {
    const { rig, engine, advance } = liveRig()
    rig.go('dawn')
    engine.transport.start()
    advance(0.5)
    rig.go('night')
    rig.ride(WIND, 0)
    rig.detach()
    expect(rig.snapshot).toMatchObject({ scene: 'dawn', queued: null, queuedRides: {}, rides: { [BED]: 1, [BELL]: 0 } })
    expect(rig.headingOf(WIND)).toBe(1)
  })

  it('takes the performance up again on the next engine', () => {
    const { rig } = liveRig()
    rig.go('night')
    rig.dial('energy', 0)
    rig.detach()
    rig.ride(WIND, 0.5)
    const next = sound()
    rig.attach(next.host)
    expect(next.approach(BED)).toEqual([0.5, START, 0.005])
    expect(next.approach(BELL)).toEqual([1, START, 0.005])
    expect(next.approach(WIND)).toEqual([0.5, START, 0.005])
    expect(next.approach(BELL, DIAL_RIDE_LAYER)).toEqual([0, START, 0.005])
    expect(rig.snapshot).toMatchObject({ scene: 'night', live: true, dials: { energy: 0 } })
  })

  it('lets go of one engine when it is handed another', () => {
    const first = liveRig()
    const { rig } = first
    rig.go('dawn')
    const second = sound()
    rig.attach(second.host)
    expect(first.approach(BELL)?.[0]).toBe(1)
    expect(second.approach(BELL)?.[0]).toBe(0)
    // Only the second one's clock moves it now.
    first.engine.transport.start()
    first.advance(0.5)
    rig.go('night')
    expect(rig.snapshot).toMatchObject({ scene: 'night', queued: null })
    expect(second.approach(BELL)?.[0]).toBe(1)
  })

  it('puts a ride back on a track the graph made anew', () => {
    const { rig, engine, ride } = liveRig()
    rig.go('dawn')
    rig.dial('energy', 0.375)
    const before = [ride(BED)?.events.length, ride(BELL)?.events.length]
    rig.refresh()
    // Nothing had gone: nothing is told twice.
    expect([ride(BED)?.events.length, ride(BELL)?.events.length]).toEqual(before)

    engine.removeTrack(BELL)
    engine.addAudioTrack(BELL)
    expect(ride(BELL)).toBeNull()
    rig.refresh()
    expect(ride(BELL)?.lastEvent('setTargetAtTime')?.args[0]).toBe(0)
    expect(ride(BELL, DIAL_RIDE_LAYER)?.lastEvent('setTargetAtTime')?.args[0]).toBeCloseTo(0.5)
  })
})

describe('the piece under a rig', () => {
  it('changes nothing when it is told of the same set and the same sounds again', () => {
    const set = twoScenes()
    const rig = rigOf(set)
    const before = rig.snapshot
    const told = vi.fn()
    rig.subscribe(told)
    rig.setPiece(set, [...TRACKS])
    expect(told).not.toHaveBeenCalled()
    expect(rig.snapshot).toBe(before)
  })

  it('climbs Energy through the sounds the piece has now', () => {
    const set = twoScenes()
    const rig = rigOf(set, [BED])
    expect(rig.snapshot.set.dials[0].targets).toEqual([])
    rig.setPiece(set, TRACKS)
    expect(rig.snapshot.set.dials[0]).toEqual(standardDials(TRACKS)[0])
    // The order is part of it.
    rig.setPiece(set, [WIND, BELL, BED])
    expect(rig.snapshot.set.dials[0]).toEqual(standardDials([WIND, BELL, BED])[0])
  })

  it('keeps the scene in play and the dials where they stand through an edit of the set', () => {
    const set = twoScenes()
    const rig = rigOf(set)
    rig.go('night')
    rig.dial('tone', 0.2)
    const edited = { ...set, scenes: [...set.scenes, scene('noon')], dials: [GLOW] }
    rig.setPiece(edited, TRACKS)
    expect(rig.snapshot).toMatchObject({ scene: 'night', rides: { [BED]: 0.5, [BELL]: 1 } })
    // A dial the edit brought starts where it rests.
    expect(rig.snapshot.dials).toEqual({ energy: 1, space: 0.5, tone: 0.2, glow: 0.2 })
    expect(rig.go('noon')).toBe(true)

    // A dial the next edit takes away is gone from what is read.
    rig.dial('glow', 1)
    rig.setPiece({ ...edited, dials: [] }, TRACKS)
    expect(rig.snapshot.dials).toEqual({ energy: 1, space: 0.5, tone: 0.2 })
  })

  it('is in no scene once the one in play is deleted, with every sound left where it is', () => {
    const set = twoScenes()
    const rig = rigOf(set)
    rig.go('night')
    rig.setPiece({ ...set, scenes: [set.scenes[0]] }, TRACKS)
    expect(rig.snapshot).toMatchObject({ scene: null, rides: { [BED]: 0.5, [BELL]: 1 }, performing: true })
  })

  it('follows the set’s switch when the set changes it, and keeps a hand’s choice otherwise', () => {
    const set = twoScenes()
    const rig = rigOf(set)
    rig.follow(true)
    rig.setPiece({ ...set, scenes: [...set.scenes, scene('noon')] }, TRACKS)
    expect(rig.snapshot.following).toBe(true)
    rig.setPiece({ ...set, follow: true }, TRACKS)
    expect(rig.snapshot.following).toBe(true)
    rig.setPiece({ ...set, follow: false }, TRACKS)
    expect(rig.snapshot.following).toBe(false)
  })

  it('hands an edited set to the engine while the sound is on', () => {
    const set = twoScenes()
    const { rig, approach, events } = liveRig(set, [BED, BELL])
    rig.go('night')
    rig.dial('energy', 0)
    const told = vi.fn()
    rig.subscribe(told)
    const edited = { ...set, scenes: [...set.scenes, scene('noon', { rides: { [BELL]: 0.25 } })] }
    rig.setPiece(edited, [BED, BELL])
    expect(told).toHaveBeenCalled()
    expect(events.at(-1)).toEqual({ type: 'set' })
    expect(rig.snapshot).toMatchObject({ scene: 'night', dials: { energy: 0 } })
    expect(rig.snapshot.set.scenes.map((each) => each.id)).toEqual(['dawn', 'night', 'noon'])
    expect(rig.go('noon')).toBe(true)
    expect(approach(BELL)?.[0]).toBe(0.25)
  })

  it('follows the set’s switch while the sound is on, and keeps a hand’s choice otherwise', () => {
    const set = twoScenes()
    const { rig } = liveRig(set, [BED, BELL])
    rig.go('dawn')
    rig.follow(true)
    // A rule written on the scene in play is the hand's to go on following.
    const rule = { a: 'next', b: 'stay', chance: 1, after: { unit: 'bars', value: 2 } } as const
    const ruled = { ...set, scenes: [{ ...set.scenes[0], follow: rule }, set.scenes[1]] }
    rig.setPiece(ruled, [BED, BELL])
    expect(rig.snapshot.following).toBe(true)
    rig.setPiece({ ...ruled, follow: true }, [BED, BELL])
    expect(rig.snapshot.following).toBe(true)
    rig.setPiece({ ...ruled, follow: false }, [BED, BELL])
    expect(rig.snapshot.following).toBe(false)
  })

  it('holds a sound the piece has just been given down with the others, and lets go of one it lost', () => {
    const set = twoScenes()
    const { rig, engine, approach } = liveRig(set, [BED, BELL])
    rig.dial('energy', 0)
    expect(approach(BELL, DIAL_RIDE_LAYER)?.[0]).toBe(0)
    engine.addAudioTrack(WIND)
    rig.setPiece(set, TRACKS)
    expect(approach(WIND, DIAL_RIDE_LAYER)?.[0]).toBe(0)
    // A sound whose last stroke was erased is no longer on the ladder.
    rig.setPiece(set, [BED, WIND])
    expect(approach(BELL, DIAL_RIDE_LAYER)?.[0]).toBe(1)
    expect(approach(WIND, DIAL_RIDE_LAYER)?.[0]).toBe(0)
  })
})

describe('a rig kept on a piece', () => {
  function piece(set: PerformSet, sounds: PerformedPiece['snapshot']['sounds']) {
    const listeners = new Set<() => void>()
    const held = {
      snapshot: { perform: set, sounds },
      onChange(listener: () => void) {
        listeners.add(listener)
        return () => void listeners.delete(listener)
      },
      /** The piece changes, and says so. */
      change(next: Partial<PerformedPiece['snapshot']>) {
        held.snapshot = { ...held.snapshot, ...next }
        for (const listener of [...listeners]) listener()
      },
      listeners,
    }
    return held
  }

  it('takes the piece as it is at once, then each change of it, until it is stopped', () => {
    const rig = new PerformRig(emptyPerformSet(), { bpm: () => 120, seed: () => 1 })
    const set = twoScenes()
    const held = piece(set, [
      { sampleId: 7, strokes: 3 },
      { sampleId: 8, strokes: 0 },
      { sampleId: 9, strokes: 1 },
    ])
    const stop = followPiece(rig, held)
    expect(rig.snapshot.set.scenes).toEqual(set.scenes)
    // A sound with no stroke on the field is not one Energy climbs through.
    expect(rig.snapshot.set.dials[0]).toEqual(standardDials([BED, WIND])[0])

    held.change({
      sounds: [
        { sampleId: 7, strokes: 3 },
        { sampleId: 8, strokes: 1 },
        { sampleId: 9, strokes: 1 },
      ],
    })
    expect(rig.snapshot.set.dials[0]).toEqual(standardDials(TRACKS)[0])
    held.change({ perform: { ...set, scenes: [...set.scenes, scene('noon')] } })
    expect(rig.go('noon')).toBe(true)

    stop()
    expect(held.listeners.size).toBe(0)
    held.change({ perform: emptyPerformSet() })
    expect(rig.snapshot.set.scenes).toHaveLength(3)
  })

  it('has a scene the arrangement was just given to go to in the same turn', () => {
    const arrangement = new Arrangement()
    const rig = new PerformRig(arrangement.snapshot.perform, { bpm: () => arrangement.bpm, seed: () => 1 })
    const stop = followPiece(rig, arrangement)
    arrangement.commit(
      [
        createSampleRegion({ sampleId: 7, name: 'Bed', url: '/bed.wav', startSec: 0, sourceDurationSec: 4, id: 'a' }),
        createSampleRegion({ sampleId: 8, name: 'Bell', url: '/bell.wav', startSec: 4, sourceDurationSec: 4, id: 'b' }),
      ],
      'Paint',
    )
    expect(rig.snapshot.set.dials[0]).toEqual(standardDials([BED, BELL])[0])
    arrangement.setPerform(twoScenes(), 'Add scenes')
    expect(rig.go('night')).toBe(true)
    expect(rig.rideOf(BED)).toBe(0.5)
    // Undo takes the scenes away again, and the rig is in none of them.
    arrangement.undo()
    expect(rig.snapshot).toMatchObject({ scene: null, set: { scenes: [] } })
    expect(rig.go('night')).toBe(false)
    stop()
  })
})

describe('a cue or a sound of the hand played once its sound is read', () => {
  const stroke = (sampleId: number, id: string) =>
    createSampleRegion({ sampleId, name: `Sound ${sampleId}`, url: `/${sampleId}.wav`, startSec: 0, sourceDurationSec: 4, id })

  /** A piece whose cue "bell" plays sound 8, on a rig with the sound on that follows it. */
  function performed() {
    const arrangement = new Arrangement()
    arrangement.commit([stroke(7, 'a')], 'Paint')
    arrangement.setPerform({ ...emptyPerformSet(), cues: [{ id: 'bell', name: 'Bell', sample: '8' }] }, 'Add cue')
    const rig = new PerformRig(arrangement.snapshot.perform, { bpm: () => arrangement.bpm, seed: () => 1 })
    const stop = followPiece(rig, arrangement)
    const made = sound([BED])
    rig.attach(made.host)
    made.engine.transport.start()
    // A sound still to be read: `read` is its audio arriving, `fail` the reading going wrong.
    let read = async () => {}
    let fail = () => {}
    const reading = new Promise<void>((resolve, reject) => {
      read = async () => {
        await made.engine.samples.load('8', tone())
        resolve()
      }
      fail = () => reject(new Error('gone'))
    })
    return { arrangement, rig, stop, ...made, reading: () => reading, read, fail }
  }

  it('plays it when its sound is in, and answers when it starts', async () => {
    const { arrangement, rig, ctx, reading, read, stop } = performed()
    const cued = playOnceRead(arrangement, reading, () => rig.cue('bell', { quantize: 'none' }))
    expect(ctx.sources).toHaveLength(0)
    await read()
    expect(await cued).toBeCloseTo(START)
    expect(ctx.sources).toHaveLength(1)
    // A sound of the hand goes the same way.
    expect(await playOnceRead(arrangement, reading, () => rig.fire(8, { quantize: 'none' }))).toBeCloseTo(START)
    expect(ctx.sources).toHaveLength(2)
    stop()
  })

  it('plays nothing when its sound could not be read', async () => {
    const { arrangement, rig, ctx, reading, fail, stop } = performed()
    const cued = playOnceRead(arrangement, reading, () => rig.cue('bell', { quantize: 'none' }))
    fail()
    expect(await cued).toBeNull()
    expect(ctx.sources).toHaveLength(0)
    stop()
  })

  it('plays nothing on a piece that took the field while its sound was read', async () => {
    const { arrangement, rig, engine, ctx, reading, read, stop } = performed()
    // Another piece with a cue of the same id, which plays another sound: that one is here already.
    const other = new Arrangement()
    other.commit([stroke(7, 'a')], 'Paint')
    other.setPerform({ ...emptyPerformSet(), cues: [{ id: 'bell', name: 'Gong', sample: '9' }] }, 'Add cue')
    await engine.samples.load('9', tone())

    const cued = playOnceRead(arrangement, reading, () => rig.cue('bell', { quantize: 'none' }))
    const fired = playOnceRead(arrangement, reading, () => rig.fire(8, { quantize: 'none' }))
    arrangement.replace(other.score)
    await read()
    expect(await cued).toBeNull()
    expect(await fired).toBeNull()
    expect(ctx.sources).toHaveLength(0)
    stop()
  })
})

describe('what a rig tells of the music', () => {
  it('passes on bars, beats, scenes, rides, dials and cues as the engine tells them, until told to stop', async () => {
    const set = { ...twoScenes(), cues: [{ id: 'bell', name: 'Bell', sample: '8' }] }
    const rig = rigOf(set)
    const { host, engine, advance } = sound()
    const events: PerformEvent[] = []
    // Listening can start before there is an engine.
    const stop = rig.onEvent((event) => events.push(event))
    rig.attach(host)
    await engine.samples.load('8', tone())
    events.length = 0

    engine.transport.start()
    advance(0.05)
    rig.go('night')
    rig.dial('tone', 0.3)
    rig.cue('bell')
    for (let pass = 0; pass < 40; pass += 1) advance(0.05)
    const of = <T extends PerformEvent['type']>(type: T) =>
      events.filter((event): event is Extract<PerformEvent, { type: T }> => event.type === type)
    expect(of('queue')).toEqual([{ type: 'queue', scene: 'night' }])
    // Each move says how long the sound takes over it: the scene its two bars, the dial its glide.
    expect(of('scene')).toEqual([{ type: 'scene', scene: 'night', at: START + 2, seconds: 4 }])
    expect(of('ride').map((event) => [event.track, event.value, event.at])).toEqual([
      [BED, 0.5, START + 2],
      [BELL, 1, START + 2],
    ])
    expect(of('dial')).toEqual([
      { type: 'dial', dial: 'tone', value: 0.3, at: expect.closeTo(START + 0.05), seconds: DEFAULT_DIAL_GLIDE_SECONDS },
    ])
    expect(of('cue')).toEqual([{ type: 'cue', cue: 'bell', at: expect.closeTo(START + 0.5) }])
    // Each beat a little ahead of where it falls, with the time it falls on.
    expect(of('beat').map((event) => [event.bar, event.beat, event.at])).toEqual([
      [0, 0, expect.closeTo(START)],
      [0, 1, expect.closeTo(START + 0.5)],
      [0, 2, expect.closeTo(START + 1)],
      [0, 3, expect.closeTo(START + 1.5)],
      [1, 0, expect.closeTo(START + 2)],
    ])
    expect(of('bar').map((event) => event.bar)).toEqual([0, 1])

    const heard = events.length
    stop()
    for (let pass = 0; pass < 20; pass += 1) advance(0.05)
    rig.go('dawn', { quantize: 'none' })
    expect(events).toHaveLength(heard)
  })

  it('goes on telling a listener from before of the engine that comes next', () => {
    const { rig, events } = liveRig()
    rig.detach()
    events.length = 0
    rig.go('dawn')
    // With no engine nothing is reported.
    expect(events).toEqual([])
    const next = sound()
    rig.attach(next.host)
    events.length = 0
    rig.go('night')
    expect(events.at(-1)).toEqual({ type: 'scene', scene: 'night', at: START, seconds: 4 })
  })

  it('counts the beats down to a scene that waits, a step with each beat', () => {
    const { rig, engine, advance } = liveRig()
    const counted: [number | null, number][] = []
    rig.clock.subscribe(() =>
      counted.push([rig.clock.get().queuedInBeats, engine.transport.position().positionSec]),
    )
    engine.transport.start()
    advance(0.05)
    rig.go('night')
    for (let pass = 0; pass < 60; pass += 1) advance(0.05)
    // Asked just after a bar line: four beats, then one fewer as each beat is reported, a moment before it falls.
    expect(counted).toEqual([
      [4, expect.closeTo(0.05)],
      [3, expect.closeTo(0.4)],
      [2, expect.closeTo(0.9)],
      [1, expect.closeTo(1.4)],
      [null, expect.closeTo(1.9)],
    ])
    expect(rig.snapshot.scene).toBe('night')
  })

  it('counts whole beats from wherever in a beat the scene was asked for', () => {
    const { rig, engine, advance } = liveRig()
    engine.transport.start()
    advance(0.7) // 0.3 s into the second beat: the bar is 2.6 beats away
    rig.go('night')
    expect(rig.clock.get().queuedInBeats).toBe(3)
    advance(0.2) // 0.9: the third beat is being reported
    expect(rig.clock.get().queuedInBeats).toBe(2)
  })

  it('has no count while the piece stands still: a scene asked for then is there at once', () => {
    const { rig } = liveRig()
    rig.go('night')
    expect(rig.clock.get()).toEqual({ queuedInBeats: null, followInBeats: null })
  })

  it('counts the beats down to a follow rule as well', () => {
    const set = { ...twoScenes(), follow: true }
    set.scenes[0].follow = { a: 'next', b: 'stay', chance: 1, after: { unit: 'bars', value: 1 } }
    const { rig, engine, advance } = liveRig(set)
    rig.go('dawn')
    expect(rig.clock.get().followInBeats).toBe(4)
    const counted: (number | null)[] = [4]
    rig.clock.subscribe(() => {
      const { followInBeats } = rig.clock.get()
      if (followInBeats !== counted.at(-1)) counted.push(followInBeats)
    })
    engine.transport.start()
    for (let pass = 0; pass < 60; pass += 1) advance(0.05)
    expect(counted).toEqual([4, 3, 2, 1, null])
    expect(rig.snapshot.scene).toBe('night')
  })
})

describe('a rig that is put away', () => {
  it('lets the engine go, keeps what stood, and tells nobody anything after', () => {
    const { rig, approach, events, engine, advance } = liveRig()
    rig.go('dawn')
    const told = vi.fn()
    rig.subscribe(told)
    const heard = events.length
    rig.dispose()
    told.mockClear()

    expect(approach(BELL)?.[0]).toBe(1)
    expect(rig.snapshot).toMatchObject({ live: false, scene: 'dawn' })
    engine.transport.start()
    advance(3)
    rig.go('night')
    rig.dial('energy', 0)
    expect(told).not.toHaveBeenCalled()
    expect(events).toHaveLength(heard)
  })

  it('can be put away with no engine, and twice', () => {
    const rig = rigOf()
    rig.dispose()
    expect(() => rig.dispose()).not.toThrow()
    expect(rig.snapshot.live).toBe(false)
  })
})

describe('DialMacro', () => {
  it('reads where the dial stands and turns it, as a controller’s knob would', () => {
    const rig = rigOf()
    const macro = new DialMacro(rig, ENERGY_DIAL, 1)
    expect(macro.value).toBe(1)
    macro.set(0.25)
    expect(rig.snapshot.dials.energy).toBe(0.25)
    expect(macro.value).toBe(0.25)
    // Whenever it is asked for: a dial is where a hand left it, not a curve in time.
    expect(macro.valueAtTime()).toBe(0.25)
    // The dial moved some other way is what the surface reads back.
    rig.dial('energy', 0.6)
    expect(macro.value).toBe(0.6)
    rig.reset()
    expect(macro.value).toBe(1)
    // The knob has no more travel than the dial.
    macro.set(4)
    expect(macro.value).toBe(1)
  })

  it('reads its rest for a dial the set does not have, and turning it does nothing', () => {
    const rig = rigOf()
    const macro = new DialMacro(rig, 'ghost', 0.3)
    const told = vi.fn()
    rig.subscribe(told)
    expect(macro.value).toBe(0.3)
    macro.set(0.9)
    expect(macro.value).toBe(0.3)
    expect(told).not.toHaveBeenCalled()
  })

  it('turns the engine’s Space and Tone while the sound is on', () => {
    const { rig, hosted } = liveRig()
    new DialMacro(rig, SPACE_DIAL, 0.5).set(0.75)
    new DialMacro(rig, TONE_DIAL, 0.5).set(0.25)
    expect(hosted.slice(-2).map(([id, value]) => [id, value])).toEqual([
      ['space', 0.75],
      ['tone', 0.25],
    ])
  })
})

// On a remote the performance is the main station's: the rig shows what that station says of it and sends its moves there.
describe('the rig of a remote', () => {
  const STANDS: MainPerformance = {
    scene: null,
    queued: null,
    rides: {},
    queuedRides: {},
    dials: { ...REST },
    following: false,
    performing: false,
    live: true,
    clock: { queuedInBeats: null, followInBeats: null },
  }

  /** A rig with a main station: what that station says of its performance, and every move the rig sent it. */
  function remoteRig() {
    const rig = rigOf()
    const part = createValueStore<MainPerformance | null>(null)
    const sent: { tool: string; args: Record<string, unknown>; latest?: string }[] = []
    const main = {
      part,
      taken: true,
      send: (tool: string, args: Record<string, unknown>, latest?: string) => {
        if (main.taken) sent.push(latest === undefined ? { tool, args } : { tool, args, latest })
        return main.taken
      },
    }
    rig.setMain(main)
    return { rig, part, sent, main }
  }

  it('shows the scene as waiting and then in play, with the beats until it lands, as the main station says them', () => {
    const { rig, part } = remoteRig()
    const told = vi.fn()
    rig.subscribe(told)
    // Before the main station has said anything: the piece as composed.
    expect(rig.snapshot).toMatchObject({ scene: null, queued: null, performing: false, live: false, dials: REST })

    part.set({ ...STANDS, queued: 'night', clock: { queuedInBeats: 3, followInBeats: null } })
    expect(rig.snapshot).toMatchObject({ scene: null, queued: 'night', live: true })
    expect(rig.snapshot.set.scenes.map((each) => each.id)).toEqual(['dawn', 'night'])
    expect(rig.clock.get()).toEqual({ queuedInBeats: 3, followInBeats: null })
    expect(told).toHaveBeenCalledTimes(1)

    part.set({ ...STANDS, scene: 'night', rides: { [BED]: 0.5, [BELL]: 1 }, performing: true })
    expect(rig.snapshot).toMatchObject({ scene: 'night', queued: null, performing: true, rides: { [BED]: 0.5, [BELL]: 1 } })
    expect(rig.clock.get()).toEqual({ queuedInBeats: null, followInBeats: null })
    expect(rig.rideOf(BED)).toBe(0.5)
  })

  it('sends each move as the call of its tool and changes nothing itself', () => {
    const { rig, part, sent } = remoteRig()
    part.set(STANDS)
    const before = rig.snapshot

    expect(rig.go('night')).toBe(true)
    expect(rig.go('night', { quantize: 'none', morphBars: 0 })).toBe(true)
    rig.cancel()
    rig.ride(BELL, 0)
    rig.ride(KEYS_TRACK, 1.5, { quantize: 'none' })
    expect(rig.toggle(BED)).toBe(0)
    expect(rig.dial(ENERGY_DIAL, 0.25)).toBe(true)
    expect(rig.cue('hit')).toBeNull()
    expect(rig.fire(8)).toBeNull()
    rig.reset()

    expect(sent).toEqual([
      { tool: 'go_to_scene', args: { scene: 'night' } },
      { tool: 'go_to_scene', args: { scene: 'night', now: true, morphBars: 0 } },
      { tool: 'go_to_scene', args: { cancel: true } },
      { tool: 'set_sound_in', args: { soundId: 8, level: 0 } },
      { tool: 'set_sound_in', args: { keys: true, level: 150, now: true } },
      { tool: 'set_sound_in', args: { soundId: 7, level: 0 } },
      // A dial is turned many times a second: only the last place it was put has to arrive.
      { tool: 'set_dial', args: { dial: ENERGY_DIAL, value: 25 }, latest: `dial ${ENERGY_DIAL}` },
      { tool: 'play_cue', args: { cue: 'hit' } },
      { tool: 'play_cue', args: { soundId: 8 } },
      { tool: 'reset_performance', args: {} },
    ])
    // Nothing here moved: what shows is still what the main station said.
    expect(rig.snapshot).toBe(before)
    // A scene the set does not have is not asked for.
    expect(rig.go('noon')).toBe(false)
    expect(sent).toHaveLength(10)
  })

  it('captures what sounds on the main station, as that station says it', () => {
    const { rig, part, sent } = remoteRig()
    part.set({ ...STANDS, rides: { [BELL]: 0 }, dials: { ...REST, energy: 0.4 }, performing: true })
    expect(rig.capture({ id: 'dusk', name: 'Dusk' })).toEqual({
      id: 'dusk',
      name: 'Dusk',
      rides: { [BED]: 1, [BELL]: 0, [WIND]: 1 },
      dials: { ...REST, energy: 0.4 },
    })
    expect(sent).toEqual([])
  })

  it('acts on its own where a move is not the main station\'s to make, and when it has none any more', () => {
    const { rig, part, sent, main } = remoteRig()
    part.set({ ...STANDS, scene: 'night', performing: true })
    // The page changes its own field: what it stops, it stops here.
    main.taken = false
    rig.reset(0)
    expect(sent).toEqual([])
    expect(rig.snapshot.scene).toBe('night')

    // The station plays again: the rig is its own, as composed.
    rig.setMain(null)
    expect(rig.snapshot).toMatchObject({ scene: null, performing: false, live: false })
    expect(rig.go('dawn')).toBe(true)
    expect(rig.snapshot.scene).toBe('dawn')
    part.set({ ...STANDS, scene: 'night' })
    expect(rig.snapshot.scene).toBe('dawn')
  })
})
