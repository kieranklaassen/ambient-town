import { describe, expect, it, vi } from 'vitest'

import type { PlanarAudio } from '@kieranklaassen/live-mix'

import { CHAINS } from './factory'
import type { RenderJob } from './render-jobs'
import {
  InlineRenderRunner,
  WorkerRenderPool,
  renderLanes,
  type RenderRunner,
  type RenderWorker,
} from './render-pool'
import type { RenderAnswer, RenderAsk } from './render-worker'
import { knownLook, type SoundLook } from './sound-look'

vi.mock('./instrument-processor?worker&url', () => ({ default: '/instrument-processor.js' }))
vi.mock('./engine.wasm?url', () => ({ default: '/engine.wasm' }))

const job = (soundId: string): RenderJob => ({ kind: 'sound', soundId })
const soundOf = (ask: RenderAsk) => ('job' in ask && ask.job.kind === 'sound' ? ask.job.soundId : '')
const LOOK: SoundLook = { peaks: null, analysis: null, durationSec: 2 }

/** A worker the test answers by hand. */
class FakeWorker implements RenderWorker {
  onmessage: ((event: { data: RenderAnswer }) => void) | null = null
  onerror: ((event: unknown) => void) | null = null
  readonly asks: RenderAsk[] = []
  /** What was given away with each ask instead of copied. */
  readonly given: Transferable[][] = []
  terminated = false

  postMessage(message: RenderAsk, transfer: Transferable[] = []): void {
    this.asks.push(message)
    this.given.push(transfer)
  }

  terminate(): void {
    this.terminated = true
  }

  answer(value = 0.5, look?: SoundLook): void {
    const ask = this.asks.at(-1)!
    if (!('job' in ask)) throw new Error('The last ask was no render.')
    this.onmessage?.({
      data: { id: ask.id, ok: true, sampleRate: ask.sampleRate, channels: [Float32Array.of(value)], look },
    })
  }

  /** Answers the last ask, a sound to read, with its look. */
  describe(look: SoundLook = LOOK): void {
    this.onmessage?.({ data: { id: this.asks.at(-1)!.id, ok: true, read: look } })
  }

  refuse(error: string): void {
    this.onmessage?.({ data: { id: this.asks.at(-1)!.id, ok: false, error } })
  }
}

function pool(lanes: number) {
  const workers: FakeWorker[] = []
  const inline: RenderRunner = {
    lanes: 1,
    offThread: false,
    run: vi.fn(async (): Promise<PlanarAudio> => ({ sampleRate: 1, channels: [Float32Array.of(9)] })),
    read: vi.fn(async (): Promise<SoundLook> => ({ peaks: null, analysis: null, durationSec: 9 })),
    dispose: () => {},
  }
  const renders = new WorkerRenderPool(
    () => {
      const worker = new FakeWorker()
      workers.push(worker)
      return worker
    },
    lanes,
    inline,
  )
  return { renders, workers, inline }
}

describe('renderLanes', () => {
  it('leaves a core free, and stops at six', () => {
    expect(renderLanes(2)).toBe(1)
    expect(renderLanes(4)).toBe(3)
    expect(renderLanes(8)).toBe(6)
    expect(renderLanes(16)).toBe(6)
    // A browser that does not say is taken to have four.
    expect(renderLanes(undefined)).toBe(3)
    expect(renderLanes(1)).toBe(1)
  })
})

describe('InlineRenderRunner', () => {
  it('reads a sound for its look on the calling thread', async () => {
    const look = await new InlineRenderRunner().read({ sampleRate: 48000, channels: [new Float32Array(24000)] })
    expect(look.durationSec).toBe(0.5)
    expect(look.peaks?.min).toHaveLength(512)
    expect(look.analysis?.kind).toBe('texture')
  })
})

