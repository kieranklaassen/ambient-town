// Loading a pack's sound: one that is asked for before the packs have been
// fetched (a piece that uses it, opened as the page starts) waits for them,
// and is rendered from the recipe its job brings. The packs here are the
// test's own (test/fake-sound-packs.ts).

import { beforeEach, describe, expect, it, vi } from 'vitest'

import type { LoadedSample, PlanarAudio } from '@kieranklaassen/live-mix'

import { fakeSoundPacks } from '../test/fake-sound-packs'
import type { MadeSound } from './made-sounds'
import type { RenderJob } from './render-jobs'
import type { RenderRunner } from './render-pool'

const library = vi.hoisted(() => ({ asked: 0, offline: false }))

vi.mock('./instrument-processor?worker&url', () => ({ default: '/instrument-processor.js' }))
vi.mock('./engine.wasm?url', () => ({ default: '/engine.wasm' }))
vi.mock('@kieranklaassen/live-mix/dsp', async (importOriginal) => {
  const original = await importOriginal<typeof import('@kieranklaassen/live-mix/dsp')>()
  const { fakeSoundPacks: fake } = await import('../test/fake-sound-packs')
  const { FACTORY_PACKS, sounds } = fake(original)
  return {
    ...original,
    FACTORY_PACKS,
    loadFactoryPackSounds: () => {
      library.asked += 1
      return library.offline ? Promise.reject(new Error('offline')) : Promise.resolve(sounds)
    },
  }
})

const FRAMES = 25

/** A page that has just opened: nothing of the packs is fetched, and audio runs. */
async function opened() {
  library.asked = 0
  library.offline = false
  vi.resetModules()
  const dsp = await import('@kieranklaassen/live-mix/dsp')
  const sounds = await import('./factory-sounds')
  const { SampleLoader } = await import('./sample-loader')
  const { Renders } = await import('./renders')
  const { MemoryRenderStore } = await import('./render-store')
  const { Warmer } = await import('./warmer')
  const { isAllowedSampleUrl } = await import('@/pages/live/sample-drag')

  const samples = new Map<number, LoadedSample>()
  const run = vi.fn(
    async (_job: RenderJob, sampleRate: number): Promise<PlanarAudio> => ({ sampleRate, channels: [new Float32Array(FRAMES).fill(0.5)] }),
  )
  const runner: RenderRunner = { lanes: 2, offThread: true, run, read: vi.fn(), dispose: () => {} }
  const renders = new Renders({ runner, store: Promise.resolve(new MemoryRenderStore()), warmer: new Warmer({ lanes: 2 }), sampleRate: 48000 })
  const fetch = vi.fn(async (): Promise<ArrayBuffer> => new ArrayBuffer(FRAMES * 4))
  const rendered = vi.fn()
  // The recipes of the sounds made in the app: none unless a test makes one.
  const recipes = new Map<number, MadeSound>()
  const loader = new SampleLoader(
    {
      engine: () => engine,
      renders: () => renders,
      allowed: isAllowedSampleUrl,
      made: (sampleId) => recipes.get(sampleId),
      sampleUrl: (sampleId) => sounds.factorySample(sampleId)?.url ?? (recipes.has(sampleId) ? `made:${sampleId}` : null),
      takeAudio: async () => null,
      fetch,
      loaded: () => {},
      inUse: () => true,
      spare: () => Promise.resolve(),
      factoryShift: () => 0,
      factoryShiftOf: () => undefined,
      factoryRendered: rendered,
      factoryTempo: () => 120,
      factoryTempoOf: () => undefined,
    },
    { budgetBytes: 1000 * FRAMES },
  )
  const engine = {
    context: { sampleRate: 48000 },
    sample: (sampleId: number) => samples.get(sampleId),
    adoptSample: vi.fn(async (sampleId: number, audio: PlanarAudio) => {
      const loaded = { kind: 'buffer', id: String(sampleId), buffer: {} as AudioBuffer, durationSec: 1, bytes: FRAMES * 4, peaks: null, analysis: null } as LoadedSample
      void audio
      samples.set(sampleId, loaded)
      return loaded
    }),
    loadSample: vi.fn(),
    forgetSample: (sampleId: number) => void samples.delete(sampleId),
  }
  const [packed] = fakeSoundPacks(dsp).sounds
  return { sounds, loader, run, fetch, rendered, engine, packed, recipes, isAllowedSampleUrl }
}

/** A sound made in the app from another one: a hall over it. Its recipe names that sound by its sample id alone. */
function madeFrom(source: number): MadeSound {
  return {
    sampleId: 2_000_000_000,
    name: 'Hall over it',
    kind: 'pad',
    description: 'A sound of a pack in a hall, for a test.',
    patch: { id: 'made-2000000000', name: 'Hall over it', category: 'made', description: '', effects: [{ deviceId: 'hall-reverb' }] },
    notes: [],
    source,
    durationSec: 4,
    skipSec: 0,
    loopCrossfadeSec: 0,
    fadeOutSec: 0.05,
    peakDb: -6,
  }
}

