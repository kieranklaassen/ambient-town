// The device tools: the instrument and its knobs, and the chain of effects on
// each channel. The engine is the real one over stand-in devices (see
// testing-engine.ts), so an edit goes the way it does in the page: through the
// arrangement's document for the instrument, a sound and the master, and on
// the graph for the live input.

import { afterEach, describe, expect, it, vi } from 'vitest'

import { LOCAL_AUTHOR, findTrack, parseScore } from '@kieranklaassen/live-mix'
import { STOCK_WASM_DEVICES } from '@kieranklaassen/live-mix/dsp'

import { NativeHostClient, missingNativeDescriptor, type NativeHostAddress } from '@kieranklaassen/live-mix/native'
import {
  FAKE_BROKEN_REASON,
  FAKE_HOST_ADDRESS,
  FakePluginHost,
} from '@kieranklaassen/live-mix/testing'

import { INPUT_TRACK, SYNTH_TRACK } from '@/audio/arrangement-score'
import { SINE_GAIN } from '@/audio/key-gain'
import { PluginHost } from '@/audio/plugin-host'
import type { EffectChannel, LiveEngine } from '@/audio/live-engine'

import type { AgentHost } from '../host'
import { agentTool } from './index'
import { runTool } from '../run'
import { createTestHost } from '../testing'
import { createAudioTestHost, registerStandIn, standIn, type StandIn } from '../testing-engine'
import { AUDIO_OFF, findDeviceDescriptor } from './shared'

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

const STAND_INS = ['tape-echo', 'plate-reverb', 'stereo-widener', 'chorus', 'string-machine'] as const
type StandInId = (typeof STAND_INS)[number]

const engines: LiveEngine[] = []

/**
 * A host whose audio runs, with stand-ins for the devices these tests put on
 * a channel. The master starts bare, like the other chains, unless a test is
 * about what a piece starts with on it (`limited`): the plate reverb first,
 * and the limiter last.
 */
async function audioHost({ limited = false } = {}) {
  const made = await createAudioTestHost({ library: [RAIN, SEA], bareMaster: !limited })
  engines.push(made.engine)
  const instances = {} as Record<StandInId, StandIn[]>
  for (const deviceId of STAND_INS) instances[deviceId] = standIn(made.engine, made.context, deviceId)
  return { ...made, instances }
}

afterEach(async () => {
  for (const engine of engines.splice(0)) await engine.close()
})

const TAPE_ECHO_DEFAULTS = {
  time: 380,
  feedback: 0.45,
  heads: 0,
  wow: 0.25,
  flutter: 0.15,
  drive: 0.3,
  lowCut: 120,
  highCut: 4500,
  spread: 0.3,
  mix: 0.35,
}

// The tape echo's presets as a refusal lists them: all of them, in the library's order.
const TAPE_ECHO_PRESETS = Object.keys(STOCK_WASM_DEVICES.find((device) => device.id === 'tape-echo')?.presets ?? {})
  .map((name) => `"${name}"`)
  .join(', ')
const HELD =
  'The person is working that control, or let go of it in the last 5 seconds, so the change was not made. Try again in a few seconds.'
const NO_PLUGIN_HOST =
  "There is no plug-in host here: VST3 and Audio Unit plug-ins need the desktop app. In a browser tab the app's own instruments and effects are what there is (list_devices)."

interface Place {
  title: string
  at: { channel: EffectChannel; soundId?: number }
}

const MASTER: Place = { title: 'the master', at: { channel: 'master' } }
const SOUND: Place = { title: 'a sound', at: { channel: 'sound', soundId: RAIN.id } }
const INSTRUMENT: Place = { title: 'the instrument', at: { channel: 'instrument' } }
const INPUT: Place = { title: 'the live input', at: { channel: 'input' } }

const deviceIds = (channel: Result): string[] => channel.effects.map((effect: Result) => effect.deviceId)

async function chainOf(host: AgentHost, at: Place['at']): Promise<string[]> {
  return deviceIds(await ok(host, 'get_channel', at))
}

/** Puts these effects on the channel, in order, on their defaults. */
async function fill(host: AgentHost, at: Place['at'], ...ids: string[]): Promise<void> {
  for (const deviceId of ids) await ok(host, 'add_effect', { ...at, deviceId })
}

describe('get_channel', () => {
  it('reads each channel as the app starts it: the plate and the limiter on the master, no other effects, and the sine under the keys', async () => {
    const { host } = await audioHost({ limited: true })
    expect(await ok(host, 'get_channel', { channel: 'master' })).toEqual({
      channel: 'master',
      effects: [
        {
          index: 0,
          deviceId: 'plate-reverb',
          name: 'Plate Reverb',
          bypass: false,
          params: { mix: 0.35, decay: 0.7, damping: 0.3, predelayMs: 20 },
        },
        {
          index: 1,
          deviceId: 'ambient-limiter',
          name: 'Ambient Limiter',
          bypass: false,
          params: { ceiling: -0.3, gain: 0, release: 1.5, ride: 1, autoGain: 12 },
        },
      ],
      undoable: true,
    })
    expect(await ok(host, 'get_channel', { channel: 'instrument' })).toEqual({
      channel: 'instrument',
      instrument: { deviceId: 'sine', params: { gain: SINE_GAIN } },
      effects: [],
      undoable: true,
    })
    expect(await ok(host, 'get_channel', { channel: 'input' })).toEqual({
      channel: 'input',
      effects: [],
      undoable: true,
    })
    expect(await ok(host, 'get_channel', { channel: 'sound', soundId: RAIN.id })).toEqual({
      channel: 'sound',
      sound: { soundId: RAIN.id, name: 'Rain' },
      effects: [],
      undoable: true,
    })
  })

  it('reads the chain in signal order: each effect with its place, name, bypass and every value', async () => {
    const { host } = await audioHost()
    await ok(host, 'add_effect', { channel: 'master', deviceId: 'tape-echo' })
    await ok(host, 'add_effect', { channel: 'master', deviceId: 'stereo-widener', params: { width: 0.9 }, bypass: true })
    expect(await ok(host, 'get_channel', { channel: 'master' })).toEqual({
      channel: 'master',
      effects: [
        { index: 0, deviceId: 'tape-echo', name: 'Tape Echo', bypass: false, params: TAPE_ECHO_DEFAULTS },
        { index: 1, deviceId: 'stereo-widener', name: 'Stereo Widener', bypass: true, params: { width: 0.9 } },
      ],
      undoable: true,
    })
    // The other channels have none of it.
    expect(await chainOf(host, { channel: 'instrument' })).toEqual([])
    expect(await chainOf(host, { channel: 'sound', soundId: RAIN.id })).toEqual([])
  })

  it('keeps the chains of two sounds apart', async () => {
    const { host } = await audioHost()
    await ok(host, 'add_effect', { channel: 'sound', soundId: RAIN.id, deviceId: 'tape-echo' })
    await ok(host, 'add_effect', { channel: 'sound', soundId: SEA.id, deviceId: 'plate-reverb' })
    expect(await chainOf(host, { channel: 'sound', soundId: RAIN.id })).toEqual(['tape-echo'])
    expect(await chainOf(host, { channel: 'sound', soundId: SEA.id })).toEqual(['plate-reverb'])
    expect((await ok(host, 'get_channel', { channel: 'sound', soundId: SEA.id })).sound).toEqual({
      soundId: SEA.id,
      name: 'Sea',
    })
  })

  it('refuses a sound channel with no sound, a sound there is not, and a channel there is not', async () => {
    const { host } = await audioHost()
    expect(await refused(host, 'get_channel', { channel: 'sound' })).toBe(
      'The "sound" channel needs a soundId: which sound\'s strokes?',
    )
    expect(await refused(host, 'get_channel', { channel: 'sound', soundId: 99 })).toBe(
      'There is no sound 99. Call list_sounds for the ids there are.',
    )
    expect(await refused(host, 'get_channel', { channel: 'reverb' })).toBe(
      'Those arguments do not fit get_channel: channel expected one of "instrument", "sound", "input", "master", got "reverb".',
    )
    expect(await refused(host, 'get_channel')).toBe('Those arguments do not fit get_channel: channel is required.')
  })
})

describe('before audio has started', () => {
  it.each([
    ['get_channel', { channel: 'master' }],
    ['set_instrument', { deviceId: 'string-machine' }],
    ['set_instrument_params', { params: { gain: 0.5 } }],
    ['add_effect', { channel: 'master', deviceId: 'tape-echo' }],
    ['update_effect', { channel: 'master', index: 0, bypass: true }],
    ['move_effect', { channel: 'master', index: 0, toIndex: 1 }],
    ['remove_effect', { channel: 'master', index: 0 }],
    ['replace_effect', { channel: 'master', index: 0, deviceId: 'chorus' }],
    ['open_device_window', { channel: 'instrument' }],
  ])('%s says the engine is not there yet', async (name, args) => {
    expect(await refused(createTestHost(), name, args)).toBe(AUDIO_OFF)
  })
})

describe('the limiter a piece starts with on the master', () => {
  it('stays last: add_effect with no index goes in front of it, and an index is taken at its word', async () => {
    const { host, engine } = await audioHost({ limited: true })
    // Behind the plate, which is the first thing there.
    const echoed = await ok(host, 'add_effect', { channel: 'master', deviceId: 'tape-echo' })
    expect(deviceIds(echoed)).toEqual(['plate-reverb', 'tape-echo', 'ambient-limiter'])
    const widened = await ok(host, 'add_effect', { channel: 'master', deviceId: 'stereo-widener' })
    expect(deviceIds(widened)).toEqual(['plate-reverb', 'tape-echo', 'stereo-widener', 'ambient-limiter'])
    expect(engine.effectIds('master')).toEqual(['plate-reverb', 'tape-echo', 'stereo-widener', 'ambient-limiter'])
    // One undo takes the last one off, and the limiter was never part of the step.
    await ok(host, 'undo')
    expect(await chainOf(host, { channel: 'master' })).toEqual(['plate-reverb', 'tape-echo', 'ambient-limiter'])

    // Asked for a place after the limiter, it goes there; and then the end is the end again.
    await ok(host, 'add_effect', { channel: 'master', deviceId: 'chorus', index: 3 })
    expect(await chainOf(host, { channel: 'master' })).toEqual(['plate-reverb', 'tape-echo', 'ambient-limiter', 'chorus'])
    await ok(host, 'add_effect', { channel: 'master', deviceId: 'stereo-widener' })
    expect(await chainOf(host, { channel: 'master' })).toEqual([
      'plate-reverb',
      'tape-echo',
      'ambient-limiter',
      'chorus',
      'stereo-widener',
    ])
  })

  it('is an effect like any other: switched off, turned and taken away, each kept', async () => {
    const { host, engine } = await audioHost({ limited: true })
    // The plate is effect 0 of the master, so the limiter is effect 1.
    const off = await ok(host, 'update_effect', { channel: 'master', index: 1, bypass: true, params: { ceiling: -3 } })
    expect(off.effects[1]).toMatchObject({ deviceId: 'ambient-limiter', bypass: true })
    expect(off.effects[1].params.ceiling).toBe(-3)
    // Bypassed it is still the last thing there, so an effect goes in front of it.
    await ok(host, 'add_effect', { channel: 'master', deviceId: 'tape-echo' })
    expect(await chainOf(host, { channel: 'master' })).toEqual(['plate-reverb', 'tape-echo', 'ambient-limiter'])
    await ok(host, 'remove_effect', { channel: 'master', index: 2 })
    expect(engine.effectIds('master')).toEqual(['plate-reverb', 'tape-echo'])
    await ok(host, 'add_effect', { channel: 'master', deviceId: 'chorus' })
    expect(engine.effectIds('master')).toEqual(['plate-reverb', 'tape-echo', 'chorus'])
  })
})

describe('the plate reverb a piece starts with on the master', () => {
  /** The master's effects as the arrangement holds them, each by the id the piece knows it by. */
  const written = (engine: LiveEngine) => engine.arbiter.score.master.inserts.map((device) => device.id)

  it('is the first effect of the chain, and an index counts it: 0 goes in front of it', async () => {
    const { host, engine } = await audioHost({ limited: true })
    expect(await chainOf(host, { channel: 'master' })).toEqual(['plate-reverb', 'ambient-limiter'])
    // It is the arrangement's, under the id the Reverb controls turn it by.
    expect(written(engine)).toEqual(['reverb', 'ambient-limiter-1'])
    await ok(host, 'add_effect', { channel: 'master', deviceId: 'tape-echo', index: 1 })
    expect(await chainOf(host, { channel: 'master' })).toEqual(['plate-reverb', 'tape-echo', 'ambient-limiter'])
    await ok(host, 'add_effect', { channel: 'master', deviceId: 'chorus', index: 0 })
    expect(await chainOf(host, { channel: 'master' })).toEqual(['chorus', 'plate-reverb', 'tape-echo', 'ambient-limiter'])
    expect(written(engine)).toEqual(['chorus-1', 'reverb', 'tape-echo-1', 'ambient-limiter-1'])
  })

  it('is an effect like any other: turned, switched off, moved and taken away, and undo brings it back', async () => {
    const { host, engine } = await audioHost({ limited: true })
    const turned = await ok(host, 'update_effect', { channel: 'master', index: 0, bypass: true, params: { decay: 0.9 } })
    expect(turned.effects[0]).toMatchObject({ deviceId: 'plate-reverb', bypass: true })
    expect(turned.effects[0].params).toEqual({ mix: 0.35, decay: 0.9, damping: 0.3, predelayMs: 20 })
    // Its knobs are the ones the Reverb controls read.
    expect(host.arrangement.snapshot.controls).toMatchObject({ 'reverb.mix': 0.35, 'reverb.decay': 0.9 })
    const moved = await ok(host, 'move_effect', { channel: 'master', index: 0, toIndex: 1 })
    expect(deviceIds(moved)).toEqual(['ambient-limiter', 'plate-reverb'])
    expect(written(engine)).toEqual(['ambient-limiter-1', 'reverb'])

    const removed = await ok(host, 'remove_effect', { channel: 'master', index: 1 })
    expect(removed.removed).toBe('plate-reverb')
    expect(deviceIds(removed)).toEqual(['ambient-limiter'])
    expect(written(engine)).toEqual(['ambient-limiter-1'])
    expect(engine.masterPlate()).toBeNull()
    // A piece without it has no reverb of the master's own: Mix reads 0.
    expect(host.arrangement.snapshot.controls['reverb.mix']).toBe(0)

    // One undo brings it back where it stood, as it was set.
    await ok(host, 'undo')
    const back = await ok(host, 'get_channel', { channel: 'master' })
    expect(deviceIds(back)).toEqual(['ambient-limiter', 'plate-reverb'])
    expect(back.effects[1]).toMatchObject({ bypass: true, params: { mix: 0.35, decay: 0.9, damping: 0.3, predelayMs: 20 } })
    expect(written(engine)).toEqual(['ambient-limiter-1', 'reverb'])
    expect(engine.masterPlate()?.getParam('decay')).toBe(0.9)
    expect(host.arrangement.snapshot.controls).toMatchObject({ 'reverb.mix': 0.35, 'reverb.decay': 0.9 })
  })
})

