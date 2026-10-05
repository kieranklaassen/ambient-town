import { describe, expect, it, vi } from 'vitest'

import type { PlanarAudio } from '@kieranklaassen/live-mix'
import { FACTORY_SOUNDS } from '@kieranklaassen/live-mix/dsp'

import { PRESETS } from './factory'
import { renderJobKey, type RenderJob } from './render-jobs'
import type { RenderRunner } from './render-pool'
import { MemoryRenderStore, type RenderStore, type SoundLook } from './render-store'
import { NotInBackground, Renders } from './renders'
import { READ_ELSEWHERE_FROM, READ_ELSEWHERE_UP_TO, knownLook, withLook } from './sound-look'
import { Warmer } from './warmer'

vi.mock('./instrument-processor?worker&url', () => ({ default: '/instrument-processor.js' }))
vi.mock('./engine.wasm?url', () => ({ default: '/engine.wasm' }))

const [pad, bell] = FACTORY_SOUNDS
const job = (soundId: string): RenderJob => ({ kind: 'sound', soundId })
const tick = () => new Promise<void>((resolve) => setTimeout(resolve, 0))

function setup(
  store: RenderStore = new MemoryRenderStore(),
  sampleRate = 48000,
  offThread = true,
  lanes = 3,
  maxNear?: number,
) {
  const run = vi.fn(
    async (_job: RenderJob, rate: number): Promise<PlanarAudio> => ({
      sampleRate: rate,
      channels: [new Float32Array(8).fill(0.5)],
    }),
  )
  const read = vi.fn(
    async (audio: PlanarAudio): Promise<SoundLook> => ({
      peaks: null,
      analysis: null,
      durationSec: audio.channels[0].length / audio.sampleRate,
    }),
  )
  const runner: RenderRunner = { lanes, offThread, run, read, dispose: () => {} }
  const renders = new Renders({
    runner,
    store: Promise.resolve(store),
    warmer: new Warmer({ lanes, maxNear }),
    sampleRate,
  })
  return { renders, run, read, store }
}

