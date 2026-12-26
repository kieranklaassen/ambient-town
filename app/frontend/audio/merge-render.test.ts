// The render of a merge: what of the mix it plays, and what the take keeps
// of it. As in `bounce.test.ts`, the engine is built on the library's mocks,
// which play nothing: what is checked is the graph a render is made of and
// the arithmetic on its audio. The sound itself is measured in a browser
// (`docs/stroke-merge.md`).
import { readFile } from 'node:fs/promises'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'
import { beforeAll, beforeEach, describe, expect, it, vi } from 'vitest'

import {
  JOIN_EASE_SECONDS,
  ScoreDocument,
  type Clip,
  type OfflineContextFactory,
  type Operation,
  type PlanarAudio,
} from '@kieranklaassen/live-mix'
import {
  MockAudioBuffer,
  asAudioContext,
  createMockContext,
  createMockOfflineContext,
  type MockAudioContext,
  type MockOfflineAudioContext,
} from '@kieranklaassen/live-mix/testing'
import { type WorkletNodeFactory } from '@kieranklaassen/live-mix/dsp'

import { standInFor } from '@/agent/testing-engine'
import { mergeOps } from '@/pages/live/channel-merge'

import { MASTER_LIMITER, MASTER_REVERB_DEVICE, brushTrackName, soundOps } from './arrangement-score'
import { BOUNCE_TAIL_MAX_SEC, captureMix } from './bounce'
import { deskOps, desksHere } from './desks'
import { type LiveEngine, type LiveEngineDeviceOptions } from './live-engine'
import {
  MERGE_EASE_SEC,
  MERGE_LOADING_SOUND,
  mergeMix,
  renderMerge,
  shapeMerged,
  type MergeSound,
} from './merge-render'
import { NO_VIBE } from './vibes'

vi.mock('./instrument-processor?worker&url', () => ({ default: '/instrument-processor.js' }))
vi.mock('./engine.wasm?url', () => ({ default: '/engine.wasm' }))

const SAMPLE_RATE = 48000
const here = dirname(fileURLToPath(import.meta.url))
let devices: LiveEngineDeviceOptions

/** The sine core's processor answers a `sync` once it has handled what came before it; so does its mock. */
const mockNodeFactory: WorkletNodeFactory = (context, name, options) => {
  const node = (context as unknown as MockAudioContext).createWorkletNode(name, options)
  const post = node.port.postMessage.bind(node.port)
  node.port.postMessage = (message: unknown, transfer?: unknown[]) => {
    post(message, transfer)
    const sent = message as { type?: string; id?: number }
    if (sent.type === 'sync') queueMicrotask(() => node.port.receive({ type: 'synced', id: sent.id }))
  }
  return node as unknown as AudioWorkletNode
}

beforeAll(async () => {
  const engineModule = await WebAssembly.compile(await readFile(join(here, 'engine.wasm')))
  const plateModule = await WebAssembly.compile(
    await readFile(join(here, '../../../node_modules/@kieranklaassen/live-mix/dist/wasm/plate-reverb.wasm')),
  )
  devices = {
    instrument: { wasm: engineModule, createNode: mockNodeFactory },
    plate: { wasm: plateModule, createNode: mockNodeFactory, processorUrl: '/wasm-device.js' },
  }
})

async function build(document?: ScoreDocument) {
  const { LiveEngine } = await import('./live-engine')
  const ctx = createMockContext({ sampleRate: SAMPLE_RATE })
  // Every arrangement has the master's limiter, and node cannot load its module.
  const live = await LiveEngine.create(
    asAudioContext(ctx) as AudioContext,
    { ...devices, register: (registry) => void standInFor(registry, MASTER_LIMITER) },
    document,
  )
  return { ctx, live }
}

let offline: MockOfflineAudioContext[] = []
/** What the mocks "render": a level on the left and another on the right, all the way through. */
let levels: [number, number] = [0.25, 0.25]
const createContext: OfflineContextFactory = (options) => {
  const ctx = createMockOfflineContext({
    ...options,
    render: (made) => {
      const buffer = new MockAudioBuffer(2, made.length, made.sampleRate)
      buffer.getChannelData(0).fill(levels[0])
      buffer.getChannelData(1).fill(levels[1])
      return buffer
    },
  })
  offline.push(ctx)
  return ctx as unknown as ReturnType<OfflineContextFactory>
}

