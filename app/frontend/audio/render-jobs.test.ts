import { readFile } from 'node:fs/promises'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'
import { describe, expect, it, vi } from 'vitest'

import { FACTORY_SOUNDS, peakOf, type RenderPatchOptions } from '@kieranklaassen/live-mix/dsp'

import { BUILT_IN_INSTRUMENT } from './arrangement-score'
import { CHAINS, PRESETS, renderSound } from './factory'
import type { MadeSound } from './made-sounds'
import { DRY_CHAIN, TRIAL_SECONDS, renderTrial } from './patch-meter'
import {
  audioBytes,
  audioTransfers,
  compactAudio,
  compactJob,
  renderJobKey,
  runRenderJob,
  soundJob,
  stampOf,
  type RenderJob,
} from './render-jobs'

vi.mock('./instrument-processor?worker&url', () => ({ default: '/instrument-processor.js' }))
vi.mock('./engine.wasm?url', () => ({ default: '/engine.wasm' }))

const here = dirname(fileURLToPath(import.meta.url))
const libraryWasm = join(here, '../../../node_modules/@kieranklaassen/live-mix/dist/wasm')

/** Node cannot fetch the modules' urls, so they are read from where they are committed. */
const compile: NonNullable<RenderPatchOptions['compile']> = async (_source, descriptor) =>
  WebAssembly.compile(
    await readFile(
      descriptor.id === BUILT_IN_INSTRUMENT
        ? join(here, 'engine.wasm')
        : join(libraryWasm, `${descriptor.id}.wasm`),
    ),
  )

const silence = { sampleRate: 48000, channels: [new Float32Array(4)] }
const recipe = (over: Partial<MadeSound> = {}): MadeSound => ({
  sampleId: 2_000_000_001,
  name: 'Made pad',
  kind: 'pad',
  description: '',
  patch: PRESETS[0],
  notes: [],
  source: null,
  durationSec: 4,
  skipSec: 0,
  loopCrossfadeSec: 0,
  fadeOutSec: 0.1,
  peakDb: -6,
  ...over,
})

describe('stampOf', () => {
  it('is the same for the same value and differs when anything in it does', () => {
    expect(stampOf({ a: 1, b: [2, 3] })).toBe(stampOf({ a: 1, b: [2, 3] }))
    expect(stampOf({ a: 1, b: [2, 3] })).not.toBe(stampOf({ a: 1, b: [2, 4] }))
  })
})

