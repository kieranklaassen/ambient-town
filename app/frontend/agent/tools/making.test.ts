// The making tools: the device lists, and making, changing and deleting a
// made sound. Without an engine the sound is rendered offline from the real
// device modules, as it is in a browser before audio has started; with one,
// its audio is kept as a sample too.

import { afterEach, describe, expect, it, vi } from 'vitest'

import type { PlanarAudio } from '@kieranklaassen/live-mix'
import { STOCK_WASM_DEVICES } from '@kieranklaassen/live-mix/dsp'

import { FACTORY_SAMPLES, isVariantSampleId } from '@/audio/factory-sounds'
import type { LiveEngine } from '@/audio/live-engine'
import { MADE_SAMPLE_ID_BASE, type MadeSound } from '@/audio/made-sounds'
import { renderJobKey } from '@/audio/render-jobs'
import { describeAudio, withLook } from '@/audio/sound-look'
import { MADE_LIBRARY_KEY } from '@/pages/live/made-library'
import { adoptMadeSounds } from '@/pages/live/saved-sessions'

import type { AgentHost } from '../host'
import { runTool } from '../run'
import { createTestHost, memoryStorage } from '../testing'
import { createAudioTestHost, registerStandIn } from '../testing-engine'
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

const FIRST = MADE_SAMPLE_ID_BASE
// The tape echo's presets by name, all of them, in the library's order.
const TAPE_ECHO_PRESETS = Object.keys(STOCK_WASM_DEVICES.find((device) => device.id === 'tape-echo')?.presets ?? {})
const SINE = { deviceId: 'sine' }
const NOTES = [
  { note: 60, atSec: 0, durSec: 1 },
  { note: 67, atSec: 0.5, durSec: 1 },
]
/** Two notes on the sine for two seconds: the sound most tests make. */
const TWO_SINES = { name: 'Two sines', durationSec: 2, instrument: SINE, notes: NOTES }

const RAIN = { id: 7, name: 'Rain', url: '/rain.wav' }

function tone(seconds: number, hz = 440): PlanarAudio {
  const channel = Float32Array.from({ length: Math.round(seconds * 48_000) }, (_, i) =>
    0.5 * Math.sin((2 * Math.PI * hz * i) / 48_000),
  )
  return { sampleRate: 48_000, channels: [channel] }
}

const engines: LiveEngine[] = []

/** A host whose audio runs, with the library sample "Rain" decoded: a second of tone. */
async function audioHost() {
  const made = await createAudioTestHost({ library: [RAIN] })
  engines.push(made.engine)
  await made.engine.adoptSample(RAIN.id, tone(1))
  return made
}

afterEach(async () => {
  for (const engine of engines.splice(0)) await engine.close()
})

describe('list_devices', () => {
  it('lists the sine and every device the library ships, each with what a caller picks it by', async () => {
    const host = createTestHost()
    const { total, devices } = await ok(host, 'list_devices')
    expect(total).toBe(1 + STOCK_WASM_DEVICES.length)
    expect(devices).toHaveLength(total)
    expect(devices[0]).toEqual({
      deviceId: 'sine',
      name: 'Sine',
      category: 'instrument',
      family: 'pad',
      description: 'Pure tones: the built-in sine voices.',
      fingers: true,
      parameters: 1,
      presets: [],
    })
    const ids = devices.map((device: Result) => device.deviceId)
    expect(new Set(ids).size).toBe(ids.length)
    expect(ids.slice(1)).toEqual(STOCK_WASM_DEVICES.map((device) => device.id))

    // Every instrument says its family, the group the picker lists it under; an effect has none.
    for (const device of devices) expect('family' in device, device.deviceId).toBe(device.category === 'instrument')
    const kits = await ok(host, 'list_devices', { family: 'drum' })
    expect(kits.devices.map((device: Result) => [device.deviceId, device.family])).toEqual([
      ['club-kit', 'drum'],
      ['drum-kit', 'drum'],
      ['glitch-kit', 'drum'],
      // No kit, and a drum all the same: one drum, tuned to the key.
      ['struck-filters', 'drum'],
    ])
    expect((await ok(host, 'list_devices', { family: 'drum', category: 'delay' })).total).toBe(0)
    // The family is taken by its group's name as well: "drums" is the same four, and their rows still say the id.
    expect((await ok(host, 'list_devices', { family: 'drums' })).devices).toEqual(kits.devices)
    expect((await ok(host, 'list_devices', { family: 'pads' })).devices).toEqual((await ok(host, 'list_devices', { family: 'pad' })).devices)
    expect(await refused(host, 'list_devices', { family: 'beat' })).toContain('family')

    const echo = devices.find((device: Result) => device.deviceId === 'tape-echo')
    expect(echo).toMatchObject({ name: 'Tape Echo', category: 'delay', parameters: 10 })
    expect(echo.description).toMatch(/^Tape delay/)
    expect(echo.presets).toEqual(TAPE_ECHO_PRESETS)
    expect(echo.presets.slice(0, 6)).toEqual(['Warm repeats', 'Short and soft', 'Three heads', 'Worn tape', 'Dub wash', 'Runaway'])
    expect(echo.presets.length).toBeGreaterThanOrEqual(16)

    // The instruments that play another sound say so; nothing here is a hosted plug-in.
    const sampled = devices.filter((device: Result) => device.playsSample).map((device: Result) => device.deviceId)
    expect(sampled.sort()).toEqual(['grain-synth', 'sampler', 'zone-sampler'])
    expect(devices.filter((device: Result) => device.plugin || device.unavailable)).toEqual([])
  })

  it('narrows the list to one category', async () => {
    const host = createTestHost()
    const reverbs = await ok(host, 'list_devices', { category: 'reverb' })
    expect(reverbs.total).toBe(reverbs.devices.length)
    expect(reverbs.total).toBeGreaterThan(3)
    expect(reverbs.devices.every((device: Result) => device.category === 'reverb')).toBe(true)
    expect(reverbs.devices.map((device: Result) => device.deviceId)).toContain('plate-reverb')

    const instruments = await ok(host, 'list_devices', { category: 'instrument' })
    expect(instruments.devices.map((device: Result) => device.deviceId)).toEqual(
      expect.arrayContaining(['sine', 'string-machine', 'sampler']),
    )
    expect(instruments.devices.map((device: Result) => device.deviceId)).not.toContain('tape-echo')
    // A category nothing here is in is an empty list; one that is not a category is refused.
    expect(await ok(host, 'list_devices', { category: 'plugin' })).toEqual({ total: 0, devices: [] })
    expect(await refused(host, 'list_devices', { category: 'echoes' })).toMatch(
      /^Those arguments do not fit list_devices: category expected one of "instrument", "reverb", "delay"/,
    )
  })

  it('narrows the list to devices that have every word of the query, whatever its case', async () => {
    const host = createTestHost()
    const ids = async (args: unknown) =>
      (await ok(host, 'list_devices', args)).devices.map((device: Result) => device.deviceId)
    // A word may be in the id, the name or the description.
    expect(await ids({ query: 'tape-echo' })).toEqual(['tape-echo'])
    expect(await ids({ query: 'Stereo Widener' })).toContain('stereo-widener')
    expect(await ids({ query: '  heads   TAPE ' })).toEqual(['tape-echo'])
    expect(await ids({ query: 'pure tones' })).toEqual(['sine'])
    expect((await ids({ query: 'tape' })).length).toBeGreaterThan(1)
    expect(await ids({ query: 'tape theremin' })).toEqual([])
    // With a category, both have to hold.
    expect(await ids({ query: 'tape', category: 'reverb' })).toEqual([])
    expect(await ids({ query: 'echo', category: 'delay' })).toContain('tape-echo')
  })

  it('lists what the engine has once audio runs, a hosted plug-in marked as one', async () => {
    const { host, engine, context } = await audioHost()
    registerStandIn(engine, context, {
      id: 'native:test-verb',
      name: 'Test Verb',
      kind: 'native',
      category: 'plugin',
      description: 'A plug-in the host found.',
      version: 1,
      params: { mix: { min: 0, max: 1, default: 0.5 } },
    })
    const { total, devices } = await ok(host, 'list_devices')
    // The engine's own list has the sine core in it: it is listed once, first.
    expect(engine.engine.devices.has('sine')).toBe(true)
    expect(total).toBe(engine.engine.devices.list().length)
    expect(devices[0].deviceId).toBe('sine')
    const ids = devices.map((device: Result) => device.deviceId)
    expect(ids).toEqual([...new Set(ids)])
    expect(devices.find((device: Result) => device.deviceId === 'native:test-verb')).toEqual({
      deviceId: 'native:test-verb',
      name: 'Test Verb',
      category: 'plugin',
      description: 'A plug-in the host found.',
      parameters: 1,
      presets: [],
      channelsOnly: true,
      plugin: true,
    })
    // The app's own devices are still the app's own.
    for (const deviceId of ['sine', 'tape-echo', 'string-machine', 'plate-reverb']) {
      const device = devices.find((entry: Result) => entry.deviceId === deviceId)
      expect(device, deviceId).toBeDefined()
      expect(device.plugin, deviceId).toBeUndefined()
      expect(device.channelsOnly, deviceId).toBeUndefined()
    }
    // The library's plain node devices go on channels only, and are no plug-ins.
    const plain = devices.filter((device: Result) => device.channelsOnly && !device.plugin)
    expect(plain.map((device: Result) => device.deviceId)).toEqual(expect.arrayContaining(['filter', 'compressor']))
    expect((await ok(host, 'list_devices', { category: 'plugin' })).devices).toHaveLength(1)
    expect((await ok(host, 'get_device', { deviceId: 'native:test-verb' })).plugin).toBe(true)
  })
})

