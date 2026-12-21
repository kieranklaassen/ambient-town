// The mix tools: the mixer strip of each painted sound, mute and solo of the
// keys and the mic, each strip's EQ, compressor and limiter, and the fixed
// controls of the bottom bar. A sound's strip is part of the arrangement, so
// it is read from, and written to, the document the real engine follows.

import { afterEach, describe, expect, it, vi } from 'vitest'

import {
  DEFAULT_HOLD_MS,
  LOCAL_AUTHOR,
  findStripHost,
  parseScore,
  patchDeviceParams,
  type MeteredDevice,
} from '@kieranklaassen/live-mix'
import { STOCK_WASM_DEVICES } from '@kieranklaassen/live-mix/dsp'

import { FACTORY_SAMPLES, isBassSound } from '@/audio/factory-sounds'
import { LIVE_CONTROLS, liveControlsOf } from '@/audio/live-controls'
import { HELD_NOTICE, type LiveEngine } from '@/audio/live-engine'
import { STRIP_TOOLS } from '@/audio/strip-tools'
import { heldPeakDb, notePeak, resetPeaks, soundPeakKey } from '@/pages/live/peak-holds'

import type { AgentHost } from '../host'
import { runTool } from '../run'
import { createTestHost } from '../testing'
import { createAudioTestHost, registerStandIn, standIn } from '../testing-engine'
import { AUDIO_OFF } from './shared'

// A tool's result is plain JSON; a test reads into it where it asserts.
// eslint-disable-next-line @typescript-eslint/no-explicit-any
type Result = Record<string, any>

/** Calls a tool that should work, and hands back its result. */
async function ok(host: AgentHost, name: string, args: unknown = {}): Promise<Result> {
  const outcome = await runTool(host, name, args, 'script')
  if (!outcome.ok) throw new Error(`${name} was refused: ${outcome.error}`)
  return outcome.result as Result
}

/** Calls a tool that should be refused, and hands back what it said. */
async function refused(host: AgentHost, name: string, args: unknown = {}): Promise<string> {
  const outcome = await runTool(host, name, args, 'script')
  if (outcome.ok) throw new Error(`${name} was not refused: ${JSON.stringify(outcome.result)}`)
  return outcome.error
}

const RAIN = { id: 7, name: 'Rain', url: '/rain.wav' }
const SEA = { id: 8, name: 'Sea', url: '/sea.wav' }
const HELD =
  'The person is working that control, or let go of it in the last 5 seconds, so the change was not made. Try again in a few seconds.'

const engines: LiveEngine[] = []

/**
 * The master starts bare, so a test switches every tool itself; `limited` is
 * a piece as it starts, with the plate reverb first on the master and the
 * limiter there and on.
 */
async function audioHost({ limited = false } = {}) {
  const made = await createAudioTestHost({ library: [RAIN, SEA], bareMaster: !limited })
  engines.push(made.engine)
  standIn(made.engine, made.context, 'tape-echo')
  // The strips' own tools, which need a module no test loads.
  const tools = Object.fromEntries(
    STRIP_TOOLS.map((tool) => [tool.id, standIn(made.engine, made.context, tool.deviceId)]),
  )
  return { ...made, tools }
}

/** A strip's tools before anyone switches one. */
const NO_TOOLS = { eq: 'none', comp: 'none' }
const NO_MASTER_TOOLS = { tools: { ...NO_TOOLS, limit: 'none' } }

afterEach(async () => {
  for (const engine of engines.splice(0)) await engine.close()
  // The held peaks are the page's own, not an engine's.
  resetPeaks()
})

/** A mixer row as a sound has it before anyone touches it. */
const untouched = (sound: { id: number; name: string }, strokes: number) => ({
  soundId: sound.id,
  name: sound.name,
  strokes,
  level: 1,
  pan: 0,
  mute: false,
  solo: false,
  tools: NO_TOOLS,
  effects: [],
})

const CONTROL_ROWS = [
  { controlId: 'reverb.mix', name: 'Reverb Mix', value: 0.35, min: 0, max: 1, default: 0.35 },
  { controlId: 'reverb.decay', name: 'Reverb Decay', value: 0.7, min: 0, max: 0.99, default: 0.7 },
  { controlId: 'reverb.damping', name: 'Reverb Damping', value: 0.3, min: 0, max: 0.99, default: 0.3 },
  { controlId: 'reverb.predelayMs', name: 'Reverb Predelay', value: 20, min: 0, max: 250, default: 20 },
  { controlId: 'master.gain', name: 'Master Gain', value: 0.8, min: 0, max: 1.5, default: 0.8 },
  { controlId: 'synth.level', name: 'Synth Level', value: 1, min: 0, max: 1.5, default: 1 },
  { controlId: 'synth.pan', name: 'Synth Pan', value: 0, min: -1, max: 1, default: 0 },
  { controlId: 'clips.level', name: 'Clips Level', value: 1, min: 0, max: 1.5, default: 1 },
  { controlId: 'clips.pan', name: 'Clips Pan', value: 0, min: -1, max: 1, default: 0 },
  { controlId: 'input.level', name: 'Live input Level', value: 1, min: 0, max: 1.5, default: 1 },
  { controlId: 'input.pan', name: 'Live input Pan', value: 0, min: -1, max: 1, default: 0 },
  { controlId: 'input.monitor', name: 'Live input Hear myself', value: 1, min: 0, max: 1, default: 1 },
]

/** The keys' and the mic's strips before anyone touches them. */
const FIXED_STRIPS = [
  { channel: 'instrument', name: 'Keys', mute: false, solo: false, tools: NO_TOOLS },
  { channel: 'input', name: 'Mic', mute: false, solo: false, tools: NO_TOOLS },
]

const CONTROL_IDS = CONTROL_ROWS.map((row) => `"${row.controlId}"`).join(', ')

async function controlValues(host: AgentHost): Promise<Record<string, number>> {
  const { controls } = await ok(host, 'get_mix')
  return Object.fromEntries(controls.map((control: Result) => [control.controlId, control.value]))
}

describe('get_mix', () => {
  it('needs the audio engine', async () => {
    expect(await refused(createTestHost(), 'get_mix')).toBe(AUDIO_OFF)
  })

  it('reads an empty mixer: no sound rows, the master limited, every fixed control on its default, a silent meter', async () => {
    const { host } = await audioHost({ limited: true })
    expect(await ok(host, 'get_mix')).toEqual({
      sounds: [],
      channels: FIXED_STRIPS,
      // The one tool a piece starts with.
      master: { tools: { ...NO_TOOLS, limit: 'on' } },
      controls: CONTROL_ROWS,
      outputPeak: 0,
    })
    // The list is the one the strip has.
    expect(CONTROL_ROWS.map((row) => row.controlId)).toEqual(LIVE_CONTROLS.map((spec) => spec.id))
  })

  it('has a row for every painted sound, in the order they were first painted', async () => {
    const { host } = await audioHost()
    await ok(host, 'add_strokes', {
      strokes: [
        { soundId: SEA.id, startSec: 0 },
        { soundId: RAIN.id, startSec: 2 },
        { soundId: SEA.id, startSec: 4 },
      ],
    })
    expect((await ok(host, 'get_mix')).sounds).toEqual([untouched(SEA, 2), untouched(RAIN, 1)])

    await ok(host, 'add_effect', { channel: 'sound', soundId: RAIN.id, deviceId: 'tape-echo' })
    await ok(host, 'set_sound_mix', { soundId: SEA.id, level: 0.5, mute: true })
    expect((await ok(host, 'get_mix')).sounds).toEqual([
      { ...untouched(SEA, 2), level: 0.5, mute: true },
      { ...untouched(RAIN, 1), effects: ['tape-echo'] },
    ])
  })

  it('reads the output meter as it stands, to three places', async () => {
    const { host, context } = await audioHost()
    for (const analyser of context.analysers) analyser.level = 0.31416
    expect((await ok(host, 'get_mix')).outputPeak).toBe(0.314)
  })
})

