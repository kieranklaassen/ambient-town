// What a performance plays on, on the real engine over the library's
// recording mocks: the strip each sound of a set rides, what Space and Tone
// move, where a cue sounds, and that none of it reaches the arrangement.

import { afterEach, describe, expect, it, vi } from 'vitest'

import { DIAL_RIDE_LAYER, SCENE_RIDE_LAYER, emptyPerformSet, type Device, type PerformSet } from '@kieranklaassen/live-mix'
import { MockAudioBuffer, type MockAudioNode } from '@kieranklaassen/live-mix/testing'

import { createAudioTestHost } from '@/agent/testing-engine'
import { MASTER_REVERB, MASTER_REVERB_DEVICE } from '@/audio/arrangement-score'
import { captureMix } from '@/audio/bounce'
import { reverbOf } from '@/audio/live-controls'
import { PERFORM_SPACE_WET, performedMix, type LiveEngine } from '@/audio/live-engine'
import { TONE_REST } from '@/audio/tone-stage'

import { KEYS_TRACK, SPACE_DIAL, TONE_DIAL, soundTrack } from './perform'
import { rigEngineOf } from './perform-engine'
import { createSampleRegion } from './timeline-model'

const BED = soundTrack(7)
const BELL = soundTrack(8)

const engines: LiveEngine[] = []

afterEach(async () => {
  for (const engine of engines.splice(0)) await engine.close()
})

const painted = (sampleId: number, id: string) => {
  const name = `Sound ${sampleId}`
  return createSampleRegion({ sampleId, name, url: `/${sampleId}.wav`, startSec: 0, sourceDurationSec: 4, id })
}

/** A page whose audio has started, with two painted sounds on the field. */
async function page() {
  const made = await createAudioTestHost()
  engines.push(made.engine)
  made.host.arrangement.commit([painted(7, 'a'), painted(8, 'b')], 'Paint')
  await made.engine.whenRendered()
  return made
}

const asNode = (node: unknown) => node as MockAudioNode

/** The mix the master's plate sounds at in the graph, read off the device itself: where the Space dial has put it. */
const plateMix = (engine: LiveEngine) =>
  (engine.masterPlate() as Device & { paramAt(name: string): number }).paramAt('mix')

/** The mix the plate is set to, which it reads as wherever the dial has the sound: the piece's (`space-dial.ts`). */
const plateKnob = (engine: LiveEngine) => engine.masterPlate()!.getParam('mix')

/** The master's plate as a bounce captures it: the last of the master's effects the vibe's medium comes after. */
function capturedPlate(engine: LiveEngine) {
  const mix = captureMix(engine)
  return mix.masterEffects[(mix.masterStagesAt ?? 0) - 1]
}

function twoScenes(): PerformSet {
  return {
    ...emptyPerformSet(),
    scenes: [
      { id: 'dawn', name: 'Dawn', rides: { [BED]: 1, [BELL]: 0 }, dials: {} },
      { id: 'night', name: 'Night', rides: { [BED]: 0.5, [BELL]: 1 }, dials: { space: 1, tone: 0.2 } },
    ],
  }
}

