// The mixer strip's tools: which device and which settings each channel gets,
// where in the chain it lands, and that switching one is an edit of the
// arrangement on the keys, a sound and the master and of the graph on the mic.

import { afterEach, describe, expect, it } from 'vitest'

import { AGENT_AUTHOR, LOCAL_AUTHOR, findStripHost, patchDeviceParams } from '@kieranklaassen/live-mix'
import { STOCK_WASM_DEVICES } from '@kieranklaassen/live-mix/dsp'

import { createAudioTestHost, standIn, type StandIn } from '@/agent/testing-engine'
import { createSampleRegion } from '@/pages/live/timeline-model'

import { INPUT_TRACK, MASTER_REVERB_DEVICE, SYNTH_TRACK, masterLimiterOf } from './arrangement-score'
import { desksHere } from './desks'
import { FACTORY_SAMPLES, isBassSound, type FactorySample } from './factory-sounds'
import { brushTrackName, type EffectChannel, type LiveEngine } from './live-engine'
import {
  STRIP_TOOLS,
  findStripTool,
  setStripTool,
  setStripTools,
  stripTool,
  stripToolPreset,
  stripToolStates,
  stripToolsFor,
} from './strip-tools'

const RAIN = { id: 7, name: 'Rain', url: '/rain.wav' }
const CHANNELS: readonly EffectChannel[] = ['instrument', 'sound', 'input', 'master']
const KINDS = ['texture', 'pad', 'drone', 'oneshot', 'melodic', 'beat', null] as const

const descriptor = (deviceId: string) => STOCK_WASM_DEVICES.find((device) => device.id === deviceId)!

const engines: LiveEngine[] = []

/**
 * An engine whose three tools, and a delay to stand among them, need no
 * module. Its master starts bare, with neither its plate nor its limiter, so
 * a test adds the limiter itself, as on a piece it was taken off; `limited`
 * is a piece as it starts: the plate, then the limiter.
 */
async function audio({ limited = false } = {}) {
  const made = await createAudioTestHost({ library: [RAIN], bareMaster: !limited })
  engines.push(made.engine)
  const standIns: Record<string, StandIn[]> = {}
  for (const id of [...STRIP_TOOLS.map((tool) => tool.deviceId), 'tape-echo']) {
    standIns[id] = standIn(made.engine, made.context, id)
  }
  return { ...made, standIns }
}

/** Gives the sound its track, as painting with it does. */
async function withTrack(made: Awaited<ReturnType<typeof audio>>) {
  made.host.ensureSound(RAIN.id, RAIN.name, RAIN.url)
  await made.engine.whenRendered()
}

afterEach(async () => {
  for (const engine of engines.splice(0)) await engine.close()
})

