import { useEffect, useRef, useState, type ReactNode } from 'react'
import { infoProps, infoText } from '@kieranklaassen/live-mix/react'

import {
  BOUNCE_BIT_DEPTH,
  BOUNCE_FADE_MAX_SEC,
  BOUNCE_FADE_MIN_SEC,
  BOUNCE_FADE_SEC,
  BOUNCE_TAIL_MAX_SEC,
  clampFadeSec,
} from '@/audio/bounce'
import { FADE_IN_MAX_SEC, FADE_IN_MIN_SEC, clampFadeInSec } from '@/audio/fade-in'
import { levelDb } from '@/audio/loudness'
import { MP3_BITRATE_KBPS, mp3BitrateKbps, mp3SampleRate } from '@/audio/mp3'
import { MAX_EXPORT_PASSES, clampExportPasses, maxExportPasses } from '@/audio/passes'
import {
  exportWarning,
  formatDb,
  formatDuration,
  formatFileSize,
  formatLufs,
  formatTook,
  type ExportFile,
  type ExportResult,
} from './export-file'
import type { ExportPhase, ExportProgress } from './export-job'
import {
  EXPORT_FADE_INS,
  EXPORT_FORMATS,
  EXPORT_SHAPES,
  FADE_STEP_SEC,
  comesRoundAt,
  exportLengthSec,
  fadeInFor,
  fadeInSecFor,
  formatFiles,
  steppedFadeInSec,
  steppedFadeSec,
  type ExportSettings,
} from './export-settings'
import HeaderPanel, { PanelNote } from './header-panel'
import { keyLine } from './info-keys'
import { shortcutLabel } from './keymap'
import { NUMBER_DRAG_INFO } from './number-drag'
import { useSwitchedOff } from './use-station-notes'

/** Seventeen cells of the grid: a file's whole name fits beside its size and its cells. */
const PANEL_WIDTH = 340

/**
 * The panel's pages, in the order they are done: the export, then what the
 * exported file is published to, and what the account keeps of the exports
 * made so far.
 */
export type ExportPage = 'export' | 'publish' | 'kept'

const PAGES: readonly { page: ExportPage; label: string; info: string }[] = [
  {
    page: 'export',
    label: 'Export',
    info: 'The first step: what kind of file the piece is exported to, its shape and its length, the export itself, and the files it wrote, to play back and save.',
  },
  {
    page: 'publish',
    label: 'Publish',
    info: 'The second step: where the exported file goes from here, to your SoundCloud account or to the public place on this site, with a cover and text made from the piece. It sends the file that was exported, so it waits for an export.',
  },
  {
    page: 'kept',
    label: 'Kept',
    info: 'The exports your account keeps, from the website and from the desktop app alike: each to play, to save on this computer and to delete. An export made while you are signed in is kept there as well as saved to your downloads.',
  },
]

/** What the Publish page says at its top while there is no exported file to send. */
export const EXPORT_FIRST =
  'Nothing is exported yet. Export the piece first, under Export: set how many passes it plays and how it ends, and hear the file. What is uploaded or published from here is that file.'

const HEADING = 'al-heading flex h-5 items-center justify-between gap-2 border-b border-al-border px-1.5 text-al-dim'

const HEADING_LINE = 'min-w-0 truncate font-mono text-[10px]'

// No spinner, as the header's number fields have none: it would take half the cell. The arrow keys still step.
const NUMBER_FIELD =
  'al-field text-center font-mono text-[10px] tabular-nums [appearance:textfield] [&::-webkit-inner-spin-button]:appearance-none'

const PHASE_WORDS: Record<ExportPhase, string> = {
  rendering: 'Rendering',
  measuring: 'Measuring',
  encoding: 'Writing the MP3',
}

/** `48 kHz`, `44.1 kHz`. */
function formatRate(hz: number): string {
  return `${Math.round(hz / 100) / 10} kHz`
}

/** What the files of a format are made of, in a line under the choice. */
export function formatLine(format: ExportSettings['format'], sampleRate: number | null): string {
  const wav = `${BOUNCE_BIT_DEPTH}-bit${sampleRate ? `, ${formatRate(sampleRate)}` : ''}`
  // A render under 32 kHz is written at less than the full bit rate: the line says the one the file has.
  const mp3 = sampleRate
    ? `${mp3BitrateKbps(sampleRate)} kbps, ${formatRate(mp3SampleRate(sampleRate))}`
    : `${MP3_BITRATE_KBPS} kbps`
  if (format === 'wav') return wav
  if (format === 'mp3') return mp3
  // One rate for the two is said once.
  if (sampleRate && mp3SampleRate(sampleRate) === sampleRate) return `${BOUNCE_BIT_DEPTH}-bit and ${mp3}`
  return `${wav} and ${mp3}`
}

