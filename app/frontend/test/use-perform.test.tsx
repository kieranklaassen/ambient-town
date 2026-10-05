// @vitest-environment jsdom
//
// The page's performance as its hook hands it out: one rig for the page's
// life, kept on the piece the arrangement holds, handed the engine once the
// sound is on, its dials given to the control surfaces, and the two edits a
// performance makes of the piece (the set changed, a scene captured).
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { act, cleanup, renderHook } from '@testing-library/react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import {
  ControlSurface,
  SCENE_RIDE_LAYER,
  emptyPerformSet,
  type PerformScene,
  type PerformSet,
  type SoundKind,
} from '@kieranklaassen/live-mix'

import { createAudioTestHost } from '@/agent/testing-engine'
import type { LiveEngine } from '@/audio/live-engine'
import { Arrangement } from '@/pages/live/arrangement'
import { performDialMacro } from '@/pages/live/map-targets'
import { DialMacro, KEYS_TRACK, PERFORM_DIALS, soundTrack, standardDials, type MainPerformance, type RigMain } from '@/pages/live/perform'
import { KEYS_SOUND } from '@/pages/live/perform-view'
import { createSampleRegion } from '@/pages/live/timeline-model'
import { usePerform } from '@/pages/live/use-perform'
import { createValueStore } from '@/pages/live/value-store'

const engines: LiveEngine[] = []

afterEach(async () => {
  cleanup()
  for (const engine of engines.splice(0)) await engine.close()
})

const BED = soundTrack(7)
const BELL = soundTrack(8)
const WIND = soundTrack(9)
const REST = { energy: 1, space: 0.5, tone: 0.5 }
const NAMES: Record<number, string> = { 7: 'Low hum', 8: 'Bowl', 9: 'Hill wind' }

const painted = (sampleId: number, id: string) =>
  createSampleRegion({
    sampleId,
    name: NAMES[sampleId],
    url: `/${sampleId}.wav`,
    startSec: 0,
    sourceDurationSec: 4,
    id,
  })

function twoScenes(): PerformSet {
  return {
    ...emptyPerformSet(),
    scenes: [
      { id: 'dawn', name: 'Dawn', rides: { [BED]: 1, [BELL]: 0 }, dials: {} },
      { id: 'night', name: 'Night', rides: { [BED]: 0.5, [BELL]: 1 }, dials: {} },
    ],
  }
}

/** Two painted sounds on the field and a set of two scenes. */
function piece(arrangement = new Arrangement()): Arrangement {
  arrangement.commit([painted(7, 'a'), painted(8, 'b')], 'Paint')
  arrangement.setPerform(twoScenes(), 'Add scenes')
  return arrangement
}

// What the page knows of the sounds besides: the first is drawn in the third colour, and is a drone.
const COLOURS: ReadonlyMap<number, number> = new Map([[7, 3]])
const kindOf = (sampleId: number): SoundKind | null => (sampleId === 7 ? 'drone' : null)
const NO_SURFACES: readonly ControlSurface[] = []

interface Props {
  started: boolean
  surfaces: readonly ControlSurface[]
}

/** The hook as the page calls it: the sounds are the arrangement's, read at each render. */
function perform(arrangement: Arrangement, engine: LiveEngine | null = null, first: Partial<Props> = {}) {
  const engineRef = { current: engine }
  return renderHook(
    ({ started, surfaces }: Props) =>
      usePerform({
        arrangement,
        engineRef,
        started,
        sounds: arrangement.snapshot.sounds,
        colours: COLOURS,
        kindOf,
        surfaces,
      }),
    { initialProps: { started: false, surfaces: NO_SURFACES, ...first } },
  )
}

/** A page whose audio has started, with the piece on its engine. */
async function audio() {
  const made = await createAudioTestHost()
  engines.push(made.engine)
  piece(made.host.arrangement)
  await made.engine.whenRendered()
  const strip = (sampleId: number) => made.engine.brushTrack(sampleId)!.track.strip
  return { ...made, arrangement: made.host.arrangement, strip }
}

