// The vibe in the graph: the engine reads `{ id, amount }` off the
// arrangement and makes the room behind the strokes and the medium on the
// master what `vibes.ts` says, when the document opens with one, when it is
// changed, and when it is undone. Built like `live-engine.test.ts`: the
// library's recording mocks with the real engine.wasm and plate-reverb.wasm, and
// a medium device that records what it is told.

import { readFile } from 'node:fs/promises'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'
import { afterEach, beforeAll, describe, expect, it, vi } from 'vitest'

import {
  DEFAULT_SPACE,
  ScoreDocument,
  createScore,
  parseScore,
  type Device,
  type DeviceRegistry,
  type ParamSpec,
} from '@kieranklaassen/live-mix'
import {
  asAudioContext,
  createMockContext,
  type MockAudioContext,
  type MockAudioNode,
} from '@kieranklaassen/live-mix/testing'
import type { WorkletNodeFactory } from '@kieranklaassen/live-mix/dsp'

import { standInFor } from '@/agent/testing-engine'

import { MASTER_LIMITER, createArrangementScore } from './arrangement-score'
import { VIBE_ROOM_SETTLE_MS, type LiveEngine } from './live-engine'
import {
  MEDIA,
  MEDIUM_DEVICE,
  NO_VIBE,
  VIBE_META,
  vibeMedium,
  vibeRoom,
  type MediumParams,
  type VibeSetting,
} from './vibes'

vi.mock('./instrument-processor?worker&url', () => ({ default: '/instrument-processor.js' }))
vi.mock('./engine.wasm?url', () => ({ default: '/engine.wasm' }))
vi.mock('./take-recorder-processor?worker&url', () => ({ default: '/take-recorder.js' }))

const here = dirname(fileURLToPath(import.meta.url))
let engineModule: WebAssembly.Module
let plateModule: WebAssembly.Module

const mockNodeFactory: WorkletNodeFactory = (context, name, options) =>
  (context as unknown as MockAudioContext).createWorkletNode(name, options) as unknown as AudioWorkletNode

beforeAll(async () => {
  engineModule = await WebAssembly.compile(await readFile(join(here, 'engine.wasm')))
  plateModule = await WebAssembly.compile(
    await readFile(join(here, '../../../node_modules/@kieranklaassen/live-mix/dist/wasm/plate-reverb.wasm')),
  )
})

const unit = (id: number, name: string): ParamSpec => ({
  id,
  name,
  min: 0,
  max: 1,
  default: 0,
  taper: 'linear',
  unit: '',
})

/** The medium's parameters as the library's Patina declares them, by name. */
const MEDIUM_PARAMS: Record<keyof MediumParams, ParamSpec> = {
  medium: { ...unit(0, 'Medium'), max: MEDIA.length - 1, step: 1, choices: [...MEDIA] },
  drive: unit(1, 'Drive'),
  wobble: unit(2, 'Wobble'),
  wear: unit(3, 'Wear'),
  noise: unit(4, 'Noise'),
  tone: { ...unit(5, 'Tone'), default: 0.5 },
  output: { ...unit(6, 'Output'), min: -12, max: 12, unit: 'dB' },
  mix: { ...unit(7, 'Mix'), default: 1 },
}

interface Medium {
  node: MockAudioNode
  values: Record<string, number>
  dispose: ReturnType<typeof vi.fn>
}

/** A registry entry for the medium that records every one made and what it is set to. */
function recordMedia(ctx: () => MockAudioContext, options: { fail?: boolean; made?: () => void } = {}) {
  const media: Medium[] = []
  const register = (devices: DeviceRegistry): void => {
    // Every arrangement has the master's limiter, and node cannot load its module.
    standInFor(devices, MASTER_LIMITER)
    devices.register(
      {
        id: MEDIUM_DEVICE,
        name: 'Patina',
        kind: 'wasm',
        category: 'texture',
        version: 1,
        params: MEDIUM_PARAMS,
        create: async (_context, { params = {} }) => {
          if (options.fail) throw new Error('the medium would not load')
          options.made?.()
          const node = ctx().createGain()
          const values: Record<string, number> = { ...params }
          const dispose = vi.fn()
          media.push({ node, values, dispose })
          return {
            id: MEDIUM_DEVICE,
            input: node as unknown as AudioNode,
            output: node as unknown as AudioNode,
            params: MEDIUM_PARAMS,
            setParam: (name: string, value: number) => {
              values[name] = value
            },
            getParam: (name: string) => values[name] ?? 0,
            bypass: false,
            latencySec: 0.006,
            dispose,
          } satisfies Device
        },
      },
      { replace: true },
    )
  }
  return { media, register }
}

