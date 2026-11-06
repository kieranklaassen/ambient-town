import { useRef, useState, type RefObject } from 'react'

import { renderBounce, type Rendered } from '@/audio/bounce'
import type { BounceNotes } from '@/audio/bounce-notes'
import { LOSSY_PEAK_CEILING_DB } from '@/audio/loudness'
import type { LiveEngine } from '@/audio/live-engine'
import {
  exportDoneNote,
  exportedFile,
  saveBlob,
  type ExportNote,
  type ExportResult,
  type RenderedFile,
} from './export-file'
import { mp3OfExport, runExport, type ExportProgress } from './export-job'
import { formatFiles, type ExportSettings } from './export-settings'
import type { SampleFaults } from './sample-faults'

interface UseExportOptions {
  engineRef: RefObject<LiveEngine | null>
  /** What the export panel is set to: an export that says nothing else is made so. */
  settings: ExportSettings
  /** The held notes and the chords that play, read as a render begins: they are in the file. */
  notes: () => BounceNotes
  /** A sound that could not be read is not on its way: the export leaves it silent and says so. */
  faults: SampleFaults
  /**
   * True for a sound that is on its way into the engine. A variant that
   * strokes play is waited for while it is: the export is refused for that
   * moment, as it is for a sound that is still loading.
   */
  loading?: (sampleId: number) => boolean
  /**
   * Waited for before a render reads the engine: the sounds that keep time
   * are rendered again a moment after the tempo moves (use-generate.ts), and
   * an export begun in that moment would have the loops of the tempo before
   * under strokes as long as the new one makes them.
   */
  ready?: () => Promise<void>
  /** The render, the MP3 written from an exported WAV and the hand-over of a file to the browser; a test stands in for them. */
  run?: typeof runExport
  mp3?: typeof mp3OfExport
  save?: typeof saveBlob
  /**
   * Hears of an export once its files are written and saved, where they are
   * the panel's: the account keeps them from there (`use-kept-exports.ts`).
   * An export whose piece left the field meanwhile went to the downloads
   * only, and is not said.
   */
  exported?: (result: ExportResult) => void
}

/** What `writeMp3` says when there is nothing it could write one from. */
export const NO_EXPORT = 'Nothing is exported yet. Export the piece first.'

/**
 * The page's export: one render at a time, how far it is, the files it left
 * and the line that says what it did. Export hands the files to the browser
 * as downloads, and what is uploaded or published is one of those files:
 * there is one way of rendering, and nothing is sent that was not exported.
 */
export interface PageExport {
  /** A render is under way, as the page last drew it. */
  exporting: boolean
  /** The same as it is this moment, for whoever asks before the page has drawn again (an agent's tool). */
  running: () => boolean
  /**
   * What runs is `writeMp3`, not an export: the one thing here that leaves
   * the last export's files as they are, so they can still be sent on.
   */
  writingMp3: boolean
  /** How far the export that is running is, and when it began on `Date.now`'s clock. */
  progress: ExportProgress | null
  startedAt: number | null
  /** The last export's files, kept with their bytes until the next: to save again, play back or send on. */
  result: ExportResult | null
  note: ExportNote | null
  /**
   * Renders the piece as the export panel is set, or as `settings` say, and
   * hands the files to the browser as downloads. They stay in the panel
   * afterwards, with what was measured of them.
   */
  exportAudio: (settings?: ExportSettings) => Promise<void>
  /**
   * The MP3 of the last export, for a place that takes nothing else: the
   * one it wrote, or one written now from its WAV, which is the same sound.
   * A new one is kept with the export's files and is not saved to the
   * downloads. Throws what to tell the person when there is no export, or
   * when one is running.
   */
  writeMp3: () => Promise<RenderedFile>
  /**
   * The piece rendered as an export of the loop would render it, with the
   * panel's passes, and handed back: nothing is saved, kept, shown or said,
   * and the panel's own export is left as it is. With `soundId`, that sound's
   * channel alone, as it reaches the master (`channelMix`). Refused while an
   * export renders. What an agent's preview is cut from.
   */
  previewLoop: (options?: { soundId?: number }) => Promise<Rendered>
  /**
   * Another piece takes the field: what was exported, and the line about it,
   * were the one's that leaves. So is an export still rendering: its files
   * are saved when it ends, as was asked, and the panel does not take them.
   */
  forget: () => void
}