describe('renderJobKey', () => {
  it('names every factory sound apart from every other', () => {
    const keys = FACTORY_SOUNDS.map((sound) => renderJobKey({ kind: 'sound', soundId: sound.id }))
    expect(keys.every((key) => key !== null)).toBe(true)
    expect(new Set(keys).size).toBe(FACTORY_SOUNDS.length)
    expect(keys[0]).toMatch(new RegExp(`^sound:${FACTORY_SOUNDS[0].id}:`))
    expect(renderJobKey({ kind: 'sound', soundId: 'no-such-sound' })).toBeNull()
  })

  it('names a factory sound apart in every key, and the same with no key as in its own', () => {
    const soundId = FACTORY_SOUNDS[0].id
    const home = renderJobKey({ kind: 'sound', soundId })
    expect(renderJobKey({ kind: 'sound', soundId, transpose: 0 })).toBe(home)
    expect(renderJobKey({ kind: 'sound', soundId, transpose: 3 })).not.toBe(home)
    expect(renderJobKey({ kind: 'sound', soundId, transpose: -3 })).not.toBe(
      renderJobKey({ kind: 'sound', soundId, transpose: 3 }),
    )
  })

  it('names a sound of the bank by its id as it always did, and a pack\u2019s sound by the recipe its job brings', () => {
    const [bank] = FACTORY_SOUNDS
    // The bank's job is what it was before there were packs: nobody's kept renders go by another name.
    expect(soundJob(bank, 2)).toEqual({ kind: 'sound', soundId: bank.id, transpose: 2 })
    const packed = { ...bank, id: 'some-pack-test-1', number: 1001, pack: 'some-pack' }
    const job = soundJob(packed, 2)
    expect(job.sound).toBe(packed)
    expect(renderJobKey(job)).toMatch(/^sound:some-pack-test-1:.+:2$/)
    expect(renderJobKey(job)).not.toBe(renderJobKey(soundJob(bank, 2)))
    expect(renderJobKey(soundJob(packed, 3))).not.toBe(renderJobKey(job))
    // The recipe is what is named: another recipe under the same id is another render.
    expect(renderJobKey(soundJob({ ...packed, durationSec: packed.durationSec + 1 }, 2))).not.toBe(renderJobKey(job))
    // Without its recipe nothing here knows it: it has no name, and is not rendered.
    expect(renderJobKey({ kind: 'sound', soundId: packed.id })).toBeNull()
  })

  it('names a preset by its patch and by what its sample instrument plays', () => {
    const [first, second] = PRESETS
    const plain = renderJobKey({ kind: 'preset', patch: first })
    expect(plain).toBe(renderJobKey({ kind: 'preset', patch: first }))
    expect(plain).not.toBe(renderJobKey({ kind: 'preset', patch: second }))
    const onPad = renderJobKey({ kind: 'preset', patch: first, sample: { key: 'sound:pad:1', audio: silence } })
    const onBell = renderJobKey({ kind: 'preset', patch: first, sample: { key: 'sound:bell:1', audio: silence } })
    expect(onPad).not.toBe(plain)
    expect(onPad).not.toBe(onBell)
  })

  it('names a chain by its patch and by what it is heard on', () => {
    const [first, second] = CHAINS
    const onPiano = renderJobKey({ kind: 'chain', patch: first })
    expect(onPiano).toMatch(/:piano$/)
    expect(onPiano).not.toBe(renderJobKey({ kind: 'chain', patch: second }))
    const onPad = renderJobKey({ kind: 'chain', patch: first, input: { key: 'sound:pad:1', audio: silence } })
    expect(onPad).not.toBe(onPiano)
  })

  it('names a made sound by its recipe, so an edited recipe is another render', () => {
    const plain = renderJobKey({ kind: 'made', recipe: recipe() })
    expect(plain).toBe(renderJobKey({ kind: 'made', recipe: recipe() }))
    expect(plain).not.toBe(renderJobKey({ kind: 'made', recipe: recipe({ durationSec: 5 }) }))
    // What the render does not read changes nothing: a sound renamed or filed under another kind is the same audio,
    // and so is the same recipe kept as another sound.
    expect(plain).toBe(
      renderJobKey({ kind: 'made', recipe: recipe({ name: 'Renamed', kind: 'drone', description: 'Said anew.' }) }),
    )
    expect(plain).toBe(renderJobKey({ kind: 'made', recipe: recipe({ sampleId: 2_000_000_002 }) }))
    // update_sound writes the new name on the patch as well: the devices of a patch are what is rendered, not what it is called.
    const patch = recipe().patch
    const relabelled = { ...patch, id: 'sound', name: 'Renamed', category: 'made', description: 'Said anew.' }
    expect(plain).toBe(renderJobKey({ kind: 'made', recipe: recipe({ name: 'Renamed', patch: relabelled }) }))
    const echoed = { ...patch, effects: [...patch.effects, { deviceId: 'tape-echo' }] }
    expect(plain).not.toBe(renderJobKey({ kind: 'made', recipe: recipe({ patch: echoed }) }))
  })

  it('names a trial by the devices of its patch, the category its phrase goes by, and what it is fed', () => {
    const [first, second] = PRESETS
    const plain = renderJobKey({ kind: 'trial', patch: first })
    expect(plain).toMatch(/^trial:.*:none$/)
    expect(plain).toBe(renderJobKey({ kind: 'trial', patch: first }))
    expect(plain).not.toBe(renderJobKey({ kind: 'trial', patch: second }))
    // A trial is not the preview of the same patch: it is longer, and at the level the patch leaves at.
    expect(plain).not.toBe(renderJobKey({ kind: 'preset', patch: first }))
    // What the trial does not read changes nothing: a patch tried and then saved under a name is the same audio.
    expect(plain).toBe(renderJobKey({ kind: 'trial', patch: { ...first, id: 'made-x', name: 'Mine', description: 'Said anew.' } }))
    // Its category decides the phrase it plays, and its devices what plays it.
    const other = first.category === 'keys' ? 'pad' : 'keys'
    expect(plain).not.toBe(renderJobKey({ kind: 'trial', patch: { ...first, category: other } }))
    expect(plain).not.toBe(
      renderJobKey({ kind: 'trial', patch: { ...first, effects: [...first.effects, { deviceId: 'tape-echo' }] } }),
    )
    const onPad = renderJobKey({ kind: 'trial', patch: CHAINS[0], feed: { key: 'sound:pad:1', audio: silence } })
    expect(onPad).not.toBe(renderJobKey({ kind: 'trial', patch: CHAINS[0] }))
    expect(onPad).not.toBe(renderJobKey({ kind: 'trial', patch: CHAINS[0], feed: { key: 'sound:bell:1', audio: silence } }))
  })

  it('gives no name to a job on audio that has none: it is rendered each time', () => {
    const unnamed = { key: null, audio: silence }
    const jobs: RenderJob[] = [
      { kind: 'preset', patch: PRESETS[0], sample: unnamed },
      { kind: 'chain', patch: CHAINS[0], input: unnamed },
      { kind: 'made', recipe: recipe({ source: 7 }), source: unnamed },
      { kind: 'trial', patch: CHAINS[0], feed: unnamed },
    ]
    expect(jobs.map(renderJobKey)).toEqual([null, null, null, null])
  })
})

