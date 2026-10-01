// The bounce on the library's recording mocks: what it reads off the running
// engine, that the offline engine is told exactly what the live one is for
// the same arrangement, how the mixer and effects reach it, and where the
// file ends. The arrangement is put into the engine's score document, as the
// page does it.

import { readFile } from 'node:fs/promises'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'
import { afterEach, beforeAll, beforeEach, describe, expect, it, vi } from 'vitest'

import {
  decodeWav,
  readWavInfo,
  type Breakpoint,
  type Clip,
  type OfflineContextFactory,
  type Operation,
  type PlanarAudio,
} from '@kieranklaassen/live-mix'
import {
  MockAudioBuffer,
  advance,
  asAudioContext,
  configureMocks,
  createMockContext,
  createMockOfflineContext,
  scheduleSnapshotOf,
  type MockAudioContext,
  type MockOfflineAudioContext,
} from '@kieranklaassen/live-mix/testing'
import { type WorkletNodeFactory } from '@kieranklaassen/live-mix/dsp'

import { brushLaneId, brushTrackName, soundOps } from './arrangement-score'
import {
  BOUNCE_SILENCE_FLOOR,
  BOUNCE_TAIL_MAX_SEC,
  arrangementEndSec,
  bounce,
  captureMix,
  trimToSound,
  undecodedSamples,
} from './bounce'
import { DEFAULT_MASTER_GAIN, type LiveEngine, type LiveEngineDeviceOptions } from './live-engine'

vi.mock('./instrument-processor?worker&url', () => ({ default: '/instrument-processor.js' }))
vi.mock('./engine.wasm?url', () => ({ default: '/engine.wasm' }))

const SAMPLE_RATE = 48000
const here = dirname(fileURLToPath(import.meta.url))
let devices: LiveEngineDeviceOptions

const mockNodeFactory: WorkletNodeFactory = (context, name, options) =>
  (context as unknown as MockAudioContext).createWorkletNode(
    name,
    options,
  ) as unknown as AudioWorkletNode

beforeAll(async () => {
  const engineModule = await WebAssembly.compile(await readFile(join(here, 'engine.wasm')))
  const dattorroModule = await WebAssembly.compile(
    await readFile(
      join(here, '../../../node_modules/@kieranklaassen/live-mix/dist/wasm/dattorro.wasm'),
    ),
  )
  devices = {
    instrument: { wasm: engineModule, createNode: mockNodeFactory },
    plate: { wasm: dattorroModule, createNode: mockNodeFactory, processorUrl: '/wasm-device.js' },
  }
})

async function build() {
  const { LiveEngine } = await import('./live-engine')
  const ctx = createMockContext({ sampleRate: SAMPLE_RATE })
  const live = await LiveEngine.create(asAudioContext(ctx) as AudioContext, devices)
  return { ctx, live }
}

/** What the mocks "render": the same level on both channels, frame by frame. */
function rendered(ctx: MockOfflineAudioContext, shape: (frame: number) => number): MockAudioBuffer {
  const buffer = new MockAudioBuffer(2, ctx.length, ctx.sampleRate)
  const channel = Float32Array.from({ length: ctx.length }, (_, frame) => shape(frame))
  buffer.copyToChannel(channel, 0)
  buffer.copyToChannel(channel, 1)
  return buffer
}

/** One second of sound, so a bounce has something to end on. */
const blip = (ctx: MockOfflineAudioContext): MockAudioBuffer =>
  rendered(ctx, (frame) => (frame < SAMPLE_RATE ? 0.25 : 0))

let offline: MockOfflineAudioContext[] = []
/** Fills in the rendered audio; a test may set its own. */
let render: (ctx: MockOfflineAudioContext) => MockAudioBuffer = blip
const createContext: OfflineContextFactory = (options) => {
  const ctx = createMockOfflineContext({ ...options, render: (made) => render(made) })
  offline.push(ctx)
  return ctx as unknown as ReturnType<OfflineContextFactory>
}

beforeEach(() => {
  offline = []
  render = blip
})

function clip(id: string, sampleId: number, startSec = 0, extra: Partial<Clip> = {}): Clip {
  return {
    id,
    sourceId: String(sampleId),
    startSec,
    offsetSec: 0,
    durationSec: 2,
    fadeInSec: 0,
    fadeOutSec: 0,
    fadeCurve: 'linear',
    gainDb: 0,
    ...extra,
  }
}

