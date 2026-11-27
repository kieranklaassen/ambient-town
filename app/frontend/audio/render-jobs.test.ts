import { readFile } from 'node:fs/promises'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'
import { describe, expect, it, vi } from 'vitest'

import type { PlanarAudio } from '@kieranklaassen/live-mix'
import {
  FACTORY_PRESETS,
  FACTORY_SOUNDS,
  KEY_TUNINGS,
  peakOf,
  tuneKey,
  type FactorySound,
  type KeyTuning,
  type RenderPatchOptions,
} from '@kieranklaassen/live-mix/dsp'

import { BUILT_IN_INSTRUMENT } from './arrangement-score'
import { CHAINS, PRESETS, renderSound } from './factory'
import { generatedRecipe } from './generated-sounds'
import { madeKeyTuning } from './made-render'
import type { MadeSound } from './made-sounds'
import { DRY_CHAIN, TRIAL_SECONDS, renderTrial } from './patch-meter'
import {
  audioBytes,
  audioTransfers,
  compactAudio,
  compactJob,
  jobTuning,
  madeJob,
  renderJobKey,
  runRenderJob,
  sameJobTuning,
  soundJob,
  soundTempo,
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

// The bank's sounds that keep time are found by what they are, never by name: more are written all the time.
const timedSounds = FACTORY_SOUNDS.filter((sound) => sound.bpm !== undefined)
/** A sound that keeps time (a pulse, a drum loop), and one with no beat to it. */
const timed = timedSounds[0]
const untimed = FACTORY_SOUNDS.find((sound) => sound.bpm === undefined)!

describe('stampOf', () => {
  it('is the same for the same value and differs when anything in it does', () => {
    expect(stampOf({ a: 1, b: [2, 3] })).toBe(stampOf({ a: 1, b: [2, 3] }))
    expect(stampOf({ a: 1, b: [2, 3] })).not.toBe(stampOf({ a: 1, b: [2, 4] }))
  })
})

describe('soundTempo', () => {
  it('is nothing for a sound with no beat to it, whatever the tempo of the piece', () => {
    for (const bpm of [40, 60, 90, 120, 240]) expect(soundTempo(untimed, bpm)).toBeUndefined()
  })

  it('is nothing at the tempo a sound is written at, and the tempo of the piece at any other', () => {
    expect(timed.bpm).toBeGreaterThan(0)
    // At its own tempo the render is the one it always was, and goes by the name it always had.
    expect(soundTempo(timed, timed.bpm)).toBeUndefined()
    expect(soundTempo(timed, 90)).toBe(90)
    expect(soundTempo(timed, 98.46)).toBe(98.46)
    expect(soundTempo(timed, timed.bpm! / 2)).toBe(timed.bpm! / 2)
  })

  it('is nothing where there is no tempo to play the sound at', () => {
    expect(soundTempo(timed, undefined)).toBeUndefined()
    // A tempo that is no number would be a render named "NaNbpm", kept for good and never asked for again.
    expect(soundTempo(timed, Number.NaN)).toBeUndefined()
    expect(soundTempo(timed, Number.POSITIVE_INFINITY)).toBeUndefined()
  })
})

describe('soundJob', () => {
  it('carries a tempo only for a sound that keeps time, played at another tempo than it is written at', () => {
    // Strictly: a job with no tempo has no `bpm` at all, as every job written before sounds kept time.
    expect(soundJob(timed, 2, 90)).toStrictEqual({ kind: 'sound', soundId: timed.id, transpose: 2, bpm: 90 })
    expect(soundJob(timed, 2, timed.bpm)).toStrictEqual({ kind: 'sound', soundId: timed.id, transpose: 2 })
    expect(soundJob(timed, 2)).toStrictEqual({ kind: 'sound', soundId: timed.id, transpose: 2 })
    expect(soundJob(timed, 2, Number.NaN)).toStrictEqual({ kind: 'sound', soundId: timed.id, transpose: 2 })
    expect(soundJob(untimed, 2, 90)).toStrictEqual({ kind: 'sound', soundId: untimed.id, transpose: 2 })
  })

  it('still brings the recipe of a pack\u2019s sound, beside the tempo it is played at', () => {
    const packed = { ...timed, id: 'some-pack-test-2', number: 1002, pack: 'some-pack' }
    const job = soundJob(packed, 2, 90)
    expect(job).toStrictEqual({ kind: 'sound', soundId: packed.id, transpose: 2, bpm: 90, sound: packed })
    expect(job.sound).toBe(packed)
    expect(soundJob(packed, 2, packed.bpm)).toStrictEqual({ kind: 'sound', soundId: packed.id, transpose: 2, sound: packed })
  })
})

describe('renderJobKey', () => {
  it('names a sound of the same id written anew another render', () => {
    const packed = { ...timed, id: 'some-pack-test-2', number: 1002, pack: 'some-pack' }
    const key = renderJobKey(soundJob(packed))
    expect(key).not.toBeNull()
    expect(renderJobKey(soundJob(packed))).toBe(key)
    expect(renderJobKey(soundJob({ ...packed }))).toBe(key)
    expect(renderJobKey(soundJob({ ...packed, description: 'written anew' }))).not.toBe(key)
    const made = FACTORY_SOUNDS.find((sound) => sound.source !== undefined)
    if (made) expect(renderJobKey(soundJob(made))).toContain(stampOf([made, FACTORY_SOUNDS.find(({ id }) => id === made.source)]))
  })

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

  it('names a sound that keeps time apart at every tempo, and as it always was at the tempo it is written at', () => {
    // The name it had before sounds kept time: what this browser kept under it is still found.
    const before = renderJobKey({ kind: 'sound', soundId: timed.id, transpose: 0 })
    expect(before).toMatch(/:0$/)
    expect(renderJobKey(soundJob(timed, 0))).toBe(before)
    expect(renderJobKey(soundJob(timed, 0, timed.bpm))).toBe(before)

    const at90 = renderJobKey(soundJob(timed, 0, 90))
    expect(at90).not.toBe(before)
    expect(at90).toBe(`${before}:90bpm`)
    expect(renderJobKey(soundJob(timed, 0, 100))).not.toBe(at90)
    expect(renderJobKey(soundJob(timed, 0, 90.5))).not.toBe(at90)
    // The key of the piece is still part of the name.
    expect(renderJobKey(soundJob(timed, 3, 90))).not.toBe(at90)
    expect(renderJobKey(soundJob(timed, 3, 90))).toBe(`${renderJobKey(soundJob(timed, 3))}:90bpm`)
  })

  it('names a sound with no beat to it the same at every tempo', () => {
    const before = renderJobKey({ kind: 'sound', soundId: untimed.id, transpose: 0 })
    for (const bpm of [40, 60, 90, 120, 240]) expect(renderJobKey(soundJob(untimed, 0, bpm))).toBe(before)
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

/** When the notes of one pass of a sound are struck, in seconds from where its render starts, as it is written. */
function strikes(sound: FactorySound): number[] {
  const skipSec = sound.skipSec ?? 0
  const within = sound.phrase.notes
    .map((note) => Math.round((note.atSec - skipSec) * 1e6) / 1e6)
    .filter((atSec) => atSec >= 0 && atSec < sound.durationSec)
  return [...new Set(within)].sort((a, b) => a - b)
}

/** The shortest time between two strikes of a sound: how clear each attack stands of the one before. */
function clearance(sound: FactorySound): number {
  const struck = strikes(sound)
  return Math.min(sound.durationSec, ...struck.slice(1).map((atSec, index) => atSec - struck[index]))
}

/**
 * When the attack nearest `atSec` is, in seconds: where an envelope follower
 * (it rises at once and falls over ten milliseconds) climbs fastest, looked
 * for from 30 ms before `atSec` to 60 ms after it.
 */
function attackNear(audio: PlanarAudio, atSec: number): number {
  const [samples] = audio.channels
  const release = Math.exp(-1 / (0.01 * audio.sampleRate))
  const step = Math.round(0.003 * audio.sampleRate)
  const from = Math.max(0, Math.round((atSec - 0.03) * audio.sampleRate) - step)
  const to = Math.min(samples.length, Math.round((atSec + 0.06) * audio.sampleRate))
  // The follower starts far enough before the window to have settled by the time it is read.
  const lead = Math.max(0, from - Math.round(0.1 * audio.sampleRate))
  const envelope = new Float32Array(to - lead)
  let level = 0
  for (let index = lead; index < to; index += 1) {
    const size = Math.abs(samples[index])
    level = size > level ? size : level * release
    envelope[index - lead] = level
  }
  let steepest = 0
  let at = from
  for (let index = from + step; index < to; index += 1) {
    const rise = envelope[index - lead] - envelope[index - step - lead]
    if (rise > steepest) {
      steepest = rise
      at = index
    }
  }
  return at / audio.sampleRate
}

describe('runRenderJob', () => {
  const context = { sampleRate: 48000, compile, sliceMs: 0 }
  // The shortest factory sound: the test renders it twice.
  const shortest = [...FACTORY_SOUNDS].sort((a, b) => a.durationSec - b.durationSec)[0]

  it('plays a sound that keeps time at the tempo its job names: twice as long at half the tempo, every note twice as far in', async () => {
    // The one whose notes are furthest apart, so each attack is measured clear of the note before it: of those
    // with notes enough well inside the loop to measure (a loop of one drum struck once has none). A loop on a
    // kit, where a hit starts the same wave whenever it falls: on a bass whose oscillators run on between notes
    // a note begins wherever in a cycle of 11 or 23 ms they are, so its attack moves by milliseconds with the
    // tempo (and with nothing else changed, from one note to the next), though nothing is stretched.
    const inside = (sound: FactorySound) => strikes(sound).filter((atSec) => atSec >= 0.1 && atSec <= sound.durationSec - 0.1)
    const sound = timedSounds.filter((each) => each.kit === true && inside(each).length >= 3).sort((a, b) => clearance(b) - clearance(a))[0]
    const half = sound.bpm! / 2
    const [written, slow, direct] = await Promise.all([
      runRenderJob(soundJob(sound, 0, sound.bpm), context),
      runRenderJob(soundJob(sound, 0, half), context),
      renderSound(sound, context, 0, half),
    ])
    const seconds = (audio: PlanarAudio) => audio.channels[0].length / audio.sampleRate
    expect(seconds(written)).toBeCloseTo(sound.durationSec, 3)
    // As many beats long as it was: twice the seconds, to within a few milliseconds.
    expect(Math.abs(seconds(slow) - 2 * seconds(written))).toBeLessThan(0.003)
    expect(peakOf(slow.channels)).toBeGreaterThan(0.05)
    // The page renders it the same way where it has no workers (use-generate.ts).
    expect(slow.channels[0]).toEqual(direct.channels[0])

    // A few notes well inside the loop, clear of its seam: each is struck where it is written, and twice as far in at half the tempo.
    const struck = inside(sound).slice(0, 4)
    expect(struck.length).toBeGreaterThanOrEqual(2)
    for (const atSec of struck) {
      // A drum or a string takes a moment to speak (a brush is at its steepest 13 ms in): each is near where it is written.
      const behind = attackNear(written, atSec) - atSec
      const behindSlow = attackNear(slow, 2 * atSec) - 2 * atSec
      expect(Math.abs(behind), `struck at ${atSec} s as written`).toBeLessThan(0.02)
      expect(Math.abs(behindSlow), `struck at ${2 * atSec} s at half the tempo`).toBeLessThan(0.02)
      // Nothing is stretched: a note speaks as fast as it did, so its attack is as far behind where it is written at either tempo.
      expect(Math.abs(behindSlow - behind), `the note at ${atSec} s speaks as fast`).toBeLessThan(0.001)
    }
  })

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

describe('the tuning of the piece', () => {
  const EQUAL: KeyTuning = { tuning: 'equal', root: 0 }
  const JUST_IN_A: KeyTuning = { tuning: 'just', root: 9 }
  const kit = FACTORY_SOUNDS.find((sound) => sound.kit)!
  const pitched = recipe({ notes: [{ atSec: 0, durSec: 1, note: 64 }] })

  it('leaves every key of a piece on Equal as it was before tunings, on any root', () => {
    // The keys of then, worked out as they were: the job with nothing said of a tuning.
    for (const sound of [untimed, timed, kit]) {
      for (const transpose of [0, -5, 3]) {
        const before = renderJobKey(soundJob(sound, transpose, 90))
        expect(before).toMatch(new RegExp(`^sound:${sound.id}:[0-9a-z]+:${transpose}(:90bpm)?$`))
        for (const root of [0, 4, 9]) {
          const equal = soundJob(sound, transpose, 90, { tuning: 'equal', root })
          // Strictly: the job of a piece on Equal carries no tuning at all.
          expect(equal).toStrictEqual(soundJob(sound, transpose, 90))
          expect(renderJobKey(equal)).toBe(before)
        }
      }
    }
    const made = renderJobKey({ kind: 'made', recipe: pitched })
    expect(made).toMatch(/^made:[0-9a-z]+:none$/)
    expect(madeJob(pitched, { tuning: 'equal', root: 9 })).toStrictEqual({ kind: 'made', recipe: pitched })
    expect(madeJob(pitched, undefined)).toStrictEqual({ kind: 'made', recipe: pitched })
    expect(renderJobKey(madeJob(pitched, EQUAL))).toBe(made)
    const source = { key: 'sound:pad:1', audio: silence }
    expect(renderJobKey(madeJob(pitched, EQUAL, source))).toBe(renderJobKey({ kind: 'made', recipe: pitched, source }))
  })

  it('names the tuning and the root of the piece after a factory sound\u2019s key, and a made sound\u2019s', () => {
    const before = renderJobKey(soundJob(untimed, 0))
    const just = soundJob(untimed, 0, undefined, JUST_IN_A)
    expect(just).toStrictEqual({ kind: 'sound', soundId: untimed.id, transpose: 0, keyTuning: JUST_IN_A })
    expect(renderJobKey(just)).toBe(`${before}:just@9`)
    expect(renderJobKey(soundJob(timed, 2, 90, JUST_IN_A))).toMatch(/:2:90bpm:just@9$/)
    // Each tuning, and each root under one, is a render of its own.
    const keys = KEY_TUNINGS.filter((id) => id !== 'equal').flatMap((tuning) =>
      [0, 9].map((root) => renderJobKey(soundJob(untimed, 0, undefined, { tuning, root }))),
    )
    expect(new Set([before, ...keys]).size).toBe(keys.length + 1)

    const made = renderJobKey({ kind: 'made', recipe: pitched })
    expect(madeJob(pitched, JUST_IN_A)).toStrictEqual({ kind: 'made', recipe: pitched, keyTuning: JUST_IN_A })
    expect(renderJobKey(madeJob(pitched, JUST_IN_A))).not.toBe(made)
    expect(renderJobKey(madeJob(pitched, JUST_IN_A))).toBe(`${made}:just@9`)
  })

  it('names the chord\u2019s root under By ear alone, and a chord nobody named as the root\u2019s own', () => {
    const onIi = soundJob(untimed, 0, undefined, { tuning: 'by-ear', root: 0, chordRoot: 2 })
    expect(renderJobKey(onIi)).toMatch(/:by-ear@0\/2$/)
    expect(renderJobKey(soundJob(untimed, 0, undefined, { tuning: 'by-ear', root: 0, chordRoot: 7 }))).toMatch(/:by-ear@0\/7$/)
    // With no chord By ear tunes against the root: the same render as the root's own chord.
    const plain = soundJob(untimed, 0, undefined, { tuning: 'by-ear', root: 0 })
    expect(renderJobKey(plain)).toBe(renderJobKey(soundJob(untimed, 0, undefined, { tuning: 'by-ear', root: 0, chordRoot: 0 })))
    // Under any other tuning a chord is not heard, so it is not carried.
    expect(soundJob(untimed, 0, undefined, { tuning: 'just', root: 0, chordRoot: 2 }).keyTuning).toEqual({ tuning: 'just', root: 0 })
    expect(jobTuning({ tuning: 'meantone', root: 14, chordRoot: 2 })).toEqual({ tuning: 'meantone', root: 2 })
    expect(sameJobTuning(undefined, { tuning: 'equal', root: 5 })).toBe(true)
    expect(sameJobTuning(JUST_IN_A, { tuning: 'just', root: 0 })).toBe(false)
  })

  it('carries no tuning for what it does not change: a kit, effects alone, a made sound with no notes or no pitch', () => {
    expect(soundJob(kit, 0, undefined, JUST_IN_A)).not.toHaveProperty('keyTuning')
    expect(madeJob(recipe(), JUST_IN_A)).not.toHaveProperty('keyTuning')
    expect(madeJob(recipe({ patch: { ...PRESETS[0], instrument: undefined }, notes: pitched.notes }), JUST_IN_A)).not.toHaveProperty('keyTuning')
    const drums = FACTORY_PRESETS.find((preset) => preset.instrument.deviceId === 'drum-kit')!
    expect(madeJob(recipe({ patch: drums, notes: pitched.notes }), JUST_IN_A)).not.toHaveProperty('keyTuning')
    const weather = recipe({
      notes: pitched.notes,
      generated: { seed: 1, kind: 'texture', degree: 0, key: { root: 0, mode: 'major' }, chord: 'C', pitched: false },
    })
    expect(madeJob(weather, JUST_IN_A)).not.toHaveProperty('keyTuning')
  })

  it('tunes a generated sound under By ear against its own chord, so a pad on ii has its A a pure fifth above its D', () => {
    const pad = generatedRecipe(2_000_000_005, { seed: 7, kind: 'pad', degree: 1 }, { root: 0, mode: 'major' })
    expect(pad.generated).toMatchObject({ degree: 1, pitched: true })
    const tuning = madeKeyTuning(pad, { tuning: 'by-ear', root: 0 })!
    expect(tuning).toEqual({ tuning: 'by-ear', root: 0, chordRoot: 2 })
    expect(madeJob(pad, { tuning: 'by-ear', root: 0 }).keyTuning).toEqual(tuning)
    // 3/2 is 701.955 cents.
    expect((tuneKey(69, tuning) - tuneKey(62, tuning)) * 100).toBeCloseTo(1200 * Math.log2(3 / 2), 3)
    // Under Just the D is the 9/8 above C, and the A the 5/3: a fifth a comma narrow.
    const just = madeKeyTuning(pad, { tuning: 'just', root: 0 })!
    expect((tuneKey(69, just) - tuneKey(62, just)) * 100).toBeCloseTo(1200 * Math.log2(40 / 27), 3)
    // A made sound nobody generated has no chord of its own, and is tuned against the root.
    expect(madeKeyTuning(pitched, { tuning: 'by-ear', root: 4 })).toEqual({ tuning: 'by-ear', root: 4 })
  })

  it('renders a made sound in the tuning its job carries, and as it always did under Equal', async () => {
    const context = { sampleRate: 48000, compile, sliceMs: 0 }
    const short = recipe({ notes: [{ atSec: 0, durSec: 0.25, note: 64 }], durationSec: 0.3 })
    const [plain, equal, just] = await Promise.all([
      runRenderJob({ kind: 'made', recipe: short }, context),
      runRenderJob(madeJob(short, EQUAL), context),
      runRenderJob(madeJob(short, { tuning: 'just', root: 0 }), context),
    ])
    expect(peakOf(plain.channels)).toBeGreaterThan(0.01)
    expect(equal.channels[0]).toEqual(plain.channels[0])
    expect(just.channels[0]).not.toEqual(plain.channels[0])
  })
})
