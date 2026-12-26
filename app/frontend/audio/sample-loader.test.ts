import { describe, expect, it, vi } from 'vitest'

import type { LoadedSample, PlanarAudio } from '@kieranklaassen/live-mix'
import { soundDegree, type KeyTuning } from '@kieranklaassen/live-mix/dsp'

import { isAllowedSampleUrl } from '@/pages/live/sample-drag'

import { UnreadableAudio } from './audio-file'
import { PRESETS } from './factory'
import { FACTORY_SAMPLES, factorySample, soundChordRoot, variantSampleId } from './factory-sounds'
import { generatedRecipe } from './generated-sounds'
import { madeSoundUrl, type MadeSound } from './made-sounds'
import type { TunedAs } from './own-tuning'
import { renderJobKey, type RenderJob } from './render-jobs'
import type { RenderRunner } from './render-pool'
import { MemoryRenderStore } from './render-store'
import { Renders } from './renders'
import { SampleLoader, factoryTuning, predictedBudgetBytes, type SampleEngine, type SampleLoaderHost } from './sample-loader'
import { READ_ELSEWHERE_FROM, knownLook, type SoundLook, type SoundReader } from './sound-look'
import { takeUrl } from './takes'
import { madeWayTake, wayTakeSampleId, wayTakeUrl, type WayTake } from './way-takes'
import { Warmer } from './warmer'

vi.mock('./instrument-processor?worker&url', () => ({ default: '/instrument-processor.js' }))
vi.mock('./engine.wasm?url', () => ({ default: '/engine.wasm' }))

const FRAMES = 25
/** What one rendered sound takes in memory here: 25 frames, mono. */
const BYTES = FRAMES * 4
const [pad, bell, keys, bass] = FACTORY_SAMPLES
const tick = () => new Promise<void>((resolve) => setTimeout(resolve, 0))
const settle = async () => {
  for (let turn = 0; turn < 5; turn += 1) await tick()
}

/** What the worker says of audio it read. */
const READ_LOOK: SoundLook = {
  peaks: null,
  analysis: { kind: 'texture', onsetsSec: [], tempo: null, loop: false },
  durationSec: 10,
}
/** A take long enough to be read by a worker. */
const longTake = (): PlanarAudio => ({ sampleRate: 48000, channels: [new Float32Array(READ_ELSEWHERE_FROM)] })

function loadedFrom(sampleId: number, audio: PlanarAudio): LoadedSample {
  const frames = audio.channels[0]?.length ?? 0
  const buffer = {
    length: frames,
    sampleRate: audio.sampleRate,
    numberOfChannels: audio.channels.length,
    duration: frames / audio.sampleRate,
    getChannelData: (index: number) => audio.channels[index],
  } as unknown as AudioBuffer
  return {
    kind: 'buffer',
    id: String(sampleId),
    buffer,
    durationSec: frames / audio.sampleRate,
    bytes: frames * 4 * audio.channels.length,
    peaks: null,
    analysis: null,
  }
}

function setup({ budgetBytes = 10 * BYTES, lanes = 3, offThread = true } = {}) {
  const samples = new Map<number, LoadedSample>()
  const engine: SampleEngine & { adoptSample: ReturnType<typeof vi.fn>; loadSample: ReturnType<typeof vi.fn> } = {
    context: { sampleRate: 48000 },
    sample: (sampleId) => samples.get(sampleId),
    // Like the engine, both have audio that comes without its look read by the reader they are given.
    adoptSample: vi.fn(async (sampleId: number, audio: PlanarAudio, reader?: SoundReader) => {
      const look = knownLook(audio) ?? (await reader?.(audio))
      const loaded = { ...loadedFrom(sampleId, audio), analysis: look?.analysis ?? null }
      samples.set(sampleId, loaded)
      return loaded
    }),
    loadSample: vi.fn(async (sampleId: number, encoded: ArrayBuffer, reader?: SoundReader) => {
      const audio = { sampleRate: 48000, channels: [new Float32Array(encoded.byteLength / 4)] }
      const look = await reader?.(audio)
      const loaded = { ...loadedFrom(sampleId, audio), analysis: look?.analysis ?? null }
      samples.set(sampleId, loaded)
      return loaded
    }),
    forgetSample: (sampleId) => void samples.delete(sampleId),
  }
  const run = vi.fn(
    async (_job: RenderJob, sampleRate: number): Promise<PlanarAudio> => ({
      sampleRate,
      channels: [new Float32Array(FRAMES).fill(0.5)],
    }),
  )
  const read = vi.fn(async (_audio: PlanarAudio): Promise<SoundLook> => READ_LOOK)
  const runner: RenderRunner = { lanes, offThread, run, read, dispose: () => {} }
  const renders = new Renders({
    runner,
    store: Promise.resolve(new MemoryRenderStore()),
    warmer: new Warmer({ lanes }),
    sampleRate: 48000,
  })
  const made = new Map<number, MadeSound>()
  const urls = new Map<number, string>(FACTORY_SAMPLES.map((sample) => [sample.id, sample.url]))
  const inUse = new Set<number>()
  const state = {
    engine: engine as SampleEngine | null,
    spare: () => Promise.resolve(),
    shift: 0,
    tempo: 120,
    tuning: { tuning: 'equal', root: 0 } as KeyTuning,
    /** The sounds that have a tuning of their own. */
    own: new Map<number, TunedAs>(),
  }
  /** The shift each factory sound in the engine was rendered at, as the page keeps it. */
  const shifts = new Map<number, number>()
  /** The tempo each was played at, as its job named it. */
  const tempos = new Map<number, number | undefined>()
  /** The tuning each was rendered in, as its job carried it. */
  const tunings = new Map<number, KeyTuning | undefined>()
  const host = {
    engine: () => state.engine,
    renders: () => (state.engine ? renders : null),
    allowed: (url: string) => !url.startsWith('javascript:'),
    made: (sampleId: number) => made.get(sampleId),
    sampleUrl: (sampleId: number) => urls.get(sampleId) ?? null,
    takeAudio: vi.fn(async (): Promise<PlanarAudio | null> => ({ sampleRate: 48000, channels: [new Float32Array(FRAMES)] })),
    fetch: vi.fn(async (): Promise<ArrayBuffer> => new ArrayBuffer(BYTES)),
    loaded: vi.fn(),
    unreadable: vi.fn(),
    inUse: (sampleId: number) => inUse.has(sampleId),
    spare: () => state.spare(),
    factoryShift: () => state.shift,
    factoryShiftOf: (sampleId: number) => shifts.get(sampleId),
    factoryRendered: vi.fn((sampleId: number, shift: number, bpm?: number, keyTuning?: KeyTuning) => {
      shifts.set(sampleId, shift)
      tempos.set(sampleId, bpm)
      tunings.set(sampleId, keyTuning)
    }),
    factoryTempo: () => state.tempo,
    factoryTempoOf: (sampleId: number) => tempos.get(sampleId),
    tuning: (sampleId: number) => state.own.get(sampleId) ?? state.tuning,
    factoryTuningOf: (sampleId: number) => tunings.get(sampleId),
  } satisfies SampleLoaderHost
  const loader = new SampleLoader(host, { budgetBytes })
  const recipe = (sampleId: number, source: number | null): MadeSound => {
    const sound: MadeSound = {
      sampleId,
      name: 'Made',
      kind: 'pad',
      description: '',
      patch: PRESETS[0],
      notes: [],
      source,
      durationSec: 2,
      skipSec: 0,
      loopCrossfadeSec: 0,
      fadeOutSec: 0,
      peakDb: -6,
    }
    made.set(sampleId, sound)
    urls.set(sampleId, madeSoundUrl(sampleId))
    return sound
  }
  return { loader, engine, samples, run, read, renders, host, made, urls, inUse, state, recipe, shifts, tempos, tunings }
}

describe('predictedBudgetBytes', () => {
  it('holds more on prediction where there is more memory', () => {
    const megabyte = 1024 * 1024
    expect(predictedBudgetBytes(undefined)).toBe(192 * megabyte)
    expect(predictedBudgetBytes(8)).toBe(256 * megabyte)
    expect(predictedBudgetBytes(4)).toBe(128 * megabyte)
    expect(predictedBudgetBytes(2)).toBe(64 * megabyte)
  })
})