describe('set_sound_mix', () => {
  it('needs the audio engine', async () => {
    const host = createTestHost({ library: [RAIN] })
    expect(await refused(host, 'set_sound_mix', { soundId: RAIN.id, level: 0.5 })).toBe(AUDIO_OFF)
  })

  it('sets level, pan, mute and solo of one sound and returns its row', async () => {
    const { host, engine } = await audioHost()
    await ok(host, 'add_strokes', {
      strokes: [
        { soundId: RAIN.id, startSec: 0 },
        { soundId: SEA.id, startSec: 2 },
      ],
    })
    const row = await ok(host, 'set_sound_mix', { soundId: RAIN.id, level: 0.5, pan: -0.25, mute: true, solo: true })
    expect(row).toEqual({
      soundId: RAIN.id,
      name: 'Rain',
      strokes: 1,
      level: 0.5,
      pan: -0.25,
      mute: true,
      solo: true,
      tools: NO_TOOLS,
      effects: [],
    })
    // The other sound is as it was, and the graph follows the row.
    expect((await ok(host, 'get_mix')).sounds).toEqual([row, untouched(SEA, 1)])
    const strip = engine.brushTrack(RAIN.id)!.track.strip
    expect([strip.level, strip.pan, strip.mute, strip.solo]).toEqual([0.5, -0.25, true, true])
    const other = engine.brushTrack(SEA.id)!.track.strip
    expect([other.level, other.pan, other.mute, other.solo]).toEqual([1, 0, false, false])
  })

  it('changes only what it is given', async () => {
    const { host } = await audioHost()
    await ok(host, 'add_strokes', { strokes: [{ soundId: RAIN.id, startSec: 0 }] })
    const row = untouched(RAIN, 1)
    expect(await ok(host, 'set_sound_mix', { soundId: RAIN.id, level: 1.5 })).toEqual({ ...row, level: 1.5 })
    expect(await ok(host, 'set_sound_mix', { soundId: RAIN.id, pan: 0.75 })).toEqual({ ...row, level: 1.5, pan: 0.75 })
    expect(await ok(host, 'set_sound_mix', { soundId: RAIN.id, mute: true })).toEqual({
      ...row,
      level: 1.5,
      pan: 0.75,
      mute: true,
    })
    expect(await ok(host, 'set_sound_mix', { soundId: RAIN.id, solo: true })).toEqual({
      ...row,
      level: 1.5,
      pan: 0.75,
      mute: true,
      solo: true,
    })
    expect(await ok(host, 'set_sound_mix', { soundId: RAIN.id, mute: false, solo: false })).toEqual({
      ...row,
      level: 1.5,
      pan: 0.75,
    })
    expect((await ok(host, 'get_mix')).sounds).toEqual([{ ...row, level: 1.5, pan: 0.75 }])
  })

  it('takes the ends of each range, and reads a value back to four places', async () => {
    const { host } = await audioHost()
    expect(await ok(host, 'set_sound_mix', { soundId: RAIN.id, level: 0, pan: -1 })).toMatchObject({ level: 0, pan: -1 })
    expect(await ok(host, 'set_sound_mix', { soundId: RAIN.id, level: 2, pan: 1 })).toMatchObject({ level: 2, pan: 1 })
    expect(await ok(host, 'set_sound_mix', { soundId: RAIN.id, level: 0.123456, pan: -0.33333 })).toMatchObject({
      level: 0.1235,
      pan: -0.3333,
    })
  })

  it('gives a sound that has no strokes yet a row', async () => {
    const { host } = await audioHost()
    const [factory] = FACTORY_SAMPLES
    expect(await ok(host, 'set_sound_mix', { soundId: factory.id, level: 0.5 })).toEqual({
      ...untouched(factory, 0),
      level: 0.5,
    })
    expect((await ok(host, 'get_mix')).sounds).toEqual([{ ...untouched(factory, 0), level: 0.5 }])
    // A stroke painted afterwards is on the row that was set.
    await ok(host, 'add_strokes', { strokes: [{ soundId: factory.id, startSec: 0 }] })
    expect((await ok(host, 'get_mix')).sounds).toEqual([{ ...untouched(factory, 1), level: 0.5 }])
  })

  it('is one undo step, however many of the four it set', async () => {
    const { host } = await audioHost()
    await ok(host, 'add_strokes', { strokes: [{ soundId: RAIN.id, startSec: 0 }] })
    await ok(host, 'set_sound_mix', { soundId: RAIN.id, level: 0.5, pan: 0.5 })
    const first = { ...untouched(RAIN, 1), level: 0.5, pan: 0.5 }
    const second = await ok(host, 'set_sound_mix', { soundId: RAIN.id, level: 0.25, pan: -0.5, mute: true, solo: true })

    expect(await ok(host, 'undo')).toMatchObject({ undone: 1, canUndo: true, canRedo: true })
    expect((await ok(host, 'get_mix')).sounds).toEqual([first])
    await ok(host, 'undo')
    expect((await ok(host, 'get_mix')).sounds).toEqual([untouched(RAIN, 1)])
    await ok(host, 'redo', { steps: 2 })
    expect((await ok(host, 'get_mix')).sounds).toEqual([second])
    // The stroke was painted before any of it and is still there.
    expect((await ok(host, 'get_state')).timeline.strokes).toBe(1)
  })

  it('refuses a call that sets nothing, and a sound there is not', async () => {
    const { host } = await audioHost()
    expect(await refused(host, 'set_sound_mix', { soundId: RAIN.id })).toBe('Give level, pan, mute or solo.')
    expect(await refused(host, 'set_sound_mix', { soundId: 99, level: 0.5 })).toBe(
      'There is no sound 99. Call list_sounds for the ids there are.',
    )
    expect(await refused(host, 'set_sound_mix', { level: 0.5 })).toBe(
      'Those arguments do not fit set_sound_mix: soundId is required.',
    )
    expect((await ok(host, 'get_state')).timeline.canUndo).toBe(false)
  })

  it('gives a sound no row for a call it refuses', async () => {
    const { host } = await audioHost()
    expect(await refused(host, 'set_sound_mix', { soundId: RAIN.id })).toBe('Give level, pan, mute or solo.')
    expect((await ok(host, 'get_mix')).sounds).toEqual([])
  })

  it('writes nothing for what the strip already has', async () => {
    const { host } = await audioHost()
    // The sound gets its row, and nothing to undo: all four stand where a new strip does.
    expect(await ok(host, 'set_sound_mix', { soundId: RAIN.id, level: 1, pan: 0, mute: false, solo: false })).toEqual(
      untouched(RAIN, 0),
    )
    expect((await ok(host, 'get_state')).timeline.canUndo).toBe(false)

    await ok(host, 'set_sound_mix', { soundId: RAIN.id, level: 0.5, mute: true })
    // Said again, and with one of them new: the step holds only what changed.
    await ok(host, 'set_sound_mix', { soundId: RAIN.id, level: 0.5, mute: true })
    expect(await ok(host, 'set_sound_mix', { soundId: RAIN.id, level: 0.5, pan: 0.25 })).toMatchObject({
      level: 0.5,
      pan: 0.25,
      mute: true,
    })
    expect(await ok(host, 'undo', { steps: 2 })).toMatchObject({ undone: 2, canUndo: false })
    expect((await ok(host, 'get_mix')).sounds).toEqual([untouched(RAIN, 0)])
  })

  it.each([
    [{ level: 3 }, 'level expected ≤ 2, got 3'],
    [{ level: -0.1 }, 'level expected ≥ 0, got -0.1'],
    [{ pan: -2 }, 'pan expected ≥ -1, got -2'],
    [{ pan: 1.5 }, 'pan expected ≤ 1, got 1.5'],
    [{ level: Number.NaN }, 'level expected a finite number'],
    [{ level: '0.5' }, 'level expected number, got string'],
    [{ mute: 'yes' }, 'mute expected boolean, got string'],
    [{ solo: 1 }, 'solo expected boolean, got integer'],
    [{ volume: 0.5 }, 'volume is not a known property'],
  ])('refuses %j and leaves the row as it was', async (args, problem) => {
    const { host } = await audioHost()
    await ok(host, 'set_sound_mix', { soundId: RAIN.id, level: 0.5, pan: 0.5 })
    expect(await refused(host, 'set_sound_mix', { soundId: RAIN.id, mute: true, ...args })).toBe(
      `Those arguments do not fit set_sound_mix: ${problem}.`,
    )
    expect((await ok(host, 'get_mix')).sounds).toEqual([{ ...untouched(RAIN, 0), level: 0.5, pan: 0.5 }])
  })

  it('is refused while the person holds the fader, and is not made when they let go', async () => {
    const { host, engine } = await audioHost()
    await ok(host, 'set_sound_mix', { soundId: RAIN.id, level: 0.5 })
    const fader = { kind: 'strip', owner: 'brush-7', param: 'level' } as const
    engine.arbiter.touch(fader, LOCAL_AUTHOR)

    expect(await refused(host, 'set_sound_mix', { soundId: RAIN.id, level: 0.1 })).toBe(HELD)
    // All of a call is refused when any of it is held.
    expect(await refused(host, 'set_sound_mix', { soundId: RAIN.id, level: 0.2, mute: true })).toBe(HELD)
    // What is not held still changes.
    expect(await ok(host, 'set_sound_mix', { soundId: RAIN.id, pan: 0.5 })).toMatchObject({ level: 0.5, pan: 0.5, mute: false })

    expect(engine.arbiter.pending()).toEqual([])
    engine.arbiter.clearHold(fader)
    engine.arbiter.tick()
    await engine.whenRendered()
    expect((await ok(host, 'get_mix')).sounds).toEqual([{ ...untouched(RAIN, 0), level: 0.5, pan: 0.5 }])
    expect(await ok(host, 'set_sound_mix', { soundId: RAIN.id, level: 0.1 })).toMatchObject({ level: 0.1 })
  })

  it('is refused after they let go too, for as long as the engine keeps the fader theirs, and says how long that is', async () => {
    const { host, engine } = await audioHost()
    await ok(host, 'set_sound_mix', { soundId: RAIN.id, level: 0.5 })
    const fader = { kind: 'strip', owner: 'brush-7', param: 'level' } as const
    engine.arbiter.touch(fader, LOCAL_AUTHOR)
    engine.arbiter.release(fader, LOCAL_AUTHOR)
    // Nobody holds it now, and the notice does not say that somebody does.
    const notice = await refused(host, 'set_sound_mix', { soundId: RAIN.id, level: 0.1 })
    expect(notice).toBe(HELD)
    expect(notice).toBe(HELD_NOTICE)
    expect(notice).not.toContain('holding')
    // The figure is the engine's own hold.
    expect(notice).toContain(`let go of it in the last ${DEFAULT_HOLD_MS / 1000} seconds`)
    engine.arbiter.clearHold(fader)
    expect(await ok(host, 'set_sound_mix', { soundId: RAIN.id, level: 0.1 })).toMatchObject({ level: 0.1 })
  })

  it('leaves the drag it was refused for one undo step', async () => {
    const { host, engine } = await audioHost()
    await ok(host, 'set_sound_mix', { soundId: RAIN.id, level: 0.5 })
    const fader = { kind: 'strip', owner: 'brush-7', param: 'level' } as const
    const steps = host.arrangement.undoSteps.length
    // The person takes the fader and moves it, and goes on moving it after the call was refused.
    engine.arbiter.touch(fader, LOCAL_AUTHOR)
    const move = (value: number) =>
      engine.arbiter.apply({ type: 'strip.set', owner: 'brush-7', param: 'level', value }, { gesture: 'drag' })
    expect(move(0.6).outcome).toBe('applied')
    expect(await refused(host, 'set_sound_mix', { soundId: RAIN.id, level: 0.1 })).toBe(HELD)
    expect(move(0.7).outcome).toBe('applied')
    engine.arbiter.release(fader, LOCAL_AUTHOR)
    engine.arbiter.endGesture()

    expect(host.arrangement.undoSteps).toHaveLength(steps + 1)
    host.arrangement.undo()
    await engine.whenRendered()
    expect((await ok(host, 'get_mix')).sounds[0].level).toBe(0.5)
  })
})