/** The graph catches up with the document, and whoever waits on that is told. */
async function rendered(engine: LiveEngine) {
  await act(async () => {
    await engine.whenRendered()
    await Promise.resolve()
  })
}

describe('usePerform', () => {
  it('has one rig for the page’s life, on the piece as the arrangement has it', () => {
    const arrangement = piece()
    const { result, rerender } = perform(arrangement)
    const { rig } = result.current
    expect(rig.snapshot).toMatchObject({ scene: null, rides: {}, dials: REST, live: false, performing: false })
    expect(rig.snapshot.set.scenes.map((scene) => scene.id)).toEqual(['dawn', 'night'])
    // Energy climbs through the piece's sounds from the first render on.
    expect(rig.snapshot.set.dials[0]).toEqual(standardDials([BED, BELL])[0])
    expect(result.current.performing).toBe(false)
    expect(result.current.silent).toBe('')
    rerender({ started: false, surfaces: NO_SURFACES })
    expect(result.current.rig).toBe(rig)
  })

  it('lists the sounds a scene brings in and out: each painted sound with a stroke, then the keys', () => {
    const arrangement = piece()
    // A sound that was given a track and has no stroke on the field.
    arrangement.ensureSound({ sampleId: 9, name: NAMES[9] })
    const { result, rerender } = perform(arrangement)
    expect(result.current.sounds).toEqual([
      { track: BED, sampleId: 7, name: 'Low hum', colour: 3, kind: 'drone' },
      { track: BELL, sampleId: 8, name: 'Bowl', colour: null, kind: null },
      KEYS_SOUND,
    ])
    // The same list for as long as the sounds are the same.
    const listed = result.current.sounds
    rerender({ started: false, surfaces: NO_SURFACES })
    expect(result.current.sounds).toBe(listed)

    act(() => arrangement.commit([...arrangement.strokes, painted(9, 'c')], 'Paint'))
    rerender({ started: false, surfaces: NO_SURFACES })
    expect(result.current.sounds.map((sound) => sound.track)).toEqual([BED, BELL, WIND, KEYS_TRACK])
  })

  it('keeps the rig on the piece as the arrangement changes, undo and redo too', () => {
    const arrangement = piece()
    const { result } = perform(arrangement)
    const { rig } = result.current
    act(() => arrangement.commit([...arrangement.strokes, painted(9, 'c')], 'Paint'))
    expect(rig.snapshot.set.dials[0]).toEqual(standardDials([BED, BELL, WIND])[0])
    act(() => void arrangement.undo())
    expect(rig.snapshot.set.dials[0]).toEqual(standardDials([BED, BELL])[0])

    const noon: PerformScene = { id: 'noon', name: 'Noon', rides: { [BELL]: 0.5 }, dials: {} }
    act(() => arrangement.setPerform({ ...twoScenes(), scenes: [...twoScenes().scenes, noon] }, 'Add scene'))
    expect(rig.go('noon')).toBe(true)
    act(() => void arrangement.undo())
    expect(rig.snapshot.set.scenes.map((scene) => scene.id)).toEqual(['dawn', 'night'])
    expect(rig.snapshot.scene).toBeNull()
  })

  it('says when something is not as the piece has it, and which sounds nothing is heard of', () => {
    const { result } = perform(piece())
    const { rig } = result.current
    act(() => void rig.toggle(BELL))
    expect(result.current.performing).toBe(true)
    expect(result.current.silent).toBe(BELL)
    act(() => void rig.dial('energy', 0))
    expect(result.current.silent).toBe(BELL)
    act(() => void rig.toggle(BELL))
    // Back in by hand, and still held down by Energy.
    expect(result.current.silent).toBe(BELL)
    act(() => rig.reset())
    expect(result.current.performing).toBe(false)
    expect(result.current.silent).toBe('')
  })

  it('writes a changed set into the piece as one undo step, without the three dials every piece has', () => {
    const arrangement = piece()
    const { result } = perform(arrangement)
    const { rig } = result.current
    const steps = arrangement.undoSteps.length
    // The set as the deck has it: the one that plays, three dials and all.
    act(() => result.current.change({ ...rig.snapshot.set, morphBars: 4, quantize: 'beat' }, 'Morph over'))
    expect(arrangement.undoSteps).toHaveLength(steps + 1)
    expect(arrangement.undoLabel).toBe('Morph over')
    expect(arrangement.snapshot.perform).toMatchObject({ morphBars: 4, quantize: 'beat', dials: [] })
    expect(arrangement.score.meta).toMatchObject({ perform: { morphBars: 4, dials: [] } })
    // The rig plays the edit at once, with its three dials still there.
    expect(rig.snapshot.set.morphBars).toBe(4)
    expect(rig.snapshot.set.dials.map((dial) => dial.id)).toEqual(['energy', 'space', 'tone'])

    // The same again is no step.
    act(() => result.current.change(rig.snapshot.set, 'Morph over'))
    expect(arrangement.undoSteps).toHaveLength(steps + 1)
    act(() => void arrangement.undo())
    expect(rig.snapshot.set.morphBars).toBe(2)
  })

  it('captures what stands as a new scene at the end of the row, and the music is in it', () => {
    const arrangement = piece()
    const { result } = perform(arrangement)
    const { rig } = result.current
    const steps = arrangement.undoSteps.length
    act(() => {
      rig.toggle(BELL)
      rig.dial('tone', 0.2)
    })
    let kept: PerformScene | null = null
    act(() => void (kept = result.current.capture()))
    expect(kept).toEqual({
      id: 'scene-3',
      name: 'Scene 3',
      rides: { [BED]: 1, [BELL]: 0 },
      dials: { energy: 1, space: 0.5, tone: 0.2 },
    })
    expect(arrangement.snapshot.perform.scenes.map((scene) => scene.id)).toEqual(['dawn', 'night', 'scene-3'])
    expect(arrangement.snapshot.perform.scenes[2]).toEqual(kept)
    expect(arrangement.undoSteps).toHaveLength(steps + 1)
    expect(arrangement.undoLabel).toBe('Capture scene')
    expect(rig.snapshot).toMatchObject({ scene: 'scene-3', rides: { [BELL]: 0 }, dials: { tone: 0.2 } })

    // The next one is named past it.
    act(() => void (kept = result.current.capture()))
    expect(kept).toMatchObject({ id: 'scene-4', name: 'Scene 4' })
    // Undo takes the last scene out of the piece, and the music is in no scene; what sounds is left as it is.
    act(() => void arrangement.undo())
    expect(arrangement.snapshot.perform.scenes).toHaveLength(3)
    expect(rig.snapshot).toMatchObject({ scene: null, rides: { [BELL]: 0 } })
  })

  it('captures the first scene of a piece that has none', () => {
    const arrangement = new Arrangement()
    arrangement.commit([painted(7, 'a')], 'Paint')
    const { result } = perform(arrangement)
    let kept: PerformScene | null = null
    act(() => void (kept = result.current.capture()))
    expect(kept).toEqual({ id: 'scene-1', name: 'Scene 1', rides: { [BED]: 1 }, dials: REST })
    expect(arrangement.score.meta).toMatchObject({ perform: { scenes: [{ id: 'scene-1' }], dials: [] } })
    expect(result.current.performing).toBe(true)
  })
})