describe('get_device', () => {
  it('gives a device in full: every parameter with its range, and every preset with its values', async () => {
    const host = createTestHost()
    const echo = await ok(host, 'get_device', { deviceId: 'tape-echo' })
    expect(echo).toMatchObject({ deviceId: 'tape-echo', name: 'Tape Echo', category: 'delay' })
    expect(echo.plugin).toBeUndefined()
    expect(echo.parameters.map((parameter: Result) => parameter.name)).toEqual([
      'time',
      'feedback',
      'heads',
      'wow',
      'flutter',
      'drive',
      'lowCut',
      'highCut',
      'spread',
      'mix',
    ])
    // A unit, a log taper and the labels of a choice are there where the parameter has them.
    expect(echo.parameters[0]).toEqual({ name: 'time', min: 30, max: 2000, default: 380, unit: 'ms', taper: 'log' })
    expect(echo.parameters[1]).toEqual({ name: 'feedback', min: 0, max: 1.1, default: 0.45 })
    expect(echo.parameters[2]).toEqual({
      name: 'heads',
      min: 0,
      max: 3,
      default: 0,
      choices: ['One', 'Two', 'Three', 'Dotted'],
    })
    expect(Object.keys(echo.presets)).toEqual(TAPE_ECHO_PRESETS)
    expect(echo.presets['Three heads']).toMatchObject({ time: 540, feedback: 0.5, heads: 2, mix: 0.4 })
  })

  it('gives the sine core, which has one parameter and no presets', async () => {
    expect(await ok(createTestHost(), 'get_device', { deviceId: 'sine' })).toEqual({
      deviceId: 'sine',
      name: 'Sine',
      category: 'instrument',
      description: 'Pure tones: the built-in sine voices.',
      fingers: true,
      parameters: [{ name: 'gain', min: 0, max: 2, default: 1 }],
      presets: {},
    })
  })

  it('refuses a device there is not, and a call that names none', async () => {
    const host = createTestHost()
    expect(await refused(host, 'get_device', { deviceId: 'theremin' })).toBe(
      'There is no device "theremin". Call list_devices for the ids there are.',
    )
    expect(await refused(host, 'get_device')).toBe(
      'Those arguments do not fit get_device: deviceId is required.',
    )
  })
})

describe('a made sound rendered off the page\u2019s own thread', () => {
  it('is rendered where the page says, with what it is made from, and takes its kind from the look that came with it', async () => {
    const { host } = await audioHost()
    // A worker's render: a second of tone, read there for its waveform and its kind.
    const elsewhere = tone(1, 220)
    const look = describeAudio(elsewhere)
    const renderMade = vi.fn((_recipe: MadeSound, _source?: PlanarAudio) => Promise.resolve(withLook(elsewhere, look)))
    host.renderMade = renderMade

    const made = await ok(host, 'create_sound', TWO_SINES)
    expect(renderMade).toHaveBeenCalledTimes(1)
    expect(renderMade.mock.calls[0][0]).toMatchObject({ name: 'Two sines', durationSec: 2 })
    expect(renderMade.mock.calls[0][1]).toBeUndefined()
    // What the worker rendered is what is kept and loaded, not a render made here.
    expect(made.durationSec).toBe(2)
    expect(host.engine()!.sample(made.soundId)?.durationSec).toBe(1)
    expect(host.engine()!.sample(made.soundId)?.peaks).toBe(look.peaks)
    expect(made.analysis.kind).toBe(look.analysis!.kind)

    // One made from another sound is handed that sound's audio.
    await ok(host, 'create_sound', {
      name: 'Echoed rain',
      durationSec: 1,
      effects: [{ deviceId: 'tape-echo', preset: 'Three heads' }],
      sourceSoundId: RAIN.id,
    })
    expect(renderMade.mock.calls[1][1]?.channels[0]).toHaveLength(48_000)
  })

  it('asks for the same render when a sound is only renamed, so what was kept is read back', async () => {
    const { host } = await audioHost()
    const asked: (string | null)[] = []
    host.renderMade = (recipe) => {
      asked.push(renderJobKey({ kind: 'made', recipe }))
      return Promise.resolve(tone(1, 220))
    }
    const made = await ok(host, 'create_sound', TWO_SINES)
    await ok(host, 'update_sound', { soundId: made.soundId, name: 'Two sines, renamed' })
    await ok(host, 'update_sound', { soundId: made.soundId, durationSec: 3 })
    expect(asked).toHaveLength(3)
    expect(asked[1]).toBe(asked[0])
    expect(asked[2]).not.toBe(asked[0])
  })

  it('is rendered here where the page has nowhere else: before audio, or with no workers', async () => {
    const { host } = await audioHost()
    host.renderMade = () => null
    const made = await ok(host, 'create_sound', TWO_SINES)
    expect(host.engine()!.sample(made.soundId)?.durationSec).toBe(2)
  })
})