describe.each([MASTER, SOUND, INSTRUMENT, INPUT])('the effects on $title', ({ at }) => {
  // Every channel's chain is the arrangement's.
  const undoable = true

  it('add_effect puts an effect last, on its defaults, and returns the chain', async () => {
    const { host, engine } = await audioHost()
    const first = await ok(host, 'add_effect', { ...at, deviceId: 'stereo-widener' })
    expect(first.channel).toBe(at.channel)
    expect(first.undoable).toBe(undoable)
    expect(first.effects).toEqual([
      { index: 0, deviceId: 'stereo-widener', name: 'Stereo Widener', bypass: false, params: { width: 0.5 } },
    ])
    const second = await ok(host, 'add_effect', { ...at, deviceId: 'tape-echo' })
    expect(second.effects).toEqual([
      first.effects[0],
      { index: 1, deviceId: 'tape-echo', name: 'Tape Echo', bypass: false, params: TAPE_ECHO_DEFAULTS },
    ])
    expect((await ok(host, 'get_channel', at)).effects).toEqual(second.effects)
    expect(engine.effectIds(at.channel, at.soundId ?? null)).toEqual(['stereo-widener', 'tape-echo'])
  })

  it('add_effect loads a preset with the given values on top, switched off when asked', async () => {
    const { host, engine } = await audioHost()
    const threeHeads = (await ok(host, 'get_device', { deviceId: 'tape-echo' })).presets['Three heads']
    const added = await ok(host, 'add_effect', {
      ...at,
      deviceId: 'tape-echo',
      preset: 'Three heads',
      params: { mix: 0.2 },
      bypass: true,
    })
    expect(added.effects).toHaveLength(1)
    expect(added.effects[0].bypass).toBe(true)
    expect(added.effects[0].params).toEqual({ ...TAPE_ECHO_DEFAULTS, ...threeHeads, mix: 0.2 })
    expect(added.effects[0].params).toMatchObject({ time: 540, feedback: 0.5, heads: 2 })
    // The device in the graph is the one that was described.
    const target = engine.effectHost(at.channel, at.soundId ?? null)!
    const device = target.host.inserts[target.pinned]
    expect(device.bypass).toBe(true)
    expect(device.getParam('time')).toBe(540)
    expect(device.getParam('mix')).toBe(0.2)

    // Params alone go on the defaults; bypass false is the same as leaving it out.
    const plain = await ok(host, 'add_effect', { ...at, deviceId: 'tape-echo', params: { feedback: 0.9 }, bypass: false })
    expect(plain.effects[1]).toMatchObject({ bypass: false, params: { ...TAPE_ECHO_DEFAULTS, feedback: 0.9 } })
  })

  it('add_effect puts an effect where index says, and last when index is past the end', async () => {
    const { host } = await audioHost()
    await fill(host, at, 'tape-echo', 'plate-reverb')
    expect(deviceIds(await ok(host, 'add_effect', { ...at, deviceId: 'stereo-widener', index: 0 }))).toEqual([
      'stereo-widener',
      'tape-echo',
      'plate-reverb',
    ])
    const inside = await ok(host, 'add_effect', { ...at, deviceId: 'chorus', index: 2, params: { mix: 0.25 } })
    expect(deviceIds(inside)).toEqual(['stereo-widener', 'tape-echo', 'chorus', 'plate-reverb'])
    expect(inside.effects.map((effect: Result) => effect.index)).toEqual([0, 1, 2, 3])
    expect(inside.effects[2].params.mix).toBe(0.25)
    // A second one of a device that is already there is its own effect.
    const again = await ok(host, 'add_effect', { ...at, deviceId: 'tape-echo', index: 99, params: { mix: 1 } })
    expect(deviceIds(again)).toEqual(['stereo-widener', 'tape-echo', 'chorus', 'plate-reverb', 'tape-echo'])
    expect(again.effects[1].params.mix).toBe(0.35)
    expect(again.effects[4].params.mix).toBe(1)
    expect(await chainOf(host, at)).toEqual(deviceIds(again))
  })

  it('add_effect refuses what would not load, and the chain stays as it was', async () => {
    const { host } = await audioHost()
    await fill(host, at, 'stereo-widener')
    expect(await refused(host, 'add_effect', { ...at, deviceId: 'theremin' })).toBe(
      'deviceId there is no device "theremin". See get_device.',
    )
    expect(await refused(host, 'add_effect', { ...at, deviceId: 'string-machine' })).toBe(
      'deviceId "string-machine" is an instrument, not an effect. See get_device.',
    )
    expect(await refused(host, 'add_effect', { ...at, deviceId: 'sine' })).toBe(
      'deviceId "sine" is an instrument, not an effect. See get_device.',
    )
    expect(
      await refused(host, 'add_effect', {
        ...at,
        deviceId: 'tape-echo',
        preset: 'Four heads',
        params: { mix: 2, shine: 1 },
      }),
    ).toBe(
      `preset "tape-echo" has no preset "Four heads"; it has ${TAPE_ECHO_PRESETS}; ` +
        'params.mix 2 is outside 0..1; ' +
        'params.shine "tape-echo" has no parameter "shine"; it has time, feedback, heads, wow, flutter, drive, lowCut, highCut, spread, mix. ' +
        'See get_device.',
    )
    expect(await refused(host, 'add_effect', at)).toBe('Those arguments do not fit add_effect: deviceId is required.')
    expect(await refused(host, 'add_effect', { ...at, deviceId: 'tape-echo', index: -1 })).toBe(
      'Those arguments do not fit add_effect: index expected ≥ 0, got -1.',
    )
    expect(await refused(host, 'add_effect', { ...at, deviceId: 'tape-echo', params: { mix: '0.5' } })).toBe(
      'Those arguments do not fit add_effect: params.mix expected number, got string.',
    )
    expect(await chainOf(host, at)).toEqual(['stereo-widener'])
  })

  it('update_effect changes the values it is given and leaves the rest', async () => {
    const { host, engine } = await audioHost()
    await fill(host, at, 'tape-echo', 'stereo-widener')
    const turned = await ok(host, 'update_effect', { ...at, index: 0, params: { mix: 0.9, time: 1000 } })
    expect(turned.channel).toBe(at.channel)
    expect(turned.effects).toEqual([
      {
        index: 0,
        deviceId: 'tape-echo',
        name: 'Tape Echo',
        bypass: false,
        params: { ...TAPE_ECHO_DEFAULTS, mix: 0.9, time: 1000 },
      },
      { index: 1, deviceId: 'stereo-widener', name: 'Stereo Widener', bypass: false, params: { width: 0.5 } },
    ])
    const target = engine.effectHost(at.channel, at.soundId ?? null)!
    expect(target.host.inserts[target.pinned].getParam('time')).toBe(1000)

    const second = await ok(host, 'update_effect', { ...at, index: 1, params: { width: 1 } })
    expect(second.effects[1].params).toEqual({ width: 1 })
    expect(second.effects[0].params).toEqual(turned.effects[0].params)
    expect((await ok(host, 'get_channel', at)).effects).toEqual(second.effects)
  })

  it('update_effect applies a preset of the effect in full, with the given values on top', async () => {
    const { host } = await audioHost()
    const presets = (await ok(host, 'get_device', { deviceId: 'tape-echo' })).presets
    await ok(host, 'add_effect', { ...at, deviceId: 'tape-echo', params: { wow: 0.9, mix: 0.9 } })

    const preset = await ok(host, 'update_effect', { ...at, index: 0, preset: 'Three heads' })
    expect(preset.effects[0].params).toEqual({ ...TAPE_ECHO_DEFAULTS, ...presets['Three heads'] })
    const both = await ok(host, 'update_effect', { ...at, index: 0, preset: 'Short and soft', params: { feedback: 0.6 } })
    expect(both.effects[0].params).toEqual({ ...TAPE_ECHO_DEFAULTS, ...presets['Short and soft'], feedback: 0.6 })
    expect(both.effects[0].bypass).toBe(false)
  })

  it('update_effect takes the name a preset had before it was renamed', async () => {
    const { host } = await audioHost()
    const presets = (await ok(host, 'get_device', { deviceId: 'tape-echo' })).presets
    expect(Object.keys(presets)).not.toContain('Space echo')
    await ok(host, 'add_effect', { ...at, deviceId: 'tape-echo', params: { wow: 0.9, mix: 0.9 } })
    const old = await ok(host, 'update_effect', { ...at, index: 0, preset: 'Space echo' })
    expect(old.effects[0].params).toEqual({ ...TAPE_ECHO_DEFAULTS, ...presets['Warm repeats'] })
  })

  it('update_effect switches an effect off and back on without touching its values', async () => {
    const { host, engine } = await audioHost()
    await ok(host, 'add_effect', { ...at, deviceId: 'tape-echo', params: { mix: 0.6 } })
    await fill(host, at, 'stereo-widener')
    const params = { ...TAPE_ECHO_DEFAULTS, mix: 0.6 }
    const target = () => engine.effectHost(at.channel, at.soundId ?? null)!
    const inGraph = () => target().host.inserts.slice(target().pinned).map((device) => device.bypass)

    const off = await ok(host, 'update_effect', { ...at, index: 0, bypass: true })
    expect(off.effects.map((effect: Result) => effect.bypass)).toEqual([true, false])
    expect(off.effects[0].params).toEqual(params)
    expect(inGraph()).toEqual([true, false])
    // Its knobs still turn while it is off.
    const turned = await ok(host, 'update_effect', { ...at, index: 0, params: { mix: 0.1 } })
    expect(turned.effects[0]).toMatchObject({ bypass: true, params: { ...params, mix: 0.1 } })

    const on = await ok(host, 'update_effect', { ...at, index: 0, bypass: false, params: { mix: 0.7 } })
    expect(on.effects[0]).toMatchObject({ bypass: false, params: { ...params, mix: 0.7 } })
    expect(inGraph()).toEqual([false, false])
    expect((await ok(host, 'get_channel', at)).effects).toEqual(on.effects)
  })

  it('update_effect refuses a change that names nothing or does not fit the effect', async () => {
    const { host } = await audioHost()
    await ok(host, 'add_effect', { ...at, deviceId: 'tape-echo', params: { mix: 0.6 } })
    const before = (await ok(host, 'get_channel', at)).effects

    expect(await refused(host, 'update_effect', { ...at, index: 0 })).toBe('Give params, a preset or bypass.')
    expect(await refused(host, 'update_effect', { ...at, index: 0, params: {} })).toBe(
      'Give params, a preset or bypass.',
    )
    expect(await refused(host, 'update_effect', { ...at, index: 0, preset: 'Four heads' })).toBe(
      `preset "tape-echo" has no preset "Four heads"; it has ${TAPE_ECHO_PRESETS}. See get_device.`,
    )
    expect(await refused(host, 'update_effect', { ...at, index: 0, params: { mix: 2, time: 500 } })).toBe(
      'params.mix 2 is outside 0..1. See get_device.',
    )
    expect(await refused(host, 'update_effect', { ...at, index: 0, params: { width: 1 }, bypass: true })).toBe(
      'params.width "tape-echo" has no parameter "width"; it has time, feedback, heads, wow, flutter, drive, lowCut, highCut, spread, mix. See get_device.',
    )
    expect(await refused(host, 'update_effect', { ...at, bypass: true })).toBe(
      'Those arguments do not fit update_effect: index is required.',
    )
    // Nothing of a refused change was made, the valid half of it included.
    expect((await ok(host, 'get_channel', at)).effects).toEqual(before)
  })

  it('move_effect moves an effect to another place and the others close up', async () => {
    const { host, engine } = await audioHost()
    await ok(host, 'add_effect', { ...at, deviceId: 'tape-echo', params: { mix: 0.6 }, bypass: true })
    await fill(host, at, 'plate-reverb', 'stereo-widener')

    const toEnd = await ok(host, 'move_effect', { ...at, index: 0, toIndex: 2 })
    expect(toEnd.channel).toBe(at.channel)
    expect(deviceIds(toEnd)).toEqual(['plate-reverb', 'stereo-widener', 'tape-echo'])
    expect(toEnd.effects.map((effect: Result) => effect.index)).toEqual([0, 1, 2])
    // It is the same effect in its new place: switched off, knobs as they were.
    expect(toEnd.effects[2]).toMatchObject({ bypass: true, params: { ...TAPE_ECHO_DEFAULTS, mix: 0.6 } })
    expect(engine.effectIds(at.channel, at.soundId ?? null)).toEqual(['plate-reverb', 'stereo-widener', 'tape-echo'])

    expect(deviceIds(await ok(host, 'move_effect', { ...at, index: 2, toIndex: 0 }))).toEqual([
      'tape-echo',
      'plate-reverb',
      'stereo-widener',
    ])
    expect(deviceIds(await ok(host, 'move_effect', { ...at, index: 0, toIndex: 1 }))).toEqual([
      'plate-reverb',
      'tape-echo',
      'stereo-widener',
    ])
    expect(deviceIds(await ok(host, 'move_effect', { ...at, index: 2, toIndex: 1 }))).toEqual([
      'plate-reverb',
      'stereo-widener',
      'tape-echo',
    ])
    // Past the end is the end; where it already is changes nothing.
    expect(deviceIds(await ok(host, 'move_effect', { ...at, index: 0, toIndex: 9 }))).toEqual([
      'stereo-widener',
      'tape-echo',
      'plate-reverb',
    ])
    expect(deviceIds(await ok(host, 'move_effect', { ...at, index: 1, toIndex: 1 }))).toEqual([
      'stereo-widener',
      'tape-echo',
      'plate-reverb',
    ])
    expect(deviceIds(await ok(host, 'move_effect', { ...at, index: 2, toIndex: 7 }))).toEqual([
      'stereo-widener',
      'tape-echo',
      'plate-reverb',
    ])
    const settled = await ok(host, 'get_channel', at)
    expect(deviceIds(settled)).toEqual(['stereo-widener', 'tape-echo', 'plate-reverb'])
    expect(settled.effects[1]).toMatchObject({ bypass: true, params: { mix: 0.6 } })
  })

  it('remove_effect takes one effect off and says which', async () => {
    const { host, engine } = await audioHost()
    await fill(host, at, 'tape-echo', 'plate-reverb')
    await ok(host, 'add_effect', { ...at, deviceId: 'stereo-widener', params: { width: 0.9 } })

    const removed = await ok(host, 'remove_effect', { ...at, index: 1 })
    expect(removed.removed).toBe('plate-reverb')
    expect(removed.channel).toBe(at.channel)
    expect(deviceIds(removed)).toEqual(['tape-echo', 'stereo-widener'])
    expect(removed.effects[1]).toMatchObject({ index: 1, params: { width: 0.9 } })
    expect(engine.effectIds(at.channel, at.soundId ?? null)).toEqual(['tape-echo', 'stereo-widener'])

    expect(await ok(host, 'remove_effect', { ...at, index: 0 })).toMatchObject({ removed: 'tape-echo' })
    const last = await ok(host, 'remove_effect', { ...at, index: 0 })
    expect(last).toMatchObject({ removed: 'stereo-widener', effects: [] })
    expect(await chainOf(host, at)).toEqual([])
  })

  it('replace_effect puts another effect where one is, and one undo brings the old one back as it was', async () => {
    const { host, engine } = await audioHost()
    await ok(host, 'add_effect', { ...at, deviceId: 'tape-echo', params: { mix: 0.6 }, bypass: true })
    await fill(host, at, 'plate-reverb', 'stereo-widener')
    const before = (await ok(host, 'get_channel', at)).effects

    const swapped = await ok(host, 'replace_effect', { ...at, index: 1, deviceId: 'chorus' })
    expect(swapped.replaced).toBe('plate-reverb')
    expect(swapped.channel).toBe(at.channel)
    expect(deviceIds(swapped)).toEqual(['tape-echo', 'chorus', 'stereo-widener'])
    expect(swapped.effects.map((effect: Result) => effect.index)).toEqual([0, 1, 2])
    // The effects around it are the ones they were: switched off, knobs as they stood.
    expect(swapped.effects[0]).toEqual(before[0])
    expect(swapped.effects[2]).toEqual(before[2])
    expect(engine.effectIds(at.channel, at.soundId ?? null)).toEqual(['tape-echo', 'chorus', 'stereo-widener'])

    // On one of its own presets, with a value on top: the first place, which was switched off, starts switched on.
    const first = await ok(host, 'replace_effect', {
      ...at,
      index: 0,
      deviceId: 'tape-echo',
      preset: 'Three heads',
      params: { mix: 0.2 },
    })
    expect(first.replaced).toBe('tape-echo')
    expect(first.effects[0]).toMatchObject({ deviceId: 'tape-echo', bypass: false, params: { mix: 0.2 } })
    expect(first.effects[0].params.heads).not.toBe(TAPE_ECHO_DEFAULTS.heads)

    // Each swap was one step.
    await ok(host, 'undo')
    expect(deviceIds(await ok(host, 'get_channel', at))).toEqual(['tape-echo', 'chorus', 'stereo-widener'])
    expect((await ok(host, 'get_channel', at)).effects[0]).toEqual(before[0])
    await ok(host, 'undo')
    expect((await ok(host, 'get_channel', at)).effects).toEqual(before)
  })

  it('replace_effect refuses what would not load, and the chain stays as it was', async () => {
    const { host } = await audioHost()
    await fill(host, at, 'tape-echo', 'plate-reverb')
    const before = (await ok(host, 'get_channel', at)).effects
    expect(await refused(host, 'replace_effect', { ...at, index: 0, deviceId: 'no-such-effect' })).toMatch(/See get_device\.$/)
    expect(await refused(host, 'replace_effect', { ...at, index: 0, deviceId: 'tape-echo', preset: 'No such preset' })).toMatch(
      /See get_device\.$/,
    )
    expect(await refused(host, 'replace_effect', { ...at, index: 0 })).toBe(
      'Those arguments do not fit replace_effect: deviceId is required.',
    )
    expect((await ok(host, 'get_channel', at)).effects).toEqual(before)
  })

  it('refuses a place the chain does not have', async () => {
    const { host } = await audioHost()
    const edits: [string, object][] = [
      ['update_effect', { bypass: true }],
      ['move_effect', { toIndex: 0 }],
      ['remove_effect', {}],
      ['replace_effect', { deviceId: 'chorus' }],
    ]
    for (const [name, rest] of edits) {
      expect(await refused(host, name, { ...at, ...rest, index: 0 }), name).toBe('That channel has no effects.')
    }
    await fill(host, at, 'tape-echo', 'plate-reverb', 'stereo-widener')
    for (const [name, rest] of edits) {
      expect(await refused(host, name, { ...at, ...rest, index: 3 }), name).toBe(
        'There is no effect 3: the chain has 3 (0 to 2).',
      )
      expect(await refused(host, name, { ...at, ...rest, index: -1 }), name).toBe(
        `Those arguments do not fit ${name}: index expected ≥ 0, got -1.`,
      )
      expect(await refused(host, name, { ...at, ...rest, index: 0.5 }), name).toMatch(
        new RegExp(`^Those arguments do not fit ${name}: index expected`),
      )
    }
    expect(await refused(host, 'move_effect', { ...at, index: 0 })).toBe(
      'Those arguments do not fit move_effect: toIndex is required.',
    )
    const after = await ok(host, 'get_channel', at)
    expect(deviceIds(after)).toEqual(['tape-echo', 'plate-reverb', 'stereo-widener'])
    expect(after.effects.every((effect: Result) => effect.bypass === false)).toBe(true)
  })
})

