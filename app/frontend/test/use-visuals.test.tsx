// @vitest-environment jsdom
//
// The picture's link to the performance, as the page's hooks make it: with Follow on the desk is handed where the
// performance stands and the frame is thinned and filtered by it, with Follow off the frame is the one the
// visuals alone make, the switch is kept in the browser, and a move takes in the picture the time the engine
// says it takes in the sound.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as a page.

import { act, cleanup, renderHook } from '@testing-library/react'
import { afterEach, describe, expect, it } from 'vitest'

import { addVisual, emptyVisualSet, type VisualFrame, type VisualSet } from '@kieranklaassen/live-mix/visuals'

import { memoryStorage } from '@/agent/testing'
import { createAudioTestHost } from '@/agent/testing-engine'
import type { LiveEngine } from '@/audio/live-engine'
import { Arrangement } from '@/pages/live/arrangement'
import { ENERGY_DIAL, TONE_DIAL, ladderOf, soundTrack } from '@/pages/live/perform'
import { PERFORM_PICTURE_STORAGE_KEY } from '@/pages/live/perform-picture'
import { createSampleRegion } from '@/pages/live/timeline-model'
import { usePerform } from '@/pages/live/use-perform'
import { useVisuals } from '@/pages/live/use-visuals'
import { readStoredSwitch } from '@/pages/live/workstation-layout'

const engines: LiveEngine[] = []

afterEach(async () => {
  cleanup()
  for (const engine of engines.splice(0)) await engine.close()
  // The file runs with no real wait: the loop is given a turn after each test.
  await new Promise((resolve) => setTimeout(resolve, 0))
})

const SOUNDS = [7, 8, 9, 10]
const NO_COLOURS: ReadonlyMap<number, number> = new Map()
const NO_SILENT: ReadonlySet<number> = new Set()
const kindOf = () => null
const onsetsOf = () => undefined
const playheadNow = () => 0

/** Four painted sounds on the field: Energy climbs through all four, and three can leave. */
function piece(arrangement = new Arrangement()): Arrangement {
  arrangement.commit(
    SOUNDS.map((sampleId) =>
      createSampleRegion({ sampleId, name: `Sound ${sampleId}`, url: `/${sampleId}.wav`, startSec: 0, sourceDurationSec: 4, id: `s${sampleId}` }),
    ),
    'Paint',
  )
  return arrangement
}

/** Three visuals that paint for the whole piece. */
function threeVisuals(): VisualSet {
  let set = emptyVisualSet()
  for (const kind of ['dot-globe', 'dusk', 'liquid-metal']) set = addVisual(set, kind).set
  return set
}

/** The two hooks as the page calls them: the rig of the one is the performance the other follows. */
function page(arrangement: Arrangement, storage = memoryStorage(), engine: LiveEngine | null = null) {
  const engineRef = { current: engine }
  const transportRef = { current: 'stopped' }
  const set = threeVisuals()
  const hooks = renderHook(() => {
    const sounds = arrangement.snapshot.sounds
    const perform = usePerform({ arrangement, engineRef, started: engine !== null, sounds, colours: NO_COLOURS, kindOf, surfaces: [] })
    const visuals = useVisuals({
      arrangement,
      set,
      strokes: arrangement.strokes,
      engineRef,
      started: engine !== null,
      playheadNow,
      transportRef,
      perform: perform.rig,
      kindOf,
      onsetsOf,
      brushColours: NO_COLOURS,
      scheme: 'graphite',
      silentSounds: NO_SILENT,
      inputOpen: false,
      storage,
      screenPage: '/screen',
      sounds: [],
      ladder: ladderOf(sounds),
    })
    return { rig: perform.rig, visuals }
  })
  return { ...hooks, storage }
}

const painted = (frame: VisualFrame): number => frame.layers.filter((layer) => 'paint' in layer).length