describe('what a rig plays on of the app’s engine', () => {
  it('is the engine’s own clock and transport', async () => {
    const { engine } = await page()
    expect(rigEngineOf(engine).engine).toBe(engine.engine)
  })

  it('rides the keys on their channel and a painted sound on its track', async () => {
    const { engine } = await page()
    const on = rigEngineOf(engine)
    expect(on.strip(KEYS_TRACK)).toBe(engine.synth.strip)
    expect(on.strip(BED)).toBe(engine.brushTrack(7)!.track.strip)
    expect(on.strip(BELL)).toBe(engine.brushTrack(8)!.track.strip)
    expect(on.strip(BED)).not.toBe(on.strip(BELL))
  })

  it('has nothing to ride for a sound with no track yet, or a name that is no sound’s', async () => {
    const { engine } = await page()
    const on = rigEngineOf(engine)
    expect(on.strip(soundTrack(9))).toBeNull()
    // The bus all painted sound goes through, the Mic and the Master are not a scene's to bring in and out.
    for (const track of ['clips', 'input', 'master', 'brush-x', '']) expect(on.strip(track), track).toBeNull()
  })

  it('finds a sound’s track once its first stroke has given it one', async () => {
    const { host, engine } = await page()
    const on = rigEngineOf(engine)
    expect(on.strip(soundTrack(9))).toBeNull()
    host.arrangement.commit([...host.arrangement.strokes, painted(9, 'c')], 'Paint')
    await engine.whenRendered()
    expect(on.strip(soundTrack(9))).toBe(engine.brushTrack(9)!.track.strip)
  })

  it('moves the master reverb for Space and the filter over the mix for Tone', async () => {
    const { context, engine } = await page()
    const on = rigEngineOf(engine)
    const composed = reverbOf(engine.document.score).mix
    const toned = vi.spyOn(engine.toneStage, 'set')

    on.host(SPACE_DIAL, 1, { at: 3, seconds: 2 })
    expect(engine.performSpace).toBe(1)
    // Space travels over the glide it was given: before the line it starts on, the mix is as composed.
    expect(plateMix(engine)).toBe(composed)
    expect(plateKnob(engine)).toBe(composed)
    expect(toned).not.toHaveBeenCalled()

    // Halfway through, the mix is on its way; by the end of it, exactly there. The plate's knob reads
    // as the piece has it all the way.
    context.advanceClock(4)
    await vi.waitFor(() => expect(plateMix(engine)).toBeGreaterThan(composed))
    expect(plateMix(engine)).toBeLessThan(performedMix(composed, 1))
    expect(plateKnob(engine)).toBe(composed)
    context.advanceClock(1)
    await vi.waitFor(() => expect(plateMix(engine)).toBe(performedMix(composed, 1)))
    expect(plateKnob(engine)).toBe(composed)

    // Tone glides from when the move begins, over as long as it takes.
    on.host(TONE_DIAL, 0.2, { at: 3, seconds: 2 })
    expect(toned).toHaveBeenCalledExactlyOnceWith(0.2, { at: 3, seconds: 2 })
    expect(engine.toneStage.tone).toBe(0.2)
    expect(engine.toneStage.filtering).toBe(true)
    expect(engine.performSpace).toBe(1)
  })

  it('moves nothing for a dial of another name', async () => {
    const { engine } = await page()
    const mix = plateMix(engine)
    rigEngineOf(engine).host('glow', 1, { at: 0, seconds: 0 })
    expect(engine.performSpace).toBe(0.5)
    expect(plateMix(engine)).toBe(mix)
    expect(engine.toneStage.tone).toBe(TONE_REST)
  })

  it('has nothing for Space to turn on a piece whose plate was taken off, and turns the plate once it is put back', async () => {
    const { engine } = await page()
    const on = rigEngineOf(engine)
    const composed = reverbOf(engine.document.score).mix
    engine.document.apply({ type: 'device.remove', id: MASTER_REVERB })
    await engine.whenRendered()
    expect(engine.masterPlate()).toBeNull()

    // The dial stands where it was put, and there is no reverb for it to bring in.
    on.host(SPACE_DIAL, 1, { at: 0, seconds: 0 })
    expect(engine.performSpace).toBe(1)
    expect(engine.performSpaceOnGraph).toBe(1)
    expect(engine.composedReverbMix).toBe(0)
    const dry = captureMix(engine)
    expect(dry.masterEffects.map((effect) => effect.id)).not.toContain(MASTER_REVERB_DEVICE)
    expect(dry.masterStagesAt).toBe(0)

    // Undo puts the plate back as the piece had it. Once the graph has caught up the dial has it where
    // the performance is, and a bounce still gets the piece's.
    engine.document.undo()
    await engine.whenRendered()
    expect(reverbOf(engine.document.score).mix).toBe(composed)
    expect(plateMix(engine)).toBe(performedMix(composed, 1))
    expect(plateKnob(engine)).toBe(composed)
    expect(capturedPlate(engine)).toMatchObject({ id: MASTER_REVERB_DEVICE, params: { mix: composed } })
  })

  it('sounds cues with the painted sounds, through their bus', async () => {
    const { engine } = await page()
    expect(rigEngineOf(engine).cueDestination).toBe(engine.clips.input)
  })
})

