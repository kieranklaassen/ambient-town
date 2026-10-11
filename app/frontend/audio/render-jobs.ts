// What the app renders offline, written down as data: a factory sound, a
// preset or a chain to hear before it is loaded, a sound made in the app, a
// patch tried so it can be measured.
// A job names everything its audio depends on, so it can be handed to a
// worker (render-pool.ts), told apart from every other job by its key, and
// its audio kept from one visit to the next (render-store.ts). Boundary rule
// (plan KTD-8 / R16): this module imports nothing from Inertia, pages, or
// server state, and nothing that needs a window: it also runs in a worker.

import type { Patch, PlanarAudio } from '@kieranklaassen/live-mix'
import { FACTORY_SOUNDS, type FactorySound } from '@kieranklaassen/live-mix/dsp'

import {
  patchStamp,
  renderChain,
  renderPreset,
  renderSound,
  type ChainPatch,
  type FactoryRenderContext,
  type PresetPatch,
} from './factory'
import { renderMadeSound } from './made-render'
import type { MadeSound } from './made-sounds'
import { renderTrial } from './patch-meter'

/** Audio a job plays or processes, with the name it goes by in the job's key. */
export interface JobAudio {
  /** What tells this audio from any other, or null when nothing does: the job is then never kept. */
  key: string | null
  audio: PlanarAudio
}

export type RenderJob =
  /**
   * A factory sound in full, `transpose` semitones from the bank's own key
   * (the key of the piece; 0 when left out). `bpm` is the tempo one that
   * keeps time is played at, where that is not the tempo it is written at
   * (see `soundTempo`); every other job has none. A sound of the bank goes by
   * its id alone. A pack's sound brings its recipe as `sound`: the packs are a
   * script of their own that a render worker never fetches (see `soundJob`).
   */
  | { kind: 'sound'; soundId: string; transpose?: number; bpm?: number; sound?: FactorySound }
  /** Eight seconds of a preset; `sample` is what a sample instrument plays. */
  | { kind: 'preset'; patch: PresetPatch; sample?: JobAudio }
  /** Eight seconds of a chain, on `input` or on the library's dry electric piano. */
  | { kind: 'chain'; patch: ChainPatch; input?: JobAudio }
  /** A sound made in the app; `source` is the sound it plays or processes. */
  | { kind: 'made'; recipe: MadeSound; source?: JobAudio }
  /**
   * Twelve seconds of a patch as it leaves the patch, to be measured
   * (patch-meter.ts); `feed` is what a sample instrument plays, or what a
   * chain is fed in place of the dry electric piano.
   */
  | { kind: 'trial'; patch: Patch; feed?: JobAudio }

const soundsById = new Map(FACTORY_SOUNDS.map((sound) => [sound.id, sound]))

/** The sound a job renders: the recipe it brings, else the bank's sound of that id. */
function soundOf(job: Extract<RenderJob, { kind: 'sound' }>): FactorySound | undefined {
  return job.sound ?? soundsById.get(job.soundId)
}

/**
 * The tempo a factory sound's render is named by when the piece is at `bpm`:
 * that tempo for a sound that keeps time (a drum loop, a pulse: one with a
 * `bpm` of its own), and nothing for every other sound, which is one render
 * at any tempo. Nothing at the tempo the sound is written at either, so the
 * render of a piece at that tempo goes by the name it always had.
 */
export function soundTempo(sound: FactorySound, bpm: number | undefined): number | undefined {
  if (sound.bpm === undefined || bpm === undefined || !Number.isFinite(bpm)) return undefined
  return bpm === sound.bpm ? undefined : bpm
}

/**
 * The job that renders a factory sound `transpose` semitones from the bank's
 * own key, with the piece at `bpm`. A sound of a pack takes its recipe along,
 * so the job can be keyed and run where the packs have not been fetched; a
 * sound of the bank is found by its id wherever the job goes, and its key is
 * what it always was.
 */
export function soundJob(
  sound: FactorySound,
  transpose: number,
  bpm?: number,
): Extract<RenderJob, { kind: 'sound' }> {
  const tempo = soundTempo(sound, bpm)
  return {
    kind: 'sound',
    soundId: sound.id,
    transpose,
    ...(tempo === undefined ? {} : { bpm: tempo }),
    ...(soundsById.has(sound.id) ? {} : { sound }),
  }
}

/** A short stamp of anything that can be written as JSON: two values with the same stamp are taken to be the same. */
export function stampOf(value: unknown): string {
  const text = JSON.stringify(value)
  let hash = 5381
  for (let index = 0; index < text.length; index += 1) {
    hash = ((hash << 5) + hash + text.charCodeAt(index)) | 0
  }
  return (hash >>> 0).toString(36)
}

/** A factory sound with the one it is made from, if any: a change to either is a different render. */
function soundStamp(sound: FactorySound): string {
  const source = sound.source === undefined ? undefined : soundsById.get(sound.source)
  return stampOf([sound, source])
}

/**
 * What of a recipe its render reads (made-render.ts): the devices of its
 * patch, the notes, the lengths and the level. A sound that was renamed (the
 * name is on its patch too), described anew or filed under another kind is
 * the same audio, so is the same recipe kept as another sound, and a field
 * added to a recipe or a patch that the render does not read changes no key.
 */
function recipeStamp(recipe: MadeSound): string {
  const { patch, notes, durationSec, skipSec, loopCrossfadeSec, fadeOutSec, peakDb } = recipe
  const devices = { instrument: patch.instrument, effects: patch.effects }
  return stampOf({ devices, notes, durationSec, skipSec, loopCrossfadeSec, fadeOutSec, peakDb })
}