describe('usePerform once the sound is on', () => {
  it('plays on the engine from the moment it has started, and not before', async () => {
    const { arrangement, engine, strip } = await audio()
    const { result, rerender } = perform(arrangement, engine)
    const { rig } = result.current
    act(() => void rig.toggle(BELL))
    // The engine is there, but the page has not taken it up yet.
    expect(rig.snapshot.live).toBe(false)
    expect(strip(8).rideLayers).toEqual([])

    rerender({ started: true, surfaces: NO_SURFACES })
    expect(rig.snapshot.live).toBe(true)
    // What was asked for meanwhile is heard now.
    expect(strip(8).ride(SCENE_RIDE_LAYER)).toBe(0)
    act(() => void rig.toggle(BELL))
    expect(strip(8).ride(SCENE_RIDE_LAYER)).toBe(1)
    expect(result.current.performing).toBe(false)
  })

  it('has no engine to play on when the page says it started and there is none', () => {
    const { result } = perform(piece(), null, { started: true })
    expect(result.current.rig.snapshot.live).toBe(false)
  })

  it('rides a sound on the track it was just given, each time the graph catches up', async () => {
    const { arrangement, engine } = await audio()
    const { result } = perform(arrangement, engine, { started: true })
    const { rig } = result.current
    act(() => rig.ride(WIND, 0))
    act(() => arrangement.commit([...arrangement.strokes, painted(9, 'c')], 'Paint'))
    await rendered(engine)
    expect(engine.brushTrack(9)!.track.strip.ride(SCENE_RIDE_LAYER)).toBe(0)
  })

  it('goes to a captured scene at once while the piece plays, with nothing left waiting', async () => {
    const { arrangement, engine, strip } = await audio()
    const { result } = perform(arrangement, engine, { started: true })
    const { rig } = result.current
    act(() => void rig.go('dawn'))
    act(() => engine.engine.transport.start())
    let kept: PerformScene | null = null
    act(() => void (kept = result.current.capture()))
    expect(kept).toMatchObject({ id: 'scene-3', rides: { [BED]: 1, [BELL]: 0 } })
    expect(rig.snapshot).toMatchObject({ scene: 'scene-3', queued: null })
    expect(strip(8).ride(SCENE_RIDE_LAYER)).toBe(0)
    // The capture was an edit of the piece: the graph follows it, and nothing it rides is lost.
    await rendered(engine)
    expect(strip(8).ride(SCENE_RIDE_LAYER)).toBe(0)
  })

  it('lets the engine go when the page does, and keeps what was being performed', async () => {
    const { arrangement, engine, strip } = await audio()
    const { result, rerender, unmount } = perform(arrangement, engine, { started: true })
    const { rig } = result.current
    act(() => void rig.go('dawn'))
    expect(strip(8).ride(SCENE_RIDE_LAYER)).toBe(0)

    rerender({ started: false, surfaces: NO_SURFACES })
    expect(rig.snapshot).toMatchObject({ live: false, scene: 'dawn' })
    expect(strip(8).ride(SCENE_RIDE_LAYER)).toBe(1)
    rerender({ started: true, surfaces: NO_SURFACES })
    expect(strip(8).ride(SCENE_RIDE_LAYER)).toBe(0)

    // The page goes: the piece plays as composed, and a render after that reaches no rig.
    const refreshed = vi.spyOn(rig, 'refresh')
    unmount()
    expect(rig.snapshot.live).toBe(false)
    expect(strip(8).ride(SCENE_RIDE_LAYER)).toBe(1)
    arrangement.commit([...arrangement.strokes, painted(9, 'c')], 'Paint')
    await engine.whenRendered()
    await Promise.resolve()
    expect(refreshed).not.toHaveBeenCalled()
  })
})