describe.each([MASTER, SOUND])('undoing effect edits on $title', ({ at }) => {
  it('undo takes back each edit as one step, and redo brings it again', async () => {
    const { host } = await audioHost()
    await ok(host, 'get_channel', at)
    const start = (await ok(host, 'get_state')).timeline.canUndo

    await ok(host, 'add_effect', { ...at, deviceId: 'tape-echo', preset: 'Three heads' })
    await ok(host, 'add_effect', { ...at, deviceId: 'stereo-widener' })
    const added = (await ok(host, 'get_channel', at)).effects
    await ok(host, 'update_effect', { ...at, index: 0, params: { mix: 0.9, time: 1000 }, bypass: true })
    const turned = (await ok(host, 'get_channel', at)).effects
    expect(turned[0]).toMatchObject({ bypass: true, params: { mix: 0.9, time: 1000 } })
    await ok(host, 'move_effect', { ...at, index: 0, toIndex: 1 })
    const moved = (await ok(host, 'get_channel', at)).effects
    expect(moved.map((effect: Result) => effect.deviceId)).toEqual(['stereo-widener', 'tape-echo'])
    await ok(host, 'remove_effect', { ...at, index: 1 })
    expect(await chainOf(host, at)).toEqual(['stereo-widener'])

    // The removal: the effect is back where it was, with its settings.
    expect(await ok(host, 'undo')).toMatchObject({ undone: 1, canUndo: true, canRedo: true })
    expect((await ok(host, 'get_channel', at)).effects).toEqual(moved)
    // The move.
    await ok(host, 'undo')
    expect((await ok(host, 'get_channel', at)).effects).toEqual(turned)
    // The knobs and the bypass, which were one edit.
    await ok(host, 'undo')
    expect((await ok(host, 'get_channel', at)).effects).toEqual(added)
    // The two additions.
    await ok(host, 'undo')
    expect(await chainOf(host, at)).toEqual(['tape-echo'])
    expect(await ok(host, 'undo')).toMatchObject({ undone: 1, canUndo: start })
    expect(await chainOf(host, at)).toEqual([])

    expect(await ok(host, 'redo', { steps: 3 })).toMatchObject({ redone: 3, canRedo: true })
    expect((await ok(host, 'get_channel', at)).effects).toEqual(turned)
    await ok(host, 'redo', { steps: 2 })
    expect(await chainOf(host, at)).toEqual(['stereo-widener'])
    expect((await ok(host, 'get_state')).timeline.canRedo).toBe(false)
  })

  it('an edit straight after undo or redo is made to the chain as the arrangement now has it', async () => {
    const { host } = await audioHost()
    await fill(host, at, 'tape-echo', 'plate-reverb', 'stereo-widener')
    await ok(host, 'move_effect', { ...at, index: 0, toIndex: 2 })
    // The move is taken back, so the echo is first again: that is the one removed.
    await ok(host, 'undo')
    const removed = await ok(host, 'remove_effect', { ...at, index: 0 })
    expect(removed.removed).toBe('tape-echo')
    expect(deviceIds(removed)).toEqual(['plate-reverb', 'stereo-widener'])

    // Back to the echo and the plate, then the widener again: it is there to be switched off.
    await ok(host, 'undo', { steps: 2 })
    await ok(host, 'redo')
    const off = await ok(host, 'update_effect', { ...at, index: 2, bypass: true })
    expect(deviceIds(off)).toEqual(['tape-echo', 'plate-reverb', 'stereo-widener'])
    expect(off.effects.map((effect: Result) => effect.bypass)).toEqual([false, false, true])

    await ok(host, 'undo', { steps: 2 })
    const added = await ok(host, 'add_effect', { ...at, deviceId: 'chorus', index: 1 })
    expect(deviceIds(added)).toEqual(['tape-echo', 'chorus', 'plate-reverb'])
  })

  it('a move to where the effect already is, and a refused edit, leave nothing to undo', async () => {
    const { host } = await audioHost()
    await fill(host, at, 'tape-echo', 'plate-reverb')
    await ok(host, 'undo', { steps: 2 })
    const start = (await ok(host, 'get_state')).timeline.canUndo
    await ok(host, 'redo', { steps: 2 })

    await ok(host, 'move_effect', { ...at, index: 1, toIndex: 5 })
    await refused(host, 'update_effect', { ...at, index: 0, params: { mix: 2 } })
    await refused(host, 'remove_effect', { ...at, index: 2 })
    await refused(host, 'add_effect', { ...at, deviceId: 'theremin' })
    expect((await ok(host, 'undo', { steps: 10 })).undone).toBe(2)
    expect((await ok(host, 'get_state')).timeline.canUndo).toBe(start)
    expect(await chainOf(host, at)).toEqual([])
  })

  it('an edit the person is holding is refused and never made, not kept for later', async () => {
    const { host, engine } = await audioHost()
    await fill(host, at, 'tape-echo', 'stereo-widener')
    const target = engine.effectHost(at.channel, at.soundId ?? null)!
    const held = { kind: 'device', device: engine.arbiter.deviceIdFor(target.host.inserts[target.pinned])!, param: 'mix' } as const
    engine.arbiter.touch(held, LOCAL_AUTHOR)
    const before = (await ok(host, 'get_channel', at)).effects

    expect(await refused(host, 'update_effect', { ...at, index: 0, params: { mix: 0.9 } })).toBe(HELD)
    expect(await refused(host, 'update_effect', { ...at, index: 0, bypass: true })).toBe(HELD)
    expect(await refused(host, 'move_effect', { ...at, index: 0, toIndex: 1 })).toBe(HELD)
    expect(await refused(host, 'remove_effect', { ...at, index: 0 })).toBe(HELD)
    expect((await ok(host, 'get_channel', at)).effects).toEqual(before)
    // What the person is not holding still changes.
    const other = await ok(host, 'update_effect', { ...at, index: 1, params: { width: 0.9 } })
    expect(other.effects[1].params).toEqual({ width: 0.9 })
    expect(other.effects[0]).toEqual(before[0])

    // The person lets go: nothing that was refused happens now.
    expect(engine.arbiter.pending()).toEqual([])
    engine.arbiter.clearHold(held)
    engine.arbiter.tick()
    expect((await ok(host, 'get_channel', at)).effects).toEqual(other.effects)
    // And the same call goes through.
    const turned = await ok(host, 'update_effect', { ...at, index: 0, params: { mix: 0.9 } })
    expect(turned.effects[0].params.mix).toBe(0.9)
  })
})

