import { describe, expect, it, vi } from 'vitest'

import type { PlanarAudio } from '@kieranklaassen/live-mix'
import { FACTORY_SOUNDS } from '@kieranklaassen/live-mix/dsp'

import { PRESETS } from './factory'
import { renderJobKey, type RenderJob } from './render-jobs'
import type { RenderRunner } from './render-pool'
import { MemoryRenderStore, type RenderStore, type SoundLook } from './render-store'
import { NotInBackground, Renders } from './renders'
import { Warmer } from './warmer'

vi.mock('./instrument-processor?worker&url', () => ({ default: '/instrument-processor.js' }))
vi.mock('./engine.wasm?url', () => ({ default: '/engine.wasm' }))

const [pad, bell] = FACTORY_SOUNDS
const job = (soundId: string): RenderJob => ({ kind: 'sound', soundId })
const tick = () => new Promise<void>((resolve) => setTimeout(resolve, 0))

function setup(store: RenderStore = new MemoryRenderStore(), sampleRate = 48000, offThread = true) {
  const run = vi.fn(
    async (_job: RenderJob, rate: number): Promise<PlanarAudio> => ({
      sampleRate: rate,
      channels: [new Float32Array(8).fill(0.5)],
    }),
  )
  const runner: RenderRunner = { lanes: 3, offThread, run, dispose: () => {} }
  const renders = new Renders({ runner, store: Promise.resolve(store), warmer: new Warmer({ lanes: 3 }), sampleRate })
  return { renders, run, store }
}

