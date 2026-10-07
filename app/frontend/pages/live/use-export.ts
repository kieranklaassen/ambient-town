import { useRef, useState, type RefObject } from 'react'

import type { BounceNotes } from '@/audio/bounce-notes'
import type { LiveEngine } from '@/audio/live-engine'
import {
  exportDoneNote,
  renderedFile,
  saveBlob,
  type ExportNote,
  type ExportResult,
  type RenderedFile,
} from './export-file'
import { runExport, type ExportProgress } from './export-job'
import { uploadFormat, type ExportSettings } from './export-settings'
import type { SampleFaults } from './sample-faults'

interface UseExportOptions {
  engineRef: RefObject<LiveEngine | null>
  /** What the export panel is set to: an export that says nothing else is made so. */
  settings: ExportSettings
  /** The held notes and the chords that play, read as a render begins: they are in the file. */
  notes: () => BounceNotes
  /** A sound that could not be read is not on its way: the export leaves it silent and says so. */
  faults: SampleFaults
  /** The render and the hand-over of a file to the browser; a test stands in for them. */
  run?: typeof runExport
  save?: typeof saveBlob
}

/**
 * The page's export: one render at a time, how far it is, the files it left
 * and the line that says what it did. Export hands the files to the browser
 * as downloads and Upload sends one on: there is one way of rendering.
 */
export interface PageExport {
  /** A render is under way, as the page last drew it. */
  exporting: boolean
  /** The same as it is this moment, for whoever asks before the page has drawn again (an agent's tool). */
  running: () => boolean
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
   * What Upload sends when no exported file was picked for it: an export as
   * the panel is set, kept in the panel and not saved. Where the panel says
   * both, the WAV goes up: SoundCloud makes its own smaller copies. Asked
   * for a `format`, the one file is that kind whatever the panel says: a
   * piece is published as an MP3.
   */
  renderForUpload: (format?: 'wav' | 'mp3') => Promise<RenderedFile>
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
  run = runExport,
  save = saveBlob,
}: UseExportOptions): PageExport {
  const [exporting, setExporting] = useState(false)
  // Set as a render begins, before anything is waited for: `exporting` is a
  // draw behind, and two asks in one tick would both find it false.
  const runningRef = useRef(false)
  // Counts the pieces that have taken the field: a render knows by it whether its piece is still there.
  const pieceRef = useRef(0)
  const [progress, setProgress] = useState<ExportProgress | null>(null)
  const [startedAt, setStartedAt] = useState<number | null>(null)
  const [result, setResult] = useState<ExportResult | null>(null)
  const [note, setNote] = useState<ExportNote | null>(null)

  /**
   * Renders the piece as `settings` say and keeps the files in the export
   * panel, with what was measured of them. Null when the sound is off or an
   * export is already running. A render that ends after another piece has
   * taken the field is handed back all the same, and is not kept: the panel
   * is that piece's, and Upload would send the files up under its title.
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
      const rendered = await run(engine, settings, notes(), setProgress, undefined, faults)
      if (pieceRef.current === piece) {
        setResult(rendered)
        // Why the last export stopped was said of the files that were not written: these were (a render for an upload).
        setNote((last) => (last?.kind === 'error' ? null : last))
      }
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
    } catch (error) {
      // The panel says of the last export only that it failed. A render for an
      // upload that fails says so in the Upload panel, and what was exported stays.
      setResult(null)
      setNote({ kind: 'error', text: error instanceof Error ? error.message : String(error) })
    }
  }

  async function renderForUpload(format: 'wav' | 'mp3' = uploadFormat(panel.format)): Promise<RenderedFile> {
    if (!engineRef.current) throw new Error('The sound is off: start it to render the piece.')
    const rendered = await produce({ ...panel, format })
    if (!rendered) throw new Error('An export is running. Upload when it is done.')
    return renderedFile(rendered, rendered.files[0])
  }

  function forget() {
    pieceRef.current += 1
    setNote(null)
    setResult(null)
  }

  const running = () => runningRef.current

  return { exporting, running, progress, startedAt, result, note, exportAudio, renderForUpload, forget }
}