/** `1 second`, `20 seconds`. */
function secondsWords(sec: number): string {
  return `${sec} ${sec === 1 ? 'second' : 'seconds'}`
}

/**
 * What a shape does with the start and the end of the file. With Realign on
 * (`comesRound`, see `passesToComeRound`), a loop also says whether it ends
 * where the sounds are back together. A fade-out says how long its fade is.
 */
export function shapeLine(
  shape: ExportSettings['shape'],
  passes = 1,
  comesRound?: number | null,
  fadeSec: number = BOUNCE_FADE_SEC,
): string {
  if (shape === 'fade-out') {
    return `Starts on the first pass. After the last the piece plays on and fades to silence over ${secondsWords(fadeSec)}, and the file ends there.`
  }
  if (shape !== 'loop') return 'Starts on the first pass and rings out after the last.'
  if (comesRound === undefined) {
    return 'Plays through once for the tails, then writes. The file ends on the loop’s edge and repeats without a gap.'
  }
  if (comesRoundAt(passes, comesRound)) {
    return 'Plays through once for the tails, then writes. The sounds are back together at the end, so the file repeats as the piece does.'
  }
  const meet =
    comesRound === null ? 'They do not meet within an export.' : `They meet after ${comesRound} passes.`
  return `Repeats without a gap, but with Repeats set to a time or Never the sounds are apart at the end, so the piece starts over there. ${meet}`
}

/** How long the file will be: its passes, and on top of them a one shot's tail or a fade-out's fade. */
export function lengthLine(
  settings: Pick<ExportSettings, 'shape' | 'passes'> & Partial<Pick<ExportSettings, 'fadeSec'>>,
): string {
  const length = formatDuration(exportLengthSec(settings.passes))
  if (settings.shape === 'loop') return length
  if (settings.shape === 'fade-out') {
    return `${length} + ${formatDuration(settings.fadeSec ?? BOUNCE_FADE_SEC)} fade`
  }
  return `${length} + tail`
}

/** What a shape's cell says in the info view. */
function shapeInfo(shape: ExportSettings['shape']): string {
  if (shape === 'loop') {
    return 'A file to play round and round. The piece is played through once first, so what rings on from the end lies under the start, and the file stops dead on the loop’s edge.'
  }
  if (shape === 'fade-out') {
    return 'A file to play once, with an ending. Every pass is heard whole, then the piece plays on while the file is turned down slowly to silence, and ends there. Fade, below, sets how many seconds that takes.'
  }
  return `A file to play once. It starts on the first pass and the reverb and delays ring out after the last, for up to ${BOUNCE_TAIL_MAX_SEC} seconds, so it ends where the sound does.`
}

/**
 * What a fade in does to the start of the file, in a line under the choice;
 * null when the file starts as the piece does. A loop says why it has none.
 * The seconds are what the file gets: never more than its passes.
 */
export function fadeInLine(
  settings: Pick<ExportSettings, 'shape' | 'passes' | 'fadeIn' | 'fadeInSec'>,
): string | null {
  if (settings.fadeIn === 'off') return null
  if (settings.shape === 'loop') return 'A loop has no fade in: its start follows its end.'
  // A piece shorter than a second per pass is not made; the whole seconds are what the field shows.
  const within = secondsWords(Math.round(fadeInSecFor(settings) * 10) / 10)
  if (settings.fadeIn === 'whole') return `The whole file comes up from silence over ${within}.`
  return `The back of the field comes in first, then the front, then the middle, each on a slow fade. All of it is there after ${within}.`
}

/** What a fade in's cell says in the info view. */
function fadeInInfo(fadeIn: ExportSettings['fadeIn']): string {
  if (fadeIn === 'whole') {
    return 'The file starts in silence and the whole piece comes up slowly, as one turn of the fader, over the seconds set below. The piece plays as it is underneath: nothing waits.'
  }
  if (fadeIn === 'layers') {
    return 'The piece builds up. What is painted is cut in three by height: the lowest strokes, at the back, come in first, then the top ones in front, then the middle. Each layer has a slow fade of its own, the next starting half-way through it. Held notes and chords come in with the first.'
  }
  return 'The file starts as the piece does, at full level from the first stroke.'
}

/** What a running export says on its bar. */
export function progressLine(progress: ExportProgress): string {
  if (progress.phase !== 'rendering' || progress.totalSec <= 0) return PHASE_WORDS[progress.phase]
  return `Rendering ${formatDuration(progress.renderedSec)} of ${formatDuration(progress.totalSec)}`
}

