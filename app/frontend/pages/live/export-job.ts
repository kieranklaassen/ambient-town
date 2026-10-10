// One export, from the press to its files: the render, the measuring of what
// was rendered, and the writing of each file asked for. The WAV and the MP3
// of one export come from the same render, so they are the same sound. Each
// step says how far it is, so the page can show a bar that moves the whole
// way and not only while the render runs.
//
// The wave a published piece is drawn with is measured here too, once, from
// the samples the files are written from: a file that is published later
// has it without anything decoding the file again.
//
// An export that wrote only the WAV can still be published where an MP3 is
// asked for: `mp3OfExport` writes the MP3 from that WAV afterwards.

import { decodeWav, encodeWav, type PlanarAudio } from '@kieranklaassen/live-mix'

import {
  BOUNCE_BIT_DEPTH,
  renderBounce,
  type BounceOptions,
  type Rendered,
} from '@/audio/bounce'
import { hasNotes, type BounceNotes } from '@/audio/bounce-notes'
import { envelopeInTurns } from '@/audio/envelope'
import type { LiveEngine } from '@/audio/live-engine'
import { LOSSY_PEAK_CEILING_DB, levelDb, measureLoudness, overLossyCeiling, type Loudness } from '@/audio/loudness'
import { encodeMp3 } from '@/audio/mp3'
import { soundsOf, strokesOf } from './arrangement'
import { EXPORT_MIME, exportFileName, type ExportFile, type ExportResult } from './export-file'
import { fadeInFor, formatFiles, type ExportSettings } from './export-settings'
import { listenNote } from './listen-note'
import { strokeCentreRow } from './paint-depth'
import { NO_FAULTS, type SampleFaults } from './sample-faults'
import { unreadSoundsNote } from './session-audio-files'

export type ExportPhase = 'rendering' | 'measuring' | 'encoding'

/** How far an export is. */
export interface ExportProgress {
  phase: ExportPhase
  /** Of the whole export, 0 to 1. */
  fraction: number
  /** While rendering: how many seconds of the render are done, and of how many. */
  renderedSec: number
  totalSec: number
}

/** The share of an export's time each step is given on the bar. */
function shares(mp3: boolean): Record<ExportPhase, number> {
  return mp3
    ? { rendering: 0.7, measuring: 0.08, encoding: 0.22 }
    : { rendering: 0.9, measuring: 0.1, encoding: 0 }
}

const ORDER: readonly ExportPhase[] = ['rendering', 'measuring', 'encoding']

export interface ExportDeps {
  render?: (live: LiveEngine, options: BounceOptions) => Promise<Rendered>
  measure?: (audio: PlanarAudio, options: { onProgress: (fraction: number) => void }) => Promise<Loudness>
  mp3?: (audio: PlanarAudio, options: { onProgress: (fraction: number) => void }) => Promise<ArrayBuffer>
  now?: () => number
  date?: () => Date
}

/**
 * Renders what `live` plays as `settings` ask and writes the files. Nothing
 * is saved here: the files come back with their bytes, for the page to hand
 * to the browser, keep for another save, or send somewhere else.
 *
 * `faults` is why each sound that could not be read has no audio
 * (sample-faults.ts). Such a sound will not load, so the export does not
 * wait for it: its strokes are silent in the files, as they are in the
 * piece, and the result says which and why.
 *
 * `loading` says whether a variant is on its way into the engine. The export
 * waits for one that is, as it does for a sound: a moment sooner the strokes
 * that play it would be in the files as the sound is listed.
 */