describe('usePerform and the control surfaces', () => {
  const macroOf = (surface: ControlSurface, dial: string) => surface.macros.get(performDialMacro(dial))

  it('gives each dial to every surface as a macro a knob can be mapped to', () => {
    const surfaces = [new ControlSurface(), new ControlSurface()]
    const { result } = perform(piece(), null, { surfaces })
    const { rig } = result.current
    for (const surface of surfaces) {
      expect([...surface.macros.keys()].sort()).toEqual(['perform.energy', 'perform.space', 'perform.tone'])
      for (const dial of PERFORM_DIALS) {
        expect(macroOf(surface, dial.id)).toBeInstanceOf(DialMacro)
        expect(macroOf(surface, dial.id)!.value).toBe(dial.rest)
      }
    }
    // A knob turns the dial, and both surfaces read back where it stands.
    act(() => macroOf(surfaces[0], 'energy')!.set(0.25))
    expect(rig.snapshot.dials.energy).toBe(0.25)
    expect(macroOf(surfaces[1], 'energy')!.value).toBe(0.25)
    expect(result.current.performing).toBe(true)
  })

  it('takes the macros off a surface it is no longer given, and off all of them when the page goes', () => {
    const first = new ControlSurface()
    const second = new ControlSurface()
    const { rerender, unmount } = perform(piece(), null, { surfaces: [first] })
    expect(first.macros.size).toBe(3)
    rerender({ started: false, surfaces: [second] })
    expect(first.macros.size).toBe(0)
    expect(second.macros.size).toBe(3)
    unmount()
    expect(second.macros.size).toBe(0)
  })

  it('tells nobody of the rig once the page has gone', () => {
    const { result, unmount } = perform(piece())
    const { rig } = result.current
    const told = vi.fn()
    const heard = vi.fn()
    rig.subscribe(told)
    rig.onEvent(heard)
    unmount()
    rig.go('night')
    rig.dial('energy', 0)
    expect(told).not.toHaveBeenCalled()
    expect(heard).not.toHaveBeenCalled()
  })
})