describe('SampleLoader and the packs’ sounds', () => {
  beforeEach(() => {
    library.offline = false
  })

  it('waits for the packs when a pack’s sound is asked for before they are here, then renders it from its recipe', async () => {
    const { sounds, loader, run, rendered, packed } = await opened()
    const sampleId = sounds.factorySampleId(packed)
    const url = sounds.factorySoundUrl(packed)
    expect(sounds.factorySoundFromUrl(url)).toBeUndefined()
    const loaded = await loader.load(sampleId, url)
    expect(loaded).not.toBeNull()
    expect(library.asked).toBe(1)
    expect(run).toHaveBeenCalledTimes(1)
    // The job brings the recipe along: the worker that runs it has never fetched the packs.
    expect(run.mock.calls[0][0]).toEqual({ kind: 'sound', soundId: packed.id, transpose: 0, sound: packed })
    expect(rendered).toHaveBeenCalledWith(sampleId, 0)
    // From then on it is a sound like any other: asked for again, it is there.
    expect(await loader.load(sampleId, url)).toBe(loaded)
    expect(run).toHaveBeenCalledTimes(1)
  })

  it('loads nothing, and fetches nothing, for a factory name that turns out to be no sound', async () => {
    const { loader, run, fetch, isAllowedSampleUrl } = await opened()
    // Before the packs are here it may be one of theirs, so it is not turned away at the door.
    expect(isAllowedSampleUrl('factory:no-such-sound')).toBe(true)
    expect(await loader.load(1_000_099_999, 'factory:no-such-sound')).toBeNull()
    expect(run).not.toHaveBeenCalled()
    expect(fetch).not.toHaveBeenCalled()
    // Once they are, it is known to be none.
    expect(isAllowedSampleUrl('factory:no-such-sound')).toBe(false)
  })

  it('renders a sound of the bank without waiting for the packs or fetching them', async () => {
    const { sounds, loader, run } = await opened()
    const [bank] = sounds.FACTORY_SAMPLES
    await loader.load(bank.id, bank.url)
    expect(run.mock.calls[0][0]).toEqual({ kind: 'sound', soundId: bank.sound.id, transpose: 0 })
    expect(library.asked).toBe(0)
  })

  it('leaves a pack’s sound unloaded while the packs cannot be fetched, and loads it when they can', async () => {
    const { sounds, loader, run, packed } = await opened()
    library.offline = true
    const sampleId = sounds.factorySampleId(packed)
    const url = sounds.factorySoundUrl(packed)
    expect(await loader.load(sampleId, url)).toBeNull()
    expect(run).not.toHaveBeenCalled()
    library.offline = false
    expect(await loader.load(sampleId, url)).not.toBeNull()
    expect(run).toHaveBeenCalledTimes(1)
  })

  it('waits for the packs when a sound made from a pack’s sound is asked for before they are here, and renders it on that sound', async () => {
    const { sounds, loader, run, packed, recipes } = await opened()
    const recipe = madeFrom(sounds.factorySampleId(packed))
    recipes.set(recipe.sampleId, recipe)
    // Nothing has an address for the pack's sound yet: the piece names the made sound alone.
    expect(sounds.factorySample(recipe.source!)).toBeUndefined()
    expect(await loader.load(recipe.sampleId, `made:${recipe.sampleId}`)).not.toBeNull()
    expect(library.asked).toBe(1)
    // The pack's sound first, then the made sound with it to run through its effects.
    expect(run.mock.calls.map(([job]) => job.kind)).toEqual(['sound', 'made'])
    expect(run.mock.calls[0][0]).toMatchObject({ soundId: packed.id })
    expect(run.mock.calls[1][0]).toMatchObject({ recipe, source: { key: expect.stringContaining(packed.id) } })
  })

  it('leaves a sound made from a pack’s sound unloaded while the packs cannot be fetched, and loads it when they can', async () => {
    const { sounds, loader, run, packed, recipes } = await opened()
    const recipe = madeFrom(sounds.factorySampleId(packed))
    recipes.set(recipe.sampleId, recipe)
    library.offline = true
    // Not rendered with nothing to run through its effects, which fails for good: it is asked for again.
    expect(await loader.load(recipe.sampleId, `made:${recipe.sampleId}`)).toBeNull()
    expect(run).not.toHaveBeenCalled()
    library.offline = false
    expect(await loader.load(recipe.sampleId, `made:${recipe.sampleId}`)).not.toBeNull()
    expect(run.mock.calls.map(([job]) => job.kind)).toEqual(['sound', 'made'])
  })

  it('leaves a sound made from a sound made from a pack’s sound unloaded too while the packs cannot be fetched', async () => {
    const { sounds, loader, run, packed, recipes } = await opened()
    const first = madeFrom(sounds.factorySampleId(packed))
    const second = { ...madeFrom(first.sampleId), sampleId: first.sampleId + 1, name: 'Hall over that' }
    recipes.set(first.sampleId, first)
    recipes.set(second.sampleId, second)
    library.offline = true
    // The sound it is made from came back unloaded for want of the packs: rendered without it, this one would fail for good.
    expect(await loader.load(second.sampleId, `made:${second.sampleId}`)).toBeNull()
    expect(run).not.toHaveBeenCalled()
    library.offline = false
    expect(await loader.load(second.sampleId, `made:${second.sampleId}`)).not.toBeNull()
    expect(run.mock.calls.map(([job]) => job.kind)).toEqual(['sound', 'made', 'made'])
    expect(run.mock.calls[2][0]).toMatchObject({ recipe: second, source: { key: expect.any(String) } })
  })

  it('renders a sound made from a sound that is gone as it did, without asking for the packs twice', async () => {
    const { loader, run, recipes } = await opened()
    // A source that is no factory sound's id (an upload that was deleted): the packs have nothing to say of it.
    const recipe = madeFrom(41)
    recipes.set(recipe.sampleId, recipe)
    await loader.load(recipe.sampleId, `made:${recipe.sampleId}`)
    expect(library.asked).toBe(0)
    expect(run.mock.calls.map(([job]) => job.kind)).toEqual(['made'])
    expect(run.mock.calls[0][0]).not.toHaveProperty('source')
  })
})