const level: Breakpoint[] = [
  { timeSec: 1, value: -20, curve: 'linear' },
  { timeSec: 3, value: 0, curve: 'step' },
]

async function edit(live: LiveEngine, ...ops: Operation[]): Promise<void> {
  for (const op of ops) live.document.apply(op)
  await live.whenRendered()
}

/** Gives each sound its place in the document, then lays its strokes down. */
async function paint(live: LiveEngine, ...clips: Clip[]): Promise<void> {
  for (const placed of clips) {
    const sampleId = Number(placed.sourceId)
    await edit(
      live,
      ...soundOps(live.document.score, { sampleId, name: `Sample ${sampleId}` }),
      { type: 'clip.add', track: brushTrackName(sampleId), clip: placed },
    )
  }
}

function brush(live: LiveEngine, sampleId: number) {
  const found = live.brushTrack(sampleId)
  if (!found) throw new Error(`no brush track for ${sampleId}`)
  return found
}

/** Two sounds, a crossfade, a loudness trim and a level lane. */
async function arrange(live: LiveEngine): Promise<void> {
  await live.loadSample(7, new ArrayBuffer(4))
  await live.loadSample(9, new ArrayBuffer(4))
  await paint(
    live,
    clip('a', 7, 0, { fadeOutSec: 0.5 }),
    clip('b', 7, 1.5, { fadeInSec: 0.5, gainDb: -6 }),
    clip('c', 9, 2.5, { durationSec: 1.5 }),
  )
  await edit(live, { type: 'lane.setBreakpoints', id: brushLaneId(7), breakpoints: level })
}

function tone(frames: number, amplitude: (frame: number) => number): Float32Array {
  return Float32Array.from({ length: frames }, (_, frame) => amplitude(frame))
}

function planar(...channels: Float32Array[]): PlanarAudio {
  return { channels, sampleRate: SAMPLE_RATE }
}

describe('captureMix', () => {
  it('reads the strokes, the level lanes and the mixer off the running engine', async () => {
    const { live } = await build()
    await arrange(live)
    live.setMasterGain(0.5)
    live.setReverbParam('decay', 0.9)
    live.clips.strip.setLevel(0.7)
    const [seven, nine] = live.brushTracks()
    seven.track.strip.setLevel(0.4)
    seven.track.strip.setPan(-0.5)
    nine.track.strip.setMute(true)
    nine.track.strip.setSolo(true)

    const mix = captureMix(live)
    expect(mix.sampleRate).toBe(SAMPLE_RATE)
    expect(mix.masterLevel).toBe(0.5)
    expect(mix.plate.id).toBe('dattorro')
    expect(mix.plate.params.decay).toBe(0.9)
    expect(mix.plateBypass).toBe(false)
    expect(mix.clips.strip.level).toBe(0.7)
    expect(mix.brushes.map((brush) => brush.sampleId)).toEqual([7, 9])
    expect(mix.brushes[0].clips.map((placed) => placed.id)).toEqual(['a', 'b'])
    expect(mix.brushes[0].automation.map(({ timeSec, value }) => [timeSec, value])).toEqual([
      [1, -20],
      [3, 0],
    ])
    expect(mix.brushes[0].strip).toEqual({
      inputGain: 1,
      level: 0.4,
      pan: -0.5,
      mute: false,
      solo: false,
    })
    expect(mix.brushes[1].strip).toMatchObject({ mute: true, solo: true })
    expect(mix.brushes[0].buffer).toBe(live.sample(7)?.buffer)
    expect(arrangementEndSec(mix)).toBe(4)
    expect(undecodedSamples(mix)).toEqual([])
  })

  it('is a copy: editing the arrangement afterwards does not reach it', async () => {
    const { live } = await build()
    await arrange(live)
    const mix = captureMix(live)
    await edit(
      live,
      { type: 'clip.remove', track: brushTrackName(7), id: 'a' },
      { type: 'clip.remove', track: brushTrackName(7), id: 'b' },
      { type: 'lane.setBreakpoints', id: brushLaneId(7), breakpoints: [] },
    )
    brush(live, 7).track.strip.setLevel(0.1)
    expect(mix.brushes[0].clips).toHaveLength(2)
    expect(mix.brushes[0].automation).toHaveLength(2)
    expect(mix.brushes[0].strip.level).toBe(1)
  })

  it('lists each chain’s effects after its pinned insert, without the bypassed ones', async () => {
    const { ctx, live } = await build()
    await arrange(live)
    const context = asAudioContext(ctx)
    const { track } = brush(live, 7)
    const filter = await live.engine.devices.create('filter', context, {
      params: { frequency: 400 },
    })
    const delay = await live.engine.devices.create('delay', context)
    delay.bypass = true
    track.strip.addInsert(filter)
    track.strip.addInsert(delay)
    live.engine.master.addInsert(await live.engine.devices.create('eq3', context))

    const mix = captureMix(live)
    // The level trim (brush) and the plate (master) are pinned, and built with the graph.
    expect(mix.brushes[0].effects.map((effect) => effect.id)).toEqual(['filter'])
    expect(mix.brushes[0].effects[0].params.frequency).toBe(400)
    expect(mix.brushes[1].effects).toEqual([])
    expect(mix.masterEffects.map((effect) => effect.id)).toEqual(['eq3'])
  })

  it('names the sounds that are painted but not decoded', async () => {
    const { live } = await build()
    await paint(live, clip('a', 7))
    const mix = captureMix(live)
    expect(mix.brushes[0].buffer).toBeNull()
    expect(undecodedSamples(mix)).toEqual([7])
  })
})