// On a remote the performance is the main station's (`RigMain` in `perform.ts`).
describe('usePerform on a remote', () => {
  const STANDS: MainPerformance = {
    scene: 'night',
    queued: null,
    rides: { [BED]: 0.5, [BELL]: 1 },
    queuedRides: {},
    dials: { ...REST, energy: 0.4 },
    following: false,
    performing: true,
    live: true,
    clock: { queuedInBeats: null, followInBeats: null },
  }

  function remote(arrangement: Arrangement) {
    const sent: { tool: string; args: Record<string, unknown> }[] = []
    const main: RigMain = {
      part: createValueStore<MainPerformance | null>(STANDS),
      send: (tool, args) => {
        sent.push({ tool, args })
        return true
      },
    }
    const engineRef = { current: null as LiveEngine | null }
    const hook = renderHook(
      ({ main }: { main: RigMain | null }) =>
        usePerform({ arrangement, engineRef, started: false, sounds: arrangement.snapshot.sounds, colours: COLOURS, kindOf, surfaces: NO_SURFACES, main }),
      { initialProps: { main: main as RigMain | null } },
    )
    return { hook, sent, main }
  }

  it('shows the main station\'s performance from the rig it always had, and its own again when the station plays', () => {
    const arrangement = piece()
    const { hook } = remote(arrangement)
    const { rig } = hook.result.current
    expect(rig.snapshot).toMatchObject({ scene: 'night', performing: true })
    expect(hook.result.current.performing).toBe(true)
    // Half of the bed is heard, so nothing is silent.
    expect(hook.result.current.silent).toBe('')
    hook.rerender({ main: null })
    expect(hook.result.current.rig).toBe(rig)
    expect(rig.snapshot).toMatchObject({ scene: null, performing: false })
    expect(hook.result.current.performing).toBe(false)
  })

  it('has Capture kept on the main station, under the name and id it will give it, and writes nothing here', () => {
    const arrangement = piece()
    const { hook, sent } = remote(arrangement)
    const before = arrangement.snapshot.perform
    let captured: PerformScene | null = null
    act(() => {
      captured = hook.result.current.capture()
    })
    expect(sent).toEqual([{ tool: 'capture_scene', args: {} }])
    // What the deck picks to edit: the scene as the main station will name it, with what sounds there.
    expect(captured).toMatchObject({ id: 'scene-3', name: 'Scene 3', rides: { [BED]: 0.5, [BELL]: 1 }, dials: { energy: 0.4 } })
    // The piece is the main station's to write: the scene is in it when its edit arrives.
    expect(arrangement.snapshot.perform).toBe(before)
    expect(arrangement.undoSteps).toHaveLength(2)
  })
})