describe('effect edits on the instrument', () => {
  const at = INSTRUMENT.at

  it('are on the undo history, each one a step', async () => {
    const { host } = await audioHost()
    await fill(host, at, 'tape-echo', 'plate-reverb')
    await ok(host, 'update_effect', { ...at, index: 0, params: { mix: 0.9 } })
    await ok(host, 'move_effect', { ...at, index: 0, toIndex: 1 })
    await ok(host, 'remove_effect', { ...at, index: 0 })
    expect((await ok(host, 'get_channel', at)).undoable).toBe(true)
    expect(await chainOf(host, at)).toEqual(['tape-echo'])

    await ok(host, 'undo')
    expect(await chainOf(host, at)).toEqual(['plate-reverb', 'tape-echo'])
    await ok(host, 'undo')
    expect(await chainOf(host, at)).toEqual(['tape-echo', 'plate-reverb'])
    await ok(host, 'undo')
    expect((await ok(host, 'get_channel', at)).effects[0].params.mix).toBe(TAPE_ECHO_DEFAULTS.mix)
    await ok(host, 'undo')
    await ok(host, 'undo')
    expect(await chainOf(host, at)).toEqual([])
    expect(await refused(host, 'undo')).toBe('There is nothing to undo.')
  })

  it('are saved with the arrangement', async () => {
    const { host, engine } = await audioHost()
    await fill(host, at, 'tape-echo')
    await ok(host, 'update_effect', { ...at, index: 0, params: { mix: 0.9 } })
    const track = engine.document.score.tracks.find((entry) => entry.id === 'synth')!
    expect(track.strip.inserts.map((device) => [device.deviceId, device.params.mix])).toEqual([['tape-echo', 0.9]])
  })
})

describe.each([INSTRUMENT, INPUT])('effect edits on $title', ({ at }) => {
  it('make one device for each effect and dispose it when it is removed', async () => {
    const { host, instances } = await audioHost()
    await fill(host, at, 'tape-echo', 'plate-reverb', 'tape-echo')
    await ok(host, 'move_effect', { ...at, index: 2, toIndex: 0 })
    await ok(host, 'update_effect', { ...at, index: 0, bypass: true })
    // Moving and editing made no new device.
    expect(instances['tape-echo'].map((entry) => entry.disposed)).toEqual([false, false])
    expect(instances['plate-reverb']).toHaveLength(1)
    // The second echo is now first: that one goes.
    await ok(host, 'remove_effect', { ...at, index: 0 })
    expect(instances['tape-echo'].map((entry) => entry.disposed)).toEqual([false, true])
    expect(instances['plate-reverb'][0].disposed).toBe(false)
  })
})

describe('effect edits on the live input', () => {
  const at = INPUT.at

  it('are on the undo history, one step each, and saved with the arrangement', async () => {
    const { host } = await audioHost()
    await fill(host, at, 'tape-echo', 'plate-reverb')
    await ok(host, 'update_effect', { ...at, index: 0, params: { mix: 0.9 } })
    await ok(host, 'move_effect', { ...at, index: 0, toIndex: 1 })
    await ok(host, 'remove_effect', { ...at, index: 0 })
    expect((await ok(host, 'get_channel', at)).undoable).toBe(true)
    expect(await chainOf(host, at)).toEqual(['tape-echo'])
    const saved = parseScore(host.arrangement.serialize())
    expect(findTrack(saved, INPUT_TRACK)?.strip.inserts).toMatchObject([{ deviceId: 'tape-echo', params: { mix: 0.9 } }])

    // The removal, the move, the turn and the two effects, newest first.
    await ok(host, 'undo')
    expect(await chainOf(host, at)).toEqual(['plate-reverb', 'tape-echo'])
    await ok(host, 'undo')
    expect(await chainOf(host, at)).toEqual(['tape-echo', 'plate-reverb'])
    await ok(host, 'undo')
    expect((await ok(host, 'get_channel', at)).effects[0].params.mix).not.toBe(0.9)
    await ok(host, 'undo')
    await ok(host, 'undo')
    expect(await chainOf(host, at)).toEqual([])
    expect(await refused(host, 'undo')).toBe('There is nothing to undo.')
    await ok(host, 'redo')
    expect(await chainOf(host, at)).toEqual(['tape-echo'])
  })
})

describe.each([MASTER, SOUND, INSTRUMENT, INPUT])('an LFO on a knob of an effect on $title', ({ at }) => {
  const live = (engine: LiveEngine) => {
    const target = engine.effectHost(at.channel, at.soundId ?? null)!
    return target.host.inserts.slice(target.pinned)
  }

  it('set_knob_lfo puts a slow sine on the knob, and get_channel names it without moving the knob', async () => {
    const { host, engine, instances } = await audioHost()
    await fill(host, at, 'tape-echo', 'stereo-widener')
    const on = await ok(host, 'set_knob_lfo', { ...at, index: 0, param: 'feedback' })
    expect(on.changed).toBe(true)
    expect(on.effects[0].lfos).toEqual({ feedback: { shape: 'sine', rateHz: 0.25, depth: 0.15 } })
    expect(on.effects[0].params).toEqual(TAPE_ECHO_DEFAULTS)
    expect(on.effects[1].lfos).toBeUndefined()
    expect((await ok(host, 'get_channel', at)).effects).toEqual(on.effects)
    // It is the arrangement's: a modulator and a route, which a piece has always carried.
    const saved = parseScore(host.arrangement.serialize())
    expect(saved.modulators).toEqual([{ id: 'knob-lfo-1', kind: 'lfo', rateHz: 0.25, shape: 'sine', depth: 1, phase: 0 }])
    expect(saved.routes).toMatchObject([{ source: 'knob-lfo-1', target: { kind: 'device', param: 'feedback' }, depth: 0.15, polarity: 'bipolar' }])
    // And the effect itself was handed it, to work out on the audio thread.
    await engine.whenRendered()
    const echo = instances['tape-echo'].find((entry) => entry.device === live(engine)[0])!
    expect(echo.modulations.feedback.routes).toMatchObject([{ depth: 0.15, polarity: 'bipolar', source: { kind: 'lfo', shape: 'sine', rateHz: 0.25 } }])
    expect(echo.device.getParam('feedback')).toBe(TAPE_ECHO_DEFAULTS.feedback)
  })

  it('set_knob_lfo changes the one a knob has, leaving what it is not given', async () => {
    const { host, engine, instances } = await audioHost()
    await fill(host, at, 'tape-echo')
    await ok(host, 'set_knob_lfo', { ...at, index: 0, param: 'mix', shape: 'triangle', rateHz: 2, depth: 0.5 })
    const slower = await ok(host, 'set_knob_lfo', { ...at, index: 0, param: 'mix', rateHz: 0.1 })
    expect(slower.effects[0].lfos).toEqual({ mix: { shape: 'triangle', rateHz: 0.1, depth: 0.5 } })
    const stepped = await ok(host, 'set_knob_lfo', { ...at, index: 0, param: 'mix', shape: 'steps' })
    expect(stepped.effects[0].lfos).toEqual({ mix: { shape: 'steps', rateHz: 0.1, depth: 0.5 } })
    const same = await ok(host, 'set_knob_lfo', { ...at, index: 0, param: 'mix', shape: 'steps' })
    expect(same.changed).toBe(false)
    // A second knob gets one of its own.
    const two = await ok(host, 'set_knob_lfo', { ...at, index: 0, param: 'time', shape: 'rampDown', depth: 0.2 })
    expect(two.effects[0].lfos).toEqual({
      mix: { shape: 'steps', rateHz: 0.1, depth: 0.5 },
      time: { shape: 'rampDown', rateHz: 0.25, depth: 0.2 },
    })
    await engine.whenRendered()
    const echo = instances['tape-echo'].find((entry) => entry.device === live(engine)[0])!
    expect(Object.keys(echo.modulations).sort()).toEqual(['mix', 'time'])
    expect(echo.modulations.mix.routes[0].source).toMatchObject({ kind: 'random', rateHz: 0.1, smooth: false })
    expect(echo.modulations.time.routes[0]).toMatchObject({ depth: -0.2, source: { kind: 'lfo', shape: 'saw' } })
  })

  it('remove_knob_lfo takes it off and leaves the knob, and each is one undo step', async () => {
    const { host, engine, instances } = await audioHost()
    await fill(host, at, 'tape-echo')
    await ok(host, 'update_effect', { ...at, index: 0, params: { mix: 0.6 } })
    await ok(host, 'set_knob_lfo', { ...at, index: 0, param: 'mix', depth: 0.3 })
    const off = await ok(host, 'remove_knob_lfo', { ...at, index: 0, param: 'mix' })
    expect(off.effects[0].lfos).toBeUndefined()
    expect(off.effects[0].params.mix).toBe(0.6)
    const saved = parseScore(host.arrangement.serialize())
    expect(saved.modulators).toEqual([])
    expect(saved.routes).toEqual([])
    await engine.whenRendered()
    const echo = () => instances['tape-echo'].find((entry) => entry.device === live(engine)[0])!
    expect(echo().modulations).toEqual({})

    await ok(host, 'undo')
    expect((await ok(host, 'get_channel', at)).effects[0].lfos).toEqual({ mix: { shape: 'sine', rateHz: 0.25, depth: 0.3 } })
    await engine.whenRendered()
    expect(Object.keys(echo().modulations)).toEqual(['mix'])
    await ok(host, 'undo')
    expect((await ok(host, 'get_channel', at)).effects[0].lfos).toBeUndefined()
    await engine.whenRendered()
    expect(echo().modulations).toEqual({})
    expect(echo().device.getParam('mix')).toBe(0.6)
  })

  it('goes with its effect: taken out with it, back with an undo, and along when the effect moves', async () => {
    const { host } = await audioHost()
    await fill(host, at, 'tape-echo', 'stereo-widener')
    await ok(host, 'set_knob_lfo', { ...at, index: 1, param: 'width', shape: 'drift' })
    const moved = await ok(host, 'move_effect', { ...at, index: 1, toIndex: 0 })
    expect(moved.effects[0].lfos).toEqual({ width: { shape: 'drift', rateHz: 0.25, depth: 0.15 } })
    const gone = await ok(host, 'remove_effect', { ...at, index: 0 })
    expect(gone.effects.map((effect: Result) => effect.lfos)).toEqual([undefined])
    expect(parseScore(host.arrangement.serialize()).routes).toEqual([])
    await ok(host, 'undo')
    expect((await ok(host, 'get_channel', at)).effects[0].lfos).toEqual({ width: { shape: 'drift', rateHz: 0.25, depth: 0.15 } })
  })

  it('refuse what cannot be: a knob that is not there, a value outside its range, a knob with no LFO', async () => {
    const { host } = await audioHost()
    await fill(host, at, 'tape-echo')
    expect(await refused(host, 'set_knob_lfo', { ...at, index: 0, param: 'size' })).toBe(
      '"tape-echo" has no parameter "size"; it has time, feedback, heads, wow, flutter, drive, lowCut, highCut, spread, mix.',
    )
    expect(await refused(host, 'set_knob_lfo', { ...at, index: 0, param: 'constructor' })).toMatch(/^"tape-echo" has no parameter "constructor"/)
    expect(await refused(host, 'set_knob_lfo', { ...at, index: 0, param: 'mix', rateHz: 50 })).toBe(
      'Those arguments do not fit set_knob_lfo: rateHz expected ≤ 20, got 50.',
    )
    expect(await refused(host, 'set_knob_lfo', { ...at, index: 0, param: 'mix', shape: 'wobble' })).toMatch(
      /^Those arguments do not fit set_knob_lfo: shape/,
    )
    expect(await refused(host, 'set_knob_lfo', { ...at, index: 3, param: 'mix' })).toMatch(/effect/)
    expect(await refused(host, 'remove_knob_lfo', { ...at, index: 0, param: 'mix' })).toBe(
      'There is no LFO on "mix" of that effect. get_channel lists each effect\'s lfos.',
    )
    expect(parseScore(host.arrangement.serialize()).modulators).toEqual([])
  })
})

describe('an LFO on a knob of a plug-in', () => {
  it('is refused with the reason: a plug-in\'s knobs are not moved on the audio thread', async () => {
    const { host, engine, context } = await audioHost()
    registerPlugin(engine, context)
    await ok(host, 'add_effect', { channel: 'master', deviceId: 'native:test-verb' })
    expect(await refused(host, 'set_knob_lfo', { channel: 'master', index: 0, param: 'mix' })).toBe(
      'This effect cannot take an LFO yet: its knobs are not moved on the audio thread, so an export would not carry it.',
    )
    expect(parseScore(host.arrangement.serialize()).modulators).toEqual([])
  })
})

describe('effects across channels', () => {
  it('lists every channel\'s effects in get_state and get_mix', async () => {
    const { host } = await audioHost()
    await fill(host, { channel: 'master' }, 'plate-reverb')
    await fill(host, { channel: 'instrument' }, 'chorus', 'tape-echo')
    await fill(host, { channel: 'input' }, 'stereo-widener')
    await fill(host, { channel: 'sound', soundId: RAIN.id }, 'tape-echo')
    expect((await ok(host, 'get_state')).devices.effects).toEqual({
      instrument: ['chorus', 'tape-echo'],
      input: ['stereo-widener'],
      master: ['plate-reverb'],
    })
    expect((await ok(host, 'get_mix')).sounds).toMatchObject([{ soundId: RAIN.id, effects: ['tape-echo'] }])
  })

  it('an effect is undone without touching another channel\'s, newest first', async () => {
    const { host } = await audioHost()
    await fill(host, { channel: 'master' }, 'plate-reverb')
    await fill(host, { channel: 'sound', soundId: RAIN.id }, 'tape-echo')
    await fill(host, { channel: 'instrument' }, 'chorus')
    await fill(host, { channel: 'input' }, 'stereo-widener')
    await ok(host, 'undo')
    expect(await chainOf(host, { channel: 'input' })).toEqual([])
    expect(await chainOf(host, { channel: 'instrument' })).toEqual(['chorus'])
    await ok(host, 'undo')
    expect(await chainOf(host, { channel: 'instrument' })).toEqual([])
    expect(await chainOf(host, { channel: 'sound', soundId: RAIN.id })).toEqual(['tape-echo'])
    await ok(host, 'undo')
    expect(await chainOf(host, { channel: 'sound', soundId: RAIN.id })).toEqual([])
    expect(await chainOf(host, { channel: 'master' })).toEqual(['plate-reverb'])
    await ok(host, 'undo')
    expect(await chainOf(host, { channel: 'master' })).toEqual([])
  })
})