/** What was measured of a finished export, in a line under its files. */
export function resultLine(result: ExportResult): string {
  return [
    formatDuration(result.durationSec),
    formatLufs(result.integratedLufs),
    `peak ${formatDb(levelDb(result.truePeak))}`,
    // What the Master limiter's Auto gain turned the whole file up by.
    ...(typeof result.autoGainDb === 'number' ? [`auto gain ${formatDb(result.autoGainDb)}`] : []),
    `took ${formatTook(result.tookMs)}`,
  ].join(' · ')
}

/** Milliseconds since `startedAt` (on `Date.now`'s clock), counted while it is set. */
function useElapsed(startedAt: number | null): number {
  const [now, setNow] = useState(() => Date.now())
  useEffect(() => {
    if (startedAt === null) return
    setNow(Date.now())
    const timer = setInterval(() => setNow(Date.now()), 200)
    return () => clearInterval(timer)
  }, [startedAt])
  return startedAt === null ? 0 : Math.max(0, now - startedAt)
}

/**
 * Plays a written file back from the panel, one at a time: a loop round and
 * round, so the join can be heard, a one shot once. It stops as soon as the
 * files are off the screen, so nothing is left sounding without its Stop.
 */
function useFilePlayer(
  shown: boolean,
  outputDeviceId: string | null,
): { playing: string | null; toggle: (file: ExportFile, loop: boolean) => void } {
  const [playing, setPlaying] = useState<string | null>(null)
  const player = useRef<{ audio: HTMLAudioElement; url: string } | null>(null)

  function stop(): void {
    const current = player.current
    player.current = null
    if (!current) return
    current.audio.pause()
    current.audio.removeAttribute('src')
    URL.revokeObjectURL(current.url)
  }

  useEffect(() => {
    if (shown) return
    stop()
    setPlaying(null)
  }, [shown])

  useEffect(() => stop, [])

  /** The file is heard where the app is: the output chosen in Settings lands before it starts. */
  async function start(audio: HTMLAudioElement): Promise<void> {
    if (outputDeviceId !== null) await audio.setSinkId?.(outputDeviceId)
    if (player.current?.audio !== audio) return
    await audio.play()
  }

  function toggle(file: ExportFile, loop: boolean): void {
    const was = playing
    stop()
    setPlaying(null)
    if (was === file.name) return
    const url = URL.createObjectURL(file.blob)
    const audio = new Audio(url)
    audio.loop = loop
    audio.onended = () => {
      if (player.current?.audio !== audio) return
      stop()
      setPlaying(null)
    }
    player.current = { audio, url }
    setPlaying(file.name)
    // A browser that will not play it (no decoder for the type) or will not move it to the
    // chosen output leaves the cell as it was, rather than sounding on the wrong device.
    void start(audio).catch(() => {
      if (player.current?.audio !== audio) return
      stop()
      setPlaying(null)
    })
  }

  return { playing, toggle }
}

interface ExportPanelProps {
  open: boolean
  onOpenChange: (open: boolean) => void
  /** Audio is running and there is something to render: a stroke, a held note or the chords. */
  enabled: boolean
  settings: ExportSettings
  onSettingsChange: (next: Partial<ExportSettings>) => void
  /** How far the export that is running is; null when none is. */
  progress: ExportProgress | null
  /** When the running export began, on `Date.now`'s clock. */
  startedAt: number | null
  /** The last export's files, kept until the next one. */
  result: ExportResult | null
  /** Why the last export wrote nothing. */
  error: string | null
  onExport: () => void
  /** Hands a written file to the browser again. */
  onSave: (file: ExportFile) => void
  /** The rate the engine runs at, which is the rate of the render. */
  sampleRate: number | null
  /** The output device the app plays to, so a written file plays back there too; null for the system's own. */
  outputDeviceId?: string | null
  /**
   * With Realign on and sounds on lanes of their own length: the fewest
   * passes after which they are all back at their starts, null when that is
   * more than an export holds. Absent when every lane is the field's.
   */
  comesRound?: number | null
  /** Which of its two pages the panel shows. */
  page?: ExportPage
  onPageChange?: (page: ExportPage) => void
  /**
   * What stands on the Publish page under the exported files: where the
   * file goes, with its cover and its text (`soundcloud/soundcloud-panel.tsx`).
   * Without it the panel has the one page and no switch.
   */
  publish?: ReactNode
  /**
   * What the Publish page is turned to sends an exported file, so the page
   * says to export first while there is none. False where it sends the piece
   * itself (a playable piece), which waits for no export. True unless given.
   */
  publishNeedsExport?: boolean
  /**
   * What stands under the exported files on the Export page: whether exports
   * are kept in the account, and where each file of this one stands
   * (`kept-exports/kept-panel.tsx`). Without it nothing is said there.
   */
  keeping?: ReactNode
  /** What stands on the Kept page: the exports the account keeps. Without it the panel has no such page. */
  kept?: ReactNode
  /** An upload or a publish is on its way: the cell says so of itself. */
  sending?: boolean
  /**
   * What runs is the writing of an MP3 from the exported WAV, for a publish,
   * and no export: the files stay as they are, and stay in the panel.
   */
  writingMp3?: boolean
}