describe('create_sound before audio has started', () => {
  it('renders the sound offline and says what came out: kind, level, length', async () => {
    const host = createTestHost()
    expect(await ok(host, 'create_sound', TWO_SINES)).toEqual({
      soundId: FIRST,
      name: 'Two sines',
      source: 'made',
      kind: 'pad',
      durationSec: 2,
      strokes: 0,
      analysis: { kind: 'pad', hits: 1, bpm: null, loopsCleanly: false },
      level: { peakDb: -6, averageDb: -14.9 },
      loops: false,
      url: `made:${FIRST}`,
      where: 'Browser, Samples, From: Made',
    })
    // The browser turns to where the sound is; nothing is painted or picked.
    expect(host.page.browser).toEqual({ mode: 'samples', tab: 'made' })
    expect(host.page.brush).toBeNull()
    expect(host.arrangement.strokes).toEqual([])
    expect((await ok(host, 'get_state')).made).toEqual({ sounds: 1, presets: 0, chains: 0 })
  })

  it('lists the sound with the made sounds and keeps the recipe it was rendered from', async () => {
    const storage = memoryStorage()
    const host = createTestHost({ storage })
    await ok(host, 'create_sound', { ...TWO_SINES, description: 'A fifth on the sine.' })

    expect(await ok(host, 'list_sounds', { source: 'made' })).toEqual({
      total: 1,
      sounds: [
        {
          soundId: FIRST,
          name: 'Two sines',
          source: 'made',
          kind: 'pad',
          durationSec: 2,
          description: 'A fifth on the sine.',
          strokes: 0,
        },
      ],
    })
    expect((await ok(host, 'list_sounds', { source: 'factory' })).sounds.map((sound: Result) => sound.soundId)).not.toContain(FIRST)
    expect((await ok(host, 'get_sound', { soundId: FIRST })).recipe).toEqual({
      patch: { instrument: SINE, effects: [] },
      notes: NOTES,
      sourceSoundId: null,
      durationSec: 2,
      skipSec: 0,
      loopCrossfadeSec: 0,
      fadeOutSec: 0.05,
      peakDb: -6,
    })
    // It is in the made library, and so in the browser's storage.
    expect(host.made.sound(FIRST)).toMatchObject({ sampleId: FIRST, name: 'Two sines', kind: 'pad' })
    expect(host.made.saved).toBe(true)
    expect(JSON.parse(storage.data.get(MADE_LIBRARY_KEY)!).sounds).toHaveLength(1)

    // The next one takes the next id.
    expect((await ok(host, 'create_sound', { ...TWO_SINES, name: 'Again' })).soundId).toBe(FIRST + 1)
    expect((await ok(host, 'list_sounds', { source: 'made' })).total).toBe(2)
  })

  it('renders to the peak, the skip and the fade the call asks for', async () => {
    const host = createTestHost()
    const made = await ok(host, 'create_sound', {
      ...TWO_SINES,
      notes: [{ note: 48, atSec: 0, durSec: 3, gain: 0.5 }],
      durationSec: 1.5,
      skipSec: 1,
      fadeOutSec: 0.5,
      peakDb: -12,
    })
    expect(made.durationSec).toBe(1.5)
    expect(made.level.peakDb).toBe(-12)
    expect(made.level.averageDb).toBeLessThan(-12)
    expect((await ok(host, 'get_sound', { soundId: FIRST })).recipe).toMatchObject({
      notes: [{ note: 48, atSec: 0, durSec: 3, gain: 0.5 }],
      durationSec: 1.5,
      skipSec: 1,
      fadeOutSec: 0.5,
      peakDb: -12,
    })
  })

  it('makes a loop when asked: a quarter of the length crossfaded, or what the call gives', async () => {
    const host = createTestHost()
    const held = { ...TWO_SINES, notes: [{ note: 60, atSec: 0, durSec: 6 }] }
    const crossfade = async (soundId: number) =>
      (await ok(host, 'get_sound', { soundId })).recipe.loopCrossfadeSec

    const looped = await ok(host, 'create_sound', { ...held, loop: true })
    expect(looped.loops).toBe(true)
    expect(looped.durationSec).toBe(2)
    expect(await crossfade(looped.soundId)).toBe(0.5)

    const given = await ok(host, 'create_sound', { ...held, loop: true, loopCrossfadeSec: 0.25 })
    expect(given.loops).toBe(true)
    expect(await crossfade(given.soundId)).toBe(0.25)
    // A crossfade alone asks for a loop too; loop false wins over one.
    const implied = await ok(host, 'create_sound', { ...held, loopCrossfadeSec: 0.25 })
    expect(implied.loops).toBe(true)
    const ended = await ok(host, 'create_sound', { ...held, loop: false, loopCrossfadeSec: 0.25 })
    expect(ended.loops).toBe(false)
    expect(await crossfade(ended.soundId)).toBe(0)
    // The default crossfade stops at two seconds.
    const long = await ok(host, 'create_sound', { ...held, durationSec: 12, loop: true })
    expect(await crossfade(long.soundId)).toBe(2)

    expect(await refused(host, 'create_sound', { ...held, loopCrossfadeSec: 2 })).toBe(
      'loopCrossfadeSec has to be shorter than the sound.',
    )
  })

  it('plays the notes on a preset, its effects first and the given ones after', async () => {
    const host = createTestHost()
    const made = await ok(host, 'create_sound', {
      name: 'Halo',
      durationSec: 1,
      presetId: 'sine-halo',
      notes: NOTES,
      effects: [{ deviceId: 'tape-echo', preset: 'Short and soft' }],
    })
    expect(made.source).toBe('made')
    expect((await ok(host, 'get_sound', { soundId: made.soundId })).recipe.patch).toEqual({
      instrument: { deviceId: 'sine', params: { gain: 0.2 } },
      effects: [
        { deviceId: 'shimmer', preset: 'Rising choir', params: { mix: 0.45, decay: 10 } },
        { deviceId: 'stereo-widener', preset: 'Wide' },
        { deviceId: 'tape-echo', preset: 'Short and soft' },
      ],
    })

    expect(await refused(host, 'create_sound', { ...TWO_SINES, presetId: 'sine-halo' })).toBe(
      'Give presetId or instrument, not both.',
    )
    expect(await refused(host, 'create_sound', { name: 'Plate', durationSec: 1, presetId: 'long-plate', notes: NOTES })).toBe(
      '"long-plate" is an effect chain. Put its effects in "effects", or name an instrument preset.',
    )
    expect(await refused(host, 'create_sound', { name: 'Lost', durationSec: 1, presetId: 'no-such-preset', notes: NOTES })).toBe(
      'There is no preset or chain "no-such-preset". Call list_patches for the ids there are.',
    )
  })

  it('makes the sound the brush when asked, and cannot audition it yet', async () => {
    const host = createTestHost()
    const made = await ok(host, 'create_sound', { ...TWO_SINES, brush: true, audition: true })
    expect(host.page.brush).toEqual({ id: FIRST, name: 'Two sines', url: `made:${FIRST}` })
    expect(host.page.tool).toBe('paint')
    expect((await ok(host, 'get_state')).painting).toMatchObject({
      tool: 'paint',
      brush: { soundId: made.soundId, name: 'Two sines' },
    })
    expect((await ok(host, 'list_sounds', { source: 'made' })).sounds[0].brush).toBe(true)
    // There is no engine to play it through.
    expect(host.page.playingSampleId).toBeNull()

    // Without brush the one before stays picked.
    await ok(host, 'create_sound', { ...TWO_SINES, name: 'Not the brush' })
    expect(host.page.brush?.id).toBe(FIRST)
  })

  it('refuses a silent render and keeps nothing', async () => {
    const host = createTestHost()
    const error = await refused(host, 'create_sound', {
      ...TWO_SINES,
      notes: [{ note: 60, atSec: 0, durSec: 1, gain: 0 }],
      brush: true,
    })
    expect(error).toMatch(/^The render is silent, so nothing was kept\. Usual causes: /)
    expect(host.made.snapshot.sounds).toEqual([])
    expect((await ok(host, 'list_sounds', { source: 'made' })).total).toBe(0)
    expect(host.page.brush).toBeNull()
    expect(host.page.browser.tab).toBe('factory')
    // The id was not used up.
    expect((await ok(host, 'create_sound', TWO_SINES)).soundId).toBe(FIRST)
  })

  it('refuses a patch that will not load, naming each thing that is wrong and where', async () => {
    const host = createTestHost()
    const error = await refused(host, 'create_sound', {
      ...TWO_SINES,
      instrument: { deviceId: 'sine', params: { gain: 9 } },
      effects: [
        { deviceId: 'tape-echo', preset: 'Four heads', params: { mix: 2, shine: 1 } },
        { deviceId: 'no-such-echo' },
      ],
    })
    expect(error).toBe(
      'The patch will not load: instrument.params.gain 9 is outside 0..2; ' +
        `effects[0].preset "tape-echo" has no preset "Four heads"; it has ${TAPE_ECHO_PRESETS.map((name) => `"${name}"`).join(', ')}; ` +
        'effects[0].params.mix 2 is outside 0..1; ' +
        'effects[0].params.shine "tape-echo" has no parameter "shine"; it has time, feedback, heads, wow, flutter, drive, lowCut, highCut, spread, mix; ' +
        'effects[1].deviceId there is no device "no-such-echo". ' +
        "See get_device for a device's parameters and presets.",
    )
    expect(
      await refused(host, 'create_sound', { ...TWO_SINES, instrument: { deviceId: 'tape-echo' } }),
    ).toMatch(/instrument\.deviceId "tape-echo" is an effect, not an instrument/)
    expect(
      await refused(host, 'create_sound', { ...TWO_SINES, effects: [{ deviceId: 'string-machine' }] }),
    ).toMatch(/effects\[0\]\.deviceId "string-machine" is an instrument, not an effect/)
    expect(host.made.snapshot.sounds).toEqual([])
  })

  it.each([
    [
      'an instrument with nothing to play',
      { name: 'S', durationSec: 1, instrument: SINE },
      'An instrument needs notes to play: give "notes".',
    ],
    [
      'a note that starts after the sound has ended',
      { name: 'S', durationSec: 1, instrument: SINE, notes: [{ note: 60, atSec: 1, durSec: 1 }] },
      'A note starts at 1 s, after the sound has ended (1 s with skipSec). Move it earlier or make the sound longer.',
    ],
    [
      'a note past the end once skipSec is counted',
      { name: 'S', durationSec: 1, skipSec: 2, instrument: SINE, notes: [{ note: 60, atSec: 3.5, durSec: 1 }] },
      'A note starts at 3.5 s, after the sound has ended (3 s with skipSec). Move it earlier or make the sound longer.',
    ],
    [
      'a sample instrument with no sound to play',
      { name: 'S', durationSec: 1, instrument: { deviceId: 'sampler' }, notes: NOTES },
      '"sampler" plays a sample: give sourceSoundId, the sound it plays.',
    ],
    [
      'neither an instrument nor effects',
      { name: 'S', durationSec: 1, notes: NOTES },
      'Nothing to render: give an instrument (or presetId) with notes, or effects with a sourceSoundId to process.',
    ],
    [
      'effects with no sound to process',
      { name: 'S', durationSec: 1, effects: [{ deviceId: 'tape-echo' }] },
      'Effects alone need a sound to process: give sourceSoundId.',
    ],
    [
      'a source there is not',
      { name: 'S', durationSec: 1, effects: [{ deviceId: 'tape-echo' }], sourceSoundId: 5 },
      'There is no sound 5. Call list_sounds for the ids there are.',
    ],
    [
      'itself as its source',
      { name: 'S', durationSec: 1, effects: [{ deviceId: 'tape-echo' }], sourceSoundId: FIRST },
      'A sound cannot be its own source.',
    ],
    [
      'a name of spaces alone',
      { name: '   ', durationSec: 2, instrument: SINE, notes: NOTES },
      'A name of spaces alone would leave its row blank: give it a name.',
    ],
  ])('refuses %s', async (_what, args, message) => {
    const host = createTestHost()
    expect(await refused(host, 'create_sound', args)).toBe(message)
    expect(host.made.snapshot.sounds).toEqual([])
  })

  it('takes a note that starts inside the part skipSec drops', async () => {
    const made = await ok(createTestHost(), 'create_sound', {
      name: 'Tail',
      durationSec: 1,
      skipSec: 0.5,
      instrument: SINE,
      notes: [{ note: 60, atSec: 1, durSec: 1 }],
    })
    expect(made.durationSec).toBe(1)
  })

  it('cannot use another sound as a source until audio runs, and says so', async () => {
    const host = createTestHost()
    const [rain] = FACTORY_SAMPLES
    expect(
      await refused(host, 'create_sound', {
        name: 'Echoed',
        durationSec: 1,
        effects: [{ deviceId: 'tape-echo' }],
        sourceSoundId: rain.id,
      }),
    ).toBe(`Using "${rain.name}" as a source needs it decoded. ${AUDIO_OFF}`)
  })

  it('checks the arguments before anything is rendered', async () => {
    const host = createTestHost()
    expect(
      await refused(host, 'create_sound', {
        name: '',
        durationSec: 100,
        notes: [{ note: 200, atSec: -1, durSec: 0 }],
        peakDb: 3,
        volume: 1,
      }),
    ).toBe(
      'Those arguments do not fit create_sound: name expected at least 1 characters; durationSec expected ≤ 60, got 100; ' +
        'notes[0].note expected ≤ 127, got 200; notes[0].atSec expected ≥ 0, got -1; notes[0].durSec expected > 0, got 0; ' +
        'peakDb expected ≤ 0, got 3.',
    )
    expect(await refused(host, 'create_sound', { instrument: SINE, notes: NOTES })).toBe(
      'Those arguments do not fit create_sound: name is required; durationSec is required.',
    )
    expect(await refused(host, 'create_sound', { ...TWO_SINES, durationSec: 0.1 })).toMatch(/durationSec expected ≥ 0\.25/)
    expect(await refused(host, 'create_sound', { ...TWO_SINES, instrument: { preset: 'Soft' } })).toMatch(
      /instrument\.deviceId is required/,
    )
  })

  it('keeps the sound of a session opened while it rendered, which another browser saved under the id it took', async () => {
    // Every browser starts its made sounds at the same number: this is another one's first.
    const elsewhere = createTestHost()
    await ok(elsewhere, 'create_sound', { ...TWO_SINES, name: 'Glass' })
    const theirs = elsewhere.made.sound(FIRST)!

    const host = createTestHost()
    let rendering!: () => void
    const reached = new Promise<void>((resolve) => (rendering = resolve))
    let release!: () => void
    const held = new Promise<void>((resolve) => (release = resolve))
    host.renderMade = () => {
      rendering()
      return held.then(() => tone(2, 220))
    }
    const making = runTool(host, 'create_sound', TWO_SINES, 'script')
    await reached
    // A session that uses that sound is opened meanwhile: by hand, or the newer save the app fetches by itself.
    adoptMadeSounds(elsewhere.arrangement.serialize(), [theirs], host.made)
    release()

    expect((await making).ok).toBe(true)
    // Kept under the id it took, the new sound would take the place of the session's.
    expect(host.made.snapshot.sounds.map((sound) => sound.name).sort()).toEqual(['Glass', 'Two sines'])
  })
})