describe('merge_channels and split_channel', () => {
  /** The rain and the sea, a stroke of each and a second of the sea. */
  async function painted() {
    const made = await audioHost()
    await ok(made.host, 'add_strokes', {
      strokes: [
        { soundId: RAIN.id, startSec: 0 },
        { soundId: SEA.id, startSec: 2 },
        { soundId: SEA.id, startSec: 6 },
      ],
    })
    return made
  }

  const echo = (host: AgentHost, soundId: number) =>
    ok(host, 'add_effect', { channel: 'sound', soundId, deviceId: 'tape-echo' })

  /** Where each sound's track and each merged channel's bus plays into. */
  const feeds = (engine: LiveEngine) =>
    Object.fromEntries(
      [...engine.document.score.tracks, ...engine.document.score.groups]
        .filter((owner) => owner.id.startsWith('brush-') || owner.id.startsWith('channel-'))
        .map((owner) => [owner.id, owner.destination.kind === 'group' ? owner.destination.id : 'master']),
    )

  /** The sounds of the clips on each sound's track, in order of sound. */
  const clipsOn = (engine: LiveEngine) =>
    Object.fromEntries(
      engine.document.score.tracks
        .filter((track) => track.kind === 'audio' && track.id.startsWith('brush-'))
        .map((track) => [track.id, track.clips.map((clip) => clip.sourceId).sort()]),
    )

  it('leave a fader the person has in hand: the merge or the split would set it afresh under their finger', async () => {
    const { host, engine } = await painted()
    const level = (owner: string) => ({ kind: 'strip', owner, param: 'level' }) as const
    // The person holds the sea's fader.
    engine.arbiter.touch(level('brush-8'))
    const before = engine.document.score
    expect(await refused(host, 'merge_channels', { soundId: RAIN.id, intoSoundId: SEA.id })).toBe(HELD_NOTICE)
    expect(engine.document.score).toBe(before)
    engine.arbiter.clearHold(level('brush-8'))
    await ok(host, 'merge_channels', { soundId: RAIN.id, intoSoundId: SEA.id })

    // Now the fader of the merged channel, which a split of its last other sound takes away.
    engine.arbiter.touch(level('channel-8'))
    const merged = engine.document.score
    expect(await refused(host, 'split_channel', { soundId: RAIN.id })).toBe(HELD_NOTICE)
    expect(engine.document.score).toBe(merged)
    engine.arbiter.clearHold(level('channel-8'))
    expect((await ok(host, 'split_channel', { soundId: RAIN.id })).split).toHaveLength(1)
  })

  it('need the audio engine', async () => {
    const host = createTestHost({ library: [RAIN, SEA] })
    expect(await refused(host, 'merge_channels', { soundId: RAIN.id, intoSoundId: SEA.id })).toBe(AUDIO_OFF)
    expect(await refused(host, 'split_channel', { soundId: RAIN.id })).toBe(AUDIO_OFF)
  })

  it('merges one sound’s channel into another’s: its strokes play through the strip that stays', async () => {
    const { host, engine } = await painted()
    await ok(host, 'set_sound_mix', { soundId: SEA.id, level: 0.5, pan: 0.25 })
    await ok(host, 'set_sound_mix', { soundId: RAIN.id, level: 1.5, solo: true })

    const sea = { ...untouched(SEA, 2), level: 0.5, pan: 0.25, carries: [{ soundId: RAIN.id, name: 'Rain' }] }
    expect(await ok(host, 'merge_channels', { soundId: RAIN.id, intoSoundId: SEA.id })).toEqual({
      merged: { soundId: RAIN.id, name: 'Rain' },
      keptEffectsOf: 'Sea',
      into: sea,
    })
    // The rain's row reads the strip it plays through, and says whose it is.
    expect((await ok(host, 'get_mix')).sounds).toEqual([
      { ...untouched(RAIN, 1), level: 0.5, pan: 0.25, playsThrough: { soundId: SEA.id, name: 'Sea' } },
      sea,
    ])
    // Every stroke stays on its own sound's track; the two tracks feed one bus, which is the channel's strip.
    expect(clipsOn(engine)).toEqual({ 'brush-7': ['7'], 'brush-8': ['8', '8'] })
    expect(feeds(engine)).toEqual({ 'brush-7': 'channel-8', 'brush-8': 'channel-8', 'channel-8': 'clips' })
    const bus = engine.channelBus(SEA.id)!.strip
    expect(engine.channelStrip(RAIN.id)!.strip).toBe(bus)
    expect(engine.channelStrip(SEA.id)!.strip).toBe(bus)
    expect([bus.level, bus.pan]).toEqual([0.5, 0.25])
    // Both tracks are left with nothing set: the solo that would have silenced the rest is off.
    for (const sound of [RAIN, SEA]) {
      const own = engine.brushTrack(sound.id)!.track.strip
      expect([own.level, own.pan, own.mute, own.solo]).toEqual([1, 0, false, false])
    }

    // A stroke painted with the rain afterwards goes the same way.
    await ok(host, 'add_strokes', { strokes: [{ soundId: RAIN.id, startSec: 9 }] })
    expect(clipsOn(engine)['brush-7']).toEqual(['7', '7'])
    expect(feeds(engine)['brush-7']).toBe('channel-8')

    // Setting the merged sound's strip sets the channel's, for every sound in it.
    expect(await ok(host, 'set_sound_mix', { soundId: RAIN.id, level: 0.75, mute: true })).toEqual({
      ...untouched(RAIN, 2),
      level: 0.75,
      pan: 0.25,
      mute: true,
      playsThrough: { soundId: SEA.id, name: 'Sea' },
    })
    expect([bus.level, bus.mute]).toEqual([0.75, true])
    expect(engine.brushTrack(RAIN.id)!.track.strip.level).toBe(1)
    expect(engine.brushTrack(SEA.id)!.track.strip.mute).toBe(false)
  })

  it('is one undo step, and one redo', async () => {
    const { host, engine } = await painted()
    await echo(host, RAIN.id)
    const before = (await ok(host, 'get_mix')).sounds
    const apart = clipsOn(engine)
    await ok(host, 'merge_channels', { soundId: RAIN.id, intoSoundId: SEA.id })
    const merged = (await ok(host, 'get_mix')).sounds
    const together = clipsOn(engine)
    expect(merged).not.toEqual(before)

    expect(await ok(host, 'undo')).toMatchObject({ undone: 1 })
    await engine.whenRendered()
    expect((await ok(host, 'get_mix')).sounds).toEqual(before)
    expect(clipsOn(engine)).toEqual(apart)
    expect(await ok(host, 'redo')).toMatchObject({ redone: 1 })
    await engine.whenRendered()
    expect((await ok(host, 'get_mix')).sounds).toEqual(merged)
    expect(clipsOn(engine)).toEqual(together)
  })

  it('keeps the one chain there is, whichever channel it was on', async () => {
    // On the channel that goes: the chain moves to the one that stays.
    const first = await painted()
    await echo(first.host, RAIN.id)
    expect(await ok(first.host, 'merge_channels', { soundId: RAIN.id, intoSoundId: SEA.id })).toMatchObject({
      keptEffectsOf: 'Rain',
      into: { soundId: SEA.id, effects: ['tape-echo'] },
    })
    expect(first.engine.effectIds('sound', SEA.id)).toEqual(['tape-echo'])
    expect(first.engine.brushTrack(RAIN.id)!.track.strip.inserts).toHaveLength(1)

    // On the channel that stays: it stays.
    const second = await painted()
    await echo(second.host, SEA.id)
    expect(await ok(second.host, 'merge_channels', { soundId: RAIN.id, intoSoundId: SEA.id })).toMatchObject({
      keptEffectsOf: 'Sea',
      into: { soundId: SEA.id, effects: ['tape-echo'] },
    })
    // keep is only an answer to a question: with one chain it changes nothing.
    const third = await painted()
    await echo(third.host, RAIN.id)
    expect(
      await ok(third.host, 'merge_channels', { soundId: RAIN.id, intoSoundId: SEA.id, keep: 'into' }),
    ).toMatchObject({ keptEffectsOf: 'Rain', into: { effects: ['tape-echo'] } })
  })

  it('with effects on both is refused until keep says which chain, and then keeps that one', async () => {
    const setUp = async () => {
      const made = await painted()
      await echo(made.host, RAIN.id)
      await ok(made.host, 'set_strip_tools', { channel: 'sound', soundId: SEA.id, eq: true })
      await echo(made.host, SEA.id)
      return made
    }
    const asked = await setUp()
    const before = (await ok(asked.host, 'get_mix')).sounds
    expect(await refused(asked.host, 'merge_channels', { soundId: RAIN.id, intoSoundId: SEA.id })).toBe(
      'Both channels have effects: "Sea" (ambient-eq, tape-echo) and "Rain" (tape-echo). Say which chain to keep: keep "into" for those of "Sea", "from" for those of "Rain".',
    )
    expect((await ok(asked.host, 'get_mix')).sounds).toEqual(before)

    expect(
      await ok(asked.host, 'merge_channels', { soundId: RAIN.id, intoSoundId: SEA.id, keep: 'into' }),
    ).toMatchObject({ keptEffectsOf: 'Sea', into: { effects: ['ambient-eq', 'tape-echo'], tools: { eq: 'on' } } })

    const other = await setUp()
    expect(
      await ok(other.host, 'merge_channels', { soundId: RAIN.id, intoSoundId: SEA.id, keep: 'from' }),
    ).toMatchObject({ keptEffectsOf: 'Rain', into: { effects: ['tape-echo'], tools: { eq: 'none' } } })
    // The chain that was not kept comes back with the undo.
    await ok(other.host, 'undo')
    await other.engine.whenRendered()
    expect((await ok(other.host, 'get_mix')).sounds).toEqual(before)
  })

  it('refuses a sound with no channel, one that is not there, and two that are one channel already', async () => {
    const { host } = await audioHost()
    await ok(host, 'add_strokes', { strokes: [{ soundId: RAIN.id, startSec: 0 }] })
    expect(await refused(host, 'merge_channels', { soundId: RAIN.id, intoSoundId: SEA.id })).toBe(
      '"Sea" has no channel yet: a sound has one once it has a stroke or an effect.',
    )
    expect(await refused(host, 'merge_channels', { soundId: RAIN.id, intoSoundId: RAIN.id })).toBe(
      '"Rain" and "Rain" play through one channel already.',
    )
    expect(await refused(host, 'merge_channels', { soundId: 999, intoSoundId: RAIN.id })).toMatch(/999/)
    expect(await refused(host, 'merge_channels', { soundId: RAIN.id, intoSoundId: SEA.id, keep: 'both' })).toMatch(/keep/)

    await ok(host, 'add_strokes', { strokes: [{ soundId: SEA.id, startSec: 2 }] })
    await ok(host, 'merge_channels', { soundId: RAIN.id, intoSoundId: SEA.id })
    expect(await refused(host, 'merge_channels', { soundId: RAIN.id, intoSoundId: SEA.id })).toBe(
      '"Rain" and "Sea" play through one channel already.',
    )
    expect(await refused(host, 'merge_channels', { soundId: SEA.id, intoSoundId: RAIN.id })).toBe(
      '"Sea" and "Rain" play through one channel already.',
    )
  })

  it('splits a merged sound off again, onto a strip of its own at the channel’s level, without its effects', async () => {
    const { host, engine } = await painted()
    await ok(host, 'set_sound_mix', { soundId: RAIN.id, level: 1.5 })
    await ok(host, 'set_sound_mix', { soundId: SEA.id, level: 0.5, pan: -0.5 })
    await echo(host, SEA.id)
    expect(await refused(host, 'split_channel', { soundId: RAIN.id })).toBe('"Rain" is not merged with any other sound.')
    const apart = clipsOn(engine)
    const routed = feeds(engine)
    await ok(host, 'merge_channels', { soundId: RAIN.id, intoSoundId: SEA.id })
    expect(clipsOn(engine)).toEqual(apart)

    // The rain was heard at the channel's level and pan, and still is; the effects stay with the sea.
    expect(await ok(host, 'split_channel', { soundId: RAIN.id })).toEqual({
      split: [{ ...untouched(RAIN, 1), level: 0.5, pan: -0.5 }],
    })
    expect((await ok(host, 'get_mix')).sounds).toEqual([
      { ...untouched(RAIN, 1), level: 0.5, pan: -0.5 },
      { ...untouched(SEA, 2), level: 0.5, pan: -0.5, effects: ['tape-echo'] },
    ])
    // The sea is a channel of one sound again: the bus is gone, and its effects are on its own track.
    expect(clipsOn(engine)).toEqual(apart)
    expect(feeds(engine)).toEqual(routed)
    expect(engine.channelBus(SEA.id)).toBeNull()
    expect(engine.brushTrack(SEA.id)!.track.strip.inserts.map((device) => device.id)).toEqual(['utility', 'tape-echo'])
    expect(await refused(host, 'split_channel', { soundId: SEA.id })).toBe('"Sea" is not merged with any other sound.')

    // One step back is the merge again; named by the channel's own sound, every sound in it is split off.
    expect(await ok(host, 'undo')).toMatchObject({ undone: 1 })
    await engine.whenRendered()
    expect((await ok(host, 'get_mix')).sounds[1]).toMatchObject({ carries: [{ soundId: RAIN.id, name: 'Rain' }] })
    expect(await ok(host, 'split_channel', { soundId: SEA.id })).toMatchObject({ split: [{ soundId: RAIN.id }] })
    expect(feeds(engine)).toEqual(routed)
  })

  describe('with a hosted plug-in on a channel, whose state is read in first', () => {
    /** The rain and the sea with a plug-in on the rain, and the reading of what plug-ins hold kept open until the test lets it go. */
    async function withPlugin() {
      const made = await painted()
      registerStandIn(made.engine, made.context, {
        id: 'native:test-verb',
        name: 'Test Verb',
        kind: 'native',
        category: 'plugin',
        description: 'A plug-in the host found.',
        version: 1,
        params: { mix: { id: 0, min: 0, max: 1, default: 0.5 } },
      })
      await ok(made.host, 'add_effect', { channel: 'sound', soundId: RAIN.id, deviceId: 'native:test-verb' })
      let read = () => {}
      const reading = new Promise<void>((resolve) => {
        read = resolve
      })
      const asked = vi.spyOn(made.engine, 'capturePluginState').mockImplementation(async () => {
        await reading
        return 0
      })
      /** Resolves once a call has come to the reading. */
      const waiting = () => vi.waitFor(() => expect(asked).toHaveBeenCalled())
      return { ...made, read, waiting }
    }

    it('merges nothing into a piece that took the field while the plug-ins were read', async () => {
      const { host, engine, read, waiting } = await withPlugin()
      // The same two sounds, apart, as a session saved earlier has them.
      const saved = engine.document.score
      const merging = runTool(host, 'merge_channels', { soundId: RAIN.id, intoSoundId: SEA.id }, 'script')
      await waiting()
      host.arrangement.replace(saved)
      await engine.whenRendered()
      const apart = feeds(engine)
      read()
      expect(await merging).toEqual({
        ok: false,
        error: 'Another piece took the field while this was read, so nothing was merged.',
      })
      expect(feeds(engine)).toEqual(apart)
      expect(host.arrangement.snapshot.canUndo).toBe(false)
    })

    it('leaves a fader the person took in hand while the plug-ins were read', async () => {
      const { host, engine, read, waiting } = await withPlugin()
      const merging = runTool(host, 'merge_channels', { soundId: RAIN.id, intoSoundId: SEA.id }, 'script')
      await waiting()
      engine.arbiter.touch({ kind: 'strip', owner: 'brush-8', param: 'level' })
      const before = engine.document.score
      read()
      expect(await merging).toEqual({ ok: false, error: HELD_NOTICE })
      expect(engine.document.score).toBe(before)
    })

    it('says so when the person merged the two while the plug-ins were read', async () => {
      const { host, read, waiting } = await withPlugin()
      const merging = runTool(host, 'merge_channels', { soundId: RAIN.id, intoSoundId: SEA.id }, 'script')
      await waiting()
      host.arrangement.mergeChannel(RAIN.id, SEA.id)
      read()
      expect(await merging).toEqual({ ok: false, error: '"Rain" and "Sea" play through one channel already.' })
    })

    it('splits nothing in a piece that took the field while the plug-ins were read', async () => {
      const { host, engine, read, waiting } = await withPlugin()
      host.arrangement.mergeChannel(RAIN.id, SEA.id)
      await engine.whenRendered()
      const saved = engine.document.score
      const splitting = runTool(host, 'split_channel', { soundId: RAIN.id }, 'script')
      await waiting()
      host.arrangement.replace(saved)
      await engine.whenRendered()
      const together = feeds(engine)
      read()
      expect(await splitting).toEqual({
        ok: false,
        error: 'Another piece took the field while this was read, so nothing was split.',
      })
      expect(feeds(engine)).toEqual(together)
    })

    it('leaves a fader the person took in hand while the plug-ins were read, on a split too', async () => {
      const { host, engine, read, waiting } = await withPlugin()
      host.arrangement.mergeChannel(RAIN.id, SEA.id)
      await engine.whenRendered()
      const splitting = runTool(host, 'split_channel', { soundId: RAIN.id }, 'script')
      await waiting()
      engine.arbiter.touch({ kind: 'strip', owner: 'channel-8', param: 'level' })
      const before = engine.document.score
      read()
      expect(await splitting).toEqual({ ok: false, error: HELD_NOTICE })
      expect(engine.document.score).toBe(before)
    })
  })
})