/** Audio as long as a worker is worth for: `READ_ELSEWHERE_FROM` samples over its two channels. */
const longAudio = (): PlanarAudio => ({
  sampleRate: 48000,
  channels: [new Float32Array(READ_ELSEWHERE_FROM / 2).fill(0.25), new Float32Array(READ_ELSEWHERE_FROM / 2)],
})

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

  it('raises a render that waits or is under way, and renders nothing to do so: not a job with no name, not one that has landed', async () => {
    const { renders, run } = setup(new MemoryRenderStore(), 48000, true, 1)
    const started: string[] = []
    const finish: Array<() => void> = []
    run.mockImplementation(
      (made: RenderJob, rate: number) =>
        new Promise<PlanarAudio>((resolve) => {
          started.push(made.kind === 'sound' ? `${made.soundId} ${made.transpose ?? 0}` : made.kind)
          finish.push(() => resolve({ sampleRate: rate, channels: [new Float32Array(8)] }))
        }),
    )
    const unnamed: RenderJob = {
      kind: 'preset',
      patch: PRESETS[0],
      sample: { key: null, audio: { sampleRate: 48000, channels: [new Float32Array(4)] } },
    }
    const busy = renders.audio(job(pad.id), 'now')
    const waiting = renders.audio(unnamed, 'now')
    // A newer ask and a prediction put it behind them. Asked for again, twice, it is ahead of the prediction.
    const newer = renders.audio(job(bell.id), 'now')
    const guess = renders.audio({ ...job(pad.id), transpose: 1 }, 'near')
    renders.raise(unnamed, 'now')
    renders.raise(unnamed, 'now')
    for (let turn = 0; turn < 4; turn += 1) {
      await tick()
      await tick()
      finish[turn]()
      // Landed, or about to: raising it makes nothing.
      renders.raise(unnamed, 'now')
    }
    await Promise.all([busy, waiting, newer, guess])
    // Rendered once for all its asks, after the newer ask and before the prediction.
    expect(started).toEqual([`${pad.id} 0`, `${bell.id} 0`, 'preset', `${pad.id} 1`])
    // A job nobody asked for is not rendered by being raised.
    renders.raise(job(bell.id), 'now')
    renders.raise({ ...unnamed }, 'now')
    await tick()
    expect(run).toHaveBeenCalledTimes(4)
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

  it('keeps the look a worker worked out with the audio, and hands it back with the audio on a later visit', async () => {
    const { renders, run, store } = setup()
    const look: SoundLook = { peaks: null, analysis: null, durationSec: 5 }
    run.mockImplementationOnce(async (_job, rate) =>
      withLook({ sampleRate: rate, channels: [new Float32Array(8).fill(0.5)] }, look),
    )
    expect(knownLook(await renders.audio(job(pad.id), 'now'))).toBe(look)
    await tick()
    expect(renders.look(job(pad.id))).toEqual(look)

    const later = setup(store)
    await later.renders.ready()
    const read = await later.renders.audio(job(pad.id), 'now')
    expect(later.run).not.toHaveBeenCalled()
    expect(knownLook(read)).toEqual(look)

    // One rendered with no look (on the page's own thread) has none to hand back.
    expect(knownLook(await renders.audio(job(bell.id), 'now'))).toBeUndefined()
    await tick()
    expect(knownLook(await later.renders.audio(job(bell.id), 'now'))).toBeUndefined()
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

  it('renders what is still waited for after newer asks ordered it behind the predictions', async () => {
    const { renders, run } = setup(new MemoryRenderStore(), 48000, false, 1, 1)
    const busy = renders.audio(job(pad.id), 'now')
    // Two sounds of the piece are asked for while the pointer moves on: the
    // first ask is ordered behind the newer ask and the prediction, but the
    // load that made it has nobody to render it other than the page itself.
    const waiting = renders.audio(job(bell.id), 'now')
    const newer = renders.audio({ ...job(pad.id), transpose: 1 }, 'now')
    const guess = renders.audio({ ...job(pad.id), transpose: 2 }, 'near')
    expect(renders.warmer.urgencyOf(`render:${renderJobKey(job(bell.id))!}`)).toBe('idle')
    expect((await waiting).channels[0]).toHaveLength(8)
    await Promise.all([busy, newer, guess])
    expect(run).toHaveBeenCalledTimes(4)
  })

  it('renders on the page’s own thread what was raised to an ask, though newer work ordered it back among the background', async () => {
    const { renders, run } = setup(new MemoryRenderStore(), 48000, false, 1, 1)
    const busy = renders.audio(job(pad.id), 'now')
    // Background work that is wanted in earnest before its turn, by a raise and not by a second ask.
    const wanted = job(bell.id)
    const waiting = renders.audio(wanted, 'idle')
    renders.raise(wanted, 'now')
    expect(renders.warmer.urgencyOf(`render:${renderJobKey(wanted)!}`)).toBe('now')
    // A newer ask and a prediction order it back to the background: it is still waited for.
    const newer = renders.audio({ ...job(pad.id), transpose: 1 }, 'now')
    const guess = renders.audio({ ...job(pad.id), transpose: 2 }, 'near')
    expect(renders.warmer.urgencyOf(`render:${renderJobKey(wanted)!}`)).toBe('idle')
    expect((await waiting).channels[0]).toHaveLength(8)
    await Promise.all([busy, newer, guess])
    expect(run).toHaveBeenCalledTimes(4)
  })

  it('renders background work that came to be asked for before its turn', async () => {
    const { renders, run } = setup(new MemoryRenderStore(), 48000, false)
    const guess = renders.audio(job(pad.id), 'idle')
    const asked = renders.audio(job(pad.id), 'now')
    expect(await guess).toBe(await asked)
    expect(run).toHaveBeenCalledTimes(1)
  })

  /** Renders the test lands by hand, on workers or on the page's own thread. */
  function held(offThread: boolean, lanes = 3) {
    const lands: Array<() => void> = []
    const run = vi.fn(
      (_job: RenderJob, rate: number, signal?: AbortSignal) =>
        new Promise<PlanarAudio>((resolve, reject) => {
          lands.push(() => resolve({ sampleRate: rate, channels: [new Float32Array(8)] }))
          // The page's own thread can stop a render; a worker cannot be told to.
          if (!offThread) signal?.addEventListener('abort', () => reject(signal.reason), { once: true })
        }),
    )
    const runner: RenderRunner = { lanes, offThread, run, dispose: () => {} }
    const renders = new Renders({
      runner,
      store: Promise.resolve(new MemoryRenderStore()),
      warmer: new Warmer({ lanes }),
      sampleRate: 48000,
    })
    return { renders, run, lands }
  }

  it('stops the wait of whoever leaves at once, and refuses an ask that has already left', async () => {
    const { renders, run } = held(true)
    const leaver = new AbortController()
    const given = renders.audio(job(pad.id), 'now', leaver.signal)
    await tick()
    leaver.abort()
    await expect(given).rejects.toMatchObject({ name: 'AbortError' })
    await expect(renders.audio(job(bell.id), 'now', leaver.signal)).rejects.toMatchObject({ name: 'AbortError' })
    expect(run).toHaveBeenCalledTimes(1)
  })

  it('joins a render a worker is still on after whoever asked for it left: it is made once', async () => {
    const { renders, run, lands } = held(true)
    const first = new AbortController()
    const given = renders.audio(job(pad.id), 'now', first.signal)
    await tick()
    // Stop, then Play again on the same row, before the worker has finished.
    first.abort()
    await expect(given).rejects.toThrow()
    const asked = renders.audio(job(pad.id), 'now', new AbortController().signal)
    await tick()
    expect(run).toHaveBeenCalledTimes(1)
    lands[0]()
    expect((await asked).channels[0]).toHaveLength(8)
    // Finished with nobody waiting, it would still have been kept.
    await tick()
    expect(renders.kept(job(pad.id))).toBe(true)
  })

  it('goes on for the others when one of several who asked leaves', async () => {
    const { renders, run, lands } = held(false)
    const first = new AbortController()
    const given = renders.audio(job(pad.id), 'now', first.signal)
    const other = renders.audio(job(pad.id), 'now', new AbortController().signal)
    const guess = renders.audio(job(pad.id), 'near')
    await tick()
    first.abort()
    await expect(given).rejects.toThrow()
    lands[0]()
    expect((await other).channels[0]).toHaveLength(8)
    expect(await guess).toBe(await other)
    expect(run).toHaveBeenCalledTimes(1)
  })

  it('does not make a render everybody left while it waited its turn', async () => {
    const { renders, run, lands } = held(true, 1)
    const busy = renders.audio(job(pad.id), 'now')
    const leaver = new AbortController()
    const given = renders.audio(job(bell.id), 'now', leaver.signal)
    await tick()
    leaver.abort()
    await expect(given).rejects.toThrow()
    lands[0]()
    await busy
    await renders.warmer.settled()
    expect(run).toHaveBeenCalledTimes(1)
    expect(renders.kept(job(bell.id))).toBe(false)
    // Asked for again later, it is made as if for the first time.
    const again = renders.audio(job(bell.id), 'now')
    await tick()
    lands[1]()
    expect((await again).channels[0]).toHaveLength(8)
  })

  it('makes a render that was left and asked for again before its turn came', async () => {
    const { renders, run, lands } = held(true, 1)
    const busy = renders.audio(job(pad.id), 'now')
    const leaver = new AbortController()
    const given = renders.audio(job(bell.id), 'now', leaver.signal)
    await tick()
    leaver.abort()
    await expect(given).rejects.toThrow()
    const asked = renders.audio(job(bell.id), 'now', new AbortController().signal)
    lands[0]()
    await busy
    await tick()
    lands[1]()
    expect((await asked).channels[0]).toHaveLength(8)
    expect(run).toHaveBeenCalledTimes(2)
  })

  it('stops a render on the page\u2019s own thread once nobody waits, and makes its own for whoever asks next', async () => {
    const { renders, run, lands } = held(false)
    const first = new AbortController()
    const given = renders.audio(job(pad.id), 'now', first.signal)
    await tick()
    expect(run).toHaveBeenCalledTimes(1)
    // Stopped, and asked for again before the render it was for has settled.
    first.abort()
    expect(run.mock.calls[0][2]?.aborted).toBe(true)
    const asked = renders.audio(job(pad.id), 'now', new AbortController().signal)
    await expect(given).rejects.toThrow()
    await tick()
    expect(run).toHaveBeenCalledTimes(2)
    lands[1]()
    expect((await asked).channels[0]).toHaveLength(8)
  })

  it('never stops a render somebody asked for who will not leave', async () => {
    const { renders, run, lands } = held(false)
    const first = new AbortController()
    const given = renders.audio(job(pad.id), 'now', first.signal)
    const loaded = renders.audio(job(pad.id), 'now')
    await tick()
    first.abort()
    await expect(given).rejects.toThrow()
    expect(run.mock.calls[0][2]?.aborted).toBe(false)
    lands[0]()
    expect((await loaded).channels[0]).toHaveLength(8)
    expect(renders.lanes).toBe(3)
  })
  it('has long audio that was not rendered read by a worker, from a copy, and then knows its look', async () => {
    const { renders, read } = setup()
    const file = longAudio()
    const look = await renders.read(file, 'now')
    expect(look?.durationSec).toBeCloseTo(READ_ELSEWHERE_FROM / 2 / 48000)
    expect(knownLook(file)).toBe(look)
    // The worker is given a copy to keep: the audio itself is still whole here.
    const given = read.mock.calls[0][0]
    expect(given === file).toBe(false)
    expect(given.channels[0].buffer === file.channels[0].buffer).toBe(false)
    expect(given.channels[0][7]).toBe(0.25)
    expect(file.channels[0]).toHaveLength(READ_ELSEWHERE_FROM / 2)
    // Asked again, the look is known: nothing is read twice.
    expect(await renders.read(file, 'now')).toBe(look)
    expect(read).toHaveBeenCalledTimes(1)
  })

  it('reads audio once when it is asked for again while being read, at the higher urgency', async () => {
    const { renders, read } = setup(new MemoryRenderStore(), 48000, true, 1)
    // The one lane is taken by a render somebody waits for.
    void renders.audio(job(pad.id), 'now')
    const file = longAudio()
    const guess = renders.read(file, 'idle')
    expect(renders.warmer.urgencyOf('read:1')).toBe('idle')
    const asked = renders.read(file, 'now')
    expect(renders.warmer.urgencyOf('read:1')).toBe('now')
    expect(await guess).toBe(await asked)
    expect(read).toHaveBeenCalledTimes(1)
  })

  it('raises a read under way, and starts none for audio that is not being read', async () => {
    const { renders, read } = setup(new MemoryRenderStore(), 48000, true, 1)
    const hold: Array<() => void> = []
    read.mockImplementation(
      (audio: PlanarAudio) =>
        new Promise<SoundLook>((resolve) => {
          hold.push(() => resolve({ peaks: null, analysis: null, durationSec: audio.channels[0].length / audio.sampleRate }))
        }),
    )
    const first = longAudio()
    const second = longAudio()
    const reading = renders.read(first, 'now')
    const behind = renders.read(second, 'idle')
    renders.raiseRead(second, 'near')
    expect(renders.warmer.size).toBe(2)
    // Audio nobody is reading: nothing is started for it.
    renders.raiseRead(longAudio(), 'now')
    expect(renders.warmer.size).toBe(2)
    await tick()
    hold[0]()
    await reading
    await tick()
    await tick()
    hold[1]()
    await behind
    // Read and done with: a raise after that reads nothing again.
    renders.raiseRead(second, 'now')
    await tick()
    expect(read).toHaveBeenCalledTimes(2)
    expect(renders.warmer.size).toBe(0)
  })

  it('leaves audio to be read where it is taken in when a worker would spare the page nothing', async () => {
    const short = { sampleRate: 48000, channels: [new Float32Array(48000)] }
    const { renders, read } = setup()
    expect(await renders.read(short, 'now')).toBeUndefined()
    // Too long to hold a second copy of.
    const endless = { sampleRate: 48000, channels: [{ length: READ_ELSEWHERE_UP_TO + 1 } as Float32Array] }
    expect(await renders.read(endless, 'now')).toBeUndefined()
    expect(read).not.toHaveBeenCalled()
    // No workers: reading it here first would hold the page twice.
    const page = setup(new MemoryRenderStore(), 48000, false)
    expect(await page.renders.read(longAudio(), 'now')).toBeUndefined()
    expect(page.read).not.toHaveBeenCalled()
    // A look that came with the audio is its look, however short the audio.
    const look: SoundLook = { peaks: null, analysis: null, durationSec: 1 }
    expect(await renders.read(withLook(short, look), 'now')).toBe(look)
  })

  it('says nothing of audio whose read failed, and tries again when asked again', async () => {
    const { renders, read } = setup()
    read.mockRejectedValueOnce(new Error('The worker that was to read this sound was lost.'))
    const file = longAudio()
    expect(await renders.read(file, 'now')).toBeUndefined()
    expect(knownLook(file)).toBeUndefined()
    expect((await renders.read(file, 'now'))?.durationSec).toBeGreaterThan(0)
  })

})