describe('create_sound with audio running', () => {
  it('keeps the rendered audio as a sample, ready to paint and play', async () => {
    const { host, engine } = await audioHost()
    const made = await ok(host, 'create_sound', { ...TWO_SINES, audition: true })
    const sample = engine.sample(made.soundId)
    expect(sample?.durationSec).toBe(2)
    expect(sample?.buffer.numberOfChannels).toBe(2)
    expect(sample?.buffer.sampleRate).toBe(48_000)
    // Its audio is what was measured.
    expect(sample?.analysis?.kind).toBe(made.kind)
    expect(host.page.playingSampleId).toBe(made.soundId)

    const read = await ok(host, 'get_sound', { soundId: made.soundId, analyze: true })
    expect(read.durationSec).toBe(2)
    expect(read.level).toEqual(made.level)
  })

  it('reads the spectrum of a sound by itself: the pitch it is tuned to, in the piece\'s key or out of it', async () => {
    const { host } = await audioHost()
    const rain = await ok(host, 'get_sound', { soundId: RAIN.id, analyze: true })
    expect(rain.level).toEqual({ peakDb: -6, averageDb: -9 })
    expect(rain.spectrum).toMatchObject({ mostIn: 'lowMid', lowMid: -9, tones: [{ note: 'A4', cents: 0, inKey: true }] })
    expect(rain.spectrum.tones).toHaveLength(1)
    // Nearly all of it is in the tone: the rest is where it begins and ends at once.
    expect(rain.spectrum.tones[0].db).toBeCloseTo(-9, 0)
    expect(rain.spectrum.tones[0].hz).toBeCloseTo(440, 0)
    expect(rain.stereo).toEqual({ widthDb: null, correlation: 1, balanceDb: 0 })
    expect(rain.spectrumOfSec).toBeUndefined()

    // A third of a semitone sharp of F sharp, which C major has no place for.
    const other = await createAudioTestHost({ library: [RAIN] })
    engines.push(other.engine)
    await other.engine.adoptSample(RAIN.id, tone(1, 377))
    const sharp = await ok(other.host, 'get_sound', { soundId: RAIN.id, analyze: true })
    expect(sharp.spectrum.tones[0]).toMatchObject({ note: 'F♯4', cents: 32, inKey: false })
  })

  it('runs an existing sound through an effect chain', async () => {
    const { host, engine } = await audioHost()
    const made = await ok(host, 'create_sound', {
      name: 'Echoed rain',
      durationSec: 2,
      effects: [{ deviceId: 'tape-echo', preset: 'Three heads' }],
      sourceSoundId: RAIN.id,
    })
    expect(made).toMatchObject({ soundId: FIRST, name: 'Echoed rain', source: 'made', durationSec: 2, loops: false })
    expect(made.level.peakDb).toBe(-6)
    expect((await ok(host, 'get_sound', { soundId: FIRST })).recipe).toMatchObject({
      patch: { instrument: null, effects: [{ deviceId: 'tape-echo', preset: 'Three heads' }] },
      notes: [],
      sourceSoundId: RAIN.id,
    })
    expect(engine.sample(FIRST)?.durationSec).toBe(2)
  })

  it('plays an existing sound on a sample instrument', async () => {
    const { host } = await audioHost()
    const made = await ok(host, 'create_sound', {
      name: 'Sampled rain',
      durationSec: 1,
      instrument: { deviceId: 'sampler' },
      notes: NOTES,
      sourceSoundId: RAIN.id,
    })
    expect(made.level.peakDb).toBe(-6)
    expect((await ok(host, 'get_sound', { soundId: made.soundId })).recipe).toMatchObject({
      patch: { instrument: { deviceId: 'sampler' } },
      sourceSoundId: RAIN.id,
    })
  })

  it('refuses a source whose audio cannot be had', async () => {
    const { host, engine } = await audioHost()
    engine.forgetSample(RAIN.id)
    expect(
      await refused(host, 'create_sound', {
        name: 'Echoed rain',
        durationSec: 1,
        effects: [{ deviceId: 'tape-echo' }],
        sourceSoundId: RAIN.id,
      }),
    ).toBe('The source "Rain" could not be loaded.')
    expect(host.made.snapshot.sounds).toEqual([])
  })
})