/**
 * The header's Export cell and the panel under it, in two pages. Export:
 * what kind of file, its shape and length, the export itself with a bar
 * that says how far it is and how long it has taken, and afterwards the
 * files that were written, to play back or save again. Publish: the same
 * files, and where one of them goes from here. Nothing is published that
 * was not exported first, so the second page says so until there is a file.
 */
export default function ExportPanel({
  open,
  onOpenChange,
  enabled,
  settings,
  onSettingsChange,
  progress,
  startedAt,
  result,
  error,
  onExport,
  onSave,
  sampleRate,
  outputDeviceId = null,
  comesRound,
  page: asked = 'export',
  onPageChange,
  publish,
  publishNeedsExport = true,
  keeping,
  kept,
  sending = false,
  writingMp3 = false,
}: ExportPanelProps) {
  // A panel that was handed nothing to publish with, and no account's exports, has the one page.
  const pages = PAGES.filter((each) => each.page === 'export' || (each.page === 'publish' ? publish !== undefined : kept !== undefined))
  const page: ExportPage = pages.some((each) => each.page === asked) ? asked : 'export'
  // On a remote there is nothing to export here: the piece sounds on the main station.
  const nothing =
    useSwitchedOff('export')?.info ??
    'Nothing to export yet. It needs the audio running and something to render: a stroke that is not muted, a held note or the chords playing.'
  const exporting = progress !== null
  // An export that renders replaces the files that are there; the writing of an MP3 from them does not.
  const rendering = exporting && !writingMp3
  const elapsed = useElapsed(exporting ? startedAt : null)
  // The file list, with its Play and Stop, is only there for a finished export on an open panel.
  const player = useFilePlayer(open && !rendering && result !== null, outputDeviceId)
  // What is being typed, while it is not yet a number of passes (an empty field, say).
  const [draft, setDraft] = useState<string | null>(null)
  // The same for the fade's seconds.
  const [fadeDraft, setFadeDraft] = useState<string | null>(null)
  const [fadeInDraft, setFadeInDraft] = useState<string | null>(null)
  // A field that goes with the panel or with its page, or is held by an export, is not left and hears no blur:
  // what was typed in it and never taken would stand in it the next time, over a file that is set as it was.
  const fieldsGone = !open || exporting || page !== 'export'
  useEffect(() => {
    if (!fieldsGone) return
    setDraft(null)
    setFadeDraft(null)
    setFadeInDraft(null)
  }, [fieldsGone])
  // A loop starts where its end leaves off: the choice is kept for the other shapes.
  const fadesIn = fadeInFor(settings) !== 'off'
  const fadeInNote = fadeInLine(settings)
  // Forty, or fewer when the piece is long: an export is one buffer in memory.
  const mostPasses = maxExportPasses()
  const percent = Math.round((progress?.fraction ?? 0) * 100)
  const kinds = formatFiles(settings.format)
  const warning = result ? exportWarning(result) : null

  const cellInfo = rendering
    ? 'An export is running. The bar shows how far it is; the files are saved when it is done. Press to see the panel.'
    : writingMp3
      ? 'The MP3 of the exported piece is being written, to be published. The bar shows how far it is. Press to see the panel, which says the same under Publish.'
      : sending
      ? 'An exported file is on its way to where it is published. Press to see the panel, which says how far it is under Publish.'
        : enabled
          ? `Opens the export panel: a WAV, an MP3 or both, as a one shot with its tail, a loop or a fade-out, over as many passes as you like, coming in at once, on a fade or layer by layer. The last export’s files stay there to play or save again${publish === undefined ? '' : ', and Publish, at its top, sends one on'}.`
          : nothing

  /** The files of the last export, each to play back and to save again, with what was measured of them. */
  const files = result && !rendering && (
    <>
      <ul data-testid="export-files">
        {result.files.map((file) => (
          <li key={file.name} className="al-bar flex h-5 border-b border-al-border" data-testid="export-file">
            <span
              className="flex min-w-0 flex-1 items-center gap-1.5 px-1.5 text-[10px] text-al-text"
              title={file.name}
            >
              <span className="w-6 shrink-0 font-mono text-[9px] text-al-dim">{file.format.toUpperCase()}</span>
              <span className="min-w-0 flex-1 truncate">{file.name}</span>
              <span className="shrink-0 font-mono text-[9px] text-al-dim">{formatFileSize(file.blob.size)}</span>
            </span>
            <button
              type="button"
              onClick={() => player.toggle(file, result.settings.shape === 'loop')}
              aria-pressed={player.playing === file.name}
              className={`al-cell w-10 border-l ${player.playing === file.name ? 'al-cell--on' : ''}`}
              data-testid={`export-play-${file.format}`}
              {...(player.playing === file.name
                ? infoProps(
                    'Stop the file',
                    'Stops the written file that is playing. It also stops when the panel closes or another export starts.',
                  )
                : infoProps(
                    'Play the file',
                    result.settings.shape === 'loop'
                      ? 'Plays the written file round and round, so you can hear how its end runs into its start. Press again to stop. It plays beside whatever the timeline is doing.'
                      : 'Plays the written file once, as anyone you send it to will hear it. Press again to stop. It plays beside whatever the timeline is doing.',
                  ))}
            >
              {player.playing === file.name ? 'Stop' : 'Play'}
            </button>
            <button
              type="button"
              onClick={() => onSave(file)}
              className="al-cell w-10 border-r-0"
              data-testid={`export-save-${file.format}`}
              {...infoProps(
                'Save again',
                'Hands this file to the browser once more, for when the download was missed or declined. The file is kept here until the next export or until the page is closed.',
              )}
            >
              Save
            </button>
          </li>
        ))}
      </ul>
      <PanelNote testId="export-result-line">{resultLine(result)}</PanelNote>
      {warning && (
        <PanelNote tone="error" testId="export-warning">
          {warning}
        </PanelNote>
      )}
    </>
  )

  return (
    <HeaderPanel
      open={open}
      onOpenChange={onOpenChange}
      name="Export"
      width={PANEL_WIDTH}
      align="right"
      testId="export"
      title={`Export the piece to a file (${shortcutLabel('session.export')})`}
      cellClassName="al-gap relative w-20 border-l border-r-0"
      cellProps={{ 'aria-busy': exporting ? 'true' : undefined }}
      info={infoProps('Export', infoText(cellInfo, keyLine('session.export')))}
      showing={page}
      label={
        exporting ? (
          <>
            <span className="font-mono text-[10px] tabular-nums" data-testid="export-percent">
              {percent}%
            </span>
            <span
              aria-hidden="true"
              className="absolute bottom-0 left-0 h-0.5 bg-al-accent"
              style={{ width: `${percent}%` }}
            />
          </>
        ) : (
          'Export'
        )
      }
    >
      {pages.length > 1 && (
        <div className="al-bar flex h-5 border-b border-al-border" role="radiogroup" aria-label="Page">
          {pages.map((each) => (
            <button
              key={each.page}
              type="button"
              role="radio"
              aria-checked={page === each.page}
              onClick={() => onPageChange?.(each.page)}
              className={`al-cell flex-1 last:border-r-0 ${page === each.page ? 'al-cell--on' : ''}`}
              data-testid={`export-page-${each.page}`}
              {...infoProps(each.label, each.info)}
            >
              {each.label}
            </button>
          ))}
        </div>
      )}

      {page === 'kept' ? (
        kept
      ) : page === 'publish' ? (
        <>
          {rendering && progress ? (
            <PanelNote testId="publish-exporting">{progressLine(progress)}</PanelNote>
          ) : files ? (
            <>
              <p className={HEADING}>Exported</p>
              {files}
            </>
          ) : publishNeedsExport ? (
            <PanelNote testId="publish-export-first">{EXPORT_FIRST}</PanelNote>
          ) : null}
          {publish}
        </>
      ) : (
        <>
          <p className={HEADING}>
            <span>Format</span>
            <span className={HEADING_LINE} data-testid="export-format-line">
              {formatLine(settings.format, sampleRate)}
            </span>
          </p>
          <div className="al-bar flex h-5 border-b border-al-border" role="radiogroup" aria-label="Format">
            {EXPORT_FORMATS.map(({ value, label }) => (
              <button
                key={value}
                type="button"
                role="radio"
                aria-checked={settings.format === value}
                disabled={exporting}
                onClick={() => onSettingsChange({ format: value })}
                className={`al-cell flex-1 last:border-r-0 ${settings.format === value ? 'al-cell--on' : ''}`}
                data-testid={`export-format-${value}`}
                {...infoProps(
                  label,
                  value === 'wav'
                    ? 'The render as it is: every sample, at the rate the engine runs. The file to keep, to master from and to upload.'
                    : value === 'mp3'
                      ? 'A small file to pass on, about a tenth of the WAV, at the highest quality an MP3 has. It cannot start and stop on the sample, so a loop that must close exactly is a WAV. Where the limiter’s Auto gain sets the level, peaks are held at -1 dB: encoding lifts them.'
                      : 'The WAV and the MP3 from one render, so they are the same sound, saved side by side under one name. Where the limiter’s Auto gain sets the level, both are held at -1 dB for the MP3’s sake.',
                )}
              >
                {label}
              </button>
            ))}
          </div>

          <p className={HEADING}>Shape</p>
          <div className="al-bar flex h-5 border-b border-al-border" role="radiogroup" aria-label="Shape">
            {EXPORT_SHAPES.map(({ value, label }) => (
              <button
                key={value}
                type="button"
                role="radio"
                aria-checked={settings.shape === value}
                disabled={exporting}
                onClick={() => onSettingsChange({ shape: value })}
                className={`al-cell flex-1 last:border-r-0 ${settings.shape === value ? 'al-cell--on' : ''}`}
                data-testid={`export-shape-${value}`}
                {...infoProps(label, shapeInfo(value))}
              >
                {label}
              </button>
            ))}
          </div>
          <PanelNote testId="export-shape-line">
            {shapeLine(settings.shape, settings.passes, comesRound, settings.fadeSec)}
          </PanelNote>

          {settings.shape === 'fade-out' && (
            <>
              <p className={HEADING}>Fade</p>
              <div className="al-bar flex h-5 border-b border-al-border" role="group" aria-label="Fade">
                <button
                  type="button"
                  disabled={exporting || settings.fadeSec <= BOUNCE_FADE_MIN_SEC}
                  onClick={() => onSettingsChange({ fadeSec: steppedFadeSec(settings.fadeSec, -1) })}
                  className="al-cell w-10"
                  aria-label="A shorter fade"
                  data-testid="export-fade-shorter"
                  {...infoProps('Shorter fade', `The fade ${FADE_STEP_SEC} seconds shorter: a quicker ending.`)}
                >
                  −
                </button>
                <label
                  className="flex w-10 items-stretch border-r border-al-border"
                  {...infoProps(
                    'Fade',
                    `How many seconds the fade takes, ${BOUNCE_FADE_MIN_SEC} to ${BOUNCE_FADE_MAX_SEC}. It starts where the last pass ends: the piece plays on under it, and the file ends in silence when it is done. It leaves and arrives gently, so a long one is heard as the piece going away. ${NUMBER_DRAG_INFO}`,
                  )}
                >
                  <input
                    type="number"
                    min={BOUNCE_FADE_MIN_SEC}
                    max={BOUNCE_FADE_MAX_SEC}
                    step={1}
                    disabled={exporting}
                    value={fadeDraft ?? String(settings.fadeSec)}
                    onChange={(event) => {
                      const typed = event.target.valueAsNumber
                      const whole = Number.isFinite(typed) && clampFadeSec(typed) === typed
                      setFadeDraft(whole ? null : event.target.value)
                      if (whole) onSettingsChange({ fadeSec: typed })
                    }}
                    onBlur={() => setFadeDraft(null)}
                    className={NUMBER_FIELD}
                    aria-label="Seconds of fade"
                    data-testid="export-fade"
                  />
                </label>
                <button
                  type="button"
                  disabled={exporting || settings.fadeSec >= BOUNCE_FADE_MAX_SEC}
                  onClick={() => onSettingsChange({ fadeSec: steppedFadeSec(settings.fadeSec, 1) })}
                  className="al-cell w-10"
                  aria-label="A longer fade"
                  data-testid="export-fade-longer"
                  {...infoProps('Longer fade', `The fade ${FADE_STEP_SEC} seconds longer: a slower ending.`)}
                >
                  +
                </button>
                <span className="flex min-w-0 flex-1 items-center truncate px-1.5 text-[10px] text-al-muted">
                  {settings.fadeSec === 1 ? 'second of fade' : 'seconds of fade'}
                </span>
              </div>
            </>
          )}

          <p className={HEADING}>Fade in</p>
          <div className="al-bar flex h-5 border-b border-al-border" role="radiogroup" aria-label="Fade in">
            {EXPORT_FADE_INS.map(({ value, label }) => (
              <button
                key={value}
                type="button"
                role="radio"
                aria-checked={settings.fadeIn === value}
                disabled={exporting || settings.shape === 'loop'}
                onClick={() => onSettingsChange({ fadeIn: value })}
                className={`al-cell flex-1 last:border-r-0 ${settings.fadeIn === value ? 'al-cell--on' : ''}`}
                data-testid={`export-fade-in-${value}`}
                {...infoProps(
                  value === 'off' ? 'No fade in' : `Fade in: ${label.toLowerCase()}`,
                  settings.shape === 'loop'
                    ? 'A loop has no fade in: played round and round, its start follows its end. Choose One shot or Fade out for a file that comes in slowly.'
                    : fadeInInfo(value),
                )}
              >
                {label}
              </button>
            ))}
          </div>
          {fadesIn && (
            <div className="al-bar flex h-5 border-b border-al-border" role="group" aria-label="Seconds to come in">
              <button
                type="button"
                disabled={exporting || settings.fadeInSec <= FADE_IN_MIN_SEC}
                onClick={() => onSettingsChange({ fadeInSec: steppedFadeInSec(settings.fadeInSec, -1) })}
                className="al-cell w-10"
                aria-label="Come in sooner"
                data-testid="export-fade-in-shorter"
                {...infoProps('Sooner', `The piece is all there ${FADE_STEP_SEC} seconds sooner.`)}
              >
                −
              </button>
              <label
                className="flex w-10 items-stretch border-r border-al-border"
                {...infoProps(
                  'Seconds to come in',
                  `How many seconds the piece takes to come in, ${FADE_IN_MIN_SEC} to ${FADE_IN_MAX_SEC}: the length of the one fade, or by layer the time until the last layer is all there. It is never longer than the passes of the file, and it adds nothing to the file’s length. ${NUMBER_DRAG_INFO}`,
                )}
              >
                <input
                  type="number"
                  min={FADE_IN_MIN_SEC}
                  max={FADE_IN_MAX_SEC}
                  step={1}
                  disabled={exporting}
                  value={fadeInDraft ?? String(settings.fadeInSec)}
                  onChange={(event) => {
                    const typed = event.target.valueAsNumber
                    const whole = Number.isFinite(typed) && clampFadeInSec(typed) === typed
                    setFadeInDraft(whole ? null : event.target.value)
                    if (whole) onSettingsChange({ fadeInSec: typed })
                  }}
                  onBlur={() => setFadeInDraft(null)}
                  className={NUMBER_FIELD}
                  aria-label="Seconds to come in"
                  data-testid="export-fade-in-sec"
                />
              </label>
              <button
                type="button"
                disabled={exporting || settings.fadeInSec >= FADE_IN_MAX_SEC}
                onClick={() => onSettingsChange({ fadeInSec: steppedFadeInSec(settings.fadeInSec, 1) })}
                className="al-cell w-10"
                aria-label="Come in later"
                data-testid="export-fade-in-longer"
                {...infoProps('Later', `The piece takes ${FADE_STEP_SEC} seconds longer to be all there: a slower build.`)}
              >
                +
              </button>
              <span className="flex min-w-0 flex-1 items-center truncate px-1.5 text-[10px] text-al-muted">
                {settings.fadeInSec === 1 ? 'second to come in' : 'seconds to come in'}
              </span>
            </div>
          )}
          {fadeInNote && <PanelNote testId="export-fade-in-line">{fadeInNote}</PanelNote>}

          <p className={HEADING}>
            <span>Length</span>
            <span className={HEADING_LINE} data-testid="export-length-line">
              {lengthLine(settings)}
            </span>
          </p>
          <div className="al-bar flex h-5 border-b border-al-border" role="group" aria-label="Passes">
            <button
              type="button"
              disabled={exporting || settings.passes <= 1}
              onClick={() => onSettingsChange({ passes: clampExportPasses(settings.passes - 1) })}
              className="al-cell w-10"
              aria-label="One pass fewer"
              data-testid="export-passes-fewer"
              {...infoProps('Fewer passes', 'One pass of the loop fewer in the file.')}
            >
              −
            </button>
            <label
              className="flex w-10 items-stretch border-r border-al-border"
              {...infoProps(
                'Passes',
                `How many times round the loop the file goes, 1 to ${mostPasses}, from the piece’s first pass. Strokes left to chance come and go and drifting chords move on as they do live, the same way in every export for one seed.${mostPasses < MAX_EXPORT_PASSES ? ` A piece this long has room for fewer than the usual ${MAX_EXPORT_PASSES}.` : ''} ${NUMBER_DRAG_INFO}`,
              )}
            >
              <input
                type="number"
                min={1}
                max={mostPasses}
                step={1}
                disabled={exporting}
                value={draft ?? String(settings.passes)}
                onChange={(event) => {
                  const typed = event.target.valueAsNumber
                  const whole = Number.isFinite(typed) && clampExportPasses(typed) === typed
                  setDraft(whole ? null : event.target.value)
                  if (whole) onSettingsChange({ passes: typed })
                }}
                onBlur={() => setDraft(null)}
                className={NUMBER_FIELD}
                aria-label="Passes to export"
                data-testid="export-passes"
              />
            </label>
            <button
              type="button"
              disabled={exporting || settings.passes >= mostPasses}
              onClick={() => onSettingsChange({ passes: clampExportPasses(settings.passes + 1) })}
              className="al-cell w-10"
              aria-label="One pass more"
              data-testid="export-passes-more"
              {...infoProps('More passes', 'One pass of the loop more in the file.')}
            >
              +
            </button>
            <span className="flex min-w-0 flex-1 items-center truncate px-1.5 text-[10px] text-al-muted">
              {settings.passes === 1 ? 'pass of the loop' : 'passes of the loop'}
            </span>
            {typeof comesRound === 'number' && settings.passes !== comesRound && (
              <button
                type="button"
                disabled={exporting}
                onClick={() => onSettingsChange({ passes: comesRound })}
                className="al-cell shrink-0 border-l border-r-0 px-1.5"
                data-testid="export-passes-round"
                {...infoProps(
                  'Meets at',
                  `Sets the length to ${comesRound} passes, ${formatDuration(exportLengthSec(comesRound))}: with Repeats set to a time or Never, that is how long the sounds take to be back at their starts together. A loop of that length repeats as the piece does.`,
                )}
              >
                Meets at {comesRound}
              </button>
            )}
          </div>

          {progress ? (
            <div
              className="relative flex h-10 items-center justify-between border-b border-al-border px-1.5"
              role="progressbar"
              aria-label="Export"
              aria-valuemin={0}
              aria-valuemax={100}
              aria-valuenow={percent}
              data-testid="export-progress"
              {...infoProps(
                'Export',
                'How far the export is: the render first, which runs faster than the piece plays, then the measuring of its loudness and the writing of the files. The clock on the right is how long it has taken.',
              )}
            >
              <span
                aria-hidden="true"
                className="absolute inset-y-0 left-0 bg-al-accent-soft"
                style={{ width: `${percent}%` }}
              />
              <span
                aria-hidden="true"
                className="absolute bottom-0 left-0 h-0.5 bg-al-accent"
                style={{ width: `${percent}%` }}
              />
              <span className="relative text-al-text" data-testid="export-progress-line">
                {progressLine(progress)}
              </span>
              <span className="relative font-mono text-[10px] tabular-nums text-al-muted" data-testid="export-elapsed">
                {formatDuration(elapsed / 1000)}
              </span>
            </div>
          ) : (
            <div className="al-bar flex h-10 border-b border-al-border">
              <button
                type="button"
                disabled={!enabled}
                onClick={onExport}
                className="al-cell al-cell--on flex-1 border-r-0"
                data-autofocus
                data-testid="export-run"
                {...infoProps(
                  'Export',
                  infoText(
                    enabled
                      ? `Renders ${lengthLine(settings)} of the piece through the same mix and effects, with held notes and playing chords, and saves ${kinds.length === 2 ? 'the two files' : 'the file'} to your downloads.`
                      : nothing,
                    keyLine('session.export'),
                  ),
                )}
              >
                {kinds.length === 2 ? 'Export WAV and MP3' : `Export ${kinds[0].toUpperCase()}`}
              </button>
            </div>
          )}

          {error && !exporting && (
            <PanelNote tone="error" testId="export-error">
              {error}
            </PanelNote>
          )}

          {files}
          {files && keeping}
          {files && publish !== undefined && (
            <div className="al-bar flex h-5 border-b border-al-border">
              <button
                type="button"
                onClick={() => onPageChange?.('publish')}
                className="al-cell flex-1 border-r-0"
                data-testid="export-publish"
                {...infoProps(
                  'Publish',
                  'Turns the panel to Publish, where the file exported here goes on to your SoundCloud account or to the public place on this site, with a cover and text made from the piece. Nothing is sent by this press.',
                )}
              >
                Publish
              </button>
            </div>
          )}
        </>
      )}
    </HeaderPanel>
  )
}