/** What of a patch its trial reads: its devices, and the category its phrase goes by. Its name and description are not heard. */
function trialStamp(patch: Patch): string {
  return stampOf({ instrument: patch.instrument, effects: patch.effects, category: patch.category })
}

/**
 * What tells a job's audio from every other job's: the same key is the same
 * audio at a given sample rate. Null when the job runs on audio that has no
 * name (a file from the person's own disk), which is then rendered each time.
 */
export function renderJobKey(job: RenderJob): string | null {
  switch (job.kind) {
    case 'sound': {
      const sound = soundOf(job)
      if (!sound) return null
      // A tempo is named only where the render is played at one: every other key is what it was before sounds kept time.
      const tempo = job.bpm === undefined ? '' : `:${job.bpm}bpm`
      return `sound:${sound.id}:${soundStamp(sound)}:${job.transpose ?? 0}${tempo}`
    }
    case 'preset':
      if (job.sample && job.sample.key === null) return null
      return `preset:${patchStamp(job.patch)}:${job.sample?.key ?? 'none'}`
    case 'chain':
      if (job.input && job.input.key === null) return null
      return `chain:${patchStamp(job.patch)}:${job.input?.key ?? 'piano'}`
    case 'made':
      if (job.source && job.source.key === null) return null
      return `made:${recipeStamp(job.recipe)}:${job.source?.key ?? 'none'}`
    case 'trial':
      if (job.feed && job.feed.key === null) return null
      return `trial:${trialStamp(job.patch)}:${job.feed?.key ?? 'none'}`
  }
}

/**
 * Renders a job, here: on the page's own thread, or inside a worker. A job
 * that cannot even be started (a made sound that has lost the sound it was
 * made from) fails as a render does, in the promise. Thrown, it would leave
 * a worker as that worker's own failure, and the pool (render-pool.ts) would
 * take the worker for dead and never settle the job.
 */
export function runRenderJob(job: RenderJob, context: FactoryRenderContext): Promise<PlanarAudio> {
  try {
    return startRenderJob(job, context)
  } catch (failure) {
    return Promise.reject(failure)
  }
}

function startRenderJob(job: RenderJob, context: FactoryRenderContext): Promise<PlanarAudio> {
  switch (job.kind) {
    case 'sound': {
      const sound = soundOf(job)
      if (!sound) return Promise.reject(new Error(`There is no factory sound "${job.soundId}".`))
      return renderSound(sound, context, job.transpose ?? 0, job.bpm)
    }
    case 'preset':
      return renderPreset(job.patch, context, job.sample?.audio)
    case 'chain':
      return renderChain(job.patch, context, job.input?.audio)
    case 'made':
      return renderMadeSound(job.recipe, { ...context, source: job.source?.audio })
    case 'trial':
      return renderTrial(
        job.patch,
        context,
        job.patch.instrument ? { sample: job.feed?.audio } : { input: job.feed?.audio },
      )
  }
}

/** True for a channel that is all of its buffer, not a view onto part of a larger one. */
function isWhole(channel: Float32Array): boolean {
  return channel.byteLength === channel.buffer.byteLength
}

/**
 * True for a render that is taken into the engine as a sound, and so is
 * drawn: its look is worked out where it is rendered (sound-look.ts). A
 * preview of a preset or a chain is only played.
 */
export function isDrawn(job: RenderJob): boolean {
  return job.kind === 'sound' || job.kind === 'made'
}

/**
 * The audio with every channel in a buffer of its own size. A view onto part
 * of a larger buffer takes all of that buffer along when it is copied to
 * another thread or into the store: eight seconds of a minute-long sound
 * would cross as the whole minute.
 */
export function compactAudio(audio: PlanarAudio): PlanarAudio {
  if (audio.channels.every(isWhole)) return audio
  return {
    sampleRate: audio.sampleRate,
    channels: audio.channels.map((channel) => (isWhole(channel) ? channel : channel.slice())),
  }
}

/** The job with the audio it plays or processes compacted (see `compactAudio`). */
export function compactJob(job: RenderJob): RenderJob {
  const compact = (held: JobAudio | undefined): JobAudio | undefined => {
    if (!held) return undefined
    const audio = compactAudio(held.audio)
    return audio === held.audio ? held : { key: held.key, audio }
  }
  switch (job.kind) {
    case 'sound':
      return job
    case 'preset': {
      const sample = compact(job.sample)
      return sample === job.sample ? job : { ...job, sample }
    }
    case 'chain': {
      const input = compact(job.input)
      return input === job.input ? job : { ...job, input }
    }
    case 'made': {
      const source = compact(job.source)
      return source === job.source ? job : { ...job, source }
    }
    case 'trial': {
      const feed = compact(job.feed)
      return feed === job.feed ? job : { ...job, feed }
    }
  }
}

/** The buffers a rendered job hands over instead of copying, when it crosses to another thread. */
export function audioTransfers(audio: PlanarAudio): ArrayBuffer[] {
  const buffers = new Set<ArrayBuffer>()
  for (const channel of audio.channels) {
    // A view onto part of a larger buffer cannot give that buffer away.
    if (channel.buffer instanceof ArrayBuffer && isWhole(channel)) buffers.add(channel.buffer)
  }
  return [...buffers]
}

/** How much audio is held, in bytes: four per sample per channel. */
export function audioBytes(audio: PlanarAudio): number {
  return audio.channels.reduce((sum, channel) => sum + channel.byteLength, 0)
}