describe('bounce', () => {
  it('renders one pass from the start, without the loop, as long as the strokes plus the tail', async () => {
    const { live } = await build()
    await arrange(live)
    const result = await bounce(live, { devices, createContext })

    expect(offline).toHaveLength(1)
    const [ctx] = offline
    expect(ctx.renderCount).toBe(1)
    expect(ctx.sampleRate).toBe(SAMPLE_RATE)
    expect(ctx.length).toBe((4 + BOUNCE_TAIL_MAX_SEC) * SAMPLE_RATE)
    const starts = ctx.sources.map((source) => source.startCalls.calls[0]?.[0] as number).sort()
    expect(starts).toEqual([0, 1.5, 2.5])
    expect(result.arrangementSec).toBe(4)
  })

  it('tells the offline graph exactly what the live engine tells its own', async () => {
    vi.useFakeTimers()
    configureMocks({ advanceTimers: vi.advanceTimersByTimeAsync })
    try {
      const { ctx, live } = await build()
      await arrange(live)
      live.engine.transport.start(0)
      await advance(ctx, 6, 40)
      // Before pausing: a pause stops the voices, which a render never does.
      const played = scheduleSnapshotOf(ctx)
      live.engine.transport.pause()

      // Read as rendering starts: afterwards the bounce disposes its engine, which stops the voices too.
      let told: ReturnType<MockOfflineAudioContext['scheduleSnapshot']> | undefined
      render = (offlineCtx) => {
        told = offlineCtx.scheduleSnapshot()
        return blip(offlineCtx)
      }
      await bounce(live, { devices, createContext })
      expect(told?.sources).toHaveLength(3)
      expect(told?.sources).toEqual(played.sources)
      expect(told?.params).toEqual(played.params)
    } finally {
      configureMocks({})
      vi.useRealTimers()
    }
  })

  it('is the same every time', async () => {
    const { live } = await build()
    await arrange(live)
    await bounce(live, { devices, createContext })
    await bounce(live, { devices, createContext })
    expect(offline[0].scheduleSnapshot().sources).toHaveLength(3)
    expect(offline[0].scheduleSnapshot()).toEqual(offline[1].scheduleSnapshot())
  })

  it('carries the mixer over, set from the first frame instead of ramped', async () => {
    const { live } = await build()
    await arrange(live)
    live.setMasterGain(0.5)
    live.setReverbParam('decay', 0.9)
    live.clips.strip.setPan(0.25)
    const [seven, nine] = live.brushTracks()
    seven.track.strip.setLevel(0.4)
    nine.track.strip.setSolo(true)

    // The render's engine is disposed with the bounce, so read it while it is built.
    const result = await bounce(live, { devices, createContext })
    expect(result.arrangementSec).toBe(4)
    const [ctx] = offline
    // Master fader: the first gain, created at the captured level.
    expect(ctx.gains[0].gain.value).toBe(0.5)
    expect(ctx.gains[0].gain.events).toEqual([])
    // The plate starts on the captured values (processor options), not on a message.
    const plate = ctx.workletNodes[1]
    const options = plate.options?.processorOptions as { params: [number, number][] }
    expect(options.params).toContainEqual([expect.any(Number), 0.9])
    expect(plate.port.posted.calls).toEqual([])
    // Every strip setting is one event at time zero with no time constant.
    const settings = [...ctx.gains, ...ctx.panners].flatMap((node) =>
      ('pan' in node ? node.pan : node.gain).events.filter(
        (event) => event.method === 'setTargetAtTime' && event.args[2] === 0,
      ),
    )
    expect(settings.map((event) => event.args)).toEqual(
      expect.arrayContaining([
        [0.4, 0, 0],
        [0.25, 0, 0],
        // The solo on the second sound closes the first one's gate.
        [0, 0, 0],
      ]),
    )
    expect(settings.every((event) => event.args[1] === 0)).toBe(true)
  })

  it('leaves the live engine as it was', async () => {
    const { ctx, live } = await build()
    await arrange(live)
    const before = scheduleSnapshotOf(ctx)
    const nodes = ctx.gains.length
    await bounce(live, { devices, createContext })
    expect(scheduleSnapshotOf(ctx)).toEqual(before)
    expect(ctx.gains).toHaveLength(nodes)
    expect(live.brushTracks().map((brush) => brush.track.clips.all().length)).toEqual([2, 1])
    expect(live.sample(7)).toBeDefined()
  })

  it('rebuilds each chain’s effects with their settings', async () => {
    const { ctx, live } = await build()
    await arrange(live)
    const context = asAudioContext(ctx)
    brush(live, 7).track.strip.addInsert(
      await live.engine.devices.create('filter', context, { params: { frequency: 400, q: 2 } }),
    )
    const bypassed = await live.engine.devices.create('delay', context)
    bypassed.bypass = true
    live.engine.master.addInsert(bypassed)

    await bounce(live, { devices, createContext })
    const [rendered] = offline
    expect(rendered.filters).toHaveLength(1)
    expect(rendered.filters[0].frequency.value).toBe(400)
    expect(rendered.filters[0].Q.value).toBe(2)
    // Set outright when the device is made, so nothing glides in at the start.
    expect(rendered.filters[0].frequency.events).toEqual([])
    // The bypassed delay is not rebuilt.
    expect(rendered.delays).toHaveLength(0)
  })

  it('refuses an effect it cannot make again', async () => {
    const { ctx, live } = await build()
    await arrange(live)
    const node = asAudioContext(ctx).createGain()
    live.engine.master.addInsert({
      id: 'hosted-plugin',
      input: node,
      output: node,
      params: {},
      setParam: () => {},
      getParam: () => 0,
      bypass: false,
      latencySec: 0,
      dispose: () => node.disconnect(),
    })
    await expect(bounce(live, { devices, createContext })).rejects.toThrow(/hosted-plugin/)
  })

  it('has nothing to render on an empty field, and waits for a sound that is still decoding', async () => {
    const { live } = await build()
    await expect(bounce(live, { devices, createContext })).rejects.toThrow(/paint a stroke/)
    await paint(live, clip('a', 7))
    await expect(bounce(live, { devices, createContext })).rejects.toThrow(/still loading/)
    expect(offline).toHaveLength(0)
  })

  it('writes a 24-bit WAV that ends where the tail does', async () => {
    const { live } = await build()
    await arrange(live)
    // Full level for the 4 s of strokes, then a tail that is gone 3 s later.
    const strokes = 4 * SAMPLE_RATE
    const tail = 3 * SAMPLE_RATE
    render = (ctx) =>
      rendered(ctx, (frame) =>
        frame < strokes ? 0.5 : frame < strokes + tail ? 0.5 * (1 - (frame - strokes) / tail) : 0,
      )

    const result = await bounce(live, { devices, createContext })
    expect(result.arrangementSec).toBe(4)
    // 7 s of sound plus the quarter-second margin, give or take the last frames under the floor.
    expect(result.durationSec).toBeGreaterThan(7.2)
    expect(result.durationSec).toBeLessThanOrEqual(7.25)
    expect(result.peak).toBeCloseTo(0.5, 6)

    const info = readWavInfo(result.wav)
    expect(info).toMatchObject({ sampleRate: SAMPLE_RATE, channelCount: 2, bitDepth: 24 })
    const decoded = decodeWav(result.wav)
    expect(decoded.channels[0]).toHaveLength(result.audio.channels[0].length)
    expect(decoded.channels[0][SAMPLE_RATE]).toBeCloseTo(0.5, 5)
  })

  it('ends with the sound when the last stroke is silent, and has no file for a silent mix', async () => {
    const { live } = await build()
    await arrange(live)
    // The strokes run to 4 s; only the first second sounds.
    const short = await bounce(live, { devices, createContext })
    expect(short.arrangementSec).toBe(4)
    expect(short.durationSec).toBe(1.25)

    render = (ctx) => rendered(ctx, () => 0)
    await expect(bounce(live, { devices, createContext })).rejects.toThrow(/silent or muted/)
  })

  it('keeps the master at its default when the fader was never moved', async () => {
    const { live } = await build()
    await arrange(live)
    await bounce(live, { devices, createContext })
    expect(offline[0].gains[0].gain.value).toBe(DEFAULT_MASTER_GAIN)
  })
})