describe('the strip tools', () => {
  it('are an EQ and a compressor on every strip, and a limiter on the master alone', () => {
    expect(STRIP_TOOLS.map((tool) => [tool.id, tool.deviceId, tool.label])).toEqual([
      ['eq', 'ambient-eq', 'EQ'],
      ['comp', 'ambient-comp', 'Comp'],
      ['limit', 'ambient-limiter', 'Limit'],
    ])
    expect(stripToolsFor('master').map((tool) => tool.id)).toEqual(['eq', 'comp', 'limit'])
    for (const channel of ['instrument', 'sound', 'input'] as const) {
      expect(stripToolsFor(channel).map((tool) => tool.id)).toEqual(['eq', 'comp'])
    }
  })

  it('are devices the library ships, each reporting what it takes off', () => {
    for (const tool of STRIP_TOOLS) {
      expect(descriptor(tool.deviceId), tool.deviceId).toBeDefined()
      expect(descriptor(tool.deviceId).name).toBe(tool.name)
      expect(Object.keys(descriptor(tool.deviceId).meters ?? {}), tool.deviceId).toContain('reduction')
    }
  })

  it('start from a preset the device has, on every channel and for every kind of sound', () => {
    for (const tool of STRIP_TOOLS) {
      const presets = Object.keys(descriptor(tool.deviceId).presets ?? {})
      for (const channel of tool.channels ?? CHANNELS) {
        for (const kind of KINDS) {
          expect(presets, `${tool.id} on ${channel}`).toContain(stripToolPreset(tool.id, channel, kind))
        }
      }
    }
  })

  it('set a sound\'s EQ by its kind, and each fixed channel\'s by what it carries', () => {
    expect(KINDS.map((kind) => stripToolPreset('eq', 'sound', kind))).toEqual([
      'Texture',
      'Layer',
      'Drone',
      'Open',
      'Layer',
      'Open',
      'Layer',
    ])
    expect(CHANNELS.map((channel) => stripToolPreset('eq', channel))).toEqual(['Keys', 'Layer', 'Voice', 'Master'])
    expect(CHANNELS.map((channel) => stripToolPreset('comp', channel))).toEqual(['Keys', 'Level', 'Mic', 'Glue'])
    expect(stripToolPreset('limit', 'master')).toBe('Full level')
    // A drone's low cut stays under its fundamental; a texture's takes the rumble off.
    const lowCut = (preset: string) =>
      patchDeviceParams(descriptor('ambient-eq'), { deviceId: 'ambient-eq', preset }).lowCut
    expect(lowCut('Drone')).toBeLessThan(40)
    expect(lowCut('Texture')).toBeGreaterThan(100)
  })

  it('start the EQ of a sound written wholly in the bass where its weight is kept, not as a layer', () => {
    const lowCut = (preset: string) =>
      patchDeviceParams(descriptor('ambient-eq'), { deviceId: 'ambient-eq', preset }).lowCut
    // A bass line listed as melodic and a held bass tone listed as a pad: a layer's cut is over the notes they play.
    const lowestHz = (sample: FactorySample) => 440 * 2 ** ((Math.min(...sample.sound.phrase.notes.map((note) => note.note)) - 69) / 12)
    const basses = FACTORY_SAMPLES.filter((sample) => isBassSound(sample.id) && (sample.sound.kind === 'pad' || sample.sound.kind === 'melodic'))
    expect(basses.length).toBeGreaterThan(0)
    for (const sample of basses) {
      const { kind } = sample.sound
      expect(lowestHz(sample), sample.sound.id).toBeLessThan(lowCut('Layer') * 1.5)
      expect(stripToolPreset('eq', 'sound', kind), sample.sound.id).toBe('Layer')
      expect(stripToolPreset('eq', 'sound', kind, sample.id), sample.sound.id).toBe('Drone')
      expect(lowCut(stripToolPreset('eq', 'sound', kind, sample.id)), sample.sound.id).toBeLessThan(lowestHz(sample))
    }
    // Every other sound starts where its kind puts it, whichever sound it is; so does a bass on a kind that is not cut.
    for (const sample of FACTORY_SAMPLES) {
      if (isBassSound(sample.id) && (sample.sound.kind === 'pad' || sample.sound.kind === 'melodic')) continue
      expect(stripToolPreset('eq', 'sound', sample.sound.kind, sample.id), sample.sound.id).toBe(
        stripToolPreset('eq', 'sound', sample.sound.kind),
      )
    }
    // The other tools and the fixed channels take no notice of which sound it is.
    const [bass] = basses
    expect(stripToolPreset('comp', 'sound', bass.sound.kind, bass.id)).toBe('Level')
    expect(stripToolPreset('eq', 'instrument', null, bass.id)).toBe('Keys')
  })
})