describe('set_instrument', () => {
  it('puts another instrument under the keys, on its defaults', async () => {
    const { host, engine } = await audioHost()
    const set = await ok(host, 'set_instrument', { deviceId: 'string-machine' })
    const defaults = Object.fromEntries(
      (await ok(host, 'get_device', { deviceId: 'string-machine' })).parameters.map((parameter: Result) => [
        parameter.name,
        parameter.default,
      ]),
    )
    expect(set).toEqual({ instrument: { deviceId: 'string-machine', name: 'String Machine', params: defaults } })
    expect(set.instrument.params).toMatchObject({ attack: 0.6, release: 1.8, volume: -9 })
    expect(engine.instrumentId).toBe('string-machine')
    expect(host.page.instrumentId).toBe('string-machine')
    expect((await ok(host, 'get_state')).devices.instrument).toMatchObject({
      deviceId: 'string-machine',
      name: 'String Machine',
    })
    expect((await ok(host, 'get_channel', { channel: 'instrument' })).instrument).toEqual({
      deviceId: 'string-machine',
      params: defaults,
    })
  })

  it('is saved with the arrangement, and one undo step', async () => {
    const { host, engine } = await audioHost()
    await ok(host, 'set_instrument', { deviceId: 'string-machine' })
    const track = engine.document.score.tracks.find((entry) => entry.id === 'synth')!
    expect(track.kind === 'instrument' && track.device.deviceId).toBe('string-machine')
    expect((await ok(host, 'get_state')).timeline.canUndo).toBe(true)

    await ok(host, 'undo')
    expect((await ok(host, 'get_channel', { channel: 'instrument' })).instrument).toEqual({
      deviceId: 'sine',
      params: { gain: SINE_GAIN },
    })
    expect(await refused(host, 'undo')).toBe('There is nothing to undo.')
    await ok(host, 'redo')
    expect((await ok(host, 'get_channel', { channel: 'instrument' })).instrument.deviceId).toBe('string-machine')
  })

  it.each([
    ['an effect', 'update_effect', { channel: 'master', index: 0, params: { mix: 0.9 } }],
    ['the instrument', 'set_instrument', { deviceId: 'string-machine' }],
  ] as const)('leaves the turn of %s it was refused for one undo step', async (which, call, args) => {
    const { host, engine } = await audioHost()
    await ok(host, 'add_effect', { channel: 'master', deviceId: 'tape-echo' })
    const [device, param] =
      which === 'an effect'
        ? [engine.arbiter.score.master.inserts[0].id, 'mix']
        : [engine.arbiter.deviceIdFor(engine.synth.device)!, 'gain']
    const held = { kind: 'device', device, param } as const
    const steps = host.arrangement.undoSteps.length
    // The person takes the knob and turns it, and goes on turning it after the call was refused.
    engine.arbiter.touch(held, LOCAL_AUTHOR)
    const turn = (value: number) =>
      engine.arbiter.apply({ type: 'device.setParam', device, param, value }, { gesture: 'turn' })
    expect(turn(0.2).outcome).toBe('applied')
    expect(await refused(host, call, args)).toContain(HELD)
    expect(turn(0.3).outcome).toBe('applied')
    engine.arbiter.release(held, LOCAL_AUTHOR)
    engine.arbiter.endGesture()
    expect(host.arrangement.undoSteps).toHaveLength(steps + 1)
  })

  it('is refused while the person is holding the instrument, and never made later', async () => {
    const { host, engine } = await audioHost()
    const held = { kind: 'device', device: engine.arbiter.deviceIdFor(engine.synth.device)!, param: 'gain' } as const
    engine.arbiter.touch(held, LOCAL_AUTHOR)
    expect(await refused(host, 'set_instrument', { deviceId: 'string-machine' })).toBe(
      `The instrument did not load: ${HELD}`,
    )
    expect(engine.arbiter.pending()).toEqual([])
    engine.arbiter.clearHold(held)
    engine.arbiter.tick()
    await engine.whenRendered()
    expect(engine.instrumentId).toBe('sine')
    // And the same call goes through, knobs right after it too.
    await ok(host, 'set_instrument', { deviceId: 'string-machine' })
    const turned = await ok(host, 'set_instrument_params', { params: { attack: 2 } })
    expect(turned.instrument).toMatchObject({ deviceId: 'string-machine', params: { attack: 2 } })
  })

  it('keeps the instrument channel\'s effects, and changes nothing when the instrument is already playing', async () => {
    const { host, instances } = await audioHost()
    await fill(host, { channel: 'instrument' }, 'tape-echo')
    await ok(host, 'set_instrument', { deviceId: 'string-machine' })
    await ok(host, 'set_instrument_params', { params: { attack: 2 } })
    expect(await chainOf(host, { channel: 'instrument' })).toEqual(['tape-echo'])

    const made = instances['string-machine'].length
    const again = await ok(host, 'set_instrument', { deviceId: 'string-machine' })
    expect(again.instrument).toMatchObject({ deviceId: 'string-machine', params: { attack: 2 } })
    expect(instances['string-machine']).toHaveLength(made)
    // The one that plays, and before it the one made to see that it loads.
    expect(instances['string-machine'].map((entry) => entry.disposed)).toEqual([true, false])

    // Back on the sine, which is on its defaults again.
    expect(await ok(host, 'set_instrument', { deviceId: 'sine' })).toEqual({
      instrument: { deviceId: 'sine', name: 'Sine', params: { gain: SINE_GAIN } },
    })
    expect(host.page.instrumentId).toBe('sine')
    expect(await chainOf(host, { channel: 'instrument' })).toEqual(['tape-echo'])
  })

  it('refuses what is not an instrument, and a pick while another is loading', async () => {
    const { host, engine } = await audioHost()
    expect(await refused(host, 'set_instrument', { deviceId: 'tape-echo' })).toMatch(
      /^"tape-echo" is not an instrument\. The instruments are: sine, .*string-machine.*\.$/,
    )
    expect(await refused(host, 'set_instrument', { deviceId: 'theremin' })).toMatch(
      /^"theremin" is not an instrument\. The instruments are: sine, /,
    )
    expect(await refused(host, 'set_instrument')).toBe(
      'Those arguments do not fit set_instrument: deviceId is required.',
    )
    host.page.instrumentLoadingId = 'organ'
    expect(await refused(host, 'set_instrument', { deviceId: 'string-machine' })).toBe(
      'Another instrument is still loading. Try again in a moment.',
    )
    expect(engine.instrumentId).toBe('sine')
  })

  it('says so when another pick took over, where it would name the instrument asked for beside the one that plays', async () => {
    const { host, engine } = await audioHost()
    // Two picks at once, as an agent outside the app can make them: the later one is the one that decides.
    const [first, second] = await Promise.all([
      runTool(host, 'set_instrument', { deviceId: 'string-machine' }, 'script'),
      runTool(host, 'set_instrument', { deviceId: 'sine' }, 'script'),
    ])
    expect(engine.instrumentId).toBe('sine')
    expect(second).toMatchObject({ ok: true, result: { instrument: { deviceId: 'sine', name: 'Sine' } } })
    expect(first).toEqual({ ok: false, error: 'The instrument did not load: another pick took over.' })
  })

  it('says why when the instrument did not load, and the one playing stays', async () => {
    const { host, engine } = await audioHost()
    engine.engine.devices.register(
      {
        ...engine.engine.devices.describe('string-machine'),
        create: () => {
          throw new Error('The module could not be fetched.')
        },
      },
      { replace: true },
    )
    expect(await refused(host, 'set_instrument', { deviceId: 'string-machine' })).toBe(
      'The instrument did not load: The module could not be fetched.',
    )
    expect(engine.instrumentId).toBe('sine')
    expect((await ok(host, 'get_state')).timeline.canUndo).toBe(false)
  })
})

describe('set_instrument_params', () => {
  it('turns the knobs of the instrument that is playing and leaves the rest', async () => {
    const { host, engine } = await audioHost()
    expect(await ok(host, 'set_instrument_params', { params: { gain: 0.5 } })).toEqual({
      instrument: { deviceId: 'sine', params: { gain: 0.5 } },
    })
    expect(engine.synth.device.getParam('gain')).toBe(0.5)

    await ok(host, 'set_instrument', { deviceId: 'string-machine' })
    const before = (await ok(host, 'get_channel', { channel: 'instrument' })).instrument.params
    const turned = await ok(host, 'set_instrument_params', { params: { attack: 2, volume: -20 } })
    expect(turned).toEqual({
      instrument: { deviceId: 'string-machine', params: { ...before, attack: 2, volume: -20 } },
    })
    expect((await ok(host, 'get_channel', { channel: 'instrument' })).instrument).toEqual(turned.instrument)
  })

  it('is saved with the arrangement, and each call one undo step', async () => {
    const { host, engine } = await audioHost()
    await ok(host, 'set_instrument', { deviceId: 'string-machine' })
    const before = (await ok(host, 'get_channel', { channel: 'instrument' })).instrument.params
    await ok(host, 'set_instrument_params', { params: { attack: 2, volume: -20 } })
    const track = engine.document.score.tracks.find((entry) => entry.id === 'synth')!
    expect(track.kind === 'instrument' && track.device.params).toMatchObject({ attack: 2, volume: -20 })

    await ok(host, 'undo')
    expect((await ok(host, 'get_channel', { channel: 'instrument' })).instrument).toEqual({
      deviceId: 'string-machine',
      params: before,
    })
    await ok(host, 'undo')
    expect((await ok(host, 'get_channel', { channel: 'instrument' })).instrument.deviceId).toBe('sine')
  })

  it('applies a preset of the instrument in full, with the given values on top', async () => {
    const { host } = await audioHost()
    await ok(host, 'set_instrument', { deviceId: 'string-machine' })
    const device = await ok(host, 'get_device', { deviceId: 'string-machine' })
    const defaults = Object.fromEntries(device.parameters.map((parameter: Result) => [parameter.name, parameter.default]))
    const [presetName, presetValues] = Object.entries(device.presets)[1] as [string, Record<string, number>]
    expect(Object.keys(presetValues).length).toBeGreaterThan(0)
    await ok(host, 'set_instrument_params', { params: { drift: 1 } })

    const preset = await ok(host, 'set_instrument_params', { preset: presetName })
    expect(preset.instrument.params).toEqual({ ...defaults, ...presetValues })
    const both = await ok(host, 'set_instrument_params', { preset: presetName, params: { volume: -20 } })
    expect(both.instrument.params).toEqual({ ...defaults, ...presetValues, volume: -20 })
  })

  it('refuses a change that names nothing or does not fit the instrument', async () => {
    const { host } = await audioHost()
    expect(await refused(host, 'set_instrument_params')).toBe('Give params, a preset, or both.')
    expect(await refused(host, 'set_instrument_params', { params: {} })).toBe('Give params, a preset, or both.')
    expect(await refused(host, 'set_instrument_params', { preset: 'Soft' })).toBe(
      'preset "sine" has no presets. See get_device.',
    )
    expect(await refused(host, 'set_instrument_params', { params: { gain: 5, tone: 1 } })).toBe(
      'params.gain 5 is outside 0..2; params.tone "sine" has no parameter "tone"; it has gain. See get_device.',
    )
    expect(await refused(host, 'set_instrument_params', { params: { gain: 'loud' } })).toBe(
      'Those arguments do not fit set_instrument_params: params.gain expected number, got string.',
    )
    expect((await ok(host, 'get_channel', { channel: 'instrument' })).instrument.params).toEqual({ gain: SINE_GAIN })

    // The parameters are the playing instrument's, not the one before it.
    await ok(host, 'set_instrument', { deviceId: 'string-machine' })
    expect(await refused(host, 'set_instrument_params', { params: { gain: 0.5 } })).toMatch(
      /^params\.gain "string-machine" has no parameter "gain"; it has attack, /,
    )
  })
})

describe('audition_effect_preset', () => {
  it('previews an effect on one of its own presets and changes nothing', async () => {
    const { host } = await audioHost()
    expect(await ok(host, 'audition_effect_preset', { deviceId: 'tape-echo', preset: 'Short and soft' })).toEqual({
      previewing: 'Tape Echo · Short and soft',
    })
    expect(host.state().previewingId).toBe('effect-preset:tape-echo:Short and soft')
    expect((await ok(host, 'get_channel', { channel: 'instrument' })).effects).toEqual([])
    expect(host.arrangement.snapshot.canUndo).toBe(false)
    await ok(host, 'stop_audition')
    expect(host.state().previewingId).toBeNull()
  })

  it('refuses an instrument, an effect that is not there, and a preset the effect does not have', async () => {
    const { host } = await audioHost()
    expect(await refused(host, 'audition_effect_preset', { deviceId: 'string-machine', preset: 'x' })).toBe(
      '"string-machine" is not an effect. See list_devices.',
    )
    expect(await refused(host, 'audition_effect_preset', { deviceId: 'nope', preset: 'x' })).toBe(
      '"nope" is not an effect. See list_devices.',
    )
    expect(await refused(host, 'audition_effect_preset', { deviceId: 'tape-echo', preset: 'Nope' })).toMatch(
      /^Tape Echo has no preset "Nope"\. It has: /,
    )
    expect(host.state().previewingId).toBeNull()
  })

  it('says the engine is not there yet before audio has started', async () => {
    expect(await refused(createTestHost(), 'audition_effect_preset', { deviceId: 'tape-echo', preset: 'x' })).toBe(
      AUDIO_OFF,
    )
  })
})

/**
 * A hosted plug-in as the registry holds one: its descriptor names no knobs,
 * which are only known once it is loaded, and the device it makes has them.
 * Like the real one, it is made with the knobs it has out of those it is
 * given, and throws at a name it lacks once it is made.
 */