describe('a performance on the app’s engine', () => {
  /** The page's own rig, on its engine, performing a set of two scenes. */
  async function performing() {
    const made = await page()
    const { host, engine } = made
    host.arrangement.setPerform(twoScenes(), 'Add scenes')
    await engine.whenRendered()
    host.perform.attach(rigEngineOf(engine))
    const strip = (sampleId: number) => engine.brushTrack(sampleId)!.track.strip
    return { ...made, rig: host.perform, strip }
  }

  it('rides a sound out after its fader, and leaves the mix that was composed alone', async () => {
    const { host, engine, rig, strip } = await performing()
    const { score } = host.arrangement
    const level = strip(8).level
    const steps = host.arrangement.undoSteps.length

    expect(rig.toggle(BELL)).toBe(0)
    expect(strip(8).ride(SCENE_RIDE_LAYER)).toBe(0)
    expect(strip(7).rideLayers).toEqual([])
    // The fader, the mute and the document are as they were: nothing to save, nothing to undo.
    expect(strip(8).level).toBe(level)
    expect(strip(8).mute).toBe(false)
    await engine.whenRendered()
    expect(host.arrangement.score).toBe(score)
    expect(host.arrangement.undoSteps).toHaveLength(steps)

    expect(rig.toggle(BELL)).toBe(1)
    expect(strip(8).ride(SCENE_RIDE_LAYER)).toBe(1)
  })

  it('goes to a scene: its sounds on their tracks, its dials on the reverb and the filter', async () => {
    const { context, engine, rig, strip } = await performing()
    const composed = reverbOf(engine.document.score).mix
    expect(rig.go('night')).toBe(true)
    expect(strip(7).ride(SCENE_RIDE_LAYER)).toBe(0.5)
    expect(strip(8).ride(SCENE_RIDE_LAYER)).toBe(1)
    expect(engine.performSpace).toBe(1)
    expect(engine.toneStage.tone).toBe(0.2)
    // The room comes in over the scene's morph, as its sounds and Tone do.
    expect(plateMix(engine)).toBe(composed)
    context.advanceClock(60)
    await vi.waitFor(() =>
      expect(plateMix(engine)).toBe(Math.max(composed, PERFORM_SPACE_WET)),
    )
    // The reverb the piece keeps is the one it had, and so is the one the plate's knob shows.
    expect(reverbOf(engine.document.score).mix).toBe(composed)
    expect(plateKnob(engine)).toBe(composed)
  })

  it('holds the later sounds down with Energy, on a layer of its own, and rides the keys like any sound', async () => {
    const { engine, rig, strip } = await performing()
    rig.dial('energy', 0)
    expect(strip(8).ride(DIAL_RIDE_LAYER)).toBe(0)
    expect(strip(8).ride(SCENE_RIDE_LAYER)).toBe(1)
    expect(strip(7).rideLayers).toEqual([])
    rig.ride(KEYS_TRACK, 0)
    expect(engine.synth.strip.ride(SCENE_RIDE_LAYER)).toBe(0)
  })

  it('rides a sound a scene names once the sound has its track', async () => {
    const { host, engine, rig } = await performing()
    rig.ride(soundTrack(9), 0)
    host.arrangement.commit([...host.arrangement.strokes, painted(9, 'c')], 'Paint')
    await engine.whenRendered()
    const late = engine.brushTrack(9)!.track.strip
    expect(late.rideLayers).toEqual([])
    // What the page does each time the graph has caught up.
    rig.refresh()
    expect(late.ride(SCENE_RIDE_LAYER)).toBe(0)
  })

  it('gives the piece back as composed on Reset, and when the engine is let go', async () => {
    const { engine, rig, strip } = await performing()
    const composed = reverbOf(engine.document.score).mix
    rig.go('night')
    rig.dial('energy', 0)
    rig.reset(0)
    expect(strip(7).ride(SCENE_RIDE_LAYER)).toBe(1)
    expect(strip(8).ride(DIAL_RIDE_LAYER)).toBe(1)
    expect(engine.performSpace).toBe(0.5)
    expect(plateMix(engine)).toBe(composed)
    expect(engine.toneStage.tone).toBe(TONE_REST)
    expect(engine.toneStage.filtering).toBe(false)

    rig.go('night')
    rig.detach()
    expect(strip(7).ride(SCENE_RIDE_LAYER)).toBe(1)
    expect(engine.performSpace).toBe(0.5)
    expect(plateMix(engine)).toBe(composed)
    expect(engine.toneStage.tone).toBe(TONE_REST)
    // The performance is kept for the next engine all the same.
    expect(rig.snapshot).toMatchObject({ scene: 'night', live: false, dials: { space: 1, tone: 0.2 } })
  })

  // Reset takes half a second, and a scene that puts Space back takes its morph: the dial reads at rest
  // from the start of that, while the plate's mix is still where the performance had it.
  it('hands a bounce the reverb as the piece has it while Space is still on its way back to rest', async () => {
    const { context, engine, rig } = await performing()
    const composed = reverbOf(engine.document.score).mix
    rig.go('night')
    context.advanceClock(60)
    await vi.waitFor(() => expect(plateMix(engine)).toBe(Math.max(composed, PERFORM_SPACE_WET)))
    expect(plateKnob(engine)).toBe(composed)
    expect(capturedPlate(engine)).toMatchObject({ id: MASTER_REVERB_DEVICE, params: { mix: composed } })

    rig.reset(2)
    expect(engine.performSpace).toBe(0.5)
    expect(plateMix(engine)).not.toBe(composed)
    expect(plateKnob(engine)).toBe(composed)
    expect(capturedPlate(engine).params.mix).toBe(composed)
    // Part of the way back it is still not the piece's, and the bounce still gets the piece's.
    context.advanceClock(1)
    await vi.waitFor(() => expect(plateMix(engine)).toBeLessThan(Math.max(composed, PERFORM_SPACE_WET)))
    expect(plateMix(engine)).toBeGreaterThan(composed)
    expect(plateKnob(engine)).toBe(composed)
    expect(capturedPlate(engine).params.mix).toBe(composed)
  })

  it('plays a sound of the hand as a cue into the bus the painted sounds share', async () => {
    const { engine, context, rig } = await performing()
    await engine.engine.samples.load('8', new MockAudioBuffer(1, 48_000, 48_000) as unknown as AudioBuffer)
    const before = context.sources.length
    expect(rig.fire(8)).toBe(engine.currentTime)
    expect(context.sources).toHaveLength(before + 1)
    expect(context.sources.at(-1)!.reaches(asNode(engine.clips.input))).toBe(true)
    // Not through the track the sound's strokes play on: a sound that is ridden out can still be fired.
    expect(context.sources.at(-1)!.reaches(asNode(engine.brushTrack(8)!.track.strip.input))).toBe(false)
  })
})