describe('setStripTool on a painted sound', () => {
  const inScore = (engine: LiveEngine) =>
    findStripHost(engine.arbiter.score, brushTrackName(RAIN.id))!.strip.inserts.map((device) => device.deviceId)

  it('adds the tool to the arrangement with its settings written out, and the graph follows', async () => {
    const made = await audio()
    await withTrack(made)
    const { engine } = made
    expect(stripToolStates(engine, 'sound', RAIN.id)).toEqual({ eq: 'none', comp: 'none' })

    expect(await setStripTool(engine, { channel: 'sound', sampleId: RAIN.id, tool: 'eq', on: true, kind: 'drone' })).toBe(
      'changed',
    )
    expect(stripToolStates(engine, 'sound', RAIN.id)).toEqual({ eq: 'on', comp: 'none' })
    expect(engine.effectIds('sound', RAIN.id)).toEqual(['ambient-eq'])
    const scored = findStripHost(engine.arbiter.score, brushTrackName(RAIN.id))!.strip.inserts.at(-1)!
    expect(scored.preset).toBeUndefined()
    expect(scored.params).toEqual(
      patchDeviceParams(descriptor('ambient-eq'), { deviceId: 'ambient-eq', preset: 'Drone' }),
    )
    // The device in the graph was made with them.
    const device = findStripTool(engine.effectHost('sound', RAIN.id)!, stripTool('eq'))!
    expect(device.getParam('lowCut')).toBe(scored.params.lowCut)
  })

  it('goes in front of the strip of the desk the mix is on, the EQ ahead of the compressor', async () => {
    const made = await audio()
    await withTrack(made)
    const { engine, host } = made
    const [desk] = desksHere()
    standIn(engine, made.context, desk)
    host.arrangement.commit(
      [createSampleRegion({ sampleId: RAIN.id, name: RAIN.name, url: RAIN.url, startSec: 0, sourceDurationSec: 10 })],
      'Paint',
    )
    host.arrangement.setDesk(desk)
    await engine.whenRendered()
    const chain = () => findStripHost(engine.arbiter.score, brushTrackName(RAIN.id))!.strip.inserts.map((device) => device.deviceId)
    expect(chain().at(-1)).toBe(desk)
    await setStripTool(engine, { channel: 'sound', sampleId: RAIN.id, tool: 'comp', on: true })
    await setStripTool(engine, { channel: 'sound', sampleId: RAIN.id, tool: 'eq', on: true })
    expect(chain().slice(-3)).toEqual(['ambient-eq', 'ambient-comp', desk])
    // The strip is none of the channel's own effects.
    expect(engine.effectIds('sound', RAIN.id)).toEqual(['ambient-eq', 'ambient-comp'])
  })

  it('starts a bass line\'s EQ from Drone though its kind is melodic: which sound it is reaches the settings', async () => {
    const line = FACTORY_SAMPLES.find((sample) => isBassSound(sample.id) && sample.sound.kind === 'melodic')!
    const bell = FACTORY_SAMPLES.find((sample) => !isBassSound(sample.id) && sample.sound.kind === 'melodic')!
    const made = await audio()
    const { engine } = made
    const written = async (sample: FactorySample, tools: 'one' | 'several') => {
      made.host.ensureSound(sample.id, sample.name, sample.url)
      await engine.whenRendered()
      const asked = { channel: 'sound' as const, sampleId: sample.id, kind: sample.sound.kind }
      expect(
        tools === 'one'
          ? await setStripTool(engine, { ...asked, tool: 'eq', on: true })
          : await setStripTools(engine, { ...asked, tools: { eq: true, comp: true } }),
      ).toBe('changed')
      return findStripHost(engine.arbiter.score, brushTrackName(sample.id))!.strip.inserts.find(
        (device) => device.deviceId === 'ambient-eq',
      )!.params
    }
    const preset = (name: string) => patchDeviceParams(descriptor('ambient-eq'), { deviceId: 'ambient-eq', preset: name })
    expect(await written(line, 'one')).toEqual(preset('Drone'))
    expect(await written(bell, 'several')).toEqual(preset('Layer'))
    expect(preset('Drone').lowCut).toBeLessThan(preset('Layer').lowCut)
  })

  it('is one undo step, in the name of whoever switched it', async () => {
    const made = await audio()
    await withTrack(made)
    const { engine } = made
    await setStripTool(engine, { channel: 'sound', sampleId: RAIN.id, tool: 'comp', on: true, author: AGENT_AUTHOR })
    expect(engine.document.canUndo).toBe(true)
    engine.document.undo()
    await engine.whenRendered()
    expect(stripToolStates(engine, 'sound', RAIN.id)).toEqual({ eq: 'none', comp: 'none' })
    expect(engine.effectIds('sound', RAIN.id)).toEqual([])
  })

  it('switches off by bypassing, so the settings stay, and on again', async () => {
    const made = await audio()
    await withTrack(made)
    const { engine, standIns } = made
    const args = { channel: 'sound', sampleId: RAIN.id, tool: 'comp' } as const
    await setStripTool(engine, { ...args, on: true })
    expect(await setStripTool(engine, { ...args, on: true })).toBe('unchanged')

    expect(await setStripTool(engine, { ...args, on: false })).toBe('changed')
    expect(stripToolStates(engine, 'sound', RAIN.id).comp).toBe('off')
    expect(engine.effectIds('sound', RAIN.id)).toEqual(['ambient-comp'])
    expect(standIns['ambient-comp'].at(-1)!.device.bypass).toBe(true)
    expect(await setStripTool(engine, { ...args, on: false })).toBe('unchanged')

    expect(await setStripTool(engine, { ...args, on: true })).toBe('changed')
    expect(stripToolStates(engine, 'sound', RAIN.id).comp).toBe('on')
    // Never a second one.
    expect(inScore(engine).filter((id) => id === 'ambient-comp')).toHaveLength(1)
  })

  it('leaves alone a tool nobody asked for: off on a strip without it changes nothing', async () => {
    const made = await audio()
    await withTrack(made)
    expect(await setStripTool(made.engine, { channel: 'sound', sampleId: RAIN.id, tool: 'eq', on: false })).toBe(
      'unchanged',
    )
    expect(made.engine.effectIds('sound', RAIN.id)).toEqual([])
    expect(made.engine.document.canUndo).toBe(false)
  })

  it('puts the EQ in front of the compressor, and both after the sound\'s other effects', async () => {
    const made = await audio()
    await withTrack(made)
    const { engine } = made
    const owner = brushTrackName(RAIN.id)
    engine.arbiter.apply({
      type: 'device.add',
      owner,
      device: { id: 'tape-echo-1', deviceId: 'tape-echo', params: {}, bypass: false },
    })
    await setStripTool(engine, { channel: 'sound', sampleId: RAIN.id, tool: 'comp', on: true })
    await setStripTool(engine, { channel: 'sound', sampleId: RAIN.id, tool: 'eq', on: true })
    expect(engine.effectIds('sound', RAIN.id)).toEqual(['tape-echo', 'ambient-eq', 'ambient-comp'])
  })

  it('has no limiter, and no tools before the sound has a track', async () => {
    const made = await audio()
    const { engine } = made
    expect(await setStripTool(engine, { channel: 'sound', sampleId: RAIN.id, tool: 'eq', on: true })).toBe('unavailable')
    await withTrack(made)
    expect(await setStripTool(engine, { channel: 'sound', sampleId: RAIN.id, tool: 'limit', on: true })).toBe(
      'unavailable',
    )
    expect(engine.effectIds('sound', RAIN.id)).toEqual([])
  })

  it('is not made while the person holds the device, nor when they let go', async () => {
    const made = await audio()
    await withTrack(made)
    const { engine } = made
    const args = { channel: 'sound', sampleId: RAIN.id, tool: 'eq' } as const
    await setStripTool(engine, { ...args, on: true })
    const scored = findStripHost(engine.arbiter.score, brushTrackName(RAIN.id))!.strip.inserts.at(-1)!
    const knob = { kind: 'device', device: scored.id, param: 'clear' } as const
    engine.arbiter.touch(knob, LOCAL_AUTHOR)
    expect(await setStripTool(engine, { ...args, on: false, author: AGENT_AUTHOR })).toBe('held')
    engine.arbiter.release(knob, LOCAL_AUTHOR)
    await engine.whenRendered()
    expect(stripToolStates(engine, 'sound', RAIN.id).eq).toBe('on')
  })
})