describe('useVisuals and the performance', () => {
  it('thins the frame by the performance while Follow is on, and leaves it alone once it is off', () => {
    const { result, storage } = page(piece())
    const { rig } = result.current
    expect(result.current.visuals.control.perform).toBe(true)
    expect(painted(result.current.visuals.pieceFrameAt(1000))).toBe(3)

    // Energy all the way down leaves one sound: of the three visuals the first drawn stays.
    act(() => void rig.dial(ENERGY_DIAL, 0))
    expect(result.current.visuals.control.performSays).toBe(
      'Now the Energy dial has thinned it to 1 of its 3 visuals. Reset gives the picture back.',
    )
    expect(painted(result.current.visuals.pieceFrameAt(3000))).toBe(1)

    // Follow off: the frame is the one its visuals alone make, at once, and the switch is kept.
    act(() => result.current.visuals.control.setPerform(false))
    expect(result.current.visuals.control.perform).toBe(false)
    expect(result.current.visuals.control.performSays).toBeNull()
    expect(painted(result.current.visuals.pieceFrameAt(3033))).toBe(3)
    expect(readStoredSwitch(storage, PERFORM_PICTURE_STORAGE_KEY)).toBe(false)

    // On again: it stands where the performance has it, with nothing to glide from.
    act(() => result.current.visuals.control.setPerform(true))
    expect(painted(result.current.visuals.pieceFrameAt(3066))).toBe(1)
    expect(readStoredSwitch(storage, PERFORM_PICTURE_STORAGE_KEY)).toBe(true)
  })

  it('filters the frame by Tone only while Follow is on', () => {
    const { result } = page(piece())
    expect(result.current.visuals.pieceFrameAt(1000).filter).toBeUndefined()
    act(() => void result.current.rig.dial(TONE_DIAL, 0))
    const filter = result.current.visuals.pieceFrameAt(3000).filter
    expect(filter?.soft).toBeGreaterThan(0.5)
    expect(filter?.dim).toBeGreaterThan(0.2)
    act(() => result.current.visuals.control.setPerform(false))
    expect(result.current.visuals.pieceFrameAt(3033).filter).toBeUndefined()
  })

  it('starts as the browser kept the switch', () => {
    const storage = memoryStorage()
    const first = page(piece(), storage)
    act(() => first.result.current.visuals.control.setPerform(false))
    first.unmount()
    const second = page(piece(), storage)
    expect(second.result.current.visuals.control.perform).toBe(false)
    act(() => void second.result.current.rig.dial(ENERGY_DIAL, 0))
    expect(painted(second.result.current.visuals.pieceFrameAt(3000))).toBe(3)
  })

  it('takes a move the time the engine says the sound takes: a cut at once, a morph over its bars', async () => {
    const made = await createAudioTestHost()
    engines.push(made.engine)
    const arrangement = piece(made.host.arrangement)
    await made.engine.whenRendered()
    const { result } = page(arrangement, memoryStorage(), made.engine)
    await act(async () => {
      await made.engine.whenRendered()
      await Promise.resolve()
    })
    const { rig } = result.current
    expect(rig.snapshot.live).toBe(true)
    expect(painted(result.current.visuals.pieceFrameAt(1000))).toBe(3)

    // Three sounds brought out over the set's morph, which is bars long: a tenth of a second in, all three visuals show.
    const out = SOUNDS.slice(1).map(soundTrack)
    act(() => {
      for (const track of out) rig.ride(track, 0, { quantize: 'none' })
    })
    expect(painted(result.current.visuals.pieceFrameAt(1100))).toBe(3)

    // Back in and then cut out, as a controller's encoder does it: a tenth of a second in, one visual is left.
    act(() => rig.reset(0))
    expect(painted(result.current.visuals.pieceFrameAt(1200))).toBe(3)
    act(() => {
      for (const track of out) rig.ride(track, 0, { quantize: 'none', morphBars: 0 })
    })
    expect(painted(result.current.visuals.pieceFrameAt(1300))).toBe(1)
  })
})