function registerPlugin(
  engine: LiveEngine,
  context: Parameters<typeof registerStandIn>[1],
  { id = 'native:test-verb', category = 'plugin' }: { id?: string; category?: 'plugin' | 'instrument' } = {},
) {
  const made = registerStandIn(engine, context, {
    id,
    name: 'Test Verb',
    kind: 'native',
    category,
    description: 'A plug-in the host found.',
    version: 1,
    params: { mix: { id: 0, min: 0, max: 1, default: 0.5 }, size: { id: 1, min: 0, max: 1, default: 0.5 } },
  })
  const loaded = engine.engine.devices.get(id)!
  engine.engine.devices.register(
    {
      ...loaded,
      params: {},
      dynamicParams: true,
      create: async (asked, options) => {
        const given = Object.entries(options.params ?? {}).filter(([name]) => name in loaded.params)
        const device = await loaded.create(asked, { ...options, params: Object.fromEntries(given) })
        const set = device.setParam.bind(device)
        device.setParam = (name, value) => {
          if (!device.params[name]) throw new Error(`live-mix: ${device.id} has no parameter "${name}"`)
          set(name, value)
        }
        return device
      },
    },
    { replace: true },
  )
  return made
}

describe('the presets a person saves from an effect', () => {
  const AT = { channel: 'instrument' as const, index: 0 }
  const SLOW = { ...TAPE_ECHO_DEFAULTS, time: 500, mix: 0.6 }

  /** The tape echo on the instrument, set slow and wet, and saved as "Slow tape". */
  async function withSlowTape() {
    const made = await audioHost()
    await ok(made.host, 'add_effect', { channel: 'instrument', deviceId: 'tape-echo', params: { time: 500, mix: 0.6 } })
    const saved = await ok(made.host, 'save_effect_preset', { ...AT, name: 'Slow tape' })
    return { ...made, saved }
  }

  it('save_effect_preset keeps every knob where it stands, and it is not an edit of the piece', async () => {
    const { host, engine, saved } = await withSlowTape()
    expect(saved).toEqual({
      deviceId: 'tape-echo',
      name: 'Slow tape',
      replaced: false,
      params: SLOW,
      where: 'The preset list of Tape Echo, under Yours; Browser, Effects, under Tape Echo',
    })
    expect(host.made.effectPresets('tape-echo')).toEqual([
      { name: 'Slow tape', deviceId: 'tape-echo', deviceVersion: findDeviceDescriptor(host, 'tape-echo').version, params: SLOW },
    ])
    // One undo step so far, the effect being added: saving made no other, and the piece does not name the preset.
    expect(JSON.stringify(engine.arbiter.score)).not.toContain('Slow tape')
    await ok(host, 'undo')
    expect(await chainOf(host, { channel: 'instrument' })).toEqual([])
    expect(host.made.effectPresets('tape-echo')).toHaveLength(1)
    // get_device lists it beside the ones the effect came with.
    const device = await ok(host, 'get_device', { deviceId: 'tape-echo' })
    expect(device.savedPresets).toEqual({ 'Slow tape': SLOW })
    expect(device.presets['Slow tape']).toBeUndefined()
    expect((await ok(host, 'get_device', { deviceId: 'chorus' })).savedPresets).toBeUndefined()
  })

  it('save_effect_preset refuses a name the effect has for one of its own presets, which loads what it came with', async () => {
    const { host } = await withSlowTape()
    const presets = (await ok(host, 'get_device', { deviceId: 'tape-echo' })).presets
    // One it ships, whatever the case, and the name one had before it was renamed.
    expect(await refused(host, 'save_effect_preset', { ...AT, name: 'Three heads' })).toBe(
      '"Three heads" is one of this effect\'s own presets: pick another name.',
    )
    expect(await refused(host, 'save_effect_preset', { ...AT, name: ' three HEADS ' })).toBe(
      '"Three heads" is one of this effect\'s own presets: pick another name.',
    )
    expect(await refused(host, 'save_effect_preset', { ...AT, name: 'Space echo' })).toBe(
      '"Space echo" is one of this effect\'s own presets: pick another name.',
    )
    expect(await refused(host, 'save_effect_preset', { ...AT, name: '   ' })).toBe('Give it a name.')
    expect(await refused(host, 'save_effect_preset', { ...AT, name: 'Default' })).toMatch(/pick another name\.$/)
    expect(await refused(host, 'save_effect_preset', { ...AT, name: 'x'.repeat(33) })).not.toBe('')
    expect(await refused(host, 'save_effect_preset', { ...AT, index: 3, name: 'Far' })).toMatch(/effect/)
    expect(host.made.effectPresets('tape-echo').map((preset) => preset.name)).toEqual(['Slow tape'])
    // The effect's own name still sets what the effect ships under it.
    const own = await ok(host, 'update_effect', { ...AT, preset: 'Three heads' })
    expect(own.effects[0].params).toEqual({ ...TAPE_ECHO_DEFAULTS, ...presets['Three heads'] })
  })

  it('save_effect_preset puts a preset saved again under its name in the place of the one before', async () => {
    const { host } = await withSlowTape()
    await ok(host, 'update_effect', { ...AT, params: { feedback: 0.7 } })
    const again = await ok(host, 'save_effect_preset', { ...AT, name: 'slow TAPE' })
    expect(again).toMatchObject({ name: 'Slow tape', replaced: true, params: { ...SLOW, feedback: 0.7 } })
    expect(host.made.effectPresets('tape-echo')).toHaveLength(1)
    // A second name stands beside it, after it.
    await ok(host, 'save_effect_preset', { ...AT, name: 'Slower tape' })
    expect(Object.keys((await ok(host, 'get_device', { deviceId: 'tape-echo' })).savedPresets)).toEqual([
      'Slow tape',
      'Slower tape',
    ])
  })

  it.each([MASTER, SOUND, INSTRUMENT, INPUT])('add_effect, update_effect and replace_effect load it by its values on $title', async ({ at }) => {
    const { host, engine } = await withSlowTape()
    const added = await ok(host, 'add_effect', { ...at, deviceId: 'tape-echo', preset: 'Slow tape' })
    const place = added.effects.length - 1
    expect(added.effects[place].params).toEqual(SLOW)
    // Values given beside it go on top, as they do on one of the effect's own.
    const both = await ok(host, 'update_effect', { ...at, index: place, preset: 'slow tape', params: { wow: 0.9 } })
    expect(both.effects[place].params).toEqual({ ...SLOW, wow: 0.9 })
    // It sets every knob: one turned away from it comes back.
    await ok(host, 'update_effect', { ...at, index: place, params: { time: 100, drive: 1 } })
    const back = await ok(host, 'update_effect', { ...at, index: place, preset: 'Slow tape' })
    expect(back.effects[place].params).toEqual(SLOW)
    await fill(host, at, 'chorus')
    const swapped = await ok(host, 'replace_effect', {
      ...at,
      index: place + 1,
      deviceId: 'tape-echo',
      preset: 'Slow tape',
      params: { mix: 0.2 },
    })
    expect(swapped.effects[place + 1].params).toEqual({ ...SLOW, mix: 0.2 })
    // The piece carries the values and never the name: it opens the same where the preset is not.
    expect(JSON.stringify(engine.arbiter.score)).not.toContain('Slow tape')
  })

  it('audition_effect_preset plays one by its values', async () => {
    const { host } = await withSlowTape()
    expect(await ok(host, 'audition_effect_preset', { deviceId: 'tape-echo', preset: 'slow tape' })).toEqual({
      previewing: 'Tape Echo · Slow tape',
    })
    expect(host.state().previewingId).toBe('effect-preset:tape-echo:Slow tape')
    // A name that is neither the effect's nor saved lists both kinds.
    expect(await refused(host, 'audition_effect_preset', { deviceId: 'tape-echo', preset: 'Nope' })).toMatch(
      /^Tape Echo has no preset "Nope"\. It has: Slow tape, /,
    )
  })

  it('delete_effect_preset is one of the tools an agent must be allowed to run: undo does not bring a preset back', () => {
    expect(agentTool('delete_effect_preset')?.consequential).toBe(true)
    // Saving over one of the person's own names is how a preset is changed, and takes no asking.
    expect(agentTool('save_effect_preset')?.consequential).toBeFalsy()
  })

  it('delete_effect_preset takes a saved one away and leaves the effect as it is set', async () => {
    const { host } = await withSlowTape()
    await ok(host, 'save_effect_preset', { ...AT, name: 'Slower tape' })
    expect(await ok(host, 'delete_effect_preset', { deviceId: 'tape-echo', name: 'SLOW tape' })).toEqual({
      deleted: 'Slow tape',
      deviceId: 'tape-echo',
      savedPresets: ['Slower tape'],
    })
    expect((await ok(host, 'get_channel', { channel: 'instrument' })).effects[0].params).toEqual(SLOW)
    expect(await refused(host, 'delete_effect_preset', { deviceId: 'tape-echo', name: 'Slow tape' })).toBe(
      'No saved preset "Slow tape" for "tape-echo". Saved: Slower tape.',
    )
    expect(await refused(host, 'delete_effect_preset', { deviceId: 'tape-echo', name: 'Three heads' })).toBe(
      '"Three heads" is one of the presets Tape Echo came with, which cannot be deleted.',
    )
    expect(await refused(host, 'delete_effect_preset', { deviceId: 'chorus', name: 'Slower tape' })).toBe(
      'Nothing is saved for "chorus".',
    )
    // The name is gone from what the effect loads.
    expect(await refused(host, 'update_effect', { ...AT, preset: 'Slow tape' })).toMatch(/has no preset "Slow tape"/)
  })

  it('delete_effect_preset needs no audio, and save_effect_preset says the engine is not there yet', async () => {
    const host = createTestHost()
    host.made.saveEffectPreset({ name: 'Slow tape', deviceId: 'tape-echo', deviceVersion: 1, params: { mix: 0.6 } })
    expect(await refused(host, 'save_effect_preset', { ...AT, name: 'Other' })).toBe(AUDIO_OFF)
    expect(await ok(host, 'delete_effect_preset', { deviceId: 'tape-echo', name: 'Slow tape' })).toEqual({
      deleted: 'Slow tape',
      deviceId: 'tape-echo',
      savedPresets: [],
    })
  })

  it('a preset saved with fewer knobs than the effect has today starts the rest where the effect starts them', async () => {
    const { host } = await audioHost()
    host.made.saveEffectPreset({ name: 'Old one', deviceId: 'tape-echo', deviceVersion: 1, params: { mix: 0.6 } })
    await ok(host, 'add_effect', { channel: 'instrument', deviceId: 'tape-echo', params: { time: 900 } })
    const on = await ok(host, 'update_effect', { ...AT, preset: 'Old one' })
    expect(on.effects[0].params).toEqual({ ...TAPE_ECHO_DEFAULTS, mix: 0.6 })
  })

  it('get_device lists a preset saved for an older version of the effect without the knob it has no more', async () => {
    const { host } = await audioHost()
    host.made.saveEffectPreset({ name: 'Old hall', deviceId: 'tape-echo', deviceVersion: 1, params: { mix: 0.6, gone: 0.5 } })
    // What is stored is left as it was saved; what a tool says is what the page's own lists show.
    expect(host.made.effectPreset('tape-echo', 'Old hall')?.params).toEqual({ mix: 0.6, gone: 0.5 })
    expect((await ok(host, 'get_device', { deviceId: 'tape-echo' })).savedPresets).toEqual({ 'Old hall': { mix: 0.6 } })
    // And it loads: the piece takes the knobs the effect has.
    const on = await ok(host, 'add_effect', { channel: 'instrument', deviceId: 'tape-echo', preset: 'Old hall' })
    expect(on.effects[0].params).toEqual({ ...TAPE_ECHO_DEFAULTS, mix: 0.6 })
  })

  it('a preset saved for a hosted plug-in loads with the values it was saved with', async () => {
    const { host, engine, context } = await audioHost()
    registerPlugin(engine, context)
    host.made.saveEffectPreset({ name: 'Far', deviceId: 'native:test-verb', deviceVersion: 1, params: { mix: 0.25, size: 0.8 } })
    const on = await ok(host, 'add_effect', { channel: 'instrument', deviceId: 'native:test-verb', preset: 'Far' })
    expect(on.effects[0].params).toEqual({ mix: 0.25, size: 0.8 })
    // What is given beside the preset still goes on top.
    const turned = await ok(host, 'update_effect', { ...AT, preset: 'Far', params: { mix: 0.5 } })
    expect(turned.effects[0].params).toEqual({ mix: 0.5, size: 0.8 })
  })

  it('a preset saved for a hosted plug-in goes on one that is loaded with the knobs that one has, each within its range', async () => {
    const { host, engine, context } = await audioHost()
    registerPlugin(engine, context)
    // Saved when the plug-in had a knob it has since dropped, and one that reached further.
    host.made.saveEffectPreset({ name: 'Old', deviceId: 'native:test-verb', deviceVersion: 1, params: { mix: 1.6, depth: 0.4 } })
    await ok(host, 'add_effect', { channel: 'instrument', deviceId: 'native:test-verb', params: { size: 0.8 } })
    const errors = vi.spyOn(console, 'error')
    const turned = await ok(host, 'update_effect', { ...AT, preset: 'Old' })
    // Every knob the plug-in has: the one the preset does not name is where it starts.
    expect(turned.effects[0].params).toEqual({ mix: 1, size: 0.5 })
    expect(errors).not.toHaveBeenCalled()
    errors.mockRestore()
  })

  it('a name every object answers to in a preset saved for a hosted plug-in is left out of what goes on', async () => {
    const { host, engine, context } = await audioHost()
    registerPlugin(engine, context)
    // Storage can hold anything.
    const params = JSON.parse('{"mix":0.25,"constructor":1,"__proto__":2}') as Record<string, number>
    host.made.saveEffectPreset({ name: 'Odd', deviceId: 'native:test-verb', deviceVersion: 1, params })
    const on = await ok(host, 'add_effect', { channel: 'instrument', deviceId: 'native:test-verb', preset: 'Odd' })
    expect(on.effects[0].params).toEqual({ mix: 0.25, size: 0.5 })
    expect(Object.keys(findTrack(engine.arbiter.score, SYNTH_TRACK)!.strip.inserts.at(-1)!.params)).toEqual(['mix'])
  })

  it('a preset saved when a knob reached further than it does today loads with the knob at the end of its range', async () => {
    const { host } = await audioHost()
    host.made.saveEffectPreset({ name: 'Wide', deviceId: 'tape-echo', deviceVersion: 1, params: { mix: 1.6 } })
    // As a click on its row leaves it: the piece's knob stops where the range does.
    const on = await ok(host, 'add_effect', { channel: 'instrument', deviceId: 'tape-echo', preset: 'Wide', params: { time: 900 } })
    expect(on.effects[0].params).toEqual({ ...TAPE_ECHO_DEFAULTS, mix: 1, time: 900 })
    await ok(host, 'update_effect', { ...AT, params: { mix: 0.2 } })
    expect((await ok(host, 'update_effect', { ...AT, preset: 'Wide' })).effects[0].params).toEqual({ ...TAPE_ECHO_DEFAULTS, mix: 1 })
    const swapped = await ok(host, 'replace_effect', { ...AT, deviceId: 'tape-echo', preset: 'Wide' })
    expect(swapped.effects[0].params).toEqual({ ...TAPE_ECHO_DEFAULTS, mix: 1 })
    // What the agent gives itself is still held to the range.
    expect(await refused(host, 'update_effect', { ...AT, preset: 'Wide', params: { mix: 1.6 } })).toBe(
      'params.mix 1.6 is outside 0..1. See get_device.',
    )
  })
})