async function build(document?: ScoreDocument, options: { fail?: boolean; made?: () => void } = {}) {
  const { LiveEngine } = await import('./live-engine')
  const ctx = createMockContext({ sampleRate: 48000 })
  const { media, register } = recordMedia(() => ctx, options)
  const live = await LiveEngine.create(
    asAudioContext(ctx) as AudioContext,
    {
      instrument: { wasm: engineModule, createNode: mockNodeFactory },
      plate: { wasm: plateModule, createNode: mockNodeFactory, processorUrl: '/wasm-device.js' },
      register,
    },
    document,
  )
  return { ctx, live, media }
}

function documentWith(vibe: VibeSetting): ScoreDocument {
  const document = new ScoreDocument(createArrangementScore())
  document.apply({ type: 'score.setMeta', patch: { [VIBE_META]: { ...vibe } } }, { history: false })
  return document
}

function setVibe(live: LiveEngine, vibe: VibeSetting): void {
  live.document.apply({ type: 'score.setMeta', patch: { [VIBE_META]: { ...vibe } } })
}

const asNode = (node: AudioNode) => node as unknown as MockAudioNode
const roomOf = (vibe: VibeSetting) => ({ ...DEFAULT_SPACE, ...vibeRoom(vibe) })

const TAPE: VibeSetting = { id: 'tape', amount: 1 }

afterEach(() => {
  vi.useRealTimers()
  vi.restoreAllMocks()
})