describe('WorkerRenderPool', () => {
  it('hands over the look the worker worked out, with the audio it is of', async () => {
    const { renders, workers } = pool(2)
    const look: SoundLook = { peaks: null, analysis: null, durationSec: 4 }
    const described = renders.run(job('pad'), 48000)
    const plain = renders.run(job('bell'), 48000)
    workers[0].answer(0.5, look)
    workers[1].answer()
    expect(knownLook(await described)).toBe(look)
    expect(knownLook(await plain)).toBeUndefined()
  })

  it('starts a worker only when a job needs one, and gives each one job at a time', async () => {
    const { renders, workers } = pool(2)
    expect(workers).toHaveLength(0)
    const first = renders.run(job('a'), 44100)
    const second = renders.run(job('b'), 44100)
    const third = renders.run(job('c'), 44100)
    expect(workers).toHaveLength(2)
    expect(workers.map((worker) => worker.asks.map(soundOf))).toEqual([['a'], ['b']])

    workers[0].answer(0.1)
    expect((await first).channels[0][0]).toBeCloseTo(0.1)
    expect((await first).sampleRate).toBe(44100)
    // The worker that came free takes the job that waited.
    expect(workers[0].asks.map(soundOf)).toEqual(['a', 'c'])
    workers[1].answer(0.2)
    workers[0].answer(0.3)
    expect((await second).channels[0][0]).toBeCloseTo(0.2)
    expect((await third).channels[0][0]).toBeCloseTo(0.3)
  })

  it('passes on a render that failed, and keeps the worker', async () => {
    const { renders, workers, inline } = pool(1)
    const broken = renders.run(job('a'), 48000)
    workers[0].refuse('There is no factory sound "a".')
    await expect(broken).rejects.toThrow('no factory sound')
    const next = renders.run(job('b'), 48000)
    workers[0].answer()
    await next
    expect(workers).toHaveLength(1)
    expect(inline.run).not.toHaveBeenCalled()
  })

  it('renders on the calling thread from then on when no worker can be loaded', async () => {
    const { renders, workers, inline } = pool(2)
    expect([renders.lanes, renders.offThread]).toEqual([2, true])
    const first = renders.run(job('a'), 48000)
    const second = renders.run(job('b'), 48000)
    // The script could not be fetched: the worker fails before it ever answers.
    workers[0].onerror?.(new Event('error'))
    expect((await first).channels[0][0]).toBe(9)
    expect((await second).channels[0][0]).toBe(9)
    expect(renders.inline).toBe(true)
    // One at a time from here on, and on the caller's thread: whoever decides what to render is told.
    expect([renders.lanes, renders.offThread]).toEqual([1, false])
    expect(workers.every((worker) => worker.terminated)).toBe(true)
    await renders.run(job('c'), 48000)
    expect(inline.run).toHaveBeenCalledTimes(3)
    expect(workers).toHaveLength(2)
  })

  it('renders a job here when the worker rendering it dies, and goes on with workers', async () => {
    const { renders, workers, inline } = pool(1)
    const proving = renders.run(job('a'), 48000)
    workers[0].answer()
    await proving
    const lost = renders.run(job('b'), 48000)
    workers[0].onerror?.(new Event('error'))
    expect((await lost).channels[0][0]).toBe(9)
    expect(inline.run).toHaveBeenCalledTimes(1)
    expect(renders.inline).toBe(false)
    const next = renders.run(job('c'), 48000)
    expect(workers).toHaveLength(2)
    workers[1].answer(0.4)
    expect((await next).channels[0][0]).toBeCloseTo(0.4)
  })

  it('fails a job that cannot be rendered here either, and still renders the ones that waited behind it', async () => {
    const workers: FakeWorker[] = []
    const renders = new WorkerRenderPool(() => {
      const worker = new FakeWorker()
      workers.push(worker)
      return worker
    }, 1)
    // A chain run over a sound that is gone: the job carries nothing to run it over.
    const made: RenderJob = {
      kind: 'made',
      recipe: {
        sampleId: 2_000_000_001,
        name: 'Washed take',
        kind: 'pad',
        description: '',
        patch: CHAINS[0],
        notes: [],
        source: 7,
        durationSec: 4,
        skipSec: 0,
        loopCrossfadeSec: 0,
        fadeOutSec: 0.1,
        peakDb: -6,
      },
    }
    const lost = renders.run(made, 48000)
    const behind = renders.run(job('no-such-sound'), 48000)
    // The worker is lost on it before any worker has answered, so both are rendered on the calling thread.
    expect(() => workers[0].onerror?.(new Event('error'))).not.toThrow()
    await expect(lost).rejects.toThrow('has no sound to run through its effects')
    await expect(behind).rejects.toThrow('no factory sound')
  })

  it('renders on the calling thread where a worker cannot even be made', async () => {
    const inline: RenderRunner = {
      lanes: 1,
      offThread: false,
      run: vi.fn(async (): Promise<PlanarAudio> => ({ sampleRate: 1, channels: [] })),
      read: vi.fn(async (): Promise<SoundLook> => LOOK),
      dispose: () => {},
    }
    const renders = new WorkerRenderPool(
      () => {
        throw new Error('SecurityError')
      },
      3,
      inline,
    )
    await renders.run(job('a'), 48000)
    expect(inline.run).toHaveBeenCalledTimes(1)
    expect(renders.inline).toBe(true)
  })

  it('fails a job whose audio cannot be sent, without giving up on the worker', async () => {
    const { renders, workers } = pool(1)
    const proving = renders.run(job('a'), 48000)
    workers[0].answer()
    await proving
    workers[0].postMessage = () => {
      throw new Error('DataCloneError')
    }
    await expect(renders.run(job('b'), 48000)).rejects.toThrow('DataCloneError')
    expect(renders.inline).toBe(false)
  })

  it('lets idle workers go after a while, all but one, and starts them again when there is work', async () => {
    vi.useFakeTimers()
    try {
      const { renders, workers } = pool(3)
      const jobs = ['a', 'b', 'c'].map((id) => renders.run(job(id), 48000))
      vi.advanceTimersByTime(60_000)
      // Still rendering: nobody is let go.
      expect(workers.some((worker) => worker.terminated)).toBe(false)
      workers.forEach((worker) => worker.answer())
      await Promise.all(jobs)
      vi.advanceTimersByTime(29_000)
      const soon = renders.run(job('d'), 48000)
      workers[0].answer()
      await soon
      // Work in between starts the wait again.
      vi.advanceTimersByTime(29_000)
      expect(workers.some((worker) => worker.terminated)).toBe(false)
      vi.advanceTimersByTime(2_000)
      expect(workers.map((worker) => worker.terminated)).toEqual([false, true, true])

      const later = ['e', 'f'].map((id) => renders.run(job(id), 48000))
      expect(workers).toHaveLength(4)
      expect(workers[0].asks.map(soundOf)).toEqual(['a', 'd', 'e'])
      workers[0].answer()
      workers[3].answer()
      await Promise.all(later)
    } finally {
      vi.useRealTimers()
    }
  })

  it('sends a worker only the part of a sound a job plays', async () => {
    const { renders, workers } = pool(1)
    const minute = new Float32Array(1000)
    const input = { key: 'sound:pad:1', audio: { sampleRate: 48000, channels: [minute.subarray(0, 100)] } }
    const running = renders.run({ kind: 'chain', patch: CHAINS[0], input }, 48000)
    const sent = workers[0].asks[0].job
    expect(sent.kind === 'chain' && sent.input?.audio.channels[0].buffer.byteLength).toBe(400)
    expect(sent.kind === 'chain' && sent.input?.key).toBe('sound:pad:1')
    workers[0].answer()
    await running
  })

  it('gives a worker a sound to read for its look, in turn with the renders', async () => {
    const { renders, workers, inline } = pool(1)
    const rendering = renders.run(job('a'), 48000)
    const file = { sampleRate: 48000, channels: [new Float32Array(8), new Float32Array(8)] }
    const reading = renders.read(file)
    // One worker, one thing at a time: the read waits for the render before it.
    expect(workers[0].asks).toHaveLength(1)
    workers[0].answer()
    await rendering
    expect(workers[0].asks.at(-1)).toMatchObject({ read: file })
    // The audio is given to the worker, not copied to it.
    expect(workers[0].given.at(-1)).toEqual(file.channels.map((channel) => channel.buffer))
    workers[0].describe()
    expect(await reading).toBe(LOOK)
    expect(inline.read).not.toHaveBeenCalled()
  })

  it('fails a read whose worker was lost: the audio went with it', async () => {
    const { renders, workers, inline } = pool(1)
    const proving = renders.run(job('a'), 48000)
    workers[0].answer()
    await proving
    const lost = renders.read({ sampleRate: 48000, channels: [new Float32Array(8)] })
    workers[0].onerror?.(new Event('error'))
    await expect(lost).rejects.toThrow('lost')
    expect(inline.read).not.toHaveBeenCalled()
    // The pool goes on with another worker.
    const next = renders.read({ sampleRate: 48000, channels: [new Float32Array(8)] })
    workers[1].describe()
    expect(await next).toBe(LOOK)
  })

  it('reads on the calling thread once the workers were given up on', async () => {
    const { renders, workers, inline } = pool(1)
    const first = renders.read({ sampleRate: 48000, channels: [new Float32Array(8)] })
    // No worker could be loaded: the read that was sent is given up, and whoever asked reads what it kept.
    workers[0].onerror?.(new Event('error'))
    await expect(first).rejects.toThrow('lost')
    expect(renders.inline).toBe(true)
    expect((await renders.read({ sampleRate: 48000, channels: [new Float32Array(8)] })).durationSec).toBe(9)
    expect(inline.read).toHaveBeenCalledTimes(1)
  })

  it('passes on a read the worker could not make, and a closed pool reads nothing', async () => {
    const { renders, workers } = pool(1)
    const refused = renders.read({ sampleRate: 48000, channels: [new Float32Array(8)] })
    workers[0].refuse('Out of memory.')
    await expect(refused).rejects.toThrow('Out of memory')
    renders.dispose()
    await expect(renders.read({ sampleRate: 48000, channels: [new Float32Array(8)] })).rejects.toThrow('closed')
  })

  it('stops its workers and fails what was under way when it is closed', async () => {
    const { renders, workers } = pool(1)
    const running = renders.run(job('a'), 48000)
    const waiting = renders.run(job('b'), 48000)
    renders.dispose()
    await expect(running).rejects.toThrow('closed')
    await expect(waiting).rejects.toThrow('closed')
    expect(workers[0].terminated).toBe(true)
    await expect(renders.run(job('c'), 48000)).rejects.toThrow('closed')
  })

  it('renders nothing here for a worker whose failure comes after the pool was closed', async () => {
    const { renders, workers, inline } = pool(1)
    const running = renders.run(job('a'), 48000)
    renders.dispose()
    // The script could not be fetched, and the browser says so after the worker was stopped with the pool.
    workers[0].onerror?.(new Event('error'))
    await expect(running).rejects.toThrow('closed')
    expect(inline.run).not.toHaveBeenCalled()
    expect(renders.inline).toBe(false)
  })

  it('renders each job here once when two workers fail to load, one after the other', async () => {
    const { renders, workers, inline } = pool(2)
    const first = renders.run(job('a'), 48000)
    const second = renders.run(job('b'), 48000)
    workers[0].onerror?.(new Event('error'))
    // The second was stopped when the workers were given up on; its own failure still arrives.
    workers[1].onerror?.(new Event('error'))
    expect((await first).channels[0][0]).toBe(9)
    expect((await second).channels[0][0]).toBe(9)
    expect(inline.run).toHaveBeenCalledTimes(2)
  })
})