describe('runRenderJob', () => {
  const context = { sampleRate: 48000, compile, sliceMs: 0 }
  // The shortest factory sound: the test renders it twice.
  const shortest = [...FACTORY_SOUNDS].sort((a, b) => a.durationSec - b.durationSec)[0]

  it('renders a factory sound exactly as the page did before jobs', async () => {
    const [job, direct] = await Promise.all([
      runRenderJob({ kind: 'sound', soundId: shortest.id }, context),
      renderSound(shortest, context),
    ])
    expect(job.sampleRate).toBe(48000)
    expect(job.channels).toHaveLength(direct.channels.length)
    expect(peakOf(job.channels)).toBeGreaterThan(0.05)
    expect(job.channels[0]).toEqual(direct.channels[0])
  })

  it('renders a trial as the meter does: twelve seconds, as the patch leaves it', async () => {
    const context = { sampleRate: 48000, compile }
    const patch = PRESETS.find((preset) => preset.instrument.deviceId === BUILT_IN_INSTRUMENT)!
    const viaJob = await runRenderJob({ kind: 'trial', patch }, context)
    const direct = await renderTrial(patch, context)
    expect(viaJob.channels[0].length).toBe(TRIAL_SECONDS * 48000)
    expect(peakOf(viaJob.channels)).toBeGreaterThan(0)
    expect(viaJob.channels[0]).toEqual(direct.channels[0])

    // A chain's trial is fed what the job carries, and the chain with nothing in it gives that back.
    const fed = Float32Array.from({ length: 48000 }, (_, i) => 0.25 * Math.sin((2 * Math.PI * 220 * i) / 48000))
    const dry = await runRenderJob(
      { kind: 'trial', patch: DRY_CHAIN, feed: { key: 'sound:tone:1', audio: { sampleRate: 48000, channels: [fed] } } },
      context,
    )
    expect(dry.channels[0].length).toBe(TRIAL_SECONDS * 48000)
    expect(dry.channels[0][12345]).toBeCloseTo(fed[12345], 5)
    expect(dry.channels[0][48000 + 12345]).toBe(0)
  })

  it('renders a pack\u2019s sound from the recipe the job brings, where nothing knows the packs', async () => {
    const packed = { ...shortest, id: 'some-pack-test-1', number: 1001, pack: 'some-pack' }
    const [job, direct] = await Promise.all([runRenderJob(soundJob(packed, 0), context), renderSound(shortest, context)])
    expect(job.channels[0]).toEqual(direct.channels[0])
  })

  it('fails for a sound the library does not have', async () => {
    await expect(runRenderJob({ kind: 'sound', soundId: 'no-such-sound' }, context)).rejects.toThrow(
      'no factory sound',
    )
  })

  it('fails, and does not throw, for a made sound that has lost the sound it was made from', async () => {
    // A chain run over a take that is gone: the job comes with no source (sample-loader.ts).
    const chained: RenderJob = { kind: 'made', recipe: recipe({ name: 'Washed take', patch: CHAINS[0], source: 7 }) }
    let running: Promise<unknown> | null = null
    expect(() => (running = runRenderJob(chained, context))).not.toThrow()
    await expect(running).rejects.toThrow('"Washed take" has no sound to run through its effects')
  })
})