describe('LiveEngine vibe', () => {
  it('is clean in a new piece: the stock room, no medium made, the mix straight across the stage', async () => {
    const { live, media } = await build()
    expect(live.vibe).toEqual(NO_VIBE)
    expect(live.engine.space).toEqual(DEFAULT_SPACE)
    expect(media).toEqual([])
    expect(live.vibeStage.medium).toBeNull()
    // After the master's plate; the Tone stage of a performance follows it.
    const plate = live.masterPlate()
    expect(plate).not.toBeNull()
    expect(live.engine.master.inserts.slice(0, 3)).toEqual([plate, live.vibeStage, live.toneStage])
    await live.close()
  })

  it('opens a piece saved with a vibe in its room and on its medium before anything sounds', async () => {
    const saved: VibeSetting = { id: 'cassette', amount: 0.6 }
    const { live, media } = await build(documentWith(saved))
    expect(live.vibe).toEqual(saved)
    expect(live.engine.space).toEqual(roomOf(saved))
    expect(media).toHaveLength(1)
    expect(media[0].values).toEqual(vibeMedium(saved))
    expect(live.vibeStage.medium).not.toBeNull()
    expect(asNode(live.vibeStage.input).isConnectedTo(media[0].node)).toBe(true)
    await live.close()
  })

  it('keeps the medium right behind the master’s plate, and first on a master whose plate is taken off', async () => {
    const { live, media } = await build(documentWith(TAPE))
    const plate = live.masterPlate()!
    const limiter = live.masterEffects.inserts[1]
    const fader = asNode(live.engine.master.input)
    const stage = asNode(live.vibeStage.input)
    const medium = media[0].node
    // The whole mix with its reverb is what goes onto the tape.
    expect(live.engine.master.inserts).toEqual([plate, live.vibeStage, live.toneStage, limiter])
    expect(fader.isConnectedTo(asNode(plate.input))).toBe(true)
    expect(asNode(plate.output).isConnectedTo(stage)).toBe(true)
    expect(medium.reaches(asNode(limiter.input))).toBe(true)

    live.document.apply({ type: 'device.remove', id: 'reverb' })
    await live.whenRendered()
    expect(live.masterPlate()).toBeNull()
    expect(live.engine.master.inserts).toEqual([live.vibeStage, live.toneStage, limiter])
    // The fader feeds the stage, and the medium in it is the one that was there.
    expect(fader.isConnectedTo(stage)).toBe(true)
    expect(stage.isConnectedTo(medium)).toBe(true)
    expect(medium.reaches(asNode(limiter.input))).toBe(true)
    expect(media).toHaveLength(1)
    expect(media[0].dispose).not.toHaveBeenCalled()

    // Undone, the plate is another device, in front of the stage again.
    live.document.undo()
    await live.whenRendered()
    const back = live.masterPlate()!
    expect(back).not.toBe(plate)
    expect(live.engine.master.inserts).toEqual([back, live.vibeStage, live.toneStage, limiter])
    expect(fader.isConnectedTo(asNode(back.input))).toBe(true)
    expect(fader.isConnectedTo(stage)).toBe(false)
    expect(asNode(back.output).isConnectedTo(stage)).toBe(true)
    expect(stage.isConnectedTo(medium)).toBe(true)
    expect(media).toHaveLength(1)
    await live.close()
  })

  it('brings a piece up to this build when it took the field while the vibe was being made', async () => {
    const written = new ScoreDocument(createArrangementScore())
    written.apply({
      type: 'device.add',
      owner: 'master',
      device: { id: 'gone-1', deviceId: 'a-device-that-left', params: { amount: 1 }, bypass: false },
    })
    const old = parseScore(written.serialize())
    const errors = vi.spyOn(console, 'error').mockImplementation(() => {})
    const document = documentWith(TAPE)
    // The page is up and has no engine to ask yet: a session opened now is loaded as it is.
    const { live } = await build(document, { made: () => queueMicrotask(() => document.load(old)) })
    expect(live.unplayable).toBeNull()
    // The device this build lacks is kept where it was saved, and stood in for on the graph.
    expect(live.document.score.master.inserts.map((device) => device.id)).toEqual(['reverb', 'ambient-limiter-1', 'gone-1'])
    // The stage is behind the plate of the piece that came, with the limiter and the stand-in after the Tone stage.
    const [plate, limiter, standIn] = live.masterEffects.inserts
    expect(live.masterEffects.inserts).toHaveLength(3)
    expect(plate).toBe(live.masterPlate())
    expect(standIn.id).toBe('a-device-that-left')
    expect(live.engine.master.inserts).toEqual([plate, live.vibeStage, live.toneStage, limiter, standIn])
    // As it came it could not be made, which was said, before it was brought up.
    expect(errors).toHaveBeenCalled()
    await live.close()
  })

  it('sets aside a piece it cannot play that took the field while the vibe was being made', async () => {
    vi.spyOn(console, 'error').mockImplementation(() => {})
    const document = documentWith(TAPE)
    const foreign = createScore({ id: 'elsewhere', name: 'Elsewhere' })
    const { live } = await build(document, { made: () => queueMicrotask(() => document.load(foreign)) })
    // What the page backs up and says of when it takes the engine.
    expect(live.unplayable).toContain('"elsewhere"')
    expect(live.document.score.groups.map((group) => group.id)).toEqual(['clips'])
    await live.close()
  })

  it('follows the arrangement: the medium at once, the room once the vibe has rested', async () => {
    vi.useFakeTimers()
    const { live, media } = await build()
    const setSpace = vi.spyOn(live.engine, 'setSpace')
    setVibe(live, TAPE)
    expect(live.vibe).toEqual(TAPE)
    await vi.advanceTimersByTimeAsync(0)
    expect(media).toHaveLength(1)
    expect(media[0].values).toEqual(vibeMedium(TAPE))
    // The room is a new impulse and a new chain: it waits for the amount to stop moving.
    expect(setSpace).not.toHaveBeenCalled()
    expect(live.engine.space).toEqual(DEFAULT_SPACE)

    for (const amount of [0.9, 0.8, 0.7]) {
      await vi.advanceTimersByTimeAsync(VIBE_ROOM_SETTLE_MS / 2)
      setVibe(live, { id: 'tape', amount })
    }
    expect(setSpace).not.toHaveBeenCalled()
    // The medium kept up with every step on the way.
    await vi.advanceTimersByTimeAsync(0)
    expect(media).toHaveLength(1)
    expect(media[0].values).toEqual(vibeMedium({ id: 'tape', amount: 0.7 }))

    await vi.advanceTimersByTimeAsync(VIBE_ROOM_SETTLE_MS)
    await live.whenVibeSettled()
    expect(setSpace).toHaveBeenCalledTimes(1)
    expect(live.engine.space).toEqual(roomOf({ id: 'tape', amount: 0.7 }))
    await live.close()
  })

  it('changes nothing for an edit that leaves the vibe as it is', async () => {
    vi.useFakeTimers()
    const { live } = await build(documentWith(TAPE))
    const setSpace = vi.spyOn(live.engine, 'setSpace')
    const set = vi.spyOn(live.vibeStage, 'set')
    live.document.apply({ type: 'score.setMeta', patch: { depth: { amount: 0.5 } } })
    await vi.advanceTimersByTimeAsync(VIBE_ROOM_SETTLE_MS * 2)
    expect(setSpace).not.toHaveBeenCalled()
    expect(set).not.toHaveBeenCalled()
    await live.close()
  })

  it('takes a vibe with no medium as a room alone, and the mix off the medium it was on', async () => {
    const { live, media } = await build(documentWith(TAPE))
    setVibe(live, { id: 'fog', amount: 1 })
    await live.whenVibeSettled()
    expect(live.engine.space).toEqual(roomOf({ id: 'fog', amount: 1 }))
    expect(live.vibeStage.medium).toBeNull()
    // The one medium is kept for the next vibe that wants it.
    expect(media).toHaveLength(1)
    expect(media[0].dispose).not.toHaveBeenCalled()
    setVibe(live, { id: 'grit', amount: 1 })
    await live.whenVibeSettled()
    expect(media).toHaveLength(1)
    expect(media[0].values.medium).toBe(MEDIA.indexOf('Valve'))
    expect(live.vibeStage.medium).not.toBeNull()
    await live.close()
  })

  it('goes back with undo and forward with redo', async () => {
    const { live } = await build()
    setVibe(live, TAPE)
    await live.whenVibeSettled()
    expect(live.engine.space).toEqual(roomOf(TAPE))
    expect(live.vibeStage.medium).not.toBeNull()

    live.document.undo()
    await live.whenVibeSettled()
    expect(live.vibe).toEqual(NO_VIBE)
    expect(live.engine.space).toEqual(DEFAULT_SPACE)
    expect(live.vibeStage.medium).toBeNull()

    live.document.redo()
    await live.whenVibeSettled()
    expect(live.vibe).toEqual(TAPE)
    expect(live.engine.space).toEqual(roomOf(TAPE))
    expect(live.vibeStage.medium).not.toBeNull()
    await live.close()
  })

  it('takes the vibe of a piece that is opened over this one', async () => {
    const { live } = await build(documentWith(TAPE))
    const other = documentWith({ id: 'glass', amount: 0.8 })
    live.document.load(other.score)
    await live.whenVibeSettled()
    expect(live.vibe).toEqual({ id: 'glass', amount: 0.8 })
    expect(live.engine.space).toEqual(roomOf({ id: 'glass', amount: 0.8 }))
    expect(live.vibeStage.medium).toBeNull()
    await live.close()
  })

  it('plays on in the vibe’s room when its medium cannot be made, and says so', async () => {
    const warn = vi.spyOn(console, 'warn').mockImplementation(() => {})
    const { live, media } = await build(documentWith(TAPE), { fail: true })
    expect(media).toEqual([])
    expect(live.vibe).toEqual(TAPE)
    expect(live.engine.space).toEqual(roomOf(TAPE))
    expect(live.vibeStage.medium).toBeNull()
    expect(warn).toHaveBeenCalledWith(expect.stringMatching(/medium could not be made/), expect.any(Error))
    await live.close()
  })

  it('makes no room for a vibe still waiting when the engine closes', async () => {
    vi.useFakeTimers()
    const { live, media } = await build()
    const setSpace = vi.spyOn(live.engine, 'setSpace')
    setVibe(live, TAPE)
    await vi.advanceTimersByTimeAsync(0)
    const closing = live.close()
    await vi.advanceTimersByTimeAsync(VIBE_ROOM_SETTLE_MS * 2)
    await closing
    // Whoever waited on the vibe is let go.
    await live.whenVibeSettled()
    expect(setSpace).not.toHaveBeenCalled()
    expect(media[0].dispose).toHaveBeenCalledTimes(1)
  })
})