describe('SampleLoader', () => {
  it('renders a factory sound into the engine, and finds it there from then on', async () => {
    const { loader, engine, run, host } = setup()
    const loaded = await loader.load(pad.id, pad.url)
    expect(loaded?.bytes).toBe(BYTES)
    expect(run).toHaveBeenCalledTimes(1)
    expect(run.mock.calls[0][0]).toEqual({ kind: 'sound', soundId: pad.sound.id, transpose: 0 })
    expect(host.loaded).toHaveBeenCalledWith(pad.id, loaded, true)
    expect(await loader.load(pad.id, pad.url)).toBe(loaded)
    expect(engine.adoptSample).toHaveBeenCalledTimes(1)
    expect(loader.predictedIds).toEqual([])
  })

  it('loads a sound once when it is asked for while it loads: no second render, no second copy', async () => {
    const { loader, engine, run } = setup()
    const [first, second] = await Promise.all([loader.load(pad.id, pad.url), loader.load(pad.id, pad.url)])
    expect(first).toBe(second)
    expect(run).toHaveBeenCalledTimes(1)
    expect(engine.adoptSample).toHaveBeenCalledTimes(1)
  })

  it('loads several sounds side by side', async () => {
    const { loader, run } = setup()
    const order: string[] = []
    const finish: Array<() => void> = []
    run.mockImplementation(
      (job: RenderJob, sampleRate: number) =>
        new Promise<PlanarAudio>((resolve) => {
          order.push(job.kind === 'sound' ? job.soundId : '')
          finish.push(() => resolve({ sampleRate, channels: [new Float32Array(FRAMES)] }))
        }),
    )
    const both = Promise.all([loader.load(pad.id, pad.url), loader.load(bell.id, bell.url)])
    await settle()
    // The second did not wait for the first to finish.
    expect(order).toEqual([pad.sound.id, bell.sound.id])
    expect(loader.isLoading(pad.id)).toBe(true)
    finish.forEach((done) => done())
    expect((await both).every(Boolean)).toBe(true)
    expect(loader.isLoading(pad.id)).toBe(false)
  })

  it('renders a sound that is asked for a second time ahead of what was predicted since, though a newer ask had put it behind', async () => {
    const { loader, run } = setup({ lanes: 1 })
    const order: string[] = []
    const finish: Array<() => void> = []
    run.mockImplementation(
      (job: RenderJob, sampleRate: number) =>
        new Promise<PlanarAudio>((resolve) => {
          order.push(job.kind === 'sound' ? job.soundId : '')
          finish.push(() => resolve({ sampleRate, channels: [new Float32Array(FRAMES)] }))
        }),
    )
    // The one lane is taken, so everything after this waits its turn.
    const first = loader.load(pad.id, pad.url)
    await settle()
    const again = loader.load(bell.id, bell.url)
    await settle()
    // A newer ask: the one for the bell is still likely, and no longer what is waited for.
    const newer = loader.load(keys.id, keys.url)
    await settle()
    loader.preload(bass.id, bass.url, 'near')
    await settle()
    // The bell is clicked again: it is waited for once more, after the keys that were asked for since.
    const second = loader.load(bell.id, bell.url)
    await settle()
    for (let turn = 0; turn < 4; turn += 1) {
      finish[turn]?.()
      await settle()
    }
    expect(order).toEqual([pad.sound.id, keys.sound.id, bell.sound.id, bass.sound.id])
    expect((await Promise.all([first, again, newer, second])).every(Boolean)).toBe(true)
    // Asked for five times in all, each sound was rendered once.
    expect(run).toHaveBeenCalledTimes(4)
  })

  it('keeps a row that was pressed ahead of a piece whose sounds are all asked for again while it loads', async () => {
    const { loader, run } = setup({ lanes: 1 })
    const order: string[] = []
    const finish: Array<() => void> = []
    run.mockImplementation(
      (job: RenderJob, sampleRate: number) =>
        new Promise<PlanarAudio>((resolve) => {
          order.push(job.kind === 'sound' ? job.soundId : '')
          finish.push(() => resolve({ sampleRate, channels: [new Float32Array(FRAMES)] }))
        }),
    )
    // The piece's three sounds are asked for as it opens; the one lane has the first.
    const piece = [pad, bell, keys]
    const opened = piece.map((sample) => loader.load(sample.id, sample.url))
    await settle()
    // A row of the browser is pressed.
    const pressed = loader.load(bass.id, bass.url)
    await settle()
    // The page asks for every sound of the piece again, as it does each time one of them lands.
    const again = piece.map((sample) => loader.load(sample.id, sample.url))
    await settle()
    for (let turn = 0; turn < 4; turn += 1) {
      finish[turn]?.()
      await settle()
    }
    // The row that was pressed is next, and the piece's sounds follow it, the last asked for first as before.
    expect(order).toEqual([pad.sound.id, bass.sound.id, keys.sound.id, bell.sound.id])
    expect((await Promise.all([...opened, pressed, ...again])).every(Boolean)).toBe(true)
    expect(run).toHaveBeenCalledTimes(4)
  })

  it('has a sound the pointer comes back to made ready ahead of the ones it passed since, though it had fallen back to background work', async () => {
    const { loader, run } = setup({ lanes: 1 })
    const order: string[] = []
    const finish: Array<() => void> = []
    run.mockImplementation(
      (job: RenderJob, sampleRate: number) =>
        new Promise<PlanarAudio>((resolve) => {
          order.push(job.kind === 'sound' ? job.soundId : '')
          finish.push(() => resolve({ sampleRate, channels: [new Float32Array(FRAMES)] }))
        }),
    )
    const first = loader.load(pad.id, pad.url)
    await settle()
    // The pointer passes the bell and then nine more rows: more than wait as predictions.
    const passed = FACTORY_SAMPLES.slice(1, 11)
    for (const sample of passed) loader.preload(sample.id, sample.url, 'near')
    await settle()
    // Back on the bell.
    loader.preload(bell.id, bell.url, 'near')
    await settle()
    finish[0]()
    await settle()
    expect(await first).toBeTruthy()
    expect(order).toEqual([pad.sound.id, bell.sound.id])
  })

  describe('a made sound made from a file, whose render has no name', () => {
    /** Effects over a file of the person's own: nothing tells its render from another, so every ask for the render makes one. */
    function madeFromAFile(lanes: number) {
      const made = setup({ lanes })
      const fileId = 9
      made.urls.set(fileId, 'blob:local-file')
      const madeId = 2_000_000_002
      made.recipe(madeId, fileId)
      const started: string[] = []
      const finish: Array<() => void> = []
      const held = () =>
        made.run.mockImplementation(
          (job: RenderJob, sampleRate: number) =>
            new Promise<PlanarAudio>((resolve) => {
              started.push(job.kind)
              finish.push(() => resolve({ sampleRate, channels: [new Float32Array(FRAMES)] }))
            }),
        )
      return { ...made, fileId, madeId, started, finish, held }
    }

    it('is rendered once, however many times it is asked for while it renders', async () => {
      const { loader, madeId, started, finish, held } = madeFromAFile(3)
      held()
      expect(loader.audioKey(madeId)).toBeNull()
      const first = loader.load(madeId, madeSoundUrl(madeId))
      await settle()
      // The file is in, and the made sound's one render is under way.
      expect(started).toEqual(['made'])
      // A stroke of it is painted three more times while it renders: three more asks that join the load.
      const more = [1, 2, 3].map(() => loader.load(madeId, madeSoundUrl(madeId)))
      await settle()
      const underWay = started.length
      for (let turn = 0; turn < finish.length; turn += 1) {
        finish[turn]()
        await settle()
      }
      expect((await Promise.all([first, ...more])).every(Boolean)).toBe(true)
      // With three lanes: one render, not three side by side; and one in all, not four.
      expect({ underWay, inAll: started.length }).toEqual({ underWay: 1, inAll: 1 })
    })

    it('is rendered once when it was predicted and is then asked for', async () => {
      const { loader, madeId, started, finish, held } = madeFromAFile(3)
      held()
      loader.preload(madeId, madeSoundUrl(madeId), 'near')
      await settle()
      expect(started).toEqual(['made'])
      const asked = loader.load(madeId, madeSoundUrl(madeId))
      await settle()
      for (let turn = 0; turn < finish.length; turn += 1) {
        finish[turn]()
        await settle()
      }
      expect(await asked).toBeTruthy()
      expect(started).toEqual(['made'])
    })

    it('is ready after one render of it, where the one lane was busy when it was asked for', async () => {
      const { loader, fileId, madeId, started, finish, held } = madeFromAFile(1)
      // The file is in the engine before anything else.
      expect(await loader.load(fileId, 'blob:local-file')).toBeTruthy()
      held()
      // The one lane is taken by another sound's render.
      const other = loader.load(pad.id, pad.url)
      await settle()
      let ready = false
      const first = loader.load(madeId, madeSoundUrl(madeId)).then((loaded) => {
        ready = true
        return loaded
      })
      await settle()
      // Asked for twice more while it waits its turn.
      const more = [1, 2].map(() => loader.load(madeId, madeSoundUrl(madeId)))
      await settle()
      // The other sound's render ends; from here each render of the made sound is ended as it starts.
      finish[0]()
      await settle()
      let rendersBeforeReady = 0
      for (let turn = 1; turn < 8 && !ready; turn += 1) {
        expect(started[turn]).toBe('made')
        finish[turn]()
        rendersBeforeReady += 1
        await settle()
      }
      expect(ready).toBe(true)
      expect((await Promise.all([other, first, ...more])).every(Boolean)).toBe(true)
      expect(rendersBeforeReady).toBe(1)
      expect(started).toEqual(['sound', 'made'])
    })
  })

  it('fetches a file once and reads a take once, however often each is asked for while on its way', async () => {
    const { loader, host, read, urls } = setup({ lanes: 1 })
    const fileId = 9
    urls.set(fileId, '/files/long.wav')
    let arrive: (bytes: ArrayBuffer) => void = () => {}
    host.fetch.mockImplementation(() => new Promise<ArrayBuffer>((resolve) => (arrive = resolve)))
    const first = loader.load(fileId, '/files/long.wav')
    await settle()
    const more = [1, 2, 3].map(() => loader.load(fileId, '/files/long.wav'))
    await settle()
    arrive(new ArrayBuffer(BYTES))
    expect((await Promise.all([first, ...more])).every(Boolean)).toBe(true)
    expect(host.fetch).toHaveBeenCalledTimes(1)

    // A long take, read by a worker as it is taken in: asked for again meanwhile, it is read once.
    const takeId = 3_000_000_001
    host.takeAudio.mockImplementation(async () => longTake())
    let readDone: (look: SoundLook) => void = () => {}
    read.mockImplementation(() => new Promise<SoundLook>((resolve) => (readDone = resolve)))
    const take = loader.load(takeId, takeUrl(takeId))
    await settle()
    const again = [1, 2, 3].map(() => loader.load(takeId, takeUrl(takeId)))
    await settle()
    readDone(READ_LOOK)
    expect((await Promise.all([take, ...again])).every(Boolean)).toBe(true)
    expect(read).toHaveBeenCalledTimes(1)
  })

  it('has a predicted sound ready, so the ask that follows finds it loaded', async () => {
    const { loader, engine, run, host } = setup()
    loader.preload(pad.id, pad.url, 'near')
    await settle()
    expect(engine.sample(pad.id)).toBeDefined()
    expect(host.loaded).toHaveBeenCalledWith(pad.id, engine.sample(pad.id), false)
    expect(loader.predictedIds).toEqual([pad.id])
    expect(loader.predictedBytes).toBe(BYTES)

    await loader.load(pad.id, pad.url)
    expect(run).toHaveBeenCalledTimes(1)
    // Asked for: it is here to stay.
    expect(loader.predictedIds).toEqual([])
    expect(loader.predictedBytes).toBe(0)
  })

  it('takes a predicted sound in when the page has a moment, unless somebody asks meanwhile', async () => {
    const { loader, engine, host, state } = setup()
    let spare: () => void = () => {}
    state.spare = () => new Promise<void>((resolve) => (spare = resolve))
    loader.preload(pad.id, pad.url, 'near')
    await settle()
    // Rendered, and waiting for a moment to spare.
    expect(engine.sample(pad.id)).toBeUndefined()
    spare()
    await settle()
    expect(engine.sample(pad.id)).toBeDefined()

    loader.preload(bell.id, bell.url, 'near')
    await settle()
    expect(engine.sample(bell.id)).toBeUndefined()
    // A click on the row: no more waiting.
    const loaded = await loader.load(bell.id, bell.url)
    expect(loaded).toBe(engine.sample(bell.id))
    expect(host.loaded).toHaveBeenLastCalledWith(bell.id, loaded, true)
    expect(loader.predictedIds).toEqual([pad.id])
  })

  it('lets the oldest prediction go when predictions take more room than they may', async () => {
    const { loader, engine } = setup({ budgetBytes: 2 * BYTES })
    for (const sample of [pad, bell, keys]) {
      loader.preload(sample.id, sample.url, 'near')
      await settle()
    }
    expect(engine.sample(pad.id)).toBeUndefined()
    expect(loader.predictedIds).toEqual([bell.id, keys.id])
    // Predicted again, the older of the two is the newest: the other goes next.
    loader.preload(bell.id, bell.url, 'near')
    loader.preload(bass.id, bass.url, 'near')
    await settle()
    expect(loader.predictedIds).toEqual([bell.id, bass.id])
    expect(engine.sample(keys.id)).toBeUndefined()
  })

  it('never lets go of a sound that was asked for, or that the piece uses', async () => {
    const { loader, engine, inUse } = setup({ budgetBytes: BYTES })
    await loader.load(pad.id, pad.url)
    loader.preload(bell.id, bell.url, 'near')
    await settle()
    inUse.add(bell.id)
    loader.preload(keys.id, keys.url, 'near')
    loader.preload(bass.id, bass.url, 'near')
    await settle()
    expect(engine.sample(pad.id)).toBeDefined()
    expect(engine.sample(bell.id)).toBeDefined()
    // Of the two that were only predicted, one fits.
    expect([engine.sample(keys.id), engine.sample(bass.id)].filter(Boolean)).toHaveLength(1)
  })

  it('only renders and keeps a sound in the background when there is no room to hold it', async () => {
    const { loader, engine, run, renders } = setup({ budgetBytes: BYTES })
    loader.preload(pad.id, pad.url, 'idle')
    await settle()
    expect(engine.sample(pad.id)).toBeDefined()
    loader.preload(bell.id, bell.url, 'idle')
    await settle()
    expect(engine.sample(bell.id)).toBeUndefined()
    expect(renders.kept({ kind: 'sound', soundId: bell.sound.id })).toBe(true)
    expect(run).toHaveBeenCalledTimes(2)
    // The ask reads it back: nothing is rendered again.
    await loader.load(bell.id, bell.url)
    expect(run).toHaveBeenCalledTimes(2)
    expect(renders.counts.read).toBe(1)
  })

  it('stops taking background sounds in once there is no room, though they were all asked for at once', async () => {
    const { loader, engine, run, renders } = setup({ budgetBytes: 2 * BYTES })
    // As at the start of a visit: every factory sound, before any of them is in.
    for (const sample of [pad, bell, keys, bass]) loader.preload(sample.id, sample.url, 'idle')
    await settle()
    expect(run).toHaveBeenCalledTimes(4)
    expect([pad, bell, keys, bass].filter((sample) => engine.sample(sample.id))).toHaveLength(2)
    expect(engine.adoptSample).toHaveBeenCalledTimes(2)
    // The ones left out are rendered and kept: an ask reads them back.
    for (const sample of [pad, bell, keys, bass]) {
      expect(renders.kept({ kind: 'sound', soundId: sample.sound.id })).toBe(true)
      expect(await loader.load(sample.id, sample.url)).toBe(engine.sample(sample.id))
    }
    expect(run).toHaveBeenCalledTimes(4)
  })

  it('still loads a sound for an ask that joins just as the background leaves it out', async () => {
    const { loader, engine, state } = setup({ budgetBytes: BYTES })
    const spares: Array<() => void> = []
    state.spare = () => new Promise<void>((resolve) => spares.push(resolve))
    loader.preload(pad.id, pad.url, 'idle')
    loader.preload(bell.id, bell.url, 'idle')
    await settle()
    expect(spares).toHaveLength(2)
    // Both get their moment: the first fills the room, the second is left out.
    spares.forEach((spare) => spare())
    // An ask that arrives while the second is on its way out, before it is forgotten as loading.
    let asked: Promise<unknown> | null = null
    for (let turn = 0; turn < 20 && !asked; turn += 1) {
      await Promise.resolve()
      if (engine.sample(pad.id) && !engine.sample(bell.id) && loader.isLoading(bell.id)) {
        asked = loader.load(bell.id, bell.url)
      }
    }
    expect(await (asked ?? loader.load(bell.id, bell.url))).toBe(engine.sample(bell.id))
    expect(engine.sample(bell.id)).toBeDefined()
  })

  it('keeps what is shown of a rendered sound beside its audio', async () => {
    const { loader, renders } = setup()
    await loader.load(pad.id, pad.url)
    await settle()
    expect(renders.look({ kind: 'sound', soundId: pad.sound.id })?.durationSec).toBeCloseTo(FRAMES / 48000)
  })

  it('fetches a file through the same lanes, and decodes it in the engine', async () => {
    const { loader, engine, host } = setup()
    const loaded = await loader.load(7, '/rails/active_storage/blobs/pad.wav')
    expect(host.fetch).toHaveBeenCalledWith('/rails/active_storage/blobs/pad.wav')
    expect(engine.loadSample).toHaveBeenCalledTimes(1)
    expect(loaded?.bytes).toBe(BYTES)
  })

  it('has a long take and a long file read by a worker as they are taken in, and a short one where it is', async () => {
    const { loader, engine, read, host } = setup()
    const takeId = 3_000_000_001
    host.takeAudio.mockResolvedValueOnce(longTake())
    const take = await loader.load(takeId, takeUrl(takeId))
    expect(read).toHaveBeenCalledTimes(1)
    expect(take?.analysis).toBe(READ_LOOK.analysis)

    host.fetch.mockResolvedValueOnce(new ArrayBuffer(READ_ELSEWHERE_FROM * 4))
    const file = await loader.load(8, '/samples/long.wav')
    expect(read).toHaveBeenCalledTimes(2)
    expect(file?.analysis).toBe(READ_LOOK.analysis)

    // A short one is not worth the trip: the engine reads it itself.
    const short = await loader.load(9, '/samples/short.wav')
    expect(engine.loadSample.mock.calls.at(-1)?.[2]).toBeTypeOf('function')
    expect(short?.analysis).toBeNull()
    expect(read).toHaveBeenCalledTimes(2)
    // A rendered sound comes with its look or is short: nothing of it goes to a reader.
    await loader.load(pad.id, pad.url)
    expect(read).toHaveBeenCalledTimes(2)
  })

  it('has a predicted sound read as a prediction, and at once when somebody asks for it meanwhile', async () => {
    const { loader, run, read, renders, host } = setup({ lanes: 1 })
    // The one lane is taken by a render that ends when the test says.
    let release: (audio: PlanarAudio) => void = () => {}
    run.mockImplementationOnce(
      () =>
        new Promise<PlanarAudio>((resolve) => {
          release = resolve
        }),
    )
    void renders.audio({ kind: 'sound', soundId: bell.sound.id }, 'now')
    await settle()

    const takeId = 3_000_000_002
    host.takeAudio.mockResolvedValueOnce(longTake())
    loader.preload(takeId, takeUrl(takeId), 'near')
    await settle()
    expect(renders.warmer.urgencyOf('read:1')).toBe('near')
    expect(read).not.toHaveBeenCalled()

    const asked = loader.load(takeId, takeUrl(takeId))
    await settle()
    expect(renders.warmer.urgencyOf('read:1')).toBe('now')
    release({ sampleRate: 48000, channels: [new Float32Array(FRAMES)] })
    expect((await asked)?.analysis).toBe(READ_LOOK.analysis)
    expect(read).toHaveBeenCalledTimes(1)
  })

  it('reads a take from where this browser keeps it, and says so when it is gone', async () => {
    const { loader, engine, host } = setup()
    const takeId = 3_000_000_001
    expect(await loader.load(takeId, takeUrl(takeId))).toBe(engine.sample(takeId))
    host.takeAudio.mockResolvedValueOnce(null)
    await expect(loader.load(takeId + 1, takeUrl(takeId + 1))).rejects.toThrow('no longer kept')
  })

  it('loads the sound a made sound is made from first, and renders the made sound from it', async () => {
    const { loader, engine, run, recipe } = setup()
    const madeId = 2_000_000_001
    const sound = recipe(madeId, pad.id)
    const loaded = await loader.load(madeId, madeSoundUrl(madeId))
    expect(loaded).toBe(engine.sample(madeId))
    expect(engine.sample(pad.id)).toBeDefined()
    expect(run).toHaveBeenCalledTimes(2)
    const job = run.mock.calls[1][0]
    expect(job.kind).toBe('made')
    if (job.kind !== 'made') return
    expect(job.recipe).toBe(sound)
    expect(job.source?.audio.channels[0]).toHaveLength(FRAMES)
    // Made from a factory sound, it has a name: it is kept between visits.
    expect(job.source?.key).toBe(loader.audioKey(pad.id))
    expect(loader.audioKey(madeId)).toMatch(new RegExp(`^made:[^:]+:${loader.audioKey(pad.id)}$`))
  })

  it('fails a made sound that is made from itself, where its load would wait on itself for ever', async () => {
    const { loader, engine, run, recipe, host } = setup()
    const within = (loading: Promise<unknown>) =>
      Promise.race([
        loading.then(
          () => 'loaded',
          (failure: unknown) => failure,
        ),
        new Promise((resolve) => setTimeout(() => resolve('still loading'), 100)),
      ])
    // Recipes as a damaged or hand-made file can bring them; no tool keeps such a one.
    // Its own source:
    recipe(2_000_000_003, 2_000_000_003)
    // Each the other's:
    recipe(2_000_000_004, 2_000_000_005)
    recipe(2_000_000_005, 2_000_000_004)
    // And one made from a sound of such a ring.
    recipe(2_000_000_006, 2_000_000_004)
    for (const madeId of [2_000_000_003, 2_000_000_004, 2_000_000_006]) {
      const outcome = await within(loader.load(madeId, madeSoundUrl(madeId)))
      expect(outcome, String(madeId)).toBeInstanceOf(UnreadableAudio)
      expect(loader.isLoading(madeId)).toBe(false)
      expect(engine.sample(madeId)).toBeUndefined()
    }
    expect(host.unreadable).toHaveBeenCalledWith(2_000_000_003, 'This sound is made from itself, so there is nothing to make it from.')
    expect(host.unreadable).toHaveBeenCalledWith(2_000_000_004, 'This sound is made from itself, so there is nothing to make it from.')
    // The one made from a sound of the ring is not made from itself, and is not told so.
    expect(host.unreadable).toHaveBeenCalledWith(
      2_000_000_006,
      'This sound is made from a sound that is made from itself, so there is nothing to make it from.',
    )
    expect(run).not.toHaveBeenCalled()
    // A sound made from another that is whole loads as ever.
    recipe(2_000_000_007, pad.id)
    recipe(2_000_000_008, 2_000_000_007)
    expect(await within(loader.load(2_000_000_008, madeSoundUrl(2_000_000_008)))).toBe('loaded')
  })

  it('names a made sound only when what it is made from has a name', () => {
    const { loader, recipe, urls } = setup()
    urls.set(9, 'blob:local-file')
    recipe(2_000_000_001, null)
    recipe(2_000_000_002, 9)
    recipe(2_000_000_003, 2_000_000_003)
    expect(loader.audioKey(pad.id)).toMatch(/^sound:/)
    expect(loader.audioKey(2_000_000_001)).toMatch(/:none$/)
    expect(loader.audioKey(2_000_000_002)).toBeNull()
    // A sound made from itself is followed only so far.
    expect(loader.audioKey(2_000_000_003)).toBeNull()
    expect(loader.audioKey(12345)).toBeNull()
  })

  it('answers with nothing before audio has started, for a url it may not load, and for a recipe that is gone', async () => {
    const { loader, run, state } = setup()
    expect(await loader.load(pad.id, 'javascript:alert(1)')).toBeNull()
    expect(await loader.load(2_000_000_009, madeSoundUrl(2_000_000_009))).toBeNull()
    state.engine = null
    expect(await loader.load(pad.id, pad.url)).toBeNull()
    loader.preload(pad.id, pad.url, 'near')
    expect(run).not.toHaveBeenCalled()
  })

  it('does not try a prediction that failed again until told the file may be back', async () => {
    const { loader, host } = setup()
    host.fetch.mockRejectedValue(new Error('Sample fetch failed (404)'))
    loader.preload(7, '/gone.wav', 'near')
    await settle()
    loader.preload(7, '/gone.wav', 'near')
    await settle()
    expect(host.fetch).toHaveBeenCalledTimes(1)
    // An ask still tries, and says what went wrong.
    await expect(loader.load(7, '/gone.wav')).rejects.toThrow('404')
    loader.retryFailed()
    loader.preload(7, '/gone.wav', 'near')
    await settle()
    expect(host.fetch).toHaveBeenCalledTimes(3)
  })

  it('says why a file could not be read, whether it was asked for or predicted, and nothing of any other failure', async () => {
    const { loader, engine, host } = setup()
    const why = 'Apple Lossless (ALAC) cannot be decoded here.'
    engine.loadSample.mockRejectedValue(new UnreadableAudio(why))
    await expect(loader.load(7, '/lossless.m4a')).rejects.toThrow(why)
    expect(host.unreadable).toHaveBeenCalledWith(7, why)
    // A prediction is nobody's ask, and the row still has to say it.
    loader.preload(8, '/other.m4a', 'near')
    await settle()
    expect(host.unreadable).toHaveBeenCalledWith(8, why)
    expect(host.loaded).not.toHaveBeenCalled()
    // The network failing says nothing about the file.
    host.fetch.mockRejectedValueOnce(new Error('offline'))
    await expect(loader.load(9, '/pad.wav')).rejects.toThrow('offline')
    expect(host.unreadable).toHaveBeenCalledTimes(2)
  })

  it('loads a file from where it is now, whatever comes of a load from where it was', async () => {
    const { loader, engine, host, urls } = setup()
    // Its folder was opened again while it was on its way: the address it had is gone, and it has another.
    const gone = 'The file could not be read. It may have been moved or deleted since it was listed.'
    let fails!: () => void
    host.fetch.mockImplementation(
      (url?: string): Promise<ArrayBuffer> =>
        url === 'blob:before'
          ? new Promise((_resolve, reject) => {
              fails = () => reject(new UnreadableAudio(gone))
            })
          : Promise.resolve(new ArrayBuffer(BYTES)),
    )
    loader.preload(-1, 'blob:before', 'near')
    await settle()
    urls.set(-1, 'blob:now')
    const asked = loader.load(-1, 'blob:now')
    fails()
    expect((await asked)?.bytes).toBe(BYTES)
    expect(host.fetch).toHaveBeenLastCalledWith('blob:now')
    expect(engine.loadSample).toHaveBeenCalledTimes(1)

    // One that did arrive from where it was is the sound all the same: it is not fetched twice.
    let arrives!: () => void
    host.fetch.mockImplementation(
      (): Promise<ArrayBuffer> =>
        new Promise((resolve) => {
          arrives = () => resolve(new ArrayBuffer(BYTES))
        }),
    )
    loader.preload(-2, '/signed/one', 'near')
    await settle()
    const joined = loader.load(-2, '/signed/two')
    arrives()
    expect((await joined)?.bytes).toBe(BYTES)
    expect(host.fetch).toHaveBeenLastCalledWith('/signed/one')
    expect(engine.loadSample).toHaveBeenCalledTimes(2)
    expect(loader.predictedIds).toEqual([])
  })

  it('does not take in a file of this computer that was written again while it was read: it is read where it is now', async () => {
    const { loader, engine, samples, host, urls } = setup()
    const before = '/watched-folder/a?v=1-100'
    const now = '/watched-folder/a?v=2-200'
    host.fetch.mockImplementation(async (url?: string) => new ArrayBuffer(url === now ? 2 * BYTES : BYTES))
    const decode = engine.loadSample.getMockImplementation()!
    let decoded = () => {}
    engine.loadSample.mockImplementationOnce(async (...args: unknown[]) => {
      await new Promise<void>((resolve) => {
        decoded = resolve
      })
      return decode(...args)
    })
    urls.set(-1, before)
    const first = loader.load(-1, before)
    await settle()
    // Written again while it is decoded: the page lets go of what it has of it, and lists it at its new address.
    engine.forgetSample(-1)
    urls.set(-1, now)
    decoded()
    expect(await first).toBeNull()
    expect(samples.has(-1)).toBe(false)
    expect(host.loaded).not.toHaveBeenCalled()
    expect((await loader.load(-1, now))?.bytes).toBe(2 * BYTES)
    expect(host.fetch).toHaveBeenLastCalledWith(now)

    // One whose folder was closed while it was fetched is not decoded at all: the next file given its id is itself.
    let arrives = () => {}
    host.fetch.mockImplementationOnce(
      (): Promise<ArrayBuffer> =>
        new Promise((resolve) => {
          arrives = () => resolve(new ArrayBuffer(BYTES))
        }),
    )
    urls.set(-2, 'blob:of-the-first-folder')
    const closed = loader.load(-2, 'blob:of-the-first-folder')
    await settle()
    engine.forgetSample(-2)
    urls.delete(-2)
    arrives()
    expect(await closed).toBeNull()
    expect(engine.loadSample).toHaveBeenCalledTimes(2)
    urls.set(-2, 'blob:of-the-second-folder')
    expect(await loader.load(-2, 'blob:of-the-second-folder')).toBe(engine.sample(-2))
    expect(host.fetch).toHaveBeenLastCalledWith('blob:of-the-second-folder')
    expect(engine.loadSample).toHaveBeenCalledTimes(3)
  })

  it('does not take in a made sound that was deleted while it rendered: a sound given its id later is rendered for itself', async () => {
    const { loader, engine, run, host, made, urls, recipe } = setup()
    const madeId = 2_000_000_020
    const deleted = recipe(madeId, null)
    let release = () => {}
    run.mockImplementationOnce(
      (_job, sampleRate) =>
        new Promise<PlanarAudio>((resolve) => {
          release = () => resolve({ sampleRate, channels: [new Float32Array(FRAMES)] })
        }),
    )
    const loading = loader.load(madeId, madeSoundUrl(madeId))
    await settle()
    made.delete(madeId)
    urls.delete(madeId)
    engine.forgetSample(madeId)
    release()
    expect(await loading).toBeNull()
    expect(engine.sample(madeId)).toBeUndefined()
    expect(host.loaded).not.toHaveBeenCalled()
    // A session saved in another browser is opened, with a sound of its own under that id.
    const other: MadeSound = { ...deleted, name: 'Another', durationSec: 3 }
    made.set(madeId, other)
    urls.set(madeId, madeSoundUrl(madeId))
    expect(await loader.load(madeId, madeSoundUrl(madeId))).toBe(engine.sample(madeId))
    expect(run).toHaveBeenCalledTimes(2)
    expect((run.mock.calls[1][0] as Extract<RenderJob, { kind: 'made' }>).recipe).toBe(other)
  })

  it('renders a pass of a generated sound played a way from the sound as that pass plays it, and the pass that is the sound once', async () => {
    const { loader, engine, run, made, urls, host } = setup()
    // Through the gate the page and the player hand their loaders: it knows a pass's url as it knows the sound's.
    host.allowed = (url) => isAllowedSampleUrl(url)
    const madeId = 2_000_000_030
    const sound = generatedRecipe(madeId, { seed: 1, kind: 'melodic' }, { root: 0, mode: 'major' })
    made.set(madeId, sound)
    urls.set(madeId, madeSoundUrl(madeId))
    const pass = (take: number): WayTake => ({ way: 'rising', seed: 5, far: 50, take })
    const at = (take: number) => {
      const url = wayTakeUrl(madeSoundUrl(madeId), pass(take))
      const id = wayTakeSampleId(url)!
      urls.set(id, url)
      return { id, url, recipe: madeWayTake(sound, pass(take)) }
    }
    // Of this way's passes one is the sound's notes as written, and the others are not.
    const all = [0, 1, 2, 3, 4].map(at)
    const own = all.find((each) => each.recipe === sound)!
    const other = all.find((each) => each.recipe !== sound)!
    expect(await loader.load(other.id, other.url)).toBe(engine.sample(other.id))
    expect(run).toHaveBeenCalledTimes(1)
    const job = run.mock.calls[0][0] as Extract<RenderJob, { kind: 'made' }>
    expect(job.kind).toBe('made')
    expect(job.recipe).toBe(other.recipe)
    expect(job.recipe.notes).not.toEqual(sound.notes)
    expect(loader.audioKey(other.id)).toBe(renderJobKey({ kind: 'made', recipe: other.recipe }))
    // The sound, then the pass that is the sound: one render, read back under the pass's id.
    await loader.load(madeId, madeSoundUrl(madeId))
    expect(run).toHaveBeenCalledTimes(2)
    expect(await loader.load(own.id, own.url)).toBe(engine.sample(own.id))
    expect(run).toHaveBeenCalledTimes(2)
    expect(loader.audioKey(own.id)).toBe(loader.audioKey(madeId))
    // The sound's own url under another number is no audio of that number's.
    expect(loader.audioKey(madeId + 1)).toBeNull()
  })

  it('renders a pass of a generated sound again where the sound moved key while it rendered, and takes none in of a sound that was deleted', async () => {
    const { loader, engine, run, host, made, urls } = setup()
    const madeId = 2_000_000_031
    const sound = generatedRecipe(madeId, { seed: 1, kind: 'melodic' }, { root: 0, mode: 'major' })
    const inE = generatedRecipe(madeId, { seed: 1, kind: 'melodic' }, { root: 4, mode: 'minor' })
    made.set(madeId, sound)
    urls.set(madeId, madeSoundUrl(madeId))
    const take: WayTake = { way: 'outside-in', seed: 5, far: 50, take: 1 }
    const url = wayTakeUrl(madeSoundUrl(madeId), take)
    const id = wayTakeSampleId(url)!
    urls.set(id, url)
    const held = () => {
      let release = () => {}
      run.mockImplementationOnce(
        (_job, sampleRate) =>
          new Promise<PlanarAudio>((resolve) => {
            release = () => resolve({ sampleRate, channels: [new Float32Array(FRAMES)] })
          }),
      )
      return () => release()
    }
    let release = held()
    const loading = loader.load(id, url)
    await settle()
    // The key of the piece moved: the sound is kept with the notes it has there (agent/tools/generating.ts).
    made.set(madeId, inE)
    release()
    expect(await loading).toBe(engine.sample(id))
    expect(run).toHaveBeenCalledTimes(2)
    expect((run.mock.calls[0][0] as Extract<RenderJob, { kind: 'made' }>).recipe).toBe(madeWayTake(sound, take))
    expect((run.mock.calls[1][0] as Extract<RenderJob, { kind: 'made' }>).recipe).toBe(madeWayTake(inE, take))
    expect(madeWayTake(inE, take).notes).not.toEqual(madeWayTake(sound, take).notes)

    // Another pass, and the sound is deleted while it renders: nothing of it is taken in.
    const next = wayTakeUrl(madeSoundUrl(madeId), { ...take, take: 2 })
    const nextId = wayTakeSampleId(next)!
    urls.set(nextId, next)
    release = held()
    const gone = loader.load(nextId, next)
    await settle()
    made.delete(madeId)
    release()
    expect(await gone).toBeNull()
    expect(engine.sample(nextId)).toBeUndefined()
    expect(host.loaded).toHaveBeenCalledTimes(1)
    // And a pass of a sound that is not here is not loaded at all.
    expect(await loader.load(nextId, next)).toBeNull()
  })

  it('says nothing of a file that failed at an address it no longer has', async () => {
    const { loader, host, urls } = setup()
    const gone = 'The file could not be read. It may have been moved or deleted since it was listed.'
    let fails!: () => void
    host.fetch.mockImplementation(
      (): Promise<ArrayBuffer> =>
        new Promise((_resolve, reject) => {
          fails = () => reject(new UnreadableAudio(gone))
        }),
    )
    urls.set(-1, 'blob:before')
    loader.preload(-1, 'blob:before', 'near')
    await settle()
    // Its folder is opened again before the load ends: the file is listed at another address, untried.
    urls.set(-1, 'blob:now')
    fails()
    await settle()
    expect(host.unreadable).not.toHaveBeenCalled()

    // One that fails where it still is says so.
    urls.set(-2, 'blob:there')
    loader.preload(-2, 'blob:there', 'near')
    await settle()
    fails()
    await settle()
    expect(host.unreadable.mock.calls).toEqual([[-2, gone]])
  })

  it('says a take is unreadable when this browser no longer keeps it', async () => {
    const { loader, host } = setup()
    const takeId = 3_000_000_001
    host.takeAudio.mockResolvedValueOnce(null)
    await expect(loader.load(takeId, takeUrl(takeId))).rejects.toBeInstanceOf(UnreadableAudio)
    expect(host.unreadable).toHaveBeenCalledWith(takeId, 'This take is no longer kept in this browser.')
  })

  it('says a made sound is unreadable too when the take it is made from is no longer kept', async () => {
    const { loader, host, urls, recipe } = setup()
    const takeId = 3_000_000_002
    const madeId = 2_000_000_030
    // The take is still listed, by its number, with no audio behind it.
    urls.set(takeId, takeUrl(takeId))
    recipe(madeId, takeId)
    host.takeAudio.mockResolvedValueOnce(null)
    await expect(loader.load(madeId, madeSoundUrl(madeId))).rejects.toBeInstanceOf(UnreadableAudio)
    expect(host.unreadable.mock.calls).toEqual([
      [takeId, 'This take is no longer kept in this browser.'],
      [madeId, 'This take is no longer kept in this browser.'],
    ])
  })

  it('leaves a sound unrendered in the background where that takes the page\u2019s thread, until the pointer nears it', async () => {
    const { loader, engine, run } = setup({ offThread: false })
    loader.preload(pad.id, pad.url, 'idle')
    await settle()
    expect(run).not.toHaveBeenCalled()
    expect(engine.sample(pad.id)).toBeUndefined()
    // Not a failure: the prediction that follows is acted on.
    loader.preload(pad.id, pad.url, 'near')
    await settle()
    expect(run).toHaveBeenCalledTimes(1)
    expect(engine.sample(pad.id)).toBeDefined()
  })

  it('leaves alone a load that finishes after the engine was replaced', async () => {
    const { loader, engine, state, host } = setup()
    const loading = loader.load(pad.id, pad.url)
    state.engine = { ...engine, sample: () => undefined }
    expect(await loading).toBeNull()
    expect(engine.adoptSample).not.toHaveBeenCalled()
    expect(host.loaded).not.toHaveBeenCalled()
  })

  it('loads a sound into the engine that asks, not into the answer of a load under way for an engine that has gone', async () => {
    const { loader, engine, state, run } = setup()
    // The render the first engine's load waits for is held up until the engine has been replaced.
    let release: (audio: PlanarAudio) => void = () => {}
    run.mockImplementationOnce(() => new Promise<PlanarAudio>((resolve) => (release = resolve)))
    const first = loader.load(pad.id, pad.url)
    await settle()
    // The page was switched off and on: another engine, with nothing in it.
    const samples = new Map<number, LoadedSample>()
    const next: SampleEngine = {
      context: { sampleRate: 48000 },
      sample: (sampleId) => samples.get(sampleId),
      adoptSample: async (sampleId, audio) => {
        const loaded = loadedFrom(sampleId, audio)
        samples.set(sampleId, loaded)
        return loaded
      },
      loadSample: async () => {
        throw new Error('not a file')
      },
      forgetSample: (sampleId) => void samples.delete(sampleId),
    }
    state.engine = next
    const second = loader.load(pad.id, pad.url)
    release({ sampleRate: 48000, channels: [new Float32Array(FRAMES).fill(0.5)] })
    // The first load's engine is gone: it answers with nothing and takes nothing in.
    expect(await first).toBeNull()
    expect(engine.adoptSample).not.toHaveBeenCalled()
    // The new engine's ask is its own: the sound is in it.
    expect(await second).not.toBeNull()
    expect(samples.has(pad.id)).toBe(true)
  })

  it('forgets what failed and what it held on prediction when the engine goes and the page stays', async () => {
    const { loader, host, state } = setup()
    host.fetch.mockRejectedValueOnce(new Error('offline'))
    loader.preload(-1, 'blob:one')
    loader.preload(pad.id, pad.url)
    await settle()
    expect(loader.predictedIds).toEqual([pad.id])
    state.engine = null
    loader.engineGone()
    expect(loader.predictedIds).toEqual([])
    // Tried again for the next engine, with no word that the file may be back.
    state.engine = { ...(host.engine() ?? {}), context: { sampleRate: 48000 }, sample: () => undefined } as unknown as SampleEngine
    loader.preload(-1, 'blob:one')
    await settle()
    expect(host.fetch).toHaveBeenCalledTimes(2)
  })

  it('takes in a sound the piece uses even with no room left for predictions: its strokes are silent without it', async () => {
    const { loader, samples, inUse, run } = setup({ budgetBytes: BYTES })
    loader.preload(pad.id, pad.url, 'idle')
    await settle()
    expect(samples.has(pad.id)).toBe(true)
    // The budget is spent. One nobody uses is only rendered and kept; one with strokes is taken in.
    inUse.add(keys.id)
    loader.preload(bell.id, bell.url, 'idle')
    loader.preload(keys.id, keys.url, 'idle')
    await settle()
    expect(run).toHaveBeenCalledTimes(3)
    expect(samples.has(bell.id)).toBe(false)
    expect(samples.has(keys.id)).toBe(true)
  })

  it('takes in a sound that came into use while its background render ran with no room left', async () => {
    const { loader, samples, inUse, run } = setup({ budgetBytes: 2 * BYTES })
    let release = () => {}
    run.mockImplementationOnce(
      (_job, sampleRate) =>
        new Promise<PlanarAudio>((resolve) => {
          release = () => resolve({ sampleRate, channels: [new Float32Array(FRAMES)] })
        }),
    )
    loader.preload(bass.id, bass.url, 'idle')
    await settle()
    // While it renders, others fill the budget, and a stroke of it is painted.
    loader.preload(pad.id, pad.url, 'near')
    loader.preload(bell.id, bell.url, 'near')
    await settle()
    expect(loader.predictedIds.sort()).toEqual([pad.id, bell.id].sort())
    inUse.add(bass.id)
    release()
    await settle()
    expect(samples.has(bass.id)).toBe(true)
  })

  describe('a made sound whose source was left out for want of room', () => {
    const MADE = 2_000_000_030
    /** A made sound of the bass, predicted with room to spare; the room is gone by the time the bass has rendered. */
    async function predicted() {
      const all = setup({ budgetBytes: BYTES })
      const { loader, run, recipe } = all
      recipe(MADE, bass.id)
      const render = run.getMockImplementation()!
      let release = () => {}
      run.mockImplementation(async (job: RenderJob, sampleRate: number) => {
        // As the render does (made-render.ts): effects with nothing to run through them fail.
        if (job.kind === 'made' && !job.source) throw new Error('"Made" has no sound to run through its effects')
        if (job.kind === 'sound' && job.soundId === bass.sound.id) {
          await new Promise<void>((resolve) => {
            release = resolve
          })
        }
        return render(job, sampleRate)
      })
      loader.preload(MADE, madeSoundUrl(MADE), 'idle')
      await settle()
      loader.preload(pad.id, pad.url, 'near')
      await settle()
      expect(loader.predictedIds).toEqual([pad.id])
      return { ...all, release: () => release() }
    }

    it('is left out too, not rendered without it: the pointer coming near it still has it made', async () => {
      const { loader, samples, release } = await predicted()
      release()
      await settle()
      expect(samples.has(bass.id)).toBe(false)
      expect(samples.has(MADE)).toBe(false)
      loader.preload(MADE, madeSoundUrl(MADE), 'near')
      await settle()
      expect(samples.has(MADE)).toBe(true)
    })

    it('is loaded with its source for an ask that came while the source rendered', async () => {
      const { loader, engine, samples, release } = await predicted()
      // A stroke of it is on the field of the piece that opens now.
      const asked = loader.load(MADE, madeSoundUrl(MADE))
      release()
      expect(await asked).toBe(engine.sample(MADE))
      expect(samples.has(bass.id)).toBe(true)
    })
  })

  describe('the key of the piece', () => {
    const GENERATED = 2_000_000_010
    const BY_HAND = 2_000_000_011
    it('renders a factory sound where the key puts it, and says which key the audio is in', async () => {
      const { loader, run, host, state } = setup()
      state.shift = 3
      await loader.load(pad.id, pad.url)
      expect(run.mock.calls[0][0]).toEqual({ kind: 'sound', soundId: pad.sound.id, transpose: 3 })
      expect(host.factoryRendered).toHaveBeenCalledWith(pad.id, 3)
    })

    it('renders it again when the key moves while it renders: what is taken in is in the key of now', async () => {
      const { loader, engine, run, host, state } = setup()
      let release = () => {}
      run.mockImplementationOnce(
        (_job, sampleRate) =>
          new Promise<PlanarAudio>((resolve) => {
            release = () => resolve({ sampleRate, channels: [new Float32Array(FRAMES).fill(0.1)] })
          }),
      )
      const loading = loader.load(pad.id, pad.url)
      await settle()
      state.shift = -2
      release()
      await loading
      expect(run.mock.calls.map(([job]) => job)).toEqual([
        { kind: 'sound', soundId: pad.sound.id, transpose: 0 },
        { kind: 'sound', soundId: pad.sound.id, transpose: -2 },
      ])
      expect(engine.adoptSample).toHaveBeenCalledTimes(1)
      expect(engine.adoptSample.mock.calls[0][1].channels[0][0]).toBe(0.5)
      expect(host.factoryRendered).toHaveBeenCalledWith(pad.id, -2)
    })

    it('renders a generated sound from its recipe as it is when the render ends', async () => {
      const { loader, run, recipe, made } = setup()
      const first: MadeSound = {
        ...recipe(GENERATED, null),
        generated: { seed: 1, kind: 'pad', degree: 0, key: { root: 0, mode: 'major' }, chord: 'C', pitched: true },
      }
      made.set(GENERATED, first)
      let release = () => {}
      run.mockImplementationOnce(
        (_job, sampleRate) =>
          new Promise<PlanarAudio>((resolve) => {
            release = () => resolve({ sampleRate, channels: [new Float32Array(FRAMES)] })
          }),
      )
      const loading = loader.load(GENERATED, madeSoundUrl(GENERATED))
      await settle()
      // The key moved: the sound's recipe was made again there, with other notes.
      const moved: MadeSound = { ...first, name: 'Made in D', notes: [{ atSec: 0, durSec: 1, note: 62 }] }
      made.set(GENERATED, moved)
      release()
      await loading
      expect(run).toHaveBeenCalledTimes(2)
      expect((run.mock.calls[1][0] as Extract<RenderJob, { kind: 'made' }>).recipe).toBe(moved)
    })

    it('renders a predicted sound again when the key moved while it waited for a moment to be taken in', async () => {
      const { loader, engine, run, host, recipe, made, state } = setup()
      const first: MadeSound = {
        ...recipe(GENERATED, null),
        generated: { seed: 1, kind: 'pad', degree: 0, key: { root: 0, mode: 'major' }, chord: 'C', pitched: true },
      }
      made.set(GENERATED, first)
      let spare: () => void = () => {}
      state.spare = () => new Promise<void>((resolve) => (spare = resolve))
      loader.preload(GENERATED, madeSoundUrl(GENERATED), 'near')
      await settle()
      // Rendered, and not in the engine yet: whoever follows the key changes its recipe and renders nothing.
      expect(run).toHaveBeenCalledTimes(1)
      expect(engine.sample(GENERATED)).toBeUndefined()
      const moved: MadeSound = { ...first, name: 'Made in D', notes: [{ atSec: 0, durSec: 1, note: 62 }] }
      made.set(GENERATED, moved)
      spare()
      await settle()
      expect(run).toHaveBeenCalledTimes(2)
      expect((run.mock.calls[1][0] as Extract<RenderJob, { kind: 'made' }>).recipe).toBe(moved)
      expect(engine.adoptSample).toHaveBeenCalledTimes(1)

      // A factory sound too: it is taken in where the key is now, and says so.
      loader.preload(pad.id, pad.url, 'near')
      await settle()
      state.shift = 4
      spare()
      await settle()
      expect(run.mock.calls[3][0]).toEqual({ kind: 'sound', soundId: pad.sound.id, transpose: 4 })
      expect(host.factoryRendered.mock.calls).toEqual([[pad.id, 4]])
    })

    it('leaves a made sound nobody generated as it was asked for', async () => {
      const { loader, run, recipe, made } = setup()
      const first = recipe(BY_HAND, null)
      let release = () => {}
      run.mockImplementationOnce(
        (_job, sampleRate) =>
          new Promise<PlanarAudio>((resolve) => {
            release = () => resolve({ sampleRate, channels: [new Float32Array(FRAMES)] })
          }),
      )
      const loading = loader.load(BY_HAND, madeSoundUrl(BY_HAND))
      await settle()
      made.set(BY_HAND, { ...first, name: 'Renamed' })
      release()
      await loading
      expect(run).toHaveBeenCalledTimes(1)
    })

    it('makes predicted factory sounds ready again when the key moves, and leaves one in use alone', async () => {
      const { loader, engine, run, samples, inUse, state, shifts } = setup()
      loader.preload(pad.id, pad.url)
      loader.preload(bell.id, bell.url)
      await settle()
      expect(loader.predictedIds.sort()).toEqual([pad.id, bell.id].sort())
      const bellBefore = samples.get(bell.id)
      inUse.add(bell.id)
      state.shift = 5
      loader.keyMoved()
      // The one only predicted is gone at once: nothing plays the old key by mistake.
      expect(samples.has(pad.id)).toBe(false)
      await settle()
      expect(run.mock.calls.map(([job]) => job)).toContainEqual({ kind: 'sound', soundId: pad.sound.id, transpose: 5 })
      expect(samples.has(pad.id)).toBe(true)
      expect(shifts.get(pad.id)).toBe(5)
      // The one in use keeps its audio until whoever follows the key swaps it under its strokes.
      expect(samples.get(bell.id)).toBe(bellBefore)
      expect(shifts.get(bell.id)).toBe(0)
      expect(engine.adoptSample).toHaveBeenCalledTimes(3)
    })

    it('names the audio in the engine by the key it was rendered in, not the key of now', async () => {
      const { loader, state } = setup()
      await loader.load(pad.id, pad.url)
      const before = loader.audioKey(pad.id)
      state.shift = 7
      expect(loader.audioKey(pad.id)).toBe(before)
      // One never loaded is named by what it would be rendered as.
      expect(loader.audioKey(bell.id)).toMatch(/:7$/)
    })
  })

  describe('the tempo of the piece', () => {
    // Found by what they are: the bank's sounds that keep time are still being written.
    const timed = FACTORY_SAMPLES.find((sample) => sample.sound.bpm !== undefined)!
    const plain = FACTORY_SAMPLES.find((sample) => sample.sound.bpm === undefined)!
    /** The tempo the sound is written at: a piece at this one plays it as it always was. */
    const WRITTEN = timed.sound.bpm!
    /** A variant of the sound that keeps time: the same recipe played another way, a sample of its own. */
    const variant = factorySample(variantSampleId(timed.sound, 7, { touch: 25 }))!
    const jobs = (run: ReturnType<typeof setup>['run']) => run.mock.calls.map(([job]) => job)

    it('renders a sound that keeps time at the tempo of the piece, and says which tempo the audio is at', async () => {
      const { loader, run, host, state } = setup()
      state.tempo = 90
      await loader.load(timed.id, timed.url)
      expect(run.mock.calls[0][0]).toStrictEqual({ kind: 'sound', soundId: timed.sound.id, transpose: 0, bpm: 90 })
      expect(host.factoryRendered.mock.calls).toEqual([[timed.id, 0, 90]])
    })

    it('asks for one with no beat to it, and for any at the tempo it is written at, as it always did: no tempo is said', async () => {
      const { loader, run, host, state } = setup()
      state.tempo = 90
      await loader.load(plain.id, plain.url)
      state.tempo = WRITTEN
      await loader.load(timed.id, timed.url)
      // Strictly: neither job has a `bpm` at all, so each is the render this browser kept before sounds kept time.
      expect(jobs(run)).toStrictEqual([
        { kind: 'sound', soundId: plain.sound.id, transpose: 0 },
        { kind: 'sound', soundId: timed.sound.id, transpose: 0 },
      ])
      // Told with two arguments, not with a third that is nothing: what follows the key was written against that.
      expect(host.factoryRendered.mock.calls).toEqual([
        [plain.id, 0],
        [timed.id, 0],
      ])
    })

    it('renders a variant of a sound that keeps time at the tempo too, from the variant\u2019s own recipe', async () => {
      const { loader, run, host, urls, state } = setup()
      urls.set(variant.id, variant.url)
      state.tempo = 90
      await loader.load(variant.id, variant.url)
      // Nothing but the page knows a variant, so its job brings its recipe (render-jobs.ts).
      expect(run.mock.calls[0][0]).toStrictEqual({
        kind: 'sound',
        soundId: variant.sound.id,
        transpose: 0,
        bpm: 90,
        sound: variant.sound,
      })
      expect(host.factoryRendered.mock.calls).toEqual([[variant.id, 0, 90]])
    })

    it('renders it again when the tempo moves while it renders: what is taken in is at the tempo of now', async () => {
      const { loader, engine, run, host, state } = setup()
      state.tempo = 90
      let release = () => {}
      run.mockImplementationOnce(
        (_job, sampleRate) =>
          new Promise<PlanarAudio>((resolve) => {
            release = () => resolve({ sampleRate, channels: [new Float32Array(FRAMES).fill(0.1)] })
          }),
      )
      const loading = loader.load(timed.id, timed.url)
      await settle()
      state.tempo = 100
      release()
      await loading
      expect(jobs(run)).toStrictEqual([
        { kind: 'sound', soundId: timed.sound.id, transpose: 0, bpm: 90 },
        { kind: 'sound', soundId: timed.sound.id, transpose: 0, bpm: 100 },
      ])
      // The render that landed late is for a tempo the piece has left: it is not what the engine is given.
      expect(engine.adoptSample).toHaveBeenCalledTimes(1)
      expect(engine.adoptSample.mock.calls[0][1].channels[0][0]).toBe(0.5)
      expect(host.factoryRendered.mock.calls).toEqual([[timed.id, 0, 100]])
    })

    it('renders it again when the tempo moves back to the one it is written at while it renders', async () => {
      const { loader, engine, run, host, state } = setup()
      state.tempo = 90
      let release = () => {}
      run.mockImplementationOnce(
        (_job, sampleRate) =>
          new Promise<PlanarAudio>((resolve) => {
            release = () => resolve({ sampleRate, channels: [new Float32Array(FRAMES).fill(0.1)] })
          }),
      )
      const loading = loader.load(timed.id, timed.url)
      await settle()
      // No tempo is said for this one, and that is still another render than the one at 90.
      state.tempo = WRITTEN
      release()
      await loading
      expect(jobs(run)).toStrictEqual([
        { kind: 'sound', soundId: timed.sound.id, transpose: 0, bpm: 90 },
        { kind: 'sound', soundId: timed.sound.id, transpose: 0 },
      ])
      expect(engine.adoptSample.mock.calls[0][1].channels[0][0]).toBe(0.5)
      expect(host.factoryRendered.mock.calls).toEqual([[timed.id, 0]])
    })

    it('renders a predicted sound again when the tempo moved while it waited for a moment to be taken in', async () => {
      const { loader, engine, run, host, state } = setup()
      state.tempo = 90
      let spare: () => void = () => {}
      state.spare = () => new Promise<void>((resolve) => (spare = resolve))
      loader.preload(timed.id, timed.url, 'near')
      await settle()
      // Rendered, and not in the engine yet: whoever follows the tempo swaps only what the engine has.
      expect(run).toHaveBeenCalledTimes(1)
      expect(engine.sample(timed.id)).toBeUndefined()
      state.tempo = 100
      spare()
      await settle()
      expect(run.mock.calls[1][0]).toStrictEqual({ kind: 'sound', soundId: timed.sound.id, transpose: 0, bpm: 100 })
      expect(engine.adoptSample).toHaveBeenCalledTimes(1)
      expect(host.factoryRendered.mock.calls).toEqual([[timed.id, 0, 100]])
    })

    it('does not render a sound with no beat to it again when the tempo moves while it renders', async () => {
      const { loader, engine, run, host, state } = setup()
      let release = () => {}
      run.mockImplementationOnce(
        (_job, sampleRate) =>
          new Promise<PlanarAudio>((resolve) => {
            release = () => resolve({ sampleRate, channels: [new Float32Array(FRAMES).fill(0.1)] })
          }),
      )
      const loading = loader.load(plain.id, plain.url)
      await settle()
      state.tempo = 90
      release()
      await loading
      expect(run).toHaveBeenCalledTimes(1)
      expect(engine.adoptSample.mock.calls[0][1].channels[0][0]).toBeCloseTo(0.1, 6)
      expect(host.factoryRendered.mock.calls).toEqual([[plain.id, 0]])
    })

    it('makes predicted sounds that keep time ready again when the tempo moves, and leaves one with no beat to it, and one in use, alone', async () => {
      const { loader, engine, run, samples, urls, inUse, state, tempos } = setup()
      urls.set(variant.id, variant.url)
      loader.preload(timed.id, timed.url)
      loader.preload(plain.id, plain.url)
      loader.preload(variant.id, variant.url)
      await settle()
      expect(loader.predictedIds.sort()).toEqual([timed.id, plain.id, variant.id].sort())
      const plainBefore = samples.get(plain.id)
      const variantBefore = samples.get(variant.id)
      inUse.add(variant.id)
      state.tempo = 90
      loader.tempoMoved()
      // The one only predicted is gone at once: nothing plays the old tempo by mistake.
      expect(samples.has(timed.id)).toBe(false)
      await settle()
      expect(jobs(run)).toContainEqual({ kind: 'sound', soundId: timed.sound.id, transpose: 0, bpm: 90 })
      expect(samples.has(timed.id)).toBe(true)
      expect(tempos.get(timed.id)).toBe(90)
      // The one with no beat to it is the same render at any tempo: the same audio stays, and nothing is rendered.
      expect(samples.get(plain.id)).toBe(plainBefore)
      expect(jobs(run).filter((job) => job.kind === 'sound' && job.soundId === plain.sound.id)).toHaveLength(1)
      // The one in use keeps its audio until whoever follows the tempo swaps it under its strokes.
      expect(samples.get(variant.id)).toBe(variantBefore)
      expect(tempos.get(variant.id)).toBeUndefined()
      expect(run).toHaveBeenCalledTimes(4)
      expect(engine.adoptSample).toHaveBeenCalledTimes(4)

      // A variant held on prediction alone follows as its sound does.
      inUse.delete(variant.id)
      state.tempo = 100
      loader.tempoMoved()
      expect(samples.has(variant.id)).toBe(false)
      await settle()
      expect(jobs(run)).toContainEqual({
        kind: 'sound',
        soundId: variant.sound.id,
        transpose: 0,
        bpm: 100,
        sound: variant.sound,
      })
      expect(tempos.get(variant.id)).toBe(100)
      expect(samples.get(plain.id)).toBe(plainBefore)
    })

    it('still makes every predicted factory sound ready again when the key moves, whether it keeps time or not', async () => {
      const { loader, run, samples, state, shifts, tempos } = setup()
      state.tempo = 90
      loader.preload(timed.id, timed.url)
      loader.preload(plain.id, plain.url)
      await settle()
      state.shift = 5
      loader.keyMoved()
      expect(samples.has(timed.id)).toBe(false)
      expect(samples.has(plain.id)).toBe(false)
      await settle()
      // In the key of now, and still at the tempo of the piece.
      expect(jobs(run)).toContainEqual({ kind: 'sound', soundId: timed.sound.id, transpose: 5, bpm: 90 })
      expect(jobs(run)).toContainEqual({ kind: 'sound', soundId: plain.sound.id, transpose: 5 })
      expect([shifts.get(timed.id), tempos.get(timed.id)]).toEqual([5, 90])
      expect([shifts.get(plain.id), tempos.get(plain.id)]).toEqual([5, undefined])
    })

    it('names the audio in the engine by the tempo it was rendered at, not the tempo of now', async () => {
      const { loader, urls, state } = setup()
      urls.set(variant.id, variant.url)
      state.tempo = 90
      await loader.load(timed.id, timed.url)
      const before = loader.audioKey(timed.id)
      expect(before).toMatch(/:0:90bpm$/)
      state.tempo = 100
      expect(loader.audioKey(timed.id)).toBe(before)
      // One never loaded is named by what it would be rendered as; one with no beat to it has no tempo in its name.
      expect(loader.audioKey(variant.id)).toMatch(/:0:100bpm$/)
      expect(loader.audioKey(plain.id)).toMatch(/:0$/)
    })

    it('names audio rendered at the tempo the sound is written at as it always was, though the tempo has moved since', async () => {
      const { loader, state } = setup()
      state.tempo = WRITTEN
      await loader.load(timed.id, timed.url)
      const before = loader.audioKey(timed.id)
      expect(before).toMatch(/:0$/)
      state.tempo = 90
      expect(loader.audioKey(timed.id)).toBe(before)
    })

    it('names a sound made from one that keeps time by the tempo that one was rendered at', async () => {
      const { loader, run, recipe, state } = setup()
      const MADE = 2_000_000_020
      recipe(MADE, timed.id)
      state.tempo = 90
      await loader.load(MADE, madeSoundUrl(MADE))
      // Effects over a drum loop at 90 are not the same audio as over the loop at 120: the name of the loop is in its own.
      const made = jobs(run).find((job) => job.kind === 'made') as Extract<RenderJob, { kind: 'made' }>
      expect(made.source?.key).toMatch(/:0:90bpm$/)
      expect(made.source?.key).toBe(loader.audioKey(timed.id))
    })
  })

  describe('the tuning of the piece', () => {
    const JUST_IN_A: KeyTuning = { tuning: 'just', root: 9 }
    const EQUAL: KeyTuning = { tuning: 'equal', root: 0 }
    const PITCHED = 2_000_000_030
    const soundJobs = (run: ReturnType<typeof setup>['run']) =>
      run.mock.calls.map(([job]) => job).filter((job): job is Extract<RenderJob, { kind: 'sound' }> => job.kind === 'sound')
    /** A recipe with notes on an instrument: what a tuning changes. */
    const withNotes = (sound: MadeSound): MadeSound => ({ ...sound, notes: [{ atSec: 0, durSec: 1, note: 64 }] })

    it('asks for every render as it always did under Equal, on any root', async () => {
      const { loader, run, host, state, recipe, made } = setup()
      state.tuning = { tuning: 'equal', root: 9 }
      made.set(PITCHED, withNotes(recipe(PITCHED, null)))
      await loader.load(pad.id, pad.url)
      await loader.load(PITCHED, madeSoundUrl(PITCHED))
      expect(run.mock.calls[0][0]).toEqual({ kind: 'sound', soundId: pad.sound.id, transpose: 0 })
      expect(run.mock.calls[1][0]).toEqual({ kind: 'made', recipe: made.get(PITCHED) })
      expect(host.factoryRendered.mock.calls).toEqual([[pad.id, 0]])
    })

    it('renders a factory sound in the tuning on the root of the piece, and says which tuning the audio is in', async () => {
      const { loader, run, host, state } = setup()
      state.tuning = JUST_IN_A
      await loader.load(pad.id, pad.url)
      expect(run.mock.calls[0][0]).toEqual({ kind: 'sound', soundId: pad.sound.id, transpose: 0, keyTuning: JUST_IN_A })
      expect(host.factoryRendered).toHaveBeenCalledWith(pad.id, 0, undefined, JUST_IN_A)
      expect(loader.audioKey(pad.id)).toMatch(/:0:just@9$/)
    })

    it('renders a made sound that plays notes in the tuning, and one of effects alone as it was', async () => {
      const { loader, run, state, recipe, made } = setup()
      state.tuning = JUST_IN_A
      made.set(PITCHED, withNotes(recipe(PITCHED, null)))
      const equalKey = renderJobKey({ kind: 'made', recipe: made.get(PITCHED)! })
      await loader.load(PITCHED, madeSoundUrl(PITCHED))
      expect(run.mock.calls[0][0]).toMatchObject({ kind: 'made', keyTuning: JUST_IN_A })
      expect(loader.audioKey(PITCHED)).not.toBe(equalKey)
      expect(loader.audioKey(PITCHED)).toBe(`${equalKey}:just@9`)
      // Effects over another sound: its own render has no notes to tune; the sound under it is tuned in its own name.
      const CHAIN = 2_000_000_031
      made.set(CHAIN, { ...recipe(CHAIN, pad.id), patch: { ...PRESETS[0], instrument: undefined } })
      await loader.load(CHAIN, madeSoundUrl(CHAIN))
      const chain = run.mock.calls.map(([job]) => job).find((job) => job.kind === 'made' && job.recipe.sampleId === CHAIN)!
      expect(chain).not.toHaveProperty('keyTuning')
      expect((chain as Extract<RenderJob, { kind: 'made' }>).source?.key).toMatch(/:just@9$/)
    })

    it('renders one sound in the tuning it has for itself, and what is made of it from that', async () => {
      const { loader, run, state, recipe, made } = setup()
      state.tuning = JUST_IN_A
      state.own.set(pad.id, { tuning: 'pelog', root: 2, own: true })
      made.set(PITCHED, { ...withNotes(recipe(PITCHED, null)), patch: { ...PRESETS[0], tuning: 'blue' } })
      await loader.load(pad.id, pad.url)
      await loader.load(PITCHED, madeSoundUrl(PITCHED))
      expect(run.mock.calls[0][0]).toMatchObject({ kind: 'sound', keyTuning: { tuning: 'pelog', root: 2 } })
      expect(loader.audioKey(pad.id)).toMatch(/:0:pelog@2$/)
      // A patch's own tuning, on the root of the piece, until the piece says one for the sound.
      expect(run.mock.calls[1][0]).toMatchObject({ kind: 'made', keyTuning: { tuning: 'blue', root: 9 } })
      state.own.set(PITCHED, { tuning: 'equal', root: 9, own: true })
      expect(loader.audioKey(PITCHED)).toBe(renderJobKey({ kind: 'made', recipe: made.get(PITCHED)! }))
    })

    it('renders it again when the tuning moves while it renders: what is taken in is in the tuning of now', async () => {
      const { loader, engine, run, host, state } = setup()
      let release = () => {}
      run.mockImplementationOnce(
        (_job, sampleRate) =>
          new Promise<PlanarAudio>((resolve) => {
            release = () => resolve({ sampleRate, channels: [new Float32Array(FRAMES).fill(0.1)] })
          }),
      )
      const loading = loader.load(pad.id, pad.url)
      await settle()
      state.tuning = JUST_IN_A
      release()
      await loading
      expect(soundJobs(run).map((job) => job.keyTuning)).toEqual([undefined, JUST_IN_A])
      expect(engine.adoptSample).toHaveBeenCalledTimes(1)
      expect(host.factoryRendered).toHaveBeenCalledWith(pad.id, 0, undefined, JUST_IN_A)
    })

    it('renders it again when the root moves under a tuning, though the bank is not moved: C major to A minor', async () => {
      const { loader, run, state } = setup()
      state.tuning = { tuning: 'just', root: 0 }
      let release = () => {}
      run.mockImplementationOnce(
        (_job, sampleRate) =>
          new Promise<PlanarAudio>((resolve) => {
            release = () => resolve({ sampleRate, channels: [new Float32Array(FRAMES)] })
          }),
      )
      const loading = loader.load(pad.id, pad.url)
      await settle()
      // A minor has the notes of C major: the shift stays 0, and the root the tuning stands on moves.
      state.tuning = JUST_IN_A
      release()
      await loading
      expect(soundJobs(run).map((job) => [job.transpose, job.keyTuning])).toEqual([
        [0, { tuning: 'just', root: 0 }],
        [0, JUST_IN_A],
      ])
    })

    it('does not render it again when the root moves under Equal', async () => {
      const { loader, run, state } = setup()
      let release = () => {}
      run.mockImplementationOnce(
        (_job, sampleRate) =>
          new Promise<PlanarAudio>((resolve) => {
            release = () => resolve({ sampleRate, channels: [new Float32Array(FRAMES)] })
          }),
      )
      const loading = loader.load(pad.id, pad.url)
      await settle()
      state.tuning = { tuning: 'equal', root: 9 }
      release()
      await loading
      expect(run).toHaveBeenCalledTimes(1)
    })

    it('makes predicted factory sounds ready again when the tuning moves, leaves one in use alone, and takes the kept renders back on Equal', async () => {
      const { loader, run, samples, inUse, state, tunings } = setup()
      loader.preload(pad.id, pad.url)
      loader.preload(bell.id, bell.url)
      await settle()
      expect(run).toHaveBeenCalledTimes(2)
      const bellBefore = samples.get(bell.id)
      inUse.add(bell.id)
      state.tuning = JUST_IN_A
      loader.tuningMoved()
      expect(samples.has(pad.id)).toBe(false)
      await settle()
      expect(soundJobs(run).at(-1)).toEqual({ kind: 'sound', soundId: pad.sound.id, transpose: 0, keyTuning: JUST_IN_A })
      expect(tunings.get(pad.id)).toEqual(JUST_IN_A)
      expect(samples.get(bell.id)).toBe(bellBefore)
      expect(tunings.get(bell.id)).toBeUndefined()

      // Back to Equal: the render of then has the name it had, and is read back where renders are kept.
      state.tuning = EQUAL
      loader.tuningMoved()
      await settle()
      expect(run).toHaveBeenCalledTimes(3)
      expect(samples.has(pad.id)).toBe(true)
      expect(tunings.get(pad.id)).toBeUndefined()
    })

    it('leaves a kit as it is when the tuning moves: its notes are drums', async () => {
      const kit = FACTORY_SAMPLES.find((sample) => sample.sound.kit)!
      const { loader, run, state } = setup()
      state.tuning = JUST_IN_A
      await loader.load(kit.id, kit.url)
      expect(run.mock.calls[0][0]).not.toHaveProperty('keyTuning')
    })

    it('names the audio in the engine by the tuning it was rendered in, not the tuning of now', async () => {
      const { loader, state } = setup()
      state.tuning = JUST_IN_A
      await loader.load(pad.id, pad.url)
      const before = loader.audioKey(pad.id)
      state.tuning = EQUAL
      expect(loader.audioKey(pad.id)).toBe(before)
      expect(loader.audioKey(bell.id)).toMatch(/:0$/)
    })

    describe('By ear', () => {
      // A sound with a chord to it, found by what it is.
      const chorded = FACTORY_SAMPLES.find((sample) => soundDegree(sample.sound) !== null && !sample.sound.kit)!
      const up = variantSampleId(chorded.sound, 1, {}, 1)
      const down = variantSampleId(chorded.sound, 1, {}, -2)

      it('renders two variants of one sound on two chords against each chord\u2019s own root', async () => {
        const { loader, run, urls, state } = setup()
        state.shift = 3
        state.tuning = { tuning: 'by-ear', root: 3 }
        for (const id of [up, down]) urls.set(id, factorySample(id)!.url)
        await loader.load(up, factorySample(up)!.url)
        await loader.load(down, factorySample(down)!.url)
        const [onUp, onDown] = soundJobs(run).map((job) => job.keyTuning!)
        expect(onUp).toEqual({ tuning: 'by-ear', root: 3, chordRoot: soundChordRoot(up, 3) })
        expect(onDown).toEqual({ tuning: 'by-ear', root: 3, chordRoot: soundChordRoot(down, 3) })
        expect(onUp.chordRoot).not.toBe(onDown.chordRoot)
        expect(loader.audioKey(up)).toMatch(new RegExp(`:by-ear@3/${onUp.chordRoot}$`))
        expect(loader.audioKey(up)).not.toBe(loader.audioKey(down))
      })

      it('says no chord under any other tuning', () => {
        expect(factoryTuning(factorySample(up)!.url, 0, { tuning: 'just', root: 0, chordRoot: 2 })).toEqual({ tuning: 'just', root: 0 })
      })
    })
  })
})