describe('Renders', () => {
  it('renders a job once, keeps it, and reads it back from then on', async () => {
    const { renders, run, store } = setup()
    expect(renders.kept(job(pad.id))).toBe(false)
    const audio = await renders.audio(job(pad.id), 'now')
    expect(audio.sampleRate).toBe(48000)
    await tick()
    expect(renders.kept(job(pad.id))).toBe(true)
    expect(renders.keptBytes).toBe(32)

    // A later visit: the same store, a new page.
    const later = setup(store)
    await later.renders.ready()
    expect(later.renders.kept(job(pad.id))).toBe(true)
    await later.renders.audio(job(pad.id), 'now')
    expect(later.run).not.toHaveBeenCalled()
    expect(later.renders.counts).toEqual({ rendered: 0, read: 1 })
    expect(run).toHaveBeenCalledTimes(1)
    expect(renders.counts).toEqual({ rendered: 1, read: 0 })
  })

  it('makes a job once when it is asked for twice while on its way', async () => {
    const { renders, run } = setup()
    const [guess, asked] = await Promise.all([
      renders.audio(job(pad.id), 'idle'),
      renders.audio(job(pad.id), 'now'),
    ])
    expect(guess).toBe(asked)
    expect(run).toHaveBeenCalledTimes(1)
    await renders.audio(job(bell.id), 'now')
    expect(run).toHaveBeenCalledTimes(2)
  })

  it('renders again what was kept at another rate', async () => {
    const store = new MemoryRenderStore()
    await store.put(renderJobKey(job(pad.id))!, {
      sampleRate: 44100,
      channels: [new Float32Array(8)],
    })
    const { renders, run } = setup(store, 48000)
    const audio = await renders.audio(job(pad.id), 'now')
    expect(audio.sampleRate).toBe(48000)
    expect(run).toHaveBeenCalledTimes(1)
  })

  it('renders a job that has no name each time, and keeps none of it', async () => {
    const { renders, run, store } = setup()
    const unnamed: RenderJob = {
      kind: 'preset',
      patch: PRESETS[0],
      sample: { key: null, audio: { sampleRate: 48000, channels: [new Float32Array(4)] } },
    }
    await renders.audio(unnamed, 'now')
    await renders.audio(unnamed, 'now')
    await tick()
    expect(run).toHaveBeenCalledTimes(2)
    expect(renders.kept(unnamed)).toBe(false)
    expect(await store.entries()).toEqual([])
  })

  it('keeps a job for later without rendering what is already kept', async () => {
    const { renders, run } = setup()
    await renders.keep(job(pad.id), 'idle')
    await tick()
    expect(run).toHaveBeenCalledTimes(1)
    await renders.keep(job(pad.id), 'idle')
    expect(run).toHaveBeenCalledTimes(1)
  })

  it('keeps what is shown of a render beside it', async () => {
    const { renders, store } = setup()
    const look: SoundLook = { peaks: null, analysis: null, durationSec: 3 }
    await renders.audio(job(pad.id), 'now')
    await tick()
    expect(renders.look(job(pad.id))).toBeUndefined()
    renders.setLook(job(pad.id), look)
    await tick()
    expect(renders.look(job(pad.id))).toEqual(look)
    expect(setup(store).renders.look(job(pad.id))).toBeUndefined()
  })

  it('still hands over the audio when the store cannot read or keep it', async () => {
    const broken: RenderStore = {
      persistent: true,
      bytes: 0,
      entries: async () => [],
      has: () => true,
      look: () => undefined,
      audio: async () => {
        throw new Error('The database is closing')
      },
      put: async () => {
        throw new Error('QuotaExceededError')
      },
      setLook: async () => {},
    }
    const { renders, run } = setup(broken)
    const audio = await renders.audio(job(pad.id), 'now')
    expect(audio.channels[0]).toHaveLength(8)
    expect(run).toHaveBeenCalledTimes(1)
  })

  it('renders nothing in the background where a render takes the page\u2019s own thread', async () => {
    const store = new MemoryRenderStore()
    const { renders, run } = setup(store, 48000, false)
    expect(renders.background).toBe(false)
    await expect(renders.audio(job(pad.id), 'idle')).rejects.toBeInstanceOf(NotInBackground)
    await renders.keep(job(pad.id), 'idle')
    expect(run).not.toHaveBeenCalled()
    // What the pointer is on, and what is asked for, is still rendered there.
    await renders.audio(job(pad.id), 'near')
    await renders.audio(job(bell.id), 'now')
    expect(run).toHaveBeenCalledTimes(2)
    await tick()
    // And what an earlier visit kept is read in the background like anywhere else.
    const later = setup(store, 48000, false)
    await later.renders.audio(job(pad.id), 'idle')
    expect(later.run).not.toHaveBeenCalled()
  })

  it('renders background work that came to be asked for before its turn', async () => {
    const { renders, run } = setup(new MemoryRenderStore(), 48000, false)
    const guess = renders.audio(job(pad.id), 'idle')
    const asked = renders.audio(job(pad.id), 'now')
    expect(await guess).toBe(await asked)
    expect(run).toHaveBeenCalledTimes(1)
  })

  it('passes the signal of whoever waits to the render', async () => {
    const { renders, run } = setup()
    const controller = new AbortController()
    await renders.audio(job(pad.id), 'now', controller.signal)
    expect(run.mock.calls[0][2]).toBe(controller.signal)
    expect(renders.lanes).toBe(3)
  })

  it('renders its own rather than joining a render whoever asked for it gave up on', async () => {
    const lands: Array<() => void> = []
    const run = vi.fn(
      (_job: RenderJob, rate: number, signal?: AbortSignal) =>
        new Promise<PlanarAudio>((resolve, reject) => {
          lands.push(() => resolve({ sampleRate: rate, channels: [new Float32Array(8)] }))
          signal?.addEventListener('abort', () => reject(signal.reason), { once: true })
        }),
    )
    const runner: RenderRunner = { lanes: 3, offThread: true, run, dispose: () => {} }
    const renders = new Renders({
      runner,
      store: Promise.resolve(new MemoryRenderStore()),
      warmer: new Warmer({ lanes: 3 }),
      sampleRate: 48000,
    })

    const first = new AbortController()
    const given = renders.audio(job(pad.id), 'now', first.signal)
    await tick()
    expect(run).toHaveBeenCalledTimes(1)
    // Stopped, and asked for again before the render it was for has settled.
    first.abort()
    const asked = renders.audio(job(pad.id), 'now', new AbortController().signal)
    await expect(given).rejects.toThrow()
    await tick()
    expect(run).toHaveBeenCalledTimes(2)
    lands[1]()
    expect((await asked).channels[0]).toHaveLength(8)
  })
})