export function useExport({
  engineRef,
  settings: panel,
  notes,
  faults,
  loading,
  ready,
  run = runExport,
  mp3 = mp3OfExport,
  save = saveBlob,
  exported,
}: UseExportOptions): PageExport {
  const [exporting, setExporting] = useState(false)
  // Set as a render begins, before anything is waited for: `exporting` is a
  // draw behind, and two asks in one tick would both find it false.
  const runningRef = useRef(false)
  // Counts the pieces that have taken the field: a render knows by it whether its piece is still there.
  const pieceRef = useRef(0)
  const [writingMp3, setWritingMp3] = useState(false)
  const [progress, setProgress] = useState<ExportProgress | null>(null)
  const [startedAt, setStartedAt] = useState<number | null>(null)
  const [result, setResult] = useState<ExportResult | null>(null)
  // The same as it is this moment, for a call that comes before the page has drawn again.
  const resultRef = useRef<ExportResult | null>(null)
  const [note, setNote] = useState<ExportNote | null>(null)

  /** The one place the kept export changes: state, and the ref the calls read at once. */
  function keep(next: ExportResult | null) {
    resultRef.current = next
    setResult(next)
  }

  /**
   * Renders the piece as `settings` say and keeps the files in the export
   * panel, with what was measured of them. Null when the sound is off or an
   * export is already running. A render that ends after another piece has
   * taken the field is handed back all the same, and is not kept: the panel
   * is that piece's, and its files would go up under that piece's title.
   */
  async function produce(settings: ExportSettings): Promise<ExportResult | null> {
    const engine = engineRef.current
    if (!engine || runningRef.current) return null
    runningRef.current = true
    setExporting(true)
    setStartedAt(Date.now())
    setProgress({ phase: 'rendering', fraction: 0, renderedSec: 0, totalSec: 0 })
    const piece = pieceRef.current
    try {
      // A wait that fails is no reason to make no file: the render takes the piece as it then is.
      // Where nothing is waited for the render begins in the tick it was asked in, as it always did.
      if (ready) await ready().catch(() => {})
      const rendered = await run(engine, settings, notes(), setProgress, undefined, faults, loading)
      if (pieceRef.current === piece) keep(rendered)
      return rendered
    } finally {
      runningRef.current = false
      setExporting(false)
      setProgress(null)
      setStartedAt(null)
    }
  }

  async function exportAudio(settings: ExportSettings = panel) {
    if (!engineRef.current || runningRef.current) return
    setNote(null)
    try {
      const rendered = await produce(settings)
      if (!rendered) return
      for (const file of rendered.files) save(file.blob, file.name)
      setNote(exportDoneNote(rendered.files, rendered))
      if (resultRef.current === rendered) exported?.(rendered)
    } catch (error) {
      // The panel says of the last export only that it failed.
      keep(null)
      setNote({ kind: 'error', text: error instanceof Error ? error.message : String(error) })
    }
  }

  async function writeMp3(): Promise<RenderedFile> {
    const exported = resultRef.current
    if (!exported) throw new Error(NO_EXPORT)
    // An export that is rendering is about to replace these files: nothing of them is handed on meanwhile.
    if (runningRef.current) throw new Error('An export is running. Publish when it is done.')
    const written = exportedFile(exported, 'mp3')
    if (written) return written
    runningRef.current = true
    setExporting(true)
    setWritingMp3(true)
    setStartedAt(Date.now())
    setProgress({ phase: 'encoding', fraction: 0, renderedSec: 0, totalSec: 0 })
    const piece = pieceRef.current
    try {
      const file = await mp3(exported, (fraction) =>
        setProgress({ phase: 'encoding', fraction, renderedSec: 0, totalSec: 0 }),
      )
      const withMp3 = { ...exported, files: [...exported.files, file] }
      // The export is still the one in the panel: no other was made meanwhile, and the piece is the one it was of.
      if (pieceRef.current === piece && resultRef.current === exported) keep(withMp3)
      return exportedFile(withMp3, 'mp3')!
    } finally {
      runningRef.current = false
      setExporting(false)
      setWritingMp3(false)
      setProgress(null)
      setStartedAt(null)
    }
  }

  async function previewLoop({ soundId }: { soundId?: number } = {}): Promise<Rendered> {
    const engine = engineRef.current
    if (!engine) throw new Error('The audio engine is not there yet.')
    if (runningRef.current) throw new Error('An export is rendering. Preview when it is done.')
    if (ready) await ready().catch(() => {})
    return renderBounce(engine, {
      passes: panel.passes,
      shape: 'loop',
      notes: notes(),
      // As the export of a loop is held: lower where the panel writes an MP3.
      ...(formatFiles(panel.format).includes('mp3') ? { ceilingDb: LOSSY_PEAK_CEILING_DB } : {}),
      gone: (sampleId) => faults.has(sampleId),
      ...(loading ? { loading } : {}),
      ...(soundId === undefined ? {} : { channelOf: soundId }),
    })
  }

  function forget() {
    pieceRef.current += 1
    setNote(null)
    keep(null)
  }

  const running = () => runningRef.current

  return { exporting, running, writingMp3, progress, startedAt, result, note, exportAudio, writeMp3, previewLoop, forget }
}