describe('set_channel_mix', () => {
  it('needs the audio engine', async () => {
    expect(await refused(createTestHost(), 'set_channel_mix', { channel: 'instrument', mute: true })).toBe(AUDIO_OFF)
  })

  it('mutes and solos the keys on their strip, and get_mix reads it back', async () => {
    const { host, engine } = await audioHost()
    expect(await ok(host, 'set_channel_mix', { channel: 'instrument', mute: true })).toEqual({
      channel: 'instrument',
      name: 'Keys',
      mute: true,
      solo: false,
      tools: NO_TOOLS,
    })
    expect(engine.synth.strip.mute).toBe(true)
    expect(await ok(host, 'set_channel_mix', { channel: 'instrument', mute: false, solo: true })).toEqual({
      channel: 'instrument',
      name: 'Keys',
      mute: false,
      solo: true,
      tools: NO_TOOLS,
    })
    expect(engine.synth.strip.mute).toBe(false)
    expect(engine.synth.strip.solo).toBe(true)
    expect((await ok(host, 'get_mix')).channels).toEqual([
      { channel: 'instrument', name: 'Keys', mute: false, solo: true, tools: NO_TOOLS },
      { channel: 'input', name: 'Mic', mute: false, solo: false, tools: NO_TOOLS },
    ])
  })

  it('mutes the mic through its monitor switch, and solos it on its strip', async () => {
    const { host, engine } = await audioHost()
    expect(await ok(host, 'set_channel_mix', { channel: 'input', mute: true, solo: true })).toEqual({
      channel: 'input',
      name: 'Mic',
      mute: true,
      solo: true,
      tools: NO_TOOLS,
    })
    expect(host.state().controls['input.monitor']).toBe(0)
    expect((await ok(host, 'get_state')).liveInput.monitor).toBe(false)
    expect(engine.input.strip.solo).toBe(true)
    await ok(host, 'set_channel_mix', { channel: 'input', mute: false })
    expect(host.state().controls['input.monitor']).toBe(1)
    // Solo was not named, so it stays.
    expect(engine.input.strip.solo).toBe(true)
  })

  it('saves the keys\' mute and solo with the arrangement, each call one undo step', async () => {
    const { host, engine } = await audioHost()
    await ok(host, 'set_channel_mix', { channel: 'instrument', mute: true, solo: true })
    const track = engine.document.score.tracks.find((entry) => entry.id === 'synth')!
    expect(track.strip).toMatchObject({ mute: true, solo: true })
    await ok(host, 'undo')
    expect(engine.synth.strip.mute).toBe(false)
    expect(engine.synth.strip.solo).toBe(false)
    expect(host.arrangement.snapshot.canUndo).toBe(false)
  })

  it('saves the mic\'s mute and solo with the arrangement too, each call one undo step', async () => {
    const { host, engine } = await audioHost()
    await ok(host, 'set_channel_mix', { channel: 'input', mute: true, solo: true })
    const track = engine.document.score.tracks.find((entry) => entry.id === 'input')!
    expect(track.strip).toMatchObject({ mute: true, solo: true })
    await ok(host, 'undo')
    expect(engine.input.strip.mute).toBe(false)
    expect(engine.input.strip.solo).toBe(false)
    expect(host.state().controls['input.monitor']).toBe(1)
    expect(host.arrangement.snapshot.canUndo).toBe(false)
    await ok(host, 'redo')
    expect(engine.input.strip.mute).toBe(true)
    expect(engine.input.strip.solo).toBe(true)
  })

  it('writes nothing for what the strip already has', async () => {
    const { host } = await audioHost()
    expect(await ok(host, 'set_channel_mix', { channel: 'instrument', mute: false, solo: false })).toEqual(FIXED_STRIPS[0])
    expect(await ok(host, 'set_channel_mix', { channel: 'input', mute: false })).toEqual(FIXED_STRIPS[1])
    expect(host.arrangement.snapshot.canUndo).toBe(false)

    await ok(host, 'set_channel_mix', { channel: 'instrument', solo: true })
    await ok(host, 'set_channel_mix', { channel: 'instrument', solo: true })
    expect(await ok(host, 'undo')).toMatchObject({ undone: 1, canUndo: false })
  })

  it('refuses a call that sets nothing, and a strip there is not', async () => {
    const { host, engine } = await audioHost()
    expect(await refused(host, 'set_channel_mix', { channel: 'instrument' })).toBe('Give mute or solo.')
    expect(await refused(host, 'set_channel_mix', { channel: 'master', mute: true })).toBe(
      'Those arguments do not fit set_channel_mix: channel expected one of "instrument", "input", got "master".',
    )
    expect(engine.synth.strip.mute).toBe(false)
  })
})