describe('audition_instrument_preset', () => {
  it('previews an instrument on one of its own presets and loads nothing', async () => {
    const { host } = await audioHost()
    const preset = Object.keys(findDeviceDescriptor(host, 'string-machine').presets ?? {})[0]
    expect(await ok(host, 'audition_instrument_preset', { deviceId: 'string-machine', preset })).toEqual({
      previewing: `String Machine · ${preset}`,
    })
    expect(host.state().previewingId).toBe(`device-preset:string-machine:${preset}`)
    expect((await ok(host, 'get_state')).devices.instrument.deviceId).toBe('sine')
    expect(host.arrangement.snapshot.canUndo).toBe(false)
    await ok(host, 'stop_audition')
    expect(host.state().previewingId).toBeNull()
  })

  it('refuses an effect, an instrument that is not there, and a preset the instrument does not have', async () => {
    const { host } = await audioHost()
    expect(await refused(host, 'audition_instrument_preset', { deviceId: 'tape-echo', preset: 'Short and soft' })).toBe(
      '"tape-echo" is not an instrument. See list_devices with category "instrument".',
    )
    expect(await refused(host, 'audition_instrument_preset', { deviceId: 'nope', preset: 'x' })).toBe(
      '"nope" is not an instrument. See list_devices with category "instrument".',
    )
    expect(await refused(host, 'audition_instrument_preset', { deviceId: 'string-machine', preset: 'Nope' })).toMatch(
      /^String Machine has no preset "Nope"\. It has: /,
    )
    expect(await refused(host, 'audition_instrument_preset', { deviceId: 'sine', preset: 'x' })).toBe(
      'Sine has no presets of its own.',
    )
    expect(host.state().previewingId).toBeNull()
  })

  it('says the engine is not there yet before audio has started', async () => {
    expect(
      await refused(createTestHost(), 'audition_instrument_preset', { deviceId: 'string-machine', preset: 'x' }),
    ).toBe(AUDIO_OFF)
  })
})

describe('show_channel', () => {
  it('brings a channel up in the device strip, with or without audio', async () => {
    const host = createTestHost()
    for (const channel of ['master', 'input', 'sound', 'instrument']) {
      expect(await ok(host, 'show_channel', { channel })).toEqual({ channelShown: channel, soundShown: null })
      expect(host.page.deviceChannel).toBe(channel)
      expect((await ok(host, 'get_state')).devices.channelShown).toBe(channel)
    }
    expect(await refused(host, 'show_channel', { channel: 'reverb' })).toBe(
      'Those arguments do not fit show_channel: channel expected one of "instrument", "sound", "input", "master", got "reverb".',
    )
    expect(await refused(host, 'show_channel')).toBe('Those arguments do not fit show_channel: channel is required.')
  })

  it('shows the channel as a chain when the mix was up', async () => {
    const host = createTestHost()
    await ok(host, 'set_layout', { stripView: 'mix', deviceRows: 14 })
    await ok(host, 'show_channel', { channel: 'master' })
    expect(host.page.stripView).toBe('chain')
    expect(host.page.deviceChannel).toBe('master')
    // The chain has the mix's height: the bar does not jump on the way in, nor on the way back.
    expect(host.page.panes.deviceRows).toBe(14)
    expect((await ok(host, 'set_layout', { stripView: 'mix' })).deviceRows).toBe(14)
  })

  it('shows a sound that has strokes by selecting the first of them', async () => {
    const host = createTestHost({ library: [RAIN, SEA] })
    const { painted } = await ok(host, 'add_strokes', {
      strokes: [
        { soundId: SEA.id, startSec: 0 },
        { soundId: RAIN.id, startSec: 4 },
        { soundId: RAIN.id, startSec: 8 },
      ],
    })
    await ok(host, 'show_channel', { channel: 'sound', soundId: RAIN.id })
    expect(host.page.deviceChannel).toBe('sound')
    expect(host.page.selectedId).toBe(painted[1].strokeId)
    expect(host.page.brush).toBeNull()
  })

  it('shows a sound that has no strokes by making it the brush', async () => {
    const host = createTestHost({ library: [RAIN, SEA] })
    await ok(host, 'show_channel', { channel: 'sound', soundId: SEA.id })
    expect(host.page.deviceChannel).toBe('sound')
    expect(host.page.brush).toEqual(SEA)
    expect(host.page.selectedId).toBeNull()
  })

  it('leaves the selection and the brush alone when the strip already shows that sound', async () => {
    const host = createTestHost({ library: [RAIN, SEA] })
    host.page.activeSound = { sampleId: RAIN.id, name: 'Rain', colour: null }
    expect(await ok(host, 'show_channel', { channel: 'sound', soundId: RAIN.id })).toEqual({
      channelShown: 'sound',
      soundShown: { soundId: RAIN.id, name: 'Rain' },
    })
    expect(host.page.brush).toBeNull()
    expect(host.page.selectedId).toBeNull()
  })

  it('leaves the selection alone for a sound merged into the channel the strip already shows', async () => {
    const host = createTestHost({ library: [RAIN, SEA] })
    const { painted } = await ok(host, 'add_strokes', {
      strokes: [
        { soundId: SEA.id, startSec: 0 },
        { soundId: RAIN.id, startSec: 4 },
        { soundId: RAIN.id, startSec: 8 },
      ],
    })
    host.arrangement.mergeChannel(RAIN.id, SEA.id)
    // The rain's second stroke is in hand: the strip shows the channel the rain plays through, named after the sea.
    host.page.selectedId = painted[2].strokeId
    host.page.activeSound = { sampleId: SEA.id, name: 'Sea', colour: null }
    expect(await ok(host, 'show_channel', { channel: 'sound', soundId: RAIN.id })).toEqual({
      channelShown: 'sound',
      soundShown: { soundId: SEA.id, name: 'Sea' },
    })
    expect(host.page.selectedId).toBe(painted[2].strokeId)
    expect(host.page.brush).toBeNull()
  })

  it('refuses a sound there is not, and changes nothing', async () => {
    const host = createTestHost({ library: [RAIN] })
    expect(await refused(host, 'show_channel', { channel: 'sound', soundId: 99 })).toBe(
      'There is no sound 99. Call list_sounds for the ids there are.',
    )
    expect(host.page.deviceChannel).toBe('instrument')
    // A soundId means nothing for another channel.
    await ok(host, 'show_channel', { channel: 'master', soundId: RAIN.id })
    expect(host.page.deviceChannel).toBe('master')
    expect(host.page.brush).toBeNull()
  })
})

describe('open_device_window', () => {
  it('says the app\'s own devices have no window, naming the device as the lists do', async () => {
    const { host } = await audioHost()
    const noWindow = (deviceId: string) =>
      `"${deviceId}" has no window of its own: its knobs are on its panel in the bottom bar. Only hosted plug-ins (desktop app) have one.`
    expect(await refused(host, 'open_device_window', { channel: 'instrument' })).toBe(noWindow('sine'))
    await ok(host, 'set_instrument', { deviceId: 'string-machine' })
    expect(await refused(host, 'open_device_window', { channel: 'instrument' })).toBe(noWindow('string-machine'))
    await fill(host, { channel: 'master' }, 'tape-echo')
    expect(await refused(host, 'open_device_window', { channel: 'master', index: 0 })).toBe(noWindow('tape-echo'))
  })

  it('needs to know which effect, and refuses a place the chain does not have', async () => {
    const { host } = await audioHost()
    expect(await refused(host, 'open_device_window', { channel: 'master' })).toBe(
      'Give index: which effect of the chain (see get_channel).',
    )
    expect(await refused(host, 'open_device_window', { channel: 'master', index: 0 })).toBe(
      'That channel has no effects.',
    )
    expect(await refused(host, 'open_device_window', { channel: 'sound', index: 0 })).toBe(
      'The "sound" channel needs a soundId: which sound\'s strokes?',
    )
  })

  it('opens and closes the window of a device that has one', async () => {
    const { host, engine, context } = await audioHost()
    const plugins = registerStandIn(engine, context, {
      id: 'native:test-verb',
      name: 'Test Verb',
      kind: 'native',
      category: 'plugin',
      description: 'A plug-in the host found.',
      version: 1,
      params: { mix: { min: 0, max: 1, default: 0.5 } },
    })
    await ok(host, 'add_effect', { channel: 'input', deviceId: 'native:test-verb', params: { mix: 0.25 } })
    const calls: string[] = []
    Object.assign(plugins[0].device, {
      openEditor: async () => void calls.push('open'),
      closeEditor: async () => void calls.push('close'),
    })

    expect((await ok(host, 'get_channel', { channel: 'input' })).effects).toEqual([
      { index: 0, deviceId: 'native:test-verb', name: 'Test Verb', bypass: false, params: { mix: 0.25 }, hasOwnWindow: true },
    ])
    expect(await ok(host, 'open_device_window', { channel: 'input', index: 0 })).toEqual({
      deviceId: 'native:test-verb',
      window: 'open',
    })
    expect(await ok(host, 'open_device_window', { channel: 'input', index: 0, open: true })).toMatchObject({ window: 'open' })
    expect(await ok(host, 'open_device_window', { channel: 'input', index: 0, open: false })).toEqual({
      deviceId: 'native:test-verb',
      window: 'closed',
    })
    expect(calls).toEqual(['open', 'open', 'close'])
  })
})