describe('trimToSound', () => {
  const second = SAMPLE_RATE

  it('ends after the last frame above the floor, plus the margin', () => {
    // Audible for 6 s, then just under the floor.
    const channel = tone(10 * second, (frame) =>
      frame < 6 * second ? 0.1 : BOUNCE_SILENCE_FLOOR * 0.9,
    )
    const trimmed = trimToSound(planar(channel), { marginSec: 0.5 })
    expect(trimmed.sampleRate).toBe(SAMPLE_RATE)
    expect(trimmed.channels[0]).toHaveLength(6.5 * second)
    // Untouched: a tail that ended by itself needs no fade.
    expect(trimmed.channels[0][6 * second - 1]).toBeCloseTo(0.1, 6)
  })

  it('keeps the silence before the first stroke', () => {
    const channel = tone(10 * second, (frame) =>
      frame >= 2 * second && frame < 3 * second ? 0.1 : 0,
    )
    const trimmed = trimToSound(planar(channel), { marginSec: 0 })
    expect(trimmed.channels[0]).toHaveLength(3 * second)
    expect(trimmed.channels[0][second]).toBe(0)
    expect(trimmed.channels[0][2 * second]).toBeCloseTo(0.1, 6)
  })

  it('takes the longest channel\u2019s tail', () => {
    const left = tone(10 * second, (frame) => (frame < 5 * second ? 0.1 : 0))
    const right = tone(10 * second, (frame) => (frame < 7 * second ? 0.1 : 0))
    const trimmed = trimToSound(planar(left, right), { marginSec: 0 })
    expect(trimmed.channels.map((channel) => channel.length)).toEqual([7 * second, 7 * second])
  })

  it('fades a tail that is still sounding where the render stops', () => {
    const channel = tone(10 * second, () => 0.2)
    const trimmed = trimToSound(planar(channel), { fadeSec: 2 })
    const out = trimmed.channels[0]
    expect(out).toHaveLength(10 * second)
    expect(out[8 * second - 1]).toBeCloseTo(0.2, 6)
    expect(out[9 * second]).toBeLessThan(0.2)
    expect(out[9 * second]).toBeGreaterThan(0.1)
    expect(Math.abs(out[10 * second - 1])).toBeLessThan(1e-6)
    // The caller's audio is not written to.
    expect(channel[10 * second - 1]).toBeCloseTo(0.2, 6)
  })

  it('comes back empty when nothing is above the floor', () => {
    const quiet = tone(2 * second, () => BOUNCE_SILENCE_FLOOR * 0.5)
    const trimmed = trimToSound(planar(quiet, quiet))
    expect(trimmed.channels.map((channel) => channel.length)).toEqual([0, 0])
  })
})