describe('reset_peaks and the peak a strip holds', () => {
  /** The rain and the sea painted, and a peak held on every strip, as the page's watch would have read them. */
  async function peaked() {
    const made = await audioHost()
    await ok(made.host, 'add_strokes', {
      strokes: [
        { soundId: RAIN.id, startSec: 0 },
        { soundId: SEA.id, startSec: 2 },
      ],
    })
    notePeak(soundPeakKey(RAIN.id), -12.34)
    notePeak(soundPeakKey(SEA.id), -3.06)
    notePeak('instrument', -20)
    notePeak('input', -6.449)
    notePeak('master', 0)
    return made
  }

  /** What get_mix says each strip holds: sounds by id, then the keys, the mic and the master. */
  async function peaks(host: AgentHost) {
    const mix = await ok(host, 'get_mix')
    return [
      ...mix.sounds.map((row: Result) => [row.soundId, row.peakDb]),
      ...mix.channels.map((row: Result) => [row.channel, row.peakDb]),
      ['master', mix.master.peakDb],
    ]
  }

  it('needs the audio engine', async () => {
    expect(await refused(createTestHost(), 'reset_peaks')).toBe(AUDIO_OFF)
  })

  it('get_mix reads the peak each strip holds to one place, and leaves it out of a strip that holds none', async () => {
    const { host } = await audioHost()
    await ok(host, 'add_strokes', { strokes: [{ soundId: RAIN.id, startSec: 0 }] })
    const before = await ok(host, 'get_mix')
    expect(before.sounds).toEqual([untouched(RAIN, 1)])
    expect('peakDb' in before.master).toBe(false)
    expect(before.channels.some((row: Result) => 'peakDb' in row)).toBe(false)

    notePeak(soundPeakKey(RAIN.id), -12.34)
    notePeak('input', -6.449)
    notePeak('master', 0)
    expect(await peaks(host)).toEqual([
      [RAIN.id, -12.3],
      ['instrument', undefined],
      ['input', -6.4],
      ['master', 0],
    ])
  })

  it('resets every strip with no argument', async () => {
    const { host } = await peaked()
    expect(await ok(host, 'reset_peaks')).toEqual({ reset: 'all' })
    expect(await peaks(host)).toEqual([
      [RAIN.id, undefined],
      [SEA.id, undefined],
      ['instrument', undefined],
      ['input', undefined],
      ['master', undefined],
    ])
  })

  it('resets the one strip it is told, and leaves the others what they hold', async () => {
    const { host } = await peaked()
    expect(await ok(host, 'reset_peaks', { channel: 'sound', soundId: SEA.id })).toEqual({ reset: 'sound', soundId: SEA.id })
    expect(await ok(host, 'reset_peaks', { channel: 'input' })).toEqual({ reset: 'input' })
    expect(await peaks(host)).toEqual([
      [RAIN.id, -12.3],
      [SEA.id, undefined],
      ['instrument', -20],
      ['input', undefined],
      ['master', 0],
    ])
    expect(await ok(host, 'reset_peaks', { channel: 'master' })).toEqual({ reset: 'master' })
    expect(await ok(host, 'reset_peaks', { channel: 'instrument' })).toEqual({ reset: 'instrument' })
    expect(await peaks(host)).toEqual([
      [RAIN.id, -12.3],
      [SEA.id, undefined],
      ['instrument', undefined],
      ['input', undefined],
      ['master', undefined],
    ])
  })

  it('is no edit of the piece: nothing to undo, nothing to save', async () => {
    const { host, engine } = await audioHost()
    notePeak('master', -3)
    notePeak('instrument', -9)
    const score = JSON.stringify(engine.document.score)
    await ok(host, 'reset_peaks', { channel: 'master' })
    await ok(host, 'reset_peaks')
    expect(host.arrangement.snapshot.canUndo).toBe(false)
    expect(JSON.stringify(engine.document.score)).toBe(score)
  })

  it('reads and resets the channel a merged sound plays through', async () => {
    const { host } = await peaked()
    await ok(host, 'merge_channels', { soundId: RAIN.id, intoSoundId: SEA.id })
    // Both rows read the one strip there is: the sea's.
    expect((await peaks(host)).slice(0, 2)).toEqual([
      [RAIN.id, -3.1],
      [SEA.id, -3.1],
    ])
    expect(await ok(host, 'reset_peaks', { channel: 'sound', soundId: RAIN.id })).toEqual({ reset: 'sound', soundId: SEA.id })
    expect(heldPeakDb(soundPeakKey(SEA.id))).toBe(-Infinity)
    expect((await peaks(host)).slice(0, 2)).toEqual([
      [RAIN.id, undefined],
      [SEA.id, undefined],
    ])
  })

  it('refuses a sound it is not told, a soundId where none goes, a sound with no strip and a strip there is not', async () => {
    const { host } = await peaked()
    expect(await refused(host, 'reset_peaks', { channel: 'sound' })).toBe(
      'Give the soundId of the painted sound whose strip to reset.',
    )
    expect(await refused(host, 'reset_peaks', { soundId: RAIN.id })).toBe(
      'Give channel "sound" with a soundId, or leave both out to reset every strip.',
    )
    expect(await refused(host, 'reset_peaks', { channel: 'master', soundId: RAIN.id })).toBe(
      'soundId goes with channel "sound".',
    )
    expect(await refused(host, 'reset_peaks', { channel: 'sound', soundId: 999 })).toMatch(/999/)
    expect(await refused(host, 'reset_peaks', { channel: 'keys' })).toBe(
      'Those arguments do not fit reset_peaks: channel expected one of "sound", "instrument", "input", "master", got "keys".',
    )
    // Refused, nothing was let go.
    expect(heldPeakDb('master')).toBe(0)
    expect(heldPeakDb(soundPeakKey(RAIN.id))).toBe(-12.34)
  })

  it('refuses a sound nothing is painted with', async () => {
    const { host } = await audioHost()
    expect(await refused(host, 'reset_peaks', { channel: 'sound', soundId: RAIN.id })).toBe(
      'Rain has no strip in the mix: nothing is painted with it.',
    )
  })
})