describe('setStripTools: several tools in one call', () => {
  it('is one edit of the arrangement: one undo takes all of them back', async () => {
    const made = await audio()
    await withTrack(made)
    const { engine } = made
    const owner = brushTrackName(RAIN.id)
    engine.arbiter.apply({
      type: 'device.add',
      owner,
      device: { id: 'tape-echo-1', deviceId: 'tape-echo', params: {}, bypass: false },
    })
    engine.arbiter.endGesture()
    expect(
      await setStripTools(engine, { channel: 'sound', sampleId: RAIN.id, tools: { comp: true, eq: true } }),
    ).toBe('changed')
    expect(engine.effectIds('sound', RAIN.id)).toEqual(['tape-echo', 'ambient-eq', 'ambient-comp'])
    engine.document.undo()
    await engine.whenRendered()
    expect(engine.effectIds('sound', RAIN.id)).toEqual(['tape-echo'])
  })

  it('puts a new tool in its place among the ones already there, and switches those in the same edit', async () => {
    const { engine } = await audio()
    await setStripTools(engine, { channel: 'master', tools: { eq: true, limit: true } })
    expect(await setStripTools(engine, { channel: 'master', tools: { eq: false, comp: true } })).toBe('changed')
    expect(engine.effectIds('master')).toEqual(['ambient-eq', 'ambient-comp', 'ambient-limiter'])
    expect(stripToolStates(engine, 'master')).toEqual({ eq: 'off', comp: 'on', limit: 'on' })
    engine.document.undo()
    await engine.whenRendered()
    expect(engine.effectIds('master')).toEqual(['ambient-eq', 'ambient-limiter'])
    expect(stripToolStates(engine, 'master')).toEqual({ eq: 'on', comp: 'none', limit: 'on' })
    expect(await setStripTools(engine, { channel: 'master', tools: { eq: true, limit: true } })).toBe('unchanged')
  })

  it('adds two in front of one already there, each in signal order', async () => {
    const { engine } = await audio()
    await setStripTools(engine, { channel: 'master', tools: { limit: true } })
    expect(await setStripTools(engine, { channel: 'master', tools: { eq: true, comp: true } })).toBe('changed')
    expect(engine.effectIds('master')).toEqual(['ambient-eq', 'ambient-comp', 'ambient-limiter'])
    expect(engine.arbiter.score.master.inserts.map((device) => device.deviceId)).toEqual([
      'ambient-eq',
      'ambient-comp',
      'ambient-limiter',
    ])
  })

  it('changes nothing when the person holds one of the tools: the others are not switched either', async () => {
    const made = await audio()
    await withTrack(made)
    const { engine } = made
    await setStripTool(engine, { channel: 'sound', sampleId: RAIN.id, tool: 'eq', on: true })
    const scored = findStripHost(engine.arbiter.score, brushTrackName(RAIN.id))!.strip.inserts.at(-1)!
    const knob = { kind: 'device', device: scored.id, param: 'clear' } as const
    engine.arbiter.touch(knob, LOCAL_AUTHOR)
    expect(
      await setStripTools(engine, {
        channel: 'sound',
        sampleId: RAIN.id,
        tools: { comp: true, eq: false },
        author: AGENT_AUTHOR,
      }),
    ).toBe('held')
    engine.arbiter.release(knob, LOCAL_AUTHOR)
    await engine.whenRendered()
    expect(stripToolStates(engine, 'sound', RAIN.id)).toEqual({ eq: 'on', comp: 'none' })
    expect(engine.effectIds('sound', RAIN.id)).toEqual(['ambient-eq'])
  })

  it('changes nothing when one of the tools is not for that channel or cannot be made', async () => {
    const made = await audio()
    await withTrack(made)
    const { engine } = made
    expect(
      await setStripTools(engine, { channel: 'sound', sampleId: RAIN.id, tools: { eq: true, limit: true } }),
    ).toBe('unavailable')
    expect(await setStripTools(engine, { channel: 'instrument', tools: { eq: true, limit: true } })).toBe('unavailable')
    expect(engine.effectIds('sound', RAIN.id)).toEqual([])
    expect(engine.effectIds('instrument')).toEqual([])
    expect(engine.document.canUndo).toBe(false)
  })

  it('says so when a tool it wrote into the arrangement could not be made, and undo takes it out', async () => {
    const made = await audio()
    const { engine } = made
    const comp = stripTool('comp')
    engine.engine.devices.register(
      { ...engine.engine.devices.describe(comp.deviceId), create: () => Promise.reject(new Error('the module did not load')) },
      { replace: true },
    )
    // The engine logs the device it could not make; the caller is the one who can tell the person.
    await expect(setStripTools(engine, { channel: 'master', tools: { comp: true } })).rejects.toThrow(
      `${comp.name} could not be loaded here, so it makes no sound. Undo takes it out of the piece.`,
    )
    expect(engine.effectIds('master')).toEqual([])
    expect(engine.document.canUndo).toBe(true)
    engine.document.undo()
    await engine.whenRendered()
    expect(stripToolStates(engine, 'master').comp).toBe('none')
  })

  it('on the keys makes every device first, then adds them in order', async () => {
    const { engine, standIns } = await audio()
    expect(await setStripTools(engine, { channel: 'instrument', tools: { comp: true, eq: true } })).toBe('changed')
    expect(engine.effectIds('instrument')).toEqual(['ambient-eq', 'ambient-comp'])
    expect(await setStripTools(engine, { channel: 'instrument', tools: { comp: false, eq: true } })).toBe('changed')
    expect(stripToolStates(engine, 'instrument')).toEqual({ eq: 'on', comp: 'off' })
    expect(standIns['ambient-eq']).toHaveLength(1)
    expect(standIns['ambient-comp']).toHaveLength(1)
  })
})