export async function runExport(
  live: LiveEngine,
  settings: ExportSettings,
  notes: BounceNotes,
  onProgress: (progress: ExportProgress) => void = () => {},
  deps: ExportDeps = {},
  faults: SampleFaults = NO_FAULTS,
  loading: (sampleId: number) => boolean = () => false,
): Promise<ExportResult> {
  const now = deps.now ?? (() => performance.now())
  const started = now()
  const kinds = formatFiles(settings.format)
  const share = shares(kinds.includes('mp3'))
  let renderedSec = 0
  let totalSec = 0
  const tell = (phase: ExportPhase, done: number): void => {
    const before = ORDER.slice(0, ORDER.indexOf(phase)).reduce((sum, each) => sum + share[each], 0)
    // The last step ends on the whole, whatever the shares add up to in floats.
    const whole = phase === ORDER[ORDER.length - 1] && done >= 1
    const fraction = whole ? 1 : before + share[phase] * Math.min(1, Math.max(0, done))
    onProgress({ phase, fraction: Math.min(1, fraction), renderedSec, totalSec })
  }

  tell('rendering', 0)
  // The piece as it stands now, which is what the render takes (but for the moment it waits on a
  // hosted plug-in's state before it reads the graph): what is said of the files is said of this
  // one, whatever is switched, renamed or opened while they are made.
  const score = live.document.score
  const fadeIn = fadeInFor(settings)
  const rendered = await (deps.render ?? renderBounce)(live, {
    passes: settings.passes,
    shape: settings.shape,
    fadeSec: settings.fadeSec,
    fadeIn,
    fadeInSec: settings.fadeInSec,
    // Where each stroke sits on the field: its height says what layer it comes in with.
    ...(fadeIn === 'layers'
      ? {
          heights: new Map(
            strokesOf(score).map((stroke) => [stroke.id, strokeCentreRow(stroke)]),
          ),
        }
      : {}),
    notes,
    // An MP3's peaks are lifted by its encoding: where the limiter sets the file's level, it leaves room for that.
    ...(kinds.includes('mp3') ? { ceilingDb: LOSSY_PEAK_CEILING_DB } : {}),
    gone: (sampleId) => faults.has(sampleId),
    loading,
    onProgress: (progress) => {
      renderedSec = progress.renderedSec
      totalSec = progress.totalSec
      tell('rendering', progress.totalSec > 0 ? progress.renderedSec / progress.totalSec : 0)
    },
  })
  renderedSec = totalSec

  tell('measuring', 0)
  const loudness = await (deps.measure ?? measureLoudness)(rendered.audio, {
    onProgress: (fraction) => tell('measuring', fraction),
  })
  // The wave of the sound every file of this export is written from.
  const wave = await envelopeInTurns(rendered.audio.channels)

  // The sounds left silent, each under the name the piece has it by, with the reason its row in the browser gives.
  const named = rendered.silent.length > 0 ? soundsOf(score) : []
  const silent = rendered.silent.flatMap((sampleId) => {
    const why = faults.get(sampleId)
    const name = named.find((sound) => sound.sampleId === sampleId)?.name ?? `Sample ${sampleId}`
    return why === undefined ? [] : [{ name, why }]
  })

  const at = (deps.date ?? (() => new Date()))()
  const files: ExportFile[] = []
  for (const format of kinds) {
    let bytes: ArrayBuffer
    if (format === 'wav') {
      bytes = encodeWav(rendered.audio, { bitDepth: BOUNCE_BIT_DEPTH })
    } else {
      tell('encoding', 0)
      bytes = await (deps.mp3 ?? encodeMp3)(rendered.audio, {
        onProgress: (fraction) => tell('encoding', fraction),
      })
    }
    files.push({
      format,
      name: exportFileName(at, format),
      blob: new Blob([bytes], { type: EXPORT_MIME[format] }),
    })
  }
  tell('encoding', 1)

  return {
    files,
    // What was rendered, where that is not what was asked: fewer passes in a long piece, a fade within its bounds.
    settings: {
      ...settings,
      passes: rendered.passes,
      ...(rendered.shape === 'fade-out' ? { fadeSec: rendered.fadeSec } : {}),
      // A fade in is never longer than the passes.
      ...(rendered.fadeIn === 'off' ? {} : { fadeInSec: rendered.fadeInSec }),
    },
    fadeInLayers: rendered.fadeInLayers,
    durationSec: rendered.durationSec,
    peak: rendered.peak,
    truePeak: loudness.truePeak,
    integratedLufs: loudness.integratedLufs,
    wave,
    autoGainDb: rendered.autoGainDb ?? null,
    tookMs: now() - started,
    at,
    silentNote: unreadSoundsNote(silent),
    listenNote: listenNote(score, { keysInFile: hasNotes(notes) }),
  }
}

/** What `mp3OfExport` says of an export it cannot write an MP3 from. */
export const NO_WAV = 'This export has no WAV to write an MP3 from. Export the piece again as an MP3.'

/**
 * The MP3 of an export that wrote only the WAV, made from that file: the
 * sound that was exported and heard, not another render of the piece. It is
 * named as the export's own MP3 would have been. The WAV holds 24 bits of
 * each sample, which is more than the MP3 keeps.
 *
 * The export was not rendered for an MP3, so its peaks may stand closer to
 * full scale than an MP3 is held, as they do where the limiter's Auto gain
 * set the level of a WAV. Encoding lifts peaks, so such a file is turned
 * down as a whole to where an export of an MP3 is held: the same sound, a
 * fraction of a decibel quieter. `heldDb` on the file says how far, and
 * `levelWarning` reads it.
 */
export async function mp3OfExport(
  result: Pick<ExportResult, 'files' | 'at' | 'truePeak'>,
  onProgress: (fraction: number) => void = () => {},
  deps: Pick<ExportDeps, 'mp3'> = {},
): Promise<ExportFile> {
  const wav = result.files.find((file) => file.format === 'wav')
  if (!wav) throw new Error(NO_WAV)
  const audio = decodeWav(await wav.blob.arrayBuffer())
  const heldDb = overLossyCeiling(result.truePeak) ? levelDb(result.truePeak) - LOSSY_PEAK_CEILING_DB : 0
  if (heldDb > 0) {
    // In place: the samples were decoded for this, and a long piece is not held in memory twice.
    const gain = 10 ** (-heldDb / 20)
    for (const channel of audio.channels) {
      for (let at = 0; at < channel.length; at += 1) channel[at] *= gain
    }
  }
  const bytes = await (deps.mp3 ?? encodeMp3)(audio, { onProgress })
  return {
    format: 'mp3',
    name: exportFileName(result.at, 'mp3'),
    blob: new Blob([bytes], { type: EXPORT_MIME.mp3 }),
    ...(heldDb > 0 ? { heldDb } : {}),
  }
}