describe('update_sound', () => {
  it('gives the sound a new name and renders it again, under the id it had', async () => {
    const { host, engine } = await audioHost()
    const made = await ok(host, 'create_sound', TWO_SINES)
    const before = engine.sample(FIRST)
    const recipe = (await ok(host, 'get_sound', { soundId: FIRST })).recipe

    const renamed = await ok(host, 'update_sound', { soundId: FIRST, name: 'A fifth', description: 'C and G.' })
    expect(renamed).toMatchObject({
      soundId: FIRST,
      name: 'A fifth',
      description: 'C and G.',
      source: 'made',
      durationSec: 2,
      level: made.level,
      analysis: made.analysis,
      loops: false,
    })
    // The recipe is the one it had, and it was rendered anew all the same.
    expect((await ok(host, 'get_sound', { soundId: FIRST })).recipe).toEqual(recipe)
    expect(host.made.sound(FIRST)?.patch.name).toBe('A fifth')
    expect(engine.sample(FIRST)).not.toBe(before)
    expect(engine.sample(FIRST)?.durationSec).toBe(2)
    expect((await ok(host, 'list_sounds', { source: 'made' })).sounds.map((sound: Result) => sound.name)).toEqual(['A fifth'])
    expect(host.made.nextSampleId()).toBe(FIRST + 1)
  })

  it('keeps both changes when one sound is changed twice at once', async () => {
    const { host } = await audioHost()
    await ok(host, 'create_sound', TWO_SINES)
    // Two calls side by side, each of another part of the recipe: the second starts from what the first keeps.
    const [described, shortened] = await Promise.all([
      ok(host, 'update_sound', { soundId: FIRST, description: 'C and G.', peakDb: -9 }),
      ok(host, 'update_sound', { soundId: FIRST, durationSec: 1, notes: [{ note: 72, atSec: 0, durSec: 0.5 }] }),
    ])
    expect(described).toMatchObject({ description: 'C and G.', durationSec: 2 })
    expect(shortened).toMatchObject({ description: 'C and G.', durationSec: 1 })
    expect(shortened.level.peakDb).toBe(-9)
    expect(await ok(host, 'get_sound', { soundId: FIRST })).toMatchObject({
      description: 'C and G.',
      durationSec: 1,
      recipe: { peakDb: -9, notes: [{ note: 72, atSec: 0, durSec: 0.5 }] },
    })
  })

  it('replaces the audio when the recipe changes, and leaves what was not named', async () => {
    const { host, engine } = await audioHost()
    await ok(host, 'create_sound', { ...TWO_SINES, description: 'A fifth on the sine.', peakDb: -9 })
    const before = Float32Array.from(engine.sample(FIRST)!.buffer.getChannelData(0))

    const changed = await ok(host, 'update_sound', {
      soundId: FIRST,
      notes: [{ note: 72, atSec: 0, durSec: 0.5 }],
      durationSec: 1,
    })
    expect(changed).toMatchObject({ soundId: FIRST, name: 'Two sines', durationSec: 1 })
    expect(changed.level.peakDb).toBe(-9)
    const after = engine.sample(FIRST)!
    expect(after.durationSec).toBe(1)
    expect(after.buffer.getChannelData(0)).not.toEqual(before.subarray(0, 48_000))
    expect((await ok(host, 'get_sound', { soundId: FIRST }))).toMatchObject({
      description: 'A fifth on the sine.',
      durationSec: 1,
      recipe: {
        patch: { instrument: SINE, effects: [] },
        notes: [{ note: 72, atSec: 0, durSec: 0.5 }],
        durationSec: 1,
        peakDb: -9,
        fadeOutSec: 0.05,
      },
    })
    expect((await ok(host, 'list_sounds', { source: 'made' })).sounds[0].durationSec).toBe(1)
  })

  it('keeps the strokes of the sound, which play the new version', async () => {
    const { host, engine } = await audioHost()
    await ok(host, 'create_sound', TWO_SINES)
    await ok(host, 'add_strokes', { strokes: [{ soundId: FIRST, startSec: 0 }, { soundId: FIRST, startSec: 8 }] })
    const changed = await ok(host, 'update_sound', { soundId: FIRST, notes: [{ note: 72, atSec: 0, durSec: 1 }] })
    expect(changed.strokes).toBe(2)
    expect(host.arrangement.strokes.map((stroke) => stroke.sampleId)).toEqual([FIRST, FIRST])
    expect(engine.sample(FIRST)).toBeDefined()
  })

  it('replaces the effects, the instrument, or both with a preset', async () => {
    const host = createTestHost()
    await ok(host, 'create_sound', { ...TWO_SINES, effects: [{ deviceId: 'tape-echo', preset: 'Short and soft' }] })
    const patch = async () => (await ok(host, 'get_sound', { soundId: FIRST })).recipe.patch

    // Effects alone keep the instrument.
    await ok(host, 'update_sound', { soundId: FIRST, effects: [{ deviceId: 'stereo-widener', preset: 'Wide' }] })
    expect(await patch()).toEqual({
      instrument: SINE,
      effects: [{ deviceId: 'stereo-widener', preset: 'Wide' }],
    })
    // An instrument alone keeps the effects.
    await ok(host, 'update_sound', { soundId: FIRST, instrument: { deviceId: 'sine', params: { gain: 0.5 } } })
    expect(await patch()).toEqual({
      instrument: { deviceId: 'sine', params: { gain: 0.5 } },
      effects: [{ deviceId: 'stereo-widener', preset: 'Wide' }],
    })
    // A preset replaces both: its instrument, its effects, then any given.
    await ok(host, 'update_sound', { soundId: FIRST, presetId: 'sine-concert-hall' })
    expect(await patch()).toEqual({
      instrument: { deviceId: 'sine', params: { gain: 0.2 } },
      effects: [
        { deviceId: 'chorus', preset: 'Subtle widener' },
        { deviceId: 'hall-reverb', preset: 'Hall', params: { mix: 0.4 } },
      ],
    })
    await ok(host, 'update_sound', {
      soundId: FIRST,
      presetId: 'sine-three-heads',
      effects: [{ deviceId: 'stereo-widener' }],
    })
    expect((await patch()).effects.map((effect: Result) => effect.deviceId)).toEqual([
      'tape-echo',
      'plate-reverb',
      'stereo-widener',
    ])
    // No effects at all is a change too.
    await ok(host, 'update_sound', { soundId: FIRST, effects: [] })
    expect((await patch()).effects).toEqual([])
    // The notes were never named, so they are the ones it was made with.
    expect((await ok(host, 'get_sound', { soundId: FIRST })).recipe.notes).toEqual(NOTES)

    expect(await refused(host, 'update_sound', { soundId: FIRST, presetId: 'sine-halo', instrument: SINE })).toBe(
      'Give presetId or instrument, not both.',
    )
  })

  it('turns looping on and off, and keeps the crossfade a loop already had', async () => {
    const host = createTestHost()
    await ok(host, 'create_sound', { ...TWO_SINES, notes: [{ note: 60, atSec: 0, durSec: 6 }] })
    const crossfade = async () => (await ok(host, 'get_sound', { soundId: FIRST })).recipe.loopCrossfadeSec

    expect((await ok(host, 'update_sound', { soundId: FIRST, loop: true })).loops).toBe(true)
    expect(await crossfade()).toBe(0.5)
    await ok(host, 'update_sound', { soundId: FIRST, loopCrossfadeSec: 0.25 })
    expect(await crossfade()).toBe(0.25)
    // Asking for a loop again, or changing something else, leaves the crossfade alone.
    await ok(host, 'update_sound', { soundId: FIRST, loop: true })
    await ok(host, 'update_sound', { soundId: FIRST, name: 'Held' })
    expect(await crossfade()).toBe(0.25)
    expect((await ok(host, 'update_sound', { soundId: FIRST, loop: false })).loops).toBe(false)
    expect(await crossfade()).toBe(0)
  })

  it('leaves the sound as it was when the new recipe is refused', async () => {
    const { host, engine } = await audioHost()
    await ok(host, 'create_sound', TWO_SINES)
    const sample = engine.sample(FIRST)
    const before = await ok(host, 'get_sound', { soundId: FIRST })

    expect(await refused(host, 'update_sound', { soundId: FIRST, name: 'Broken', effects: [{ deviceId: 'gone' }] })).toBe(
      'The patch will not load: effects[0].deviceId there is no device "gone". ' +
        "See get_device for a device's parameters and presets.",
    )
    expect(
      await refused(host, 'update_sound', { soundId: FIRST, name: 'Silent', notes: [{ note: 60, atSec: 0, durSec: 1, gain: 0 }] }),
    ).toMatch(/^The render is silent, so nothing was kept\./)
    expect(await refused(host, 'update_sound', { soundId: FIRST, notes: [] })).toBe(
      'An instrument needs notes to play: give "notes".',
    )
    expect(await refused(host, 'update_sound', { soundId: FIRST, durationSec: 0.5 })).toBe(
      'A note starts at 0.5 s, after the sound has ended (0.5 s with skipSec). Move it earlier or make the sound longer.',
    )
    expect(await ok(host, 'get_sound', { soundId: FIRST })).toEqual(before)
    expect(engine.sample(FIRST)).toBe(sample)
  })

  it('does not bring back a sound that was deleted while its new version rendered', async () => {
    const { host, engine } = await audioHost()
    await ok(host, 'create_sound', TWO_SINES)
    // The render of the new version is held until the sound has been deleted.
    let rendering!: () => void
    const reached = new Promise<void>((resolve) => (rendering = resolve))
    let release!: () => void
    const held = new Promise<void>((resolve) => (release = resolve))
    host.renderMade = () => {
      rendering()
      return held.then(() => tone(1, 220))
    }
    const updating = runTool(host, 'update_sound', { soundId: FIRST, name: 'A fifth' }, 'script')
    await reached
    await ok(host, 'delete_sound', { soundId: FIRST })
    engine.forgetSample(FIRST)
    release()

    const outcome = await updating
    expect(host.made.snapshot.sounds.map((sound) => sound.name)).toEqual([])
    expect(engine.sample(FIRST)).toBeUndefined()
    expect(outcome.ok ? 'kept' : outcome.error).toBe(
      '"A fifth" was deleted while it rendered, so nothing was kept.',
    )
  })

  it('refuses a new name of spaces alone, and the sound keeps the one it has', async () => {
    const host = createTestHost()
    const made = await ok(host, 'create_sound', TWO_SINES)
    expect(await refused(host, 'update_sound', { soundId: made.soundId, name: '  ' })).toBe(
      'A name of spaces alone would leave its row blank: give it a name.',
    )
    expect(host.made.sound(made.soundId)?.name).toBe('Two sines')
  })

  it('refuses a sound that has no recipe: a factory sound, an upload, one there is not', async () => {
    const { host } = await audioHost()
    for (const soundId of [FACTORY_SAMPLES[0].id, RAIN.id, FIRST]) {
      expect(await refused(host, 'update_sound', { soundId, name: 'Mine' })).toBe(
        `Sound ${soundId} is not a made sound, so it has no recipe to change. Make a new one from it with create_sound and sourceSoundId.`,
      )
    }
    expect(await refused(host, 'update_sound', { name: 'Mine' })).toBe(
      'Those arguments do not fit update_sound: soundId is required.',
    )
  })

  it('refuses to make a sound from itself, straight or by way of another made sound', async () => {
    const { host } = await audioHost()
    const first = await ok(host, 'create_sound', TWO_SINES)
    const second = await ok(host, 'create_sound', {
      name: 'Echoed sines',
      durationSec: 2,
      effects: [{ deviceId: 'tape-echo', preset: 'Three heads' }],
      sourceSoundId: first.soundId,
    })
    const third = await ok(host, 'create_sound', {
      name: 'Widened echoes',
      durationSec: 2,
      effects: [{ deviceId: 'stereo-widener', preset: 'Wide' }],
      sourceSoundId: second.soundId,
    })

    expect(await refused(host, 'update_sound', { soundId: first.soundId, sourceSoundId: first.soundId })).toBe(
      'A sound cannot be its own source.',
    )
    // The first is what the second is made from, and the third from the second.
    expect(await refused(host, 'update_sound', { soundId: first.soundId, sourceSoundId: second.soundId })).toBe(
      '"Echoed sines" is made from "Two sines", so it cannot be its source.',
    )
    expect(await refused(host, 'update_sound', { soundId: first.soundId, sourceSoundId: third.soundId })).toBe(
      '"Widened echoes" is made from "Two sines", so it cannot be its source.',
    )
    expect(host.made.sound(first.soundId)?.source).toBeNull()
    // Down the line is fine: the third may as well be made from the first.
    await ok(host, 'update_sound', { soundId: third.soundId, sourceSoundId: first.soundId })
    expect(host.made.sound(third.soundId)?.source).toBe(first.soundId)
  })

  it('keeps no two sounds each made from the other, when both changes render at the same time', async () => {
    const { host } = await audioHost()
    const first = await ok(host, 'create_sound', TWO_SINES)
    const second = await ok(host, 'create_sound', { ...TWO_SINES, name: 'Two more sines' })
    // Both renders are held until each change has looked at what its new source is made from: nothing, so far.
    let rendering = 0
    let release!: () => void
    const held = new Promise<void>((resolve) => (release = resolve))
    host.renderMade = () => {
      rendering += 1
      return held.then(() => tone(2, 220))
    }
    const changes = [
      runTool(host, 'update_sound', { soundId: first.soundId, sourceSoundId: second.soundId }, 'script'),
      runTool(host, 'update_sound', { soundId: second.soundId, sourceSoundId: first.soundId }, 'script'),
    ]
    await vi.waitFor(() => expect(rendering).toBe(2))
    release()
    const outcomes = await Promise.all(changes)

    // The one that ends first is kept. The other would close the ring, and neither could be loaded again.
    expect(outcomes.map((outcome) => (outcome.ok ? 'kept' : outcome.error))).toEqual([
      'kept',
      '"Two sines" was made from "Two more sines" while it rendered, so it cannot be its source: nothing was kept.',
    ])
    expect(host.made.sound(first.soundId)?.source).toBe(second.soundId)
    expect(host.made.sound(second.soundId)?.source).toBeNull()
  })

  it('keeps no sound whose source was deleted while it rendered', async () => {
    const { host, engine } = await audioHost()
    const first = await ok(host, 'create_sound', TWO_SINES)
    // The render of a sound made from the first is held until the first has been deleted.
    let rendering!: () => void
    const reached = new Promise<void>((resolve) => (rendering = resolve))
    let release!: () => void
    const held = new Promise<void>((resolve) => (release = resolve))
    host.renderMade = () => {
      rendering()
      return held.then(() => tone(2, 220))
    }
    const making = runTool(
      host,
      'create_sound',
      {
        name: 'Echoed sines',
        durationSec: 2,
        effects: [{ deviceId: 'tape-echo', preset: 'Three heads' }],
        sourceSoundId: first.soundId,
      },
      'script',
    )
    await reached
    // Nothing is made from it yet, so it can go.
    await ok(host, 'delete_sound', { soundId: first.soundId })
    engine.forgetSample(first.soundId)
    release()

    const outcome = await making
    // Kept, it would be a sound made from one that is not there: it could never be rendered again.
    expect(host.made.snapshot.sounds.filter((sound) => sound.source !== null && !host.made.sound(sound.source))).toEqual([])
    expect(outcome.ok ? 'kept' : outcome.error).toBe(
      'What "Echoed sines" is made from was deleted or closed while it rendered, so nothing was kept.',
    )
    expect(host.made.snapshot.sounds).toEqual([])
    // The id it had taken is the next sound's.
    expect(host.made.nextSampleId()).toBe(FIRST + 1)
  })
})