describe('setStripTool on the master', () => {
  it('finds the limiter a piece starts with on, and switches that one off and on: never a second', async () => {
    const { engine } = await audio({ limited: true })
    expect(stripToolStates(engine, 'master')).toEqual({ eq: 'none', comp: 'none', limit: 'on' })
    const limiter = findStripTool(engine.effectHost('master')!, stripTool('limit'))!
    // Set as the cell would set it: the device's own Full level, with nothing pushed into it by hand.
    const preset = patchDeviceParams(descriptor('ambient-limiter'), {
      deviceId: 'ambient-limiter',
      preset: stripToolPreset('limit', 'master'),
    })
    // It is the last thing on the master, behind the plate.
    expect(engine.arbiter.score.master.inserts.map((device) => device.deviceId)).toEqual([
      MASTER_REVERB_DEVICE,
      'ambient-limiter',
    ])
    expect(engine.arbiter.score.master.inserts[1].params).toEqual(preset)
    expect(['gain', 'ceiling', 'autoGain'].map((name) => limiter.getParam(name))).toEqual([0, expect.closeTo(-0.3, 5), 12])

    expect(await setStripTool(engine, { channel: 'master', tool: 'limit', on: true })).toBe('unchanged')
    expect(engine.document.canUndo).toBe(false)
    expect(await setStripTool(engine, { channel: 'master', tool: 'limit', on: false })).toBe('changed')
    expect(stripToolStates(engine, 'master').limit).toBe('off')
    expect(limiter.bypass).toBe(true)
    expect(await setStripTool(engine, { channel: 'master', tool: 'limit', on: true })).toBe('changed')
    expect(limiter.bypass).toBe(false)
    // The EQ and the compressor go in front of it, behind the plate.
    await setStripTools(engine, { channel: 'master', tools: { comp: true, eq: true } })
    expect(engine.effectIds('master')).toEqual([MASTER_REVERB_DEVICE, 'ambient-eq', 'ambient-comp', 'ambient-limiter'])
    expect(findStripTool(engine.effectHost('master')!, stripTool('limit'))).toBe(limiter)
  })

  it('stands for the limiter the mix leaves through when a second is put in front of it', async () => {
    const { engine } = await audio({ limited: true })
    const own = findStripTool(engine.effectHost('master')!, stripTool('limit'))!
    // In front of the one the piece starts with, behind the plate.
    engine.arbiter.apply({
      type: 'device.add',
      owner: 'master',
      device: { id: 'ambient-limiter-2', deviceId: 'ambient-limiter', params: {}, bypass: true },
      index: 1,
    })
    await engine.whenRendered()
    expect(engine.effectIds('master')).toEqual([MASTER_REVERB_DEVICE, 'ambient-limiter', 'ambient-limiter'])
    // The one in front is switched off; the cell says what the last one is, and switches that one.
    expect(findStripTool(engine.effectHost('master')!, stripTool('limit'))).toBe(own)
    expect(stripToolStates(engine, 'master').limit).toBe('on')
    expect(await setStripTool(engine, { channel: 'master', tool: 'limit', on: false })).toBe('changed')
    expect(own.bypass).toBe(true)
    // The plate is left on: only the limiters are off.
    expect(engine.arbiter.score.master.inserts.map((device) => device.bypass)).toEqual([false, true, true])
    expect(await setStripTool(engine, { channel: 'master', tool: 'limit', on: true })).toBe('changed')
    expect(engine.arbiter.score.master.inserts.map((device) => device.bypass)).toEqual([false, true, false])
  })

  it('keeps the limiter last and the plate first', async () => {
    // A piece whose limiter was taken off: the plate is all its master has.
    const { engine } = await audio({ limited: true })
    engine.document.apply({ type: 'device.remove', id: masterLimiterOf(engine.arbiter.score)!.id }, { history: false })
    await engine.whenRendered()
    const plate = engine.masterPlate()!
    expect(engine.engine.master.inserts).toEqual([plate, engine.vibeStage, engine.toneStage])
    await setStripTool(engine, { channel: 'master', tool: 'limit', on: true })
    await setStripTool(engine, { channel: 'master', tool: 'eq', on: true })
    await setStripTool(engine, { channel: 'master', tool: 'comp', on: true })
    expect(engine.effectIds('master')).toEqual([MASTER_REVERB_DEVICE, 'ambient-eq', 'ambient-comp', 'ambient-limiter'])
    // The plate is the one that was there, with the engine's two stages still right behind it and the tools after those.
    const [, eq, comp, limiter] = engine.masterEffects.inserts
    expect(engine.masterEffects.inserts).toHaveLength(4)
    expect(engine.engine.master.inserts).toEqual([plate, engine.vibeStage, engine.toneStage, eq, comp, limiter])
    expect(stripToolStates(engine, 'master')).toEqual({ eq: 'on', comp: 'on', limit: 'on' })
    expect(engine.arbiter.score.master.inserts.map((device) => device.deviceId)).toEqual([
      MASTER_REVERB_DEVICE,
      'ambient-eq',
      'ambient-comp',
      'ambient-limiter',
    ])
  })

  it('sets them for a whole mix', async () => {
    const { engine } = await audio()
    await setStripTool(engine, { channel: 'master', tool: 'comp', on: true })
    const [scored] = engine.arbiter.score.master.inserts
    expect(scored.params).toEqual(
      patchDeviceParams(descriptor('ambient-comp'), { deviceId: 'ambient-comp', preset: 'Glue' }),
    )
  })
})