describe('set_strip_tools', () => {
  const descriptor = (deviceId: string) => STOCK_WASM_DEVICES.find((device) => device.id === deviceId)!

  it('needs the audio engine', async () => {
    expect(await refused(createTestHost(), 'set_strip_tools', { channel: 'master', limit: true })).toBe(AUDIO_OFF)
  })

  it('switches a sound\'s EQ and compressor on, set for the kind of sound it is', async () => {
    const { host, engine, tools } = await audioHost()
    const pad = FACTORY_SAMPLES.find((sample) => sample.sound.kind === 'drone')!
    await ok(host, 'add_strokes', { strokes: [{ soundId: pad.id, startSec: 0 }] })
    expect(await ok(host, 'set_strip_tools', { channel: 'sound', soundId: pad.id, eq: true, comp: true })).toEqual({
      channel: 'sound',
      sound: { soundId: pad.id, name: pad.name },
      tools: { eq: 'on', comp: 'on' },
      startsFrom: { eq: 'Drone', comp: 'Level' },
      effects: ['ambient-eq', 'ambient-comp'],
    })
    const eq = tools.eq.at(-1)!.device
    const drone = patchDeviceParams(descriptor('ambient-eq'), { deviceId: 'ambient-eq', preset: 'Drone' })
    expect(eq.getParam('lowCut')).toBe(drone.lowCut)
    // It is an effect of the chain like any other: the device tools find it and turn it.
    const chain = await ok(host, 'get_channel', { channel: 'sound', soundId: pad.id })
    expect(chain.effects.map((effect: Result) => effect.deviceId)).toEqual(['ambient-eq', 'ambient-comp'])
    await ok(host, 'update_effect', { channel: 'sound', soundId: pad.id, index: 0, params: { clear: 0.8 } })
    expect(findStripHost(engine.arbiter.score, `brush-${pad.id}`)!.strip.inserts.at(-2)!.params.clear).toBe(0.8)
  })

  it('starts the EQ of a bass line from Drone, whatever kind it is listed as', async () => {
    const { host, tools } = await audioHost()
    const line = FACTORY_SAMPLES.find((sample) => isBassSound(sample.id) && sample.sound.kind === 'melodic')!
    await ok(host, 'add_strokes', { strokes: [{ soundId: line.id, startSec: 0 }] })
    expect(await ok(host, 'set_strip_tools', { channel: 'sound', soundId: line.id, eq: true })).toMatchObject({
      tools: { eq: 'on' },
      startsFrom: { eq: 'Drone' },
    })
    const drone = patchDeviceParams(descriptor('ambient-eq'), { deviceId: 'ambient-eq', preset: 'Drone' })
    expect(tools.eq.at(-1)!.device.getParam('lowCut')).toBe(drone.lowCut)
  })

  it('bypasses with false and keeps the tool, and get_mix shows where each strip\'s tools stand', async () => {
    const { host } = await audioHost()
    await ok(host, 'add_strokes', { strokes: [{ soundId: RAIN.id, startSec: 0 }] })
    await ok(host, 'set_strip_tools', { channel: 'sound', soundId: RAIN.id, eq: true, comp: true })
    expect(await ok(host, 'set_strip_tools', { channel: 'sound', soundId: RAIN.id, comp: false })).toMatchObject({
      tools: { eq: 'on', comp: 'off' },
      effects: ['ambient-eq', 'ambient-comp'],
    })
    await ok(host, 'set_strip_tools', { channel: 'instrument', comp: true })
    await ok(host, 'set_strip_tools', { channel: 'input', eq: true })
    await ok(host, 'set_strip_tools', { channel: 'master', limit: true, eq: true })
    const mix = await ok(host, 'get_mix')
    expect(mix.sounds).toEqual([
      { ...untouched(RAIN, 1), tools: { eq: 'on', comp: 'off' }, effects: ['ambient-eq', 'ambient-comp'] },
    ])
    expect(mix.channels.map((strip: Result) => strip.tools)).toEqual([
      { eq: 'none', comp: 'on' },
      { eq: 'on', comp: 'none' },
    ])
    expect(mix.master).toEqual({ tools: { eq: 'on', comp: 'none', limit: 'on' } })
    expect((await ok(host, 'get_channel', { channel: 'master' })).effects.map((effect: Result) => effect.deviceId)).toEqual([
      'ambient-eq',
      'ambient-limiter',
    ])
  })

  it('switches the limiter a piece starts with off and on again, each one undo step, and never adds a second', async () => {
    const { host, engine } = await audioHost({ limited: true })
    expect(host.arrangement.snapshot.canUndo).toBe(false)
    // On already: nothing to do, and nothing to undo.
    expect(await ok(host, 'set_strip_tools', { channel: 'master', limit: true })).toMatchObject({
      tools: { eq: 'none', comp: 'none', limit: 'on' },
      effects: ['plate-reverb', 'ambient-limiter'],
    })
    expect(host.arrangement.snapshot.canUndo).toBe(false)
    expect(await ok(host, 'set_strip_tools', { channel: 'master', limit: false })).toMatchObject({
      tools: { limit: 'off' },
      effects: ['plate-reverb', 'ambient-limiter'],
    })
    // The plate in front of it is left as it was.
    expect(engine.arbiter.score.master.inserts).toEqual([
      {
        id: 'reverb',
        deviceId: 'plate-reverb',
        params: { mix: 0.35, decay: 0.7, damping: 0.3, predelayMs: 20 },
        bypass: false,
      },
      {
        id: 'ambient-limiter-1',
        deviceId: 'ambient-limiter',
        params: { ceiling: -0.3, gain: 0, release: 1.5, ride: 1, autoGain: 12 },
        bypass: true,
      },
    ])
    await ok(host, 'undo')
    expect((await ok(host, 'get_mix')).master).toEqual({ tools: { ...NO_TOOLS, limit: 'on' } })
    // The EQ and the compressor go in front of it, behind the plate.
    await ok(host, 'set_strip_tools', { channel: 'master', comp: true, eq: true })
    expect(engine.effectIds('master')).toEqual(['plate-reverb', 'ambient-eq', 'ambient-comp', 'ambient-limiter'])
  })

  it('is one undo step on the mic, the keys and the master', async () => {
    const { host } = await audioHost()
    await ok(host, 'set_strip_tools', { channel: 'input', eq: true })
    await ok(host, 'set_strip_tools', { channel: 'master', limit: true })
    await ok(host, 'set_strip_tools', { channel: 'instrument', eq: true, comp: true })
    await ok(host, 'undo')
    expect((await ok(host, 'get_channel', { channel: 'instrument' })).effects).toEqual([])
    await ok(host, 'undo')
    expect((await ok(host, 'get_mix')).master).toEqual(NO_MASTER_TOOLS)
    expect((await ok(host, 'get_channel', { channel: 'input' })).effects).toHaveLength(1)
    await ok(host, 'undo')
    expect((await ok(host, 'get_channel', { channel: 'input' })).effects).toEqual([])
    expect(host.arrangement.snapshot.canUndo).toBe(false)
  })

  it('switches every tool it is given in one edit: one undo takes them all back', async () => {
    const { host } = await audioHost()
    await ok(host, 'set_strip_tools', { channel: 'master', eq: true, comp: true, limit: true })
    expect((await ok(host, 'get_mix')).master).toEqual({ tools: { eq: 'on', comp: 'on', limit: 'on' } })
    await ok(host, 'undo')
    expect((await ok(host, 'get_mix')).master).toEqual(NO_MASTER_TOOLS)
    expect(host.arrangement.snapshot.canUndo).toBe(false)
  })

  it('switches none of them when the person holds one', async () => {
    const { host, engine } = await audioHost()
    await ok(host, 'set_strip_tools', { channel: 'master', eq: true })
    const [scored] = engine.arbiter.score.master.inserts
    const knob = { kind: 'device', device: scored.id, param: 'clear' } as const
    engine.arbiter.touch(knob, LOCAL_AUTHOR)
    expect(await refused(host, 'set_strip_tools', { channel: 'master', comp: true, eq: false, limit: true })).toMatch(
      /working that control/,
    )
    engine.arbiter.release(knob, LOCAL_AUTHOR)
    await engine.whenRendered()
    expect((await ok(host, 'get_mix')).master).toEqual({ tools: { eq: 'on', comp: 'none', limit: 'none' } })
  })

  it('gives a sound that has no strokes yet its strip first', async () => {
    const { host } = await audioHost()
    expect(await ok(host, 'set_strip_tools', { channel: 'sound', soundId: SEA.id, comp: true })).toMatchObject({
      tools: { eq: 'none', comp: 'on' },
    })
    expect((await ok(host, 'get_mix')).sounds).toEqual([
      { ...untouched(SEA, 0), tools: { eq: 'none', comp: 'on' }, effects: ['ambient-comp'] },
    ])
  })

  it('reports what a tool is taking off, for a tool that says', async () => {
    const { host, tools } = await audioHost()
    await ok(host, 'set_strip_tools', { channel: 'master', comp: true, limit: true })
    // The stand-ins report nothing, so there is nothing to read yet.
    expect((await ok(host, 'get_mix')).master).toEqual({ tools: { eq: 'none', comp: 'on', limit: 'on' } })
    let watching = 0
    Object.assign(tools.limit.at(-1)!.device, {
      meters: { reduction: { id: 0, name: 'Gain reduction', unit: 'dB' } },
      meter: () => -3.24,
      watchMeters: () => {
        watching += 1
        return () => {
          watching -= 1
        }
      },
    } satisfies Pick<MeteredDevice, 'meters' | 'meter' | 'watchMeters'>)
    expect((await ok(host, 'get_mix')).master).toEqual({
      tools: { eq: 'none', comp: 'on', limit: 'on' },
      reductionDb: { limit: -3.2 },
    })
    // It listened only for as long as it took to read.
    expect(watching).toBe(0)
    // The limiter says what its Auto gain adds too: read while that is on, and left out when it is at 0.
    const limiter = tools.limit.at(-1)!.device
    Object.assign(limiter, {
      meters: {
        reduction: { id: 0, name: 'Gain reduction', unit: 'dB' },
        lift: { id: 2, name: 'Auto gain', unit: 'dB' },
      },
      meter: (name: string) => (name === 'lift' ? 5.26 : -3.24),
    })
    expect(limiter.getParam('autoGain')).toBe(12)
    expect((await ok(host, 'get_mix')).master).toEqual({
      tools: { eq: 'none', comp: 'on', limit: 'on' },
      reductionDb: { limit: -3.2 },
      autoGainDb: 5.3,
    })
    await ok(host, 'update_effect', { channel: 'master', index: 1, params: { autoGain: 0 } })
    expect((await ok(host, 'get_mix')).master).toEqual({
      tools: { eq: 'none', comp: 'on', limit: 'on' },
      reductionDb: { limit: -3.2 },
    })
    expect(watching).toBe(0)
    // A bypassed tool takes nothing off, and is not asked.
    await ok(host, 'set_strip_tools', { channel: 'master', limit: false })
    expect((await ok(host, 'get_mix')).master).toEqual({ tools: { eq: 'none', comp: 'on', limit: 'off' } })
  })

  it('refuses a call that names no tool, a limiter off the master, and a sound it is not told', async () => {
    const { host, engine } = await audioHost()
    expect(await refused(host, 'set_strip_tools', { channel: 'master' })).toBe(
      'Give eq, comp or limit: true to switch it on, false to bypass it.',
    )
    expect(await refused(host, 'set_strip_tools', { channel: 'instrument', limit: true })).toBe(
      'Only the master strip has "limit". On another channel, add_effect with deviceId "ambient-limiter" puts the same device in its chain.',
    )
    expect(await refused(host, 'set_strip_tools', { channel: 'sound', eq: true })).toBe(
      'The "sound" channel needs a soundId: which sound\'s strokes?',
    )
    expect(await refused(host, 'set_strip_tools', { channel: 'master', eq: 'on' })).toBe(
      'Those arguments do not fit set_strip_tools: eq expected boolean, got string.',
    )
    expect(engine.effectIds('master')).toEqual([])
    expect(engine.effectIds('instrument')).toEqual([])
  })

  it('is refused while the person holds one of the tool\'s knobs', async () => {
    const { host, engine } = await audioHost()
    await ok(host, 'set_strip_tools', { channel: 'master', comp: true })
    const [scored] = engine.arbiter.score.master.inserts
    engine.arbiter.touch({ kind: 'device', device: scored.id, param: 'threshold' }, LOCAL_AUTHOR)
    expect(await refused(host, 'set_strip_tools', { channel: 'master', comp: false })).toBe(HELD)
    expect((await ok(host, 'get_mix')).master.tools.comp).toBe('on')
  })

  it('says that a tool could not be loaded, where it answered that the tool was on', async () => {
    const { host, engine } = await audioHost()
    const descriptor = engine.engine.devices.describe('ambient-comp')
    engine.engine.devices.register(
      { ...descriptor, create: () => Promise.reject(new Error('the module did not load')) },
      { replace: true },
    )
    expect(await refused(host, 'set_strip_tools', { channel: 'master', comp: true })).toBe(
      'Ambient Compressor could not be loaded here, so it makes no sound. Undo takes it out of the piece.',
    )
    await ok(host, 'undo')
    expect((await ok(host, 'get_mix')).master.tools.comp).toBe('none')
  })

  it('leaves the turn it was refused for one undo step', async () => {
    const { host, engine } = await audioHost()
    await ok(host, 'set_strip_tools', { channel: 'master', comp: true })
    const [scored] = engine.arbiter.score.master.inserts
    const knob = { kind: 'device', device: scored.id, param: 'threshold' } as const
    const steps = host.arrangement.undoSteps.length
    // The person takes the knob and turns it, and goes on turning it after the call was refused.
    engine.arbiter.touch(knob, LOCAL_AUTHOR)
    const turn = (value: number) =>
      engine.arbiter.apply({ type: 'device.setParam', device: scored.id, param: 'threshold', value }, { gesture: 'turn' })
    expect(turn(-20).outcome).toBe('applied')
    expect(await refused(host, 'set_strip_tools', { channel: 'master', comp: false })).toBe(HELD)
    expect(turn(-22).outcome).toBe('applied')
    engine.arbiter.release(knob, LOCAL_AUTHOR)
    engine.arbiter.endGesture()
    expect(host.arrangement.undoSteps).toHaveLength(steps + 1)
  })
})