describe('delete_sound', () => {
  it('takes a made sound out of the list, and its id is not given out again', async () => {
    const host = createTestHost()
    await ok(host, 'create_sound', TWO_SINES)
    await ok(host, 'create_sound', { ...TWO_SINES, name: 'Kept', brush: true })

    expect(await ok(host, 'delete_sound', { soundId: FIRST })).toEqual({ deleted: 'Two sines' })
    expect((await ok(host, 'list_sounds', { source: 'made' })).sounds.map((sound: Result) => sound.soundId)).toEqual([FIRST + 1])
    expect(host.made.sound(FIRST)).toBeUndefined()
    expect(await refused(host, 'get_sound', { soundId: FIRST })).toBe(
      `There is no sound ${FIRST}. Call list_sounds for the ids there are.`,
    )
    // Another sound was the brush, and still is.
    expect(host.page.brush?.id).toBe(FIRST + 1)

    expect(await ok(host, 'delete_sound', { soundId: FIRST + 1 })).toEqual({ deleted: 'Kept' })
    expect(host.page.brush).toBeNull()
    expect((await ok(host, 'create_sound', TWO_SINES)).soundId).toBe(FIRST + 2)
  })

  it('does not give a new sound’s id out again when the sound is deleted before its making has answered', async () => {
    const host = createTestHost()
    // The sound is kept, and listed, a moment before create_sound reads it back: another caller deletes it in between.
    const settle = host.settle
    let deleted = false
    host.settle = async () => {
      if (!deleted && host.made.sound(FIRST)) {
        deleted = true
        await ok(host, 'delete_sound', { soundId: FIRST })
      }
      return settle()
    }
    expect(await refused(host, 'create_sound', TWO_SINES)).toBe(
      `There is no sound ${FIRST}. Call list_sounds for the ids there are.`,
    )
    expect(deleted).toBe(true)
    // The id was a sound's, if only for a moment: a stroke an undo brings back may name it, so the next sound takes another.
    expect((await ok(host, 'create_sound', TWO_SINES)).soundId).toBe(FIRST + 1)
  })

  it('is refused while the sound has strokes on the timeline, and allowed once they are gone', async () => {
    const host = createTestHost()
    await ok(host, 'create_sound', TWO_SINES)
    const { painted } = await ok(host, 'add_strokes', {
      strokes: [{ soundId: FIRST, startSec: 0 }, { soundId: FIRST, startSec: 8 }],
    })
    expect(await refused(host, 'delete_sound', { soundId: FIRST })).toBe(
      '"Two sines" has 2 strokes on the timeline. Remove them first (remove_strokes), or they would fall silent.',
    )
    expect(host.made.sound(FIRST)).toBeDefined()

    await ok(host, 'remove_strokes', { strokeIds: [painted[1].strokeId] })
    expect(await refused(host, 'delete_sound', { soundId: FIRST })).toBe(
      '"Two sines" has 1 stroke on the timeline. Remove it first (remove_strokes), or it would fall silent.',
    )
    await ok(host, 'remove_strokes', { strokeIds: [painted[0].strokeId] })
    // The sound still has its mixer row, with nothing on it: that does not hold it.
    expect(host.arrangement.snapshot.sounds).toMatchObject([{ sampleId: FIRST, strokes: 0 }])
    expect(await ok(host, 'delete_sound', { soundId: FIRST })).toEqual({ deleted: 'Two sines' })
    expect(host.made.snapshot.sounds).toEqual([])
  })

  it('is refused while another made sound is made from it', async () => {
    const { host } = await audioHost()
    const first = await ok(host, 'create_sound', TWO_SINES)
    const second = await ok(host, 'create_sound', {
      name: 'Echoed sines',
      durationSec: 2,
      effects: [{ deviceId: 'tape-echo' }],
      sourceSoundId: first.soundId,
    })
    await ok(host, 'create_sound', {
      name: 'Sampled sines',
      durationSec: 1,
      instrument: { deviceId: 'sampler' },
      notes: NOTES,
      sourceSoundId: first.soundId,
    })
    expect(await refused(host, 'delete_sound', { soundId: first.soundId })).toBe(
      '"Two sines" is the source of "Echoed sines", "Sampled sines". Delete those first.',
    )
    // What is made from it can go, and then it can.
    await ok(host, 'delete_sound', { soundId: second.soundId })
    await ok(host, 'delete_sound', { soundId: second.soundId + 1 })
    expect(await ok(host, 'delete_sound', { soundId: first.soundId })).toEqual({ deleted: 'Two sines' })
  })

  it('refuses a sound that is not a made one', async () => {
    const { host } = await audioHost()
    for (const soundId of [FACTORY_SAMPLES[0].id, RAIN.id, FIRST]) {
      expect(await refused(host, 'delete_sound', { soundId })).toBe(
        `Sound ${soundId} is not a made sound. A library upload is removed with delete_library_sound.`,
      )
    }
    expect(await refused(host, 'delete_sound', { soundId: 'first' })).toMatch(
      /^Those arguments do not fit delete_sound: soundId expected/,
    )
  })
})