describe('setStripTool on the keys', () => {
  it('is an edit of the arrangement, as on a sound: in order, set for the keys, undone', async () => {
    const { engine } = await audio()
    const scored = () => findStripHost(engine.arbiter.score, SYNTH_TRACK)!.strip.inserts
    expect(await setStripTool(engine, { channel: 'instrument', tool: 'comp', on: true })).toBe('changed')
    expect(await setStripTool(engine, { channel: 'instrument', tool: 'eq', on: true })).toBe('changed')
    expect(scored().map((device) => device.deviceId)).toEqual(['ambient-eq', 'ambient-comp'])
    expect(engine.effectIds('instrument')).toEqual(['ambient-eq', 'ambient-comp'])
    expect(scored()[1].params).toEqual(
      patchDeviceParams(descriptor('ambient-comp'), { deviceId: 'ambient-comp', preset: 'Keys' }),
    )

    expect(await setStripTool(engine, { channel: 'instrument', tool: 'eq', on: false })).toBe('changed')
    expect(stripToolStates(engine, 'instrument')).toEqual({ eq: 'off', comp: 'on' })
    expect(scored().map((device) => device.deviceId)).toEqual(['ambient-eq', 'ambient-comp'])
    expect(await setStripTool(engine, { channel: 'instrument', tool: 'limit', on: true })).toBe('unavailable')

    engine.document.undo()
    engine.document.undo()
    await engine.whenRendered()
    expect(stripToolStates(engine, 'instrument')).toEqual({ eq: 'none', comp: 'on' })
    expect(engine.effectIds('instrument')).toEqual(['ambient-comp'])
  })
})