describe('the knobs of a hosted plug-in', () => {
  it('are turned as the tools say: by add_effect, update_effect and replace_effect', async () => {
    const { host, engine, context } = await audioHost()
    registerPlugin(engine, context)
    const on = await ok(host, 'add_effect', { channel: 'input', deviceId: 'native:test-verb', params: { mix: 0.25 } })
    expect(on.effects[0].params).toEqual({ mix: 0.25, size: 0.5 })
    const turned = await ok(host, 'update_effect', { channel: 'input', index: 0, params: { size: 0.8 } })
    expect(turned.effects[0].params).toEqual({ mix: 0.25, size: 0.8 })
    const swapped = await ok(host, 'replace_effect', { channel: 'input', index: 0, deviceId: 'native:test-verb', params: { size: 0.1 } })
    expect(swapped.effects[0].params).toEqual({ mix: 0.5, size: 0.1 })
    // One of the app's own effects is still held to the knobs it has.
    expect(await refused(host, 'add_effect', { channel: 'input', deviceId: 'tape-echo', params: { size: 0.8 } })).toMatch(
      /^params.size "tape-echo" has no parameter "size"/,
    )
  })

  it('are held to the names and ranges the loaded plug-in has, once it is on a channel', async () => {
    const { host, engine, context } = await audioHost()
    registerPlugin(engine, context)
    await ok(host, 'add_effect', { channel: 'input', deviceId: 'native:test-verb', params: { mix: 0.25 } })
    const errors = vi.spyOn(console, 'error')
    expect(await refused(host, 'update_effect', { channel: 'input', index: 0, params: { wet: 0.3 } })).toBe(
      'params.wet "native:test-verb" has no parameter "wet"; it has mix, size. See get_channel.',
    )
    expect(await refused(host, 'update_effect', { channel: 'input', index: 0, params: { size: 1.5, constructor: 1 } })).toBe(
      'params.size 1.5 is outside 0..1; params.constructor "native:test-verb" has no parameter "constructor"; it has mix, size. See get_channel.',
    )
    // Nothing was written: the piece is as the add left it, and the next edit reaches the plug-in.
    expect(findTrack(engine.arbiter.score, INPUT_TRACK)!.strip.inserts.at(-1)!.params).toEqual({ mix: 0.25 })
    const turned = await ok(host, 'update_effect', { channel: 'input', index: 0, params: { size: 0.8 }, bypass: true })
    expect(turned.effects[0]).toMatchObject({ bypass: true, params: { mix: 0.25, size: 0.8 } })
    expect(errors).not.toHaveBeenCalled()
    errors.mockRestore()
  })

  it('are the instrument\'s too: set_instrument_params takes the ones the loaded plug-in has', async () => {
    const { host, engine, context } = await audioHost()
    registerPlugin(engine, context, { id: 'native:test-keys', category: 'instrument' })
    await ok(host, 'set_instrument', { deviceId: 'native:test-keys' })
    const errors = vi.spyOn(console, 'error')
    expect(await refused(host, 'set_instrument_params', { params: { wet: 0.3, mix: -1 } })).toBe(
      'params.wet "native:test-keys" has no parameter "wet"; it has mix, size; params.mix -1 is outside 0..1. See get_channel.',
    )
    const turned = await ok(host, 'set_instrument_params', { params: { mix: 0.25 } })
    expect(turned.instrument).toEqual({ deviceId: 'native:test-keys', params: { mix: 0.25, size: 0.5 } })
    expect(errors).not.toHaveBeenCalled()
    errors.mockRestore()
  })

  it('are not there to turn on a plug-in that did not load: its stand-in keeps the settings it came with', async () => {
    const { host, engine } = await audioHost()
    engine.engine.devices.register(missingNativeDescriptor('native:gone', 'Gone'))
    host.made.saveEffectPreset({ name: 'Far', deviceId: 'native:gone', deviceVersion: 1, params: { mix: 0.25 } })
    await ok(host, 'add_effect', { channel: 'input', deviceId: 'native:gone', params: { mix: 0.5 } })
    const notLoaded =
      '"native:gone" is not loaded here, so its parameters cannot be set. This plug-in is not available here. Its sound passes through unchanged and its settings are kept.'
    expect(await refused(host, 'update_effect', { channel: 'input', index: 0, params: { mix: 0.3 } })).toBe(notLoaded)
    expect(await refused(host, 'update_effect', { channel: 'input', index: 0, preset: 'Far' })).toBe(notLoaded)
    expect(findTrack(engine.arbiter.score, INPUT_TRACK)!.strip.inserts.at(-1)!.params).toEqual({ mix: 0.5 })
    // Switching it off and on is still the chain's to do.
    const off = await ok(host, 'update_effect', { channel: 'input', index: 0, bypass: true })
    expect(off.effects[0].bypass).toBe(true)
  })

  it('cannot be named as what every object answers to, where the plug-in is not made yet', async () => {
    const { host, engine, context } = await audioHost()
    registerPlugin(engine, context)
    await fill(host, { channel: 'input' }, 'tape-echo')
    const unsafe = (name: string) => `params.${name} "${name}" is not a name a parameter can have. See get_device.`
    expect(await refused(host, 'add_effect', { channel: 'input', deviceId: 'native:test-verb', params: { constructor: 1 } })).toBe(
      unsafe('constructor'),
    )
    expect(
      await refused(host, 'add_effect', { channel: 'input', deviceId: 'native:test-verb', params: JSON.parse('{"__proto__":1}') }),
    ).toBe(unsafe('__proto__'))
    expect(
      await refused(host, 'replace_effect', { channel: 'input', index: 0, deviceId: 'native:test-verb', params: { toString: 1 } }),
    ).toBe(unsafe('toString'))
    expect(await chainOf(host, { channel: 'input' })).toEqual(['tape-echo'])
    // Any other name is the plug-in's to know: it is made with the ones it has.
    const on = await ok(host, 'add_effect', { channel: 'input', deviceId: 'native:test-verb', params: { wet: 0.3, mix: 0.25 } })
    expect(on.effects[1].params).toEqual({ mix: 0.25, size: 0.5 })
  })
})

describe('the plug-in tools with a plug-in host', () => {
  const STUCK = '/plugins/Stuck.vst3'
  const UNIT = 'AudioUnit:Effects/aufx,Pure,UADx'

  /** A test host with the library's fake plug-in host behind it, already connected. */
  async function pluginRig() {
    const fake = new FakePluginHost({ crashed: [STUCK, UNIT] })
    const plugins = new PluginHost({
      address: FAKE_HOST_ADDRESS,
      folders: null,
      connect: (address: NativeHostAddress) =>
        NativeHostClient.connect(address, { createSocket: fake.createSocket }),
    })
    await plugins.open()
    return { fake, plugins, host: createTestHost({ plugins }) }
  }

  it('get_plugins names what was left out, with the file a retry takes', async () => {
    const { host } = await pluginRig()
    const seen = await ok(host, 'get_plugins')
    expect(seen.available).toBe(true)
    expect(seen.couldNotLoad).toEqual([])
    expect(seen.leftOut).toEqual([
      { name: 'Stuck', file: STUCK },
      { name: 'aufx,Pure,UADx', file: UNIT },
    ])
  })

  it('get_plugins says why a file could not be loaded, where the scan could tell', async () => {
    const fake = new FakePluginHost({ failed: ['/plugins/Old.vst3'] })
    const plugins = new PluginHost({
      address: FAKE_HOST_ADDRESS,
      folders: null,
      connect: (address: NativeHostAddress) =>
        NativeHostClient.connect(address, { createSocket: fake.createSocket }),
    })
    await plugins.open()
    const seen = await ok(createTestHost({ plugins }), 'get_plugins')
    expect(seen.couldNotLoad).toEqual([
      { name: 'Old', file: '/plugins/Old.vst3', why: FAKE_BROKEN_REASON },
    ])
  })

  it('stop_plugin_scan ends a scan that is running, and says so when none is', async () => {
    const idle = await pluginRig()
    const nothing = await ok(idle.host, 'stop_plugin_scan')
    expect(nothing.stopped).toBe(false)
    expect(idle.fake.calls('stopScan')).toHaveLength(0)

    const fake = new FakePluginHost({ holdScans: true })
    const plugins = new PluginHost({
      address: FAKE_HOST_ADDRESS,
      folders: null,
      connect: (address: NativeHostAddress) =>
        NativeHostClient.connect(address, { createSocket: fake.createSocket }),
    })
    await plugins.open()
    const host = createTestHost({ plugins })
    void plugins.scan()
    await vi.waitFor(() => expect(fake.calls('scan')).toHaveLength(1))
    expect((await ok(host, 'get_plugins')).status).toBe('scanning')

    const after = await ok(host, 'stop_plugin_scan')
    expect(after.stopped).toBe(true)
    expect(after.status).toBe('ready')
    expect(after.scanStopped).toBe(true)
    expect(fake.calls('stopScan')).toHaveLength(1)
  })

  it('scan_plugins with retry gives the named ones another go, by name or by file', async () => {
    const { host, fake } = await pluginRig()
    const after = await ok(host, 'scan_plugins', { retry: ['stuck'] })
    expect(fake.calls('scan').map((call) => call.params)).toEqual([{ rescan: false, retry: [STUCK] }])
    expect(after.leftOut).toEqual([{ name: 'aufx,Pure,UADx', file: UNIT }])

    await ok(host, 'scan_plugins', { retry: [UNIT] })
    expect(fake.calls('scan').at(-1)?.params).toEqual({ rescan: false, retry: [UNIT] })

    // One that is not left out is refused, and nothing is scanned for it.
    expect(await refused(host, 'scan_plugins', { retry: ['Valhalla'] })).toBe(
      '"Valhalla" is not among the plug-ins that could not be loaded or were left out.',
    )
    expect(fake.calls('scan')).toHaveLength(2)

    // With fresh, everything is tried again anyway.
    await ok(host, 'scan_plugins', { fresh: true, retry: ['Valhalla'] })
    expect(fake.calls('scan').at(-1)?.params).toEqual({ rescan: true })
  })
})

describe('the plug-in tools where there is no plug-in host', () => {
  it('get_plugins says there is none, and why', async () => {
    expect(await ok(createTestHost(), 'get_plugins')).toEqual({ available: false, note: NO_PLUGIN_HOST })
    const { host } = await audioHost()
    expect(await ok(host, 'get_plugins')).toEqual({ available: false, note: NO_PLUGIN_HOST })
  })

  it('scan_plugins and set_plugin_buffer are refused with the same reason', async () => {
    const host = createTestHost()
    expect(await refused(host, 'scan_plugins')).toBe(NO_PLUGIN_HOST)
    expect(await refused(host, 'scan_plugins', { fresh: true })).toBe(NO_PLUGIN_HOST)
    expect(await refused(host, 'set_plugin_buffer', { buffer: 512 })).toBe(NO_PLUGIN_HOST)
    expect(await refused(host, 'set_plugin_buffer', { buffer: 'auto' })).toBe(NO_PLUGIN_HOST)
  })

  it('still checks the arguments first', async () => {
    const host = createTestHost()
    expect(await refused(host, 'set_plugin_buffer', { buffer: 300 })).toBe(
      'Those arguments do not fit set_plugin_buffer: buffer expected one of "auto", 256, 512, 1024, 2048, got 300.',
    )
    expect(await refused(host, 'set_plugin_buffer')).toBe(
      'Those arguments do not fit set_plugin_buffer: buffer is required.',
    )
    expect(await refused(host, 'scan_plugins', { fresh: 'yes' })).toBe(
      'Those arguments do not fit scan_plugins: fresh expected boolean, got string.',
    )
  })
})

describe('a device the engine cannot make', () => {
  /** In the registry, with a descriptor that checks out, and no way to build it here. */
  function breakDevice(engine: LiveEngine, deviceId: string) {
    engine.engine.devices.register(
      {
        ...engine.engine.devices.describe(deviceId),
        create: () => {
          throw new Error('The module did not load.')
        },
      },
      { replace: true },
    )
  }

  it.each(['master', 'instrument', 'input'] as const)('is not reported as added to the %s, and undo takes it out of the arrangement', async (channel) => {
    const { host, engine } = await audioHost()
    const before = (await ok(host, 'get_channel', { channel })).effects.length
    breakDevice(engine, 'chorus')
    // The engine says so on the console, and only there.
    const silenced = [vi.spyOn(console, 'error'), vi.spyOn(console, 'warn')].map((spy) =>
      spy.mockImplementation(() => {}),
    )
    expect(await refused(host, 'add_effect', { channel, deviceId: 'chorus' })).toBe(
      '"chorus" could not be loaded here, so it makes no sound. It is written in the arrangement all the same: undo takes it out.',
    )
    for (const spy of silenced) spy.mockRestore()
    expect((await ok(host, 'get_channel', { channel })).effects).toHaveLength(before)
    await ok(host, 'undo')
    expect(host.arrangement.snapshot.canUndo).toBe(false)
  })

  /** The person's undo, landing while the engine is making what the tool wrote. */
  function undoneWhileMade(engine: LiveEngine) {
    const rendered = engine.whenRendered.bind(engine)
    const apply = engine.arbiter.apply.bind(engine.arbiter)
    let written = false
    vi.spyOn(engine.arbiter, 'apply').mockImplementation((...args) => {
      written = true
      return apply(...args)
    })
    vi.spyOn(engine, 'whenRendered').mockImplementation(() => {
      // Once: the undo waits for the engine too.
      const now = written
      written = false
      if (now) engine.document.undo()
      return rendered()
    })
  }

  it('is not said of an effect the person undid while it was being made', async () => {
    const { host, engine } = await audioHost()
    undoneWhileMade(engine)
    expect(await refused(host, 'add_effect', { channel: 'instrument', deviceId: 'chorus' })).toBe(
      '"chorus" was undone or taken out while it was being made: it is not in the chain, and there is nothing of it to undo.',
    )
    expect(host.arrangement.snapshot.canUndo).toBe(false)
  })

  it('is not said of a swap the person undid while the new effect was being made', async () => {
    const { host, engine } = await audioHost()
    await ok(host, 'add_effect', { channel: 'instrument', deviceId: 'chorus' })
    undoneWhileMade(engine)
    expect(await refused(host, 'replace_effect', { channel: 'instrument', index: 0, deviceId: 'tape-echo' })).toBe(
      '"tape-echo" was undone or taken out while it was being made: it is not in the chain, and there is nothing of it to undo.',
    )
    expect((await ok(host, 'get_channel', { channel: 'instrument' })).effects.map((effect: Result) => effect.deviceId)).toEqual(['chorus'])
  })

  /** The person's own edit of the chain, landing while the engine is making what the tool wrote. */
  function editedWhileMade(engine: LiveEngine, edit: () => void) {
    const rendered = engine.whenRendered.bind(engine)
    const apply = engine.arbiter.apply.bind(engine.arbiter)
    let written = false
    vi.spyOn(engine.arbiter, 'apply').mockImplementation((...args) => {
      written = true
      return apply(...args)
    })
    vi.spyOn(engine, 'whenRendered').mockImplementation(() => {
      const now = written
      written = false
      if (now) edit()
      return rendered()
    })
  }

  const scored = (engine: LiveEngine) => findTrack(engine.arbiter.score, SYNTH_TRACK)!.strip.inserts

  it('is not said of an effect that loaded while another was taken off the chain', async () => {
    const { host, engine } = await audioHost()
    await ok(host, 'add_effect', { channel: 'instrument', deviceId: 'chorus' })
    const [chorus] = scored(engine)
    editedWhileMade(engine, () => engine.document.apply({ type: 'device.remove', id: chorus.id }, { author: LOCAL_AUTHOR }))
    // The chain is as long after as before: the one that was added is in it all the same.
    const on = await ok(host, 'add_effect', { channel: 'instrument', deviceId: 'tape-echo' })
    expect(deviceIds(on)).toEqual(['tape-echo'])
  })

  it('is not said of a swap that loaded while an effect in front of it was taken off', async () => {
    const { host, engine } = await audioHost()
    await fill(host, { channel: 'instrument' }, 'chorus', 'stereo-widener')
    const [chorus] = scored(engine)
    editedWhileMade(engine, () => engine.document.apply({ type: 'device.remove', id: chorus.id }, { author: LOCAL_AUTHOR }))
    // The new effect stands one place further to the front than the one it was swapped for.
    const swapped = await ok(host, 'replace_effect', { channel: 'instrument', index: 1, deviceId: 'tape-echo' })
    expect(swapped.replaced).toBe('stereo-widener')
    expect(deviceIds(swapped)).toEqual(['tape-echo'])
  })
})