describe('a made sound deleted while a tool reads its length', () => {
  /** A made sound with no stroke yet, and a host whose reading of it is held until `release`. */
  async function heldReading() {
    const { host, engine } = await audioHost()
    await ok(host, 'create_sound', TWO_SINES)
    let reading!: () => void
    const reached = new Promise<void>((resolve) => (reading = resolve))
    let release!: () => void
    const held = new Promise<void>((resolve) => (release = resolve))
    const load = host.loadSample
    host.loadSample = async (sampleId, url) => {
      reading()
      await held
      return load(sampleId, url)
    }
    /** Deleted in the wait: nothing holds it yet, so it can go. */
    const deleteMeanwhile = async () => {
      await reached
      await ok(host, 'delete_sound', { soundId: FIRST })
      engine.forgetSample(FIRST)
      release()
    }
    return { host, deleteMeanwhile }
  }

  it('paints no stroke of it', async () => {
    const { host, deleteMeanwhile } = await heldReading()
    const painting = runTool(host, 'add_strokes', { strokes: [{ soundId: FIRST, startSec: 0 }] }, 'script')
    await deleteMeanwhile()

    const outcome = await painting
    expect(host.arrangement.strokes).toEqual([])
    expect(host.arrangement.snapshot.sounds).toEqual([])
    expect(outcome.ok ? 'painted' : outcome.error).toBe(
      '"Two sines" was deleted or closed while it was read, so nothing was painted.',
    )
  })

  it('proposes no stroke of it', async () => {
    const { host, deleteMeanwhile } = await heldReading()
    const proposing = runTool(host, 'propose_strokes', { strokes: [{ soundId: FIRST, startSec: 0 }] }, 'script')
    await deleteMeanwhile()

    const outcome = await proposing
    expect(host.proposals.snapshot.waiting).toEqual([])
    expect(outcome.ok ? 'proposed' : outcome.error).toBe(
      '"Two sines" was deleted or closed while it was read, so nothing was proposed.',
    )
  })

  it('fills no sketch with it, and the sketch stays', async () => {
    const { host, deleteMeanwhile } = await heldReading()
    const drawn = host.sketches.add({ startSec: 2, durationSec: 1, row: 4, rows: 2, levels: [] })!
    const filling = runTool(host, 'fill_sketch', { sketchId: drawn.id, soundId: FIRST }, 'script')
    await deleteMeanwhile()

    const outcome = await filling
    expect(host.arrangement.strokes).toEqual([])
    expect(host.sketches.snapshot.open.map((sketch) => sketch.id)).toEqual([drawn.id])
    expect(outcome.ok ? 'filled' : outcome.error).toBe(
      '"Two sines" was deleted or closed while it was read, so nothing was put on the field.',
    )
  })

  it('paints no stroke of it either when it goes while the variant of another stroke of the call is rendered', async () => {
    const { host, engine } = await audioHost()
    await ok(host, 'create_sound', TWO_SINES)
    await ok(host, 'set_brush', { vary: { touch: 30 } })
    // The call paints the made sound and a factory sound, whose stroke plays a variant that is rendered first.
    const factory = FACTORY_SAMPLES[0]
    let rendering!: () => void
    const reached = new Promise<void>((resolve) => (rendering = resolve))
    let release!: () => void
    const held = new Promise<void>((resolve) => (release = resolve))
    const load = host.loadSample
    host.loadSample = async (sampleId, url) => {
      if (isVariantSampleId(sampleId)) {
        rendering()
        await held
      }
      return load(sampleId, url)
    }
    const painting = runTool(
      host,
      'add_strokes',
      { strokes: [{ soundId: FIRST, startSec: 0 }, { soundId: factory.id, startSec: 8 }] },
      'script',
    )
    await reached
    await ok(host, 'delete_sound', { soundId: FIRST })
    engine.forgetSample(FIRST)
    release()

    const outcome = await painting
    expect(host.arrangement.strokes).toEqual([])
    expect(host.arrangement.snapshot.sounds).toEqual([])
    expect(outcome.ok ? 'painted' : outcome.error).toBe(
      '"Two sines" was deleted or closed while it was read, so nothing was painted.',
    )
  })
})