describe('the render worker', () => {
  it('answers a job that cannot be rendered with why, as it answers any render that failed', async () => {
    const answers: unknown[] = []
    const scope: { onmessage: ((event: { data: unknown }) => void) | null; postMessage: (answer: unknown) => void } = {
      onmessage: null,
      postMessage: (answer) => void answers.push(answer),
    }
    vi.stubGlobal('self', scope)
    try {
      await import('./render-worker')
      const job: RenderJob = { kind: 'made', recipe: recipe({ name: 'Washed take', patch: CHAINS[0], source: 7 }) }
      // Thrown out of here, it would reach the page as the worker's own failure, and the pool would take the worker for dead.
      expect(() => scope.onmessage?.({ data: { id: 3, job, sampleRate: 48000 } })).not.toThrow()
      await vi.waitFor(() => expect(answers).toHaveLength(1))
      expect(answers[0]).toEqual({
        id: 3,
        ok: false,
        error: '"Washed take" has no sound to run through its effects',
      })
    } finally {
      vi.unstubAllGlobals()
    }
  })
})

describe('audioTransfers and audioBytes', () => {
  it('hands over whole buffers once each, and never part of one', () => {
    const left = new Float32Array(8)
    const whole = { sampleRate: 48000, channels: [left, left, new Float32Array(8)] }
    expect(audioTransfers(whole)).toHaveLength(2)
    const part = { sampleRate: 48000, channels: [new Float32Array(16).subarray(0, 8)] }
    expect(audioTransfers(part)).toEqual([])
    expect(audioBytes(whole)).toBe(96)
    expect(audioBytes(part)).toBe(32)
  })
})

describe('compactAudio and compactJob', () => {
  it('copy a view onto part of a buffer into a buffer of its own, and leave whole channels alone', () => {
    const whole = { sampleRate: 48000, channels: [new Float32Array(8)] }
    expect(compactAudio(whole)).toBe(whole)
    const long = new Float32Array(1000).fill(0.5)
    const part = { sampleRate: 48000, channels: [long.subarray(10, 20), whole.channels[0]] }
    const compact = compactAudio(part)
    expect(compact.channels[0]).toEqual(part.channels[0])
    expect(compact.channels[0].buffer.byteLength).toBe(40)
    expect(compact.channels[1]).toBe(whole.channels[0])
    expect(audioTransfers(compact)).toHaveLength(2)
  })

  it('compact what a job plays, keep its name, and leave a job with nothing to compact as it is', () => {
    const long = new Float32Array(1000)
    const held = { key: 'sound:pad:1', audio: { sampleRate: 48000, channels: [long.subarray(0, 10)] } }
    const jobs: RenderJob[] = [
      { kind: 'preset', patch: PRESETS[0], sample: held },
      { kind: 'chain', patch: CHAINS[0], input: held },
      { kind: 'made', recipe: recipe({ source: 7 }), source: held },
      { kind: 'trial', patch: CHAINS[0], feed: held },
    ]
    for (const job of jobs) {
      const compact = compactJob(job)
      expect(renderJobKey(compact)).toBe(renderJobKey(job))
      const audio =
        compact.kind === 'preset'
          ? compact.sample
          : compact.kind === 'chain'
            ? compact.input
            : compact.kind === 'made'
              ? compact.source
              : compact.kind === 'trial'
                ? compact.feed
                : undefined
      expect(audio?.audio.channels[0].buffer.byteLength).toBe(40)
    }
    const plain: RenderJob[] = [
      { kind: 'sound', soundId: FACTORY_SOUNDS[0].id },
      { kind: 'preset', patch: PRESETS[0] },
      { kind: 'chain', patch: CHAINS[0], input: { key: null, audio: silence } },
      { kind: 'trial', patch: PRESETS[0] },
    ]
    for (const job of plain) expect(compactJob(job)).toBe(job)
  })
})