describe('setStripTool on the mic', () => {
  it('is an edit of the arrangement too: after the effects it has, set for a mic, undone', async () => {
    const { engine, standIns } = await audio()
    const scored = () => findStripHost(engine.arbiter.score, INPUT_TRACK)!.strip.inserts
    engine.document.apply({
      type: 'device.add',
      owner: INPUT_TRACK,
      device: { id: 'tape-echo-1', deviceId: 'tape-echo', params: {}, bypass: false },
    })
    await engine.whenRendered()
    expect(await setStripTool(engine, { channel: 'input', tool: 'comp', on: true })).toBe('changed')
    expect(await setStripTool(engine, { channel: 'input', tool: 'eq', on: true })).toBe('changed')
    expect(scored().map((device) => device.deviceId)).toEqual(['tape-echo', 'ambient-eq', 'ambient-comp'])
    expect(engine.effectIds('input')).toEqual(['tape-echo', 'ambient-eq', 'ambient-comp'])
    expect(stripToolStates(engine, 'input')).toEqual({ eq: 'on', comp: 'on' })

    expect(await setStripTool(engine, { channel: 'input', tool: 'eq', on: false })).toBe('changed')
    expect(stripToolStates(engine, 'input')).toEqual({ eq: 'off', comp: 'on' })
    expect(engine.effectIds('input')).toEqual(['tape-echo', 'ambient-eq', 'ambient-comp'])
    expect(await setStripTool(engine, { channel: 'input', tool: 'limit', on: true })).toBe('unavailable')

    // The mic's EQ and compressor start from Voice and Mic.
    const [micComp] = standIns['ambient-comp'].map((made) => made.device)
    expect(micComp.getParam('attack')).toBe(
      patchDeviceParams(descriptor('ambient-comp'), { deviceId: 'ambient-comp', preset: 'Mic' }).attack,
    )

    // Each switch is one undo step: the EQ off, then the EQ itself.
    engine.document.undo()
    engine.document.undo()
    await engine.whenRendered()
    expect(stripToolStates(engine, 'input')).toEqual({ eq: 'none', comp: 'on' })
    expect(engine.effectIds('input')).toEqual(['tape-echo', 'ambient-comp'])
  })

  it('makes one device when it is asked twice before the first is there', async () => {
    const { engine, standIns } = await audio()
    const [first, second] = await Promise.all([
      setStripTool(engine, { channel: 'input', tool: 'eq', on: true }),
      setStripTool(engine, { channel: 'input', tool: 'eq', on: true }),
    ])
    expect([first, second].sort()).toEqual(['changed', 'unchanged'])
    expect(engine.effectIds('input')).toEqual(['ambient-eq'])
    expect(standIns['ambient-eq']).toHaveLength(1)
  })
})