beforeEach(() => {
  offline = []
  levels = [0.25, 0.25]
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

async function edit(live: LiveEngine, ...ops: Operation[]): Promise<void> {
  for (const op of ops) live.document.apply(op)
  await live.whenRendered()
}

/** Three sounds with a stroke or two each, the first of them at second 4. */
async function arrange(live: LiveEngine): Promise<void> {
  for (const sampleId of [7, 8, 9]) {
    await live.loadSample(sampleId, new ArrayBuffer(4))
    await edit(live, ...soundOps(live.document.score, { sampleId, name: `Sample ${sampleId}` }))
  }
  await edit(
    live,
    { type: 'clip.add', track: brushTrackName(7), clip: clip('a', 7, 4) },
    { type: 'clip.add', track: brushTrackName(7), clip: clip('b', 7, 8) },
    { type: 'clip.add', track: brushTrackName(8), clip: clip('c', 8, 6) },
    { type: 'clip.add', track: brushTrackName(9), clip: clip('d', 9, 5) },
  )
}

function brush(live: LiveEngine, sampleId: number) {
  const found = live.brushTrack(sampleId)
  if (!found) throw new Error(`no brush track for ${sampleId}`)
  return found
}

/** The strokes of a sound as a merge hands them over: the first at second 0. */
const sound = (sampleId: number, ...clips: Clip[]): MergeSound => ({ sampleId, clips, automation: [] })

const audioOf = (live: LiveEngine) => (sampleId: number) => live.sample(sampleId)?.buffer ?? null

describe('the mix a merge renders', () => {
  it('has only the sounds of the merge, with the strokes the merge names', async () => {
    const { live } = await build()
    await arrange(live)
    const mix = mergeMix(
      captureMix(live),
      { sounds: [sound(7, clip('a', 7, 0), clip('b', 7, 4))], through: 'nothing' },
      audioOf(live),
    )
    expect(mix.brushes.map((each) => each.sampleId)).toEqual([7])
    expect(mix.brushes[0].clips.map((each) => [each.id, each.startSec])).toEqual([['a', 0], ['b', 4]])
    expect(mix.brushes[0].buffer).toBe(live.sample(7)?.buffer)
  })

  it('leaves out everything after the sounds: the Master, the plate, the vibe and the bus of all painted sound', async () => {
    const { live } = await build()
    await arrange(live)
    live.setMasterGain(0.5)
    live.clips.strip.setLevel(0.7)
    live.clips.strip.setPan(0.3)
    const playing = captureMix(live)
    // The plate is the first of the master's effects, with the vibe's medium behind it.
    expect(playing.masterEffects.map((each) => each.id)).toEqual([MASTER_REVERB_DEVICE, MASTER_LIMITER])
    expect(playing.masterStagesAt).toBe(1)
    expect(playing.masterEffects[0].params.mix).toBeGreaterThan(0)

    const mix = mergeMix(playing, { sounds: [sound(7, clip('a', 7))], through: 'channel' }, audioOf(live))
    expect(mix.masterLevel).toBe(1)
    // The plate is not in it at all, and the medium has nothing to come after.
    expect(mix.masterEffects).toEqual([])
    expect(mix.masterStagesAt).toBe(0)
    expect(mix.vibe).toBe(NO_VIBE)
    expect(mix.clips).toEqual({ strip: { inputGain: 1, level: 1, pan: 0, mute: false, solo: false }, effects: [] })
    // The mix the engine plays is as it was.
    expect(playing.masterEffects.map((each) => each.id)).toEqual([MASTER_REVERB_DEVICE, MASTER_LIMITER])
    expect(playing.masterEffects[0].params.mix).toBeGreaterThan(0)
    expect(playing.masterStagesAt).toBe(1)
  })

  it('plays through nothing of a strip that stays live', async () => {
    const { ctx, live } = await build()
    await arrange(live)
    const { track } = brush(live, 7)
    track.strip.setLevel(0.4)
    track.strip.setPan(-0.5)
    track.strip.addInsert(await live.engine.devices.create('filter', asAudioContext(ctx)))
    const mix = mergeMix(captureMix(live), { sounds: [sound(7, clip('a', 7))], through: 'nothing' }, audioOf(live))
    expect(mix.brushes[0].strip).toEqual({ inputGain: 1, level: 1, pan: 0, mute: false, solo: false })
    expect(mix.brushes[0].effects).toEqual([])
    expect(mix.channels).toEqual([])
  })

  it('plays through a strip that is printed, as it is set and as it is heard', async () => {
    const { ctx, live } = await build()
    await arrange(live)
    const { track } = brush(live, 7)
    track.strip.setLevel(0.4)
    track.strip.setPan(-0.5)
    track.strip.setMute(true)
    brush(live, 8).track.strip.setSolo(true)
    track.strip.addInsert(await live.engine.devices.create('filter', asAudioContext(ctx)))
    const mix = mergeMix(
      captureMix(live),
      { sounds: [sound(7, clip('a', 7)), sound(8, clip('c', 8, 2))], through: 'channel' },
      audioOf(live),
    )
    // A mute or a solo says what is listened to now; the merged stroke has what its parts play.
    expect(mix.brushes[0].strip).toEqual({ inputGain: 1, level: 0.4, pan: -0.5, mute: false, solo: false })
    expect(mix.brushes[1].strip).toMatchObject({ mute: false, solo: false })
    expect(mix.brushes[0].effects.map((each) => each.id)).toEqual(['filter'])
  })

  it('leaves out each channel\'s strip of the desk the mix is on, which a bounce has', async () => {
    const { live } = await build()
    for (const desk of desksHere()) standInFor(live.engine.devices, desk)
    await arrange(live)
    await edit(live, ...mergeOps(live.document.score, 7, 8, 'into'))
    await edit(live, ...deskOps(live.document.score, desksHere()[0]))
    const playing = captureMix(live)
    const strips = [...playing.brushes, ...(playing.channels ?? [])].flatMap((each) => each.effects.filter((effect) => effect.desk))
    // One on the bus the two sounds share, and one on the sound that has a channel of its own.
    expect(strips.map((effect) => effect.id)).toEqual([desksHere()[0], desksHere()[0]])
    const mix = mergeMix(
      playing,
      { sounds: [sound(7, clip('a', 7)), sound(8, clip('c', 8, 2)), sound(9, clip('d', 9, 1))], through: 'channel' },
      audioOf(live),
    )
    expect(mix.brushes.map((each) => each.effects)).toEqual([[], [], []])
    expect(mix.channels?.map((each) => each.effects)).toEqual([[]])
  })

  it('renders the bus of a merged channel only where the whole channel is printed', async () => {
    const { live } = await build()
    await arrange(live)
    await edit(live, ...mergeOps(live.document.score, 7, 8, 'into'))
    live.channelBus(8)?.strip.setLevel(0.6)
    const playing = captureMix(live)
    expect(playing.channels?.map((each) => each.sampleId)).toEqual([8])
    const sounds = [sound(7, clip('a', 7)), sound(8, clip('c', 8, 2))]

    // The bus stays on the mixer: each sound's own track is in the audio, and feeds nothing.
    const track = mergeMix(playing, { sounds, through: 'track' }, audioOf(live))
    expect(track.channels).toEqual([])
    expect(track.brushes.every((each) => each.channel === undefined)).toBe(true)

    // With a third sound the channels differ, and the bus is in the audio with its sounds.
    const whole = mergeMix(playing, { sounds: [...sounds, sound(9, clip('d', 9, 1))], through: 'channel' }, audioOf(live))
    expect(whole.channels?.map((each) => [each.sampleId, each.strip.level])).toEqual([[8, 0.6]])
    expect(whole.brushes.map((each) => each.channel)).toEqual([8, 8, undefined])
  })

  it('says so when a sound of the merge has no audio yet', async () => {
    const { live } = await build()
    await arrange(live)
    live.forgetSample(7)
    expect(() => mergeMix(captureMix(live), { sounds: [sound(7, clip('a', 7))], through: 'nothing' }, audioOf(live))).toThrow(
      MERGE_LOADING_SOUND,
    )
  })
})

function planar(...channels: Float32Array[]): PlanarAudio {
  return { channels, sampleRate: 100 }
}

const ramp = (frames: number, of: (frame: number) => number) => Float32Array.from({ length: frames }, (_, frame) => of(frame))

describe('the audio a merged take keeps', () => {
  it('is the span and the moment in which the last stroke is let go, where nothing rings on', () => {
    expect(MERGE_EASE_SEC).toBe(JOIN_EASE_SECONDS)
    const rendered = planar(ramp(400, (frame) => frame), ramp(400, (frame) => -frame))
    const kept = shapeMerged(rendered, { spanSec: 2, tail: false, mono: false })
    // Two seconds and 5 ms at 100 frames a second: the half frame is kept whole.
    expect(kept.channels.map((channel) => channel.length)).toEqual([201, 201])
    expect(kept.channels[0][200]).toBe(200)
    expect(kept.sampleRate).toBe(100)
  })

  it('is never longer than what was rendered', () => {
    const rendered = planar(new Float32Array(150), new Float32Array(150))
    expect(shapeMerged(rendered, { spanSec: 2, tail: false, mono: false }).channels[0]).toHaveLength(150)
  })

  it('ends where its sound does with a tail, and not before the span is over', () => {
    const rings = planar(ramp(1000, (frame) => (frame < 520 ? 0.5 : 0)), ramp(1000, (frame) => (frame < 520 ? 0.5 : 0)))
    const tailed = shapeMerged(rings, { spanSec: 2, tail: true, mono: false })
    expect(tailed.channels[0].length).toBeGreaterThanOrEqual(520)
    expect(tailed.channels[0].length).toBeLessThan(1000)

    const quiet = planar(ramp(1000, (frame) => (frame < 50 ? 0.5 : 0)), ramp(1000, (frame) => (frame < 50 ? 0.5 : 0)))
    expect(shapeMerged(quiet, { spanSec: 2, tail: true, mono: false }).channels[0]).toHaveLength(201)
  })

  it('is one channel where the merge says so: the two of the render in one', () => {
    const rendered = planar(ramp(300, () => 0.5), ramp(300, () => 0.25))
    const mono = shapeMerged(rendered, { spanSec: 1, tail: false, mono: true })
    expect(mono.channels).toHaveLength(1)
    expect(mono.channels[0]).toHaveLength(101)
    expect(mono.channels[0][10]).toBeCloseTo(0.375, 6)
  })
})

describe('rendering a merge', () => {
  it('plays only the merged strokes, once, from second 0, for the span and the let-go', async () => {
    const { live } = await build()
    await arrange(live)
    const audio = await renderMerge(live, {
      sounds: [sound(7, clip('a', 7, 0), clip('b', 7, 4))],
      through: 'nothing',
      spanSec: 6,
      tail: false,
      mono: false,
      devices,
      createContext,
    })
    expect(offline).toHaveLength(1)
    const [ctx] = offline
    expect(ctx.renderCount).toBe(1)
    expect(ctx.sampleRate).toBe(SAMPLE_RATE)
    expect(ctx.length).toBe((6 + MERGE_EASE_SEC) * SAMPLE_RATE)
    expect(ctx.sources.map((source) => source.startCalls.calls[0]?.[0] as number).sort()).toEqual([0, 4])
    // Nothing of the Master's is made for it: the two instrument cores are its only worklets, and no plate is one.
    expect(ctx.workletNodes.map((node) => node.name)).toEqual(['ambient-instrument', 'ambient-instrument'])
    expect(audio.sampleRate).toBe(SAMPLE_RATE)
    expect(audio.channels.map((channel) => channel.length)).toEqual([ctx.length, ctx.length])
    // The piece is as it was: a render reads the engine, and plays on another.
    expect(live.document.score.tracks.find((track) => track.id === brushTrackName(7))).toMatchObject({
      clips: [{ id: 'a', startSec: 4 }, { id: 'b', startSec: 8 }],
    })
  })

  it('runs on for what rings where a place or a channel is printed, and keeps it to where the sound ends', async () => {
    const { live } = await build()
    await arrange(live)
    const audio = await renderMerge(live, {
      sounds: [sound(7, clip('a', 7, 0)), sound(8, clip('c', 8, 2))],
      through: 'channel',
      spanSec: 4,
      tail: true,
      mono: false,
      devices,
      createContext,
    })
    const [ctx] = offline
    expect(ctx.length).toBe((4 + BOUNCE_TAIL_MAX_SEC) * SAMPLE_RATE)
    expect(ctx.sources.map((source) => source.startCalls.calls[0]?.[0] as number).sort()).toEqual([0, 2])
    // The mocks sound all the way through, so the take is the whole render.
    expect(audio.channels[0]).toHaveLength(ctx.length)
  })

  it('gives one channel where every part had one', async () => {
    const { live } = await build()
    await arrange(live)
    levels = [0.5, 0.3]
    const audio = await renderMerge(live, {
      sounds: [sound(7, clip('a', 7, 0), clip('b', 7, 4))],
      through: 'nothing',
      spanSec: 6,
      tail: false,
      mono: true,
      devices,
      createContext,
    })
    expect(audio.channels).toHaveLength(1)
    expect(audio.channels[0][1000]).toBeCloseTo(0.4, 6)
  })

  it('makes nothing of a sound that has no audio', async () => {
    const { live } = await build()
    await arrange(live)
    live.forgetSample(7)
    await expect(
      renderMerge(live, {
        sounds: [sound(7, clip('a', 7, 0))],
        through: 'nothing',
        spanSec: 2,
        tail: false,
        mono: false,
        devices,
        createContext,
      }),
    ).rejects.toThrow(MERGE_LOADING_SOUND)
    expect(offline).toEqual([])
  })
})