describe('set_control', () => {
  it('needs the audio engine, and sets nothing without it', async () => {
    const host = createTestHost()
    expect(await refused(host, 'set_control', { controlId: 'master.gain', value: 0.5 })).toBe(AUDIO_OFF)
    expect(host.page.controls['master.gain']).toBe(0.8)
  })

  // The Reverb controls are the knobs of the plate a piece starts with on its master.
  it.each(CONTROL_ROWS)('sets $controlId and returns the control as get_mix lists it', async (row) => {
    const { host } = await audioHost({ limited: true })
    const before = await controlValues(host)
    const asked = row.min + (row.max - row.min) * 0.25
    // The monitor is a switch: a value between its ends lands on the nearer one.
    const value = row.controlId === 'input.monitor' ? Math.round(asked) : asked

    expect(await ok(host, 'set_control', { controlId: row.controlId, value: asked })).toEqual({ ...row, value })
    expect(await controlValues(host)).toEqual({ ...before, [row.controlId]: value })
    // Both ends of the range are values.
    expect(await ok(host, 'set_control', { controlId: row.controlId, value: row.max })).toEqual({ ...row, value: row.max })
    expect(await ok(host, 'set_control', { controlId: row.controlId, value: row.min })).toEqual({ ...row, value: row.min })
    expect(await controlValues(host)).toEqual({ ...before, [row.controlId]: row.min })
  })

  it.each(CONTROL_ROWS)('refuses a value outside the range of $controlId', async (row) => {
    const { host } = await audioHost({ limited: true })
    const above = row.max + 0.5
    const below = row.min - 0.5
    expect(await refused(host, 'set_control', { controlId: row.controlId, value: above })).toBe(
      `${row.controlId} goes from ${row.min} to ${row.max}; ${above} is outside it.`,
    )
    expect(await refused(host, 'set_control', { controlId: row.controlId, value: below })).toBe(
      `${row.controlId} goes from ${row.min} to ${row.max}; ${below} is outside it.`,
    )
    expect((await controlValues(host))[row.controlId]).toBe(row.default)
  })

  it('refuses just past the end of a range that is not a round number', async () => {
    const { host } = await audioHost({ limited: true })
    expect(await refused(host, 'set_control', { controlId: 'reverb.decay', value: 1 })).toBe(
      'reverb.decay goes from 0 to 0.99; 1 is outside it.',
    )
    expect(await ok(host, 'set_control', { controlId: 'reverb.decay', value: 0.99 })).toMatchObject({ value: 0.99 })
  })

  it('refuses a control there is not, and a value that is not a number', async () => {
    const { host } = await audioHost({ limited: true })
    expect(await refused(host, 'set_control', { controlId: 'reverb.size', value: 0.5 })).toBe(
      `Those arguments do not fit set_control: controlId expected one of ${CONTROL_IDS}, got "reverb.size".`,
    )
    expect(await refused(host, 'set_control', { controlId: 'master.gain' })).toBe(
      'Those arguments do not fit set_control: value is required.',
    )
    expect(await refused(host, 'set_control', { value: 0.5 })).toBe(
      'Those arguments do not fit set_control: controlId is required.',
    )
    expect(await refused(host, 'set_control', { controlId: 'master.gain', value: '0.5' })).toBe(
      'Those arguments do not fit set_control: value expected number, got string.',
    )
    expect(await refused(host, 'set_control', { controlId: 'master.gain', value: Number.NaN })).toBe(
      'Those arguments do not fit set_control: value expected a finite number.',
    )
    expect(await refused(host, 'set_control', { controlId: 'master.gain', value: Infinity })).toBe(
      'Those arguments do not fit set_control: value expected a finite number.',
    )
    expect(await controlValues(host)).toEqual(Object.fromEntries(CONTROL_ROWS.map((row) => [row.controlId, row.default])))
  })

  it('switches the live input\'s monitor, which get_state reads as on or off', async () => {
    const { host } = await audioHost()
    expect((await ok(host, 'get_state')).liveInput.monitor).toBe(true)
    await ok(host, 'set_control', { controlId: 'input.monitor', value: 0 })
    expect((await ok(host, 'get_state')).liveInput.monitor).toBe(false)
    await ok(host, 'set_control', { controlId: 'input.monitor', value: 1 })
    expect((await ok(host, 'get_state')).liveInput.monitor).toBe(true)
  })

  it('is an edit of the arrangement: saved with it, and each control turned one undo step', async () => {
    const { host, engine } = await audioHost({ limited: true })
    await ok(host, 'set_control', { controlId: 'clips.level', value: 0.25 })
    await ok(host, 'set_control', { controlId: 'reverb.decay', value: 0.9 })
    await ok(host, 'set_control', { controlId: 'master.gain', value: 1.2 })
    expect(engine.clips.strip.level).toBe(0.25)
    expect(liveControlsOf(parseScore(host.arrangement.serialize()))).toMatchObject({
      'clips.level': 0.25,
      'reverb.decay': 0.9,
      'master.gain': 1.2,
    })

    await ok(host, 'undo')
    expect(await controlValues(host)).toMatchObject({ 'clips.level': 0.25, 'reverb.decay': 0.9, 'master.gain': 0.8 })
    await ok(host, 'undo')
    expect(await controlValues(host)).toMatchObject({ 'clips.level': 0.25, 'reverb.decay': 0.7 })
    await ok(host, 'undo')
    expect(await controlValues(host)).toMatchObject({ 'clips.level': 1, 'reverb.decay': 0.7 })
    expect(engine.clips.strip.level).toBe(1)
    expect((await ok(host, 'get_state')).timeline.canUndo).toBe(false)

    await ok(host, 'redo')
    await ok(host, 'redo')
    await ok(host, 'redo')
    expect(await controlValues(host)).toMatchObject({ 'clips.level': 0.25, 'reverb.decay': 0.9, 'master.gain': 1.2 })
    expect(engine.clips.strip.level).toBe(0.25)
  })

  it('writes nothing for a value the control already has', async () => {
    const { host } = await audioHost({ limited: true })
    await ok(host, 'set_control', { controlId: 'master.gain', value: 0.8 })
    await ok(host, 'set_control', { controlId: 'reverb.mix', value: 0.35 })
    expect((await ok(host, 'get_state')).timeline.canUndo).toBe(false)
  })

  it('turns the plate on the master: the effect get_channel lists first, which update_effect turns too', async () => {
    const { host, engine } = await audioHost({ limited: true })
    await ok(host, 'set_control', { controlId: 'reverb.decay', value: 0.9 })
    await ok(host, 'set_control', { controlId: 'reverb.predelayMs', value: 60 })
    const [plate] = (await ok(host, 'get_channel', { channel: 'master' })).effects
    expect(plate).toMatchObject({
      index: 0,
      deviceId: 'plate-reverb',
      bypass: false,
      params: { mix: 0.35, decay: 0.9, damping: 0.3, predelayMs: 60 },
    })
    expect(engine.arbiter.score.master.inserts[0]).toMatchObject({ id: 'reverb', params: { decay: 0.9, predelayMs: 60 } })
    expect(engine.masterPlate()?.getParam('decay')).toBe(0.9)
    // Turned or switched off as an effect, it is what the controls read. Off, it is turned all the same and stays off.
    await ok(host, 'update_effect', { channel: 'master', index: 0, params: { mix: 0.6 }, bypass: true })
    expect(await controlValues(host)).toMatchObject({ 'reverb.mix': 0.6, 'reverb.decay': 0.9 })
    expect(await ok(host, 'set_control', { controlId: 'reverb.mix', value: 0.2 })).toMatchObject({ value: 0.2 })
    expect((await ok(host, 'get_channel', { channel: 'master' })).effects[0]).toMatchObject({
      bypass: true,
      params: { mix: 0.2 },
    })
  })

  it('has nothing to turn in a piece whose plate was taken off: Mix reads 0, and Decay, Damping and Predelay do nothing', async () => {
    const { host, engine } = await audioHost({ limited: true })
    await ok(host, 'set_control', { controlId: 'reverb.decay', value: 0.9 })
    await ok(host, 'remove_effect', { channel: 'master', index: 0 })
    const steps = host.arrangement.undoSteps.length
    // No plate, no reverb of the master's own; the other knobs read where a plate put back would come in.
    const none = { 'reverb.mix': 0, 'reverb.decay': 0.7, 'reverb.damping': 0.3, 'reverb.predelayMs': 20 }
    expect(await controlValues(host)).toMatchObject(none)
    for (const [controlId, value] of [
      ['reverb.decay', 0.5],
      ['reverb.damping', 0.6],
      ['reverb.predelayMs', 100],
      ['reverb.mix', 0],
    ] as const) {
      expect(await ok(host, 'set_control', { controlId, value })).toMatchObject({ controlId, value: none[controlId] })
    }
    expect(await controlValues(host)).toMatchObject(none)
    expect(engine.effectIds('master')).toEqual(['ambient-limiter'])
    expect(host.arrangement.undoSteps).toHaveLength(steps)
    // The same on a master that never had one.
    const bare = await audioHost()
    expect(await controlValues(bare.host)).toMatchObject(none)
    await ok(bare.host, 'set_control', { controlId: 'reverb.decay', value: 0.5 })
    expect(bare.engine.effectIds('master')).toEqual([])
    expect(bare.host.arrangement.snapshot.canUndo).toBe(false)
  })

  it('puts the plate back with reverb.mix above 0: first on the master, otherwise as a piece starts with it, one undo step', async () => {
    const { host, engine } = await audioHost({ limited: true })
    await ok(host, 'set_control', { controlId: 'reverb.decay', value: 0.9 })
    await ok(host, 'remove_effect', { channel: 'master', index: 0 })
    await ok(host, 'add_effect', { channel: 'master', deviceId: 'tape-echo' })
    expect(engine.effectIds('master')).toEqual(['tape-echo', 'ambient-limiter'])

    expect(await ok(host, 'set_control', { controlId: 'reverb.mix', value: 0.5 })).toEqual({ ...CONTROL_ROWS[0], value: 0.5 })
    expect(engine.effectIds('master')).toEqual(['plate-reverb', 'tape-echo', 'ambient-limiter'])
    // The plate a piece starts with, under its own id, but for the Mix asked for: not the one that was taken off.
    expect(engine.arbiter.score.master.inserts[0]).toEqual({
      id: 'reverb',
      deviceId: 'plate-reverb',
      params: { mix: 0.5, decay: 0.7, damping: 0.3, predelayMs: 20 },
      bypass: false,
    })
    expect(engine.masterPlate()?.getParam('mix')).toBe(0.5)
    expect(await controlValues(host)).toMatchObject({ 'reverb.mix': 0.5, 'reverb.decay': 0.7 })
    // From here the other knobs have a plate to turn again.
    expect(await ok(host, 'set_control', { controlId: 'reverb.damping', value: 0.6 })).toMatchObject({ value: 0.6 })
    expect(engine.arbiter.score.master.inserts[0].params.damping).toBe(0.6)

    await ok(host, 'undo')
    expect(await controlValues(host)).toMatchObject({ 'reverb.mix': 0.5, 'reverb.damping': 0.3 })
    // Putting it back was one step.
    await ok(host, 'undo')
    expect(engine.effectIds('master')).toEqual(['tape-echo', 'ambient-limiter'])
    expect(engine.masterPlate()).toBeNull()
    expect((await controlValues(host))['reverb.mix']).toBe(0)
    await ok(host, 'redo')
    await engine.whenRendered()
    expect(engine.effectIds('master')).toEqual(['plate-reverb', 'tape-echo', 'ambient-limiter'])
    expect((await controlValues(host))['reverb.mix']).toBe(0.5)
  })

  it('answers once the plate it put back is in the graph, and the rest of the master\'s chain behind it', async () => {
    const { host, engine } = await audioHost({ limited: true })
    await ok(host, 'remove_effect', { channel: 'master', index: 0 })
    // A plate that takes a moment to be made, as the real one does: until it is, the effects behind it are off the master.
    const plate = engine.engine.devices.describe('plate-reverb')
    engine.engine.devices.register(
      {
        ...plate,
        create: async (...asked) => {
          await new Promise((resolve) => setTimeout(resolve, 20))
          return plate.create(...asked)
        },
      },
      { replace: true },
    )
    await ok(host, 'set_control', { controlId: 'reverb.mix', value: 0.5 })
    expect(engine.effectIds('master')).toEqual(['plate-reverb', 'ambient-limiter'])
    expect((await ok(host, 'get_state')).devices.effects.master).toEqual(['plate-reverb', 'ambient-limiter'])
  })

  it('writes nothing for a monitor value between the two that lands where the switch stands', async () => {
    const { host } = await audioHost()
    await ok(host, 'set_control', { controlId: 'input.monitor', value: 0.7 })
    expect((await ok(host, 'get_state')).liveInput.monitor).toBe(true)
    expect((await ok(host, 'get_state')).timeline.canUndo).toBe(false)

    await ok(host, 'set_control', { controlId: 'input.monitor', value: 0.2 })
    await ok(host, 'set_control', { controlId: 'input.monitor', value: 0.4 })
    expect((await ok(host, 'get_state')).liveInput.monitor).toBe(false)
    expect(await ok(host, 'undo')).toMatchObject({ undone: 1, canUndo: false })
  })

  it('leaves the sounds\' rows alone', async () => {
    const { host } = await audioHost()
    await ok(host, 'set_sound_mix', { soundId: RAIN.id, level: 0.5 })
    await ok(host, 'set_control', { controlId: 'clips.level', value: 0.25 })
    await ok(host, 'set_control', { controlId: 'master.gain', value: 1.2 })
    expect((await ok(host, 'get_mix')).sounds).toEqual([{ ...untouched(RAIN, 0), level: 0.5 }])
  })
})
