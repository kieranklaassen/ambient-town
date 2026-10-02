import type { CSSProperties } from 'react'

import { REALIGN_CHOICES, REALIGN_LABELS, formatSpan, type Realign } from '@/audio/realign'
import { tapeLabel, tapeReach } from '@/audio/tape'
import { formatShortcutKeys, isMacPlatform, shortcutKeys, shortcutLabel } from './keymap'
import { LOOP_LENGTH_SEC } from './timeline-model'
import { ZOOM_MAX, ZOOM_MIN, stepZoom, zoomLabel, type FollowState } from './timeline-view'
import {
  KEEP_SOURCES,
  KEEP_SOURCE_HINTS,
  KEEP_SOURCE_LABELS,
  keepLands,
  type KeepSource,
  type KeepState,
} from './use-keep'
import type { RecordingState } from './use-live-recording'
import type { TapeHold } from './use-tape'

export type TransportState = 'stopped' | 'playing' | 'paused'

interface TransportProps {
  transport: TransportState
  playheadSec: number
  loopEnabled: boolean
  onTransportChange: (next: TransportState) => void
  onLoopEnabledChange: (enabled: boolean) => void
  /** How long before the piece comes round to the same place; left out, the bar has no realign. */
  realign?: Realign
  onRealignChange?: (realign: Realign) => void
  /** The sounds whose lanes have a length of their own, with that length: what the readout's hint lists. */
  lanes?: readonly TransportLane[]
  /** How long until the lanes are all at their start together again, in seconds. */
  meetsInSec?: number
  /** Recording the live input; left out, the bar has no record button. */
  recording?: RecordingState
  /** Audio has started, so there is something to record with. */
  recordEnabled?: boolean
  onRecordToggle?: () => void
  /** Keeping what was just played; left out, the bar has no keep button. */
  keep?: KeepStatus
  /** Audio has started, so the buffer Keep cuts from is listening. */
  keepEnabled?: boolean
  onKeep?: () => void
  onKeepSourceChange?: (source: KeepSource) => void
  /** Whether the timeline keeps the playhead in view; left out, the bar has no follow button. */
  follow?: FollowState
  onFollowToggle?: () => void
  /** How far the timeline is zoomed in; left out, the bar has no zoom. */
  zoom?: number
  onZoomChange?: (zoom: number) => void
  /**
   * The counted pass of the loop, 0 the first time through; left out, the bar
   * has no pass counter. In a narrow window the − and + are left off and the
   * count alone stays (a click on it still goes back to the first pass).
   */
  pass?: number
  onPassChange?: (pass: number) => void
  /** Play held as tape: pushed and pulled by a drag; left out, Play is only a button. */
  tape?: TapeHold
}

/** One sound's lane, as the bar names it. */
export interface TransportLane {
  name: string
  lengthSec: number
}

/** A lane length as the bar writes it: `32 s`, `36.94 s`. */
export function laneLengthLabel(lengthSec: number): string {
  return `${Number(lengthSec.toFixed(2))} s`
}

/** What the realign choice says, by what is chosen and whether the loop is on. */
export function realignTitle(realign: Realign, loopEnabled: boolean): string {
  if (!loopEnabled) return 'Realign needs the loop on: played through once, there is nothing to come round to'
  if (realign === 'off') {
    return 'Realign: how long before the piece comes round to the same place. Every pass, each sound repeats with the field. Pick a time and each sound loops at a length of its own, so they slide apart and only meet again then'
  }
  if (realign === 'never') {
    return 'Realign never: each sound loops at a length of its own, chosen so they do not all meet again while anyone is listening. Stop starts them together again'
  }
  return `Realign in ${REALIGN_LABELS[realign]}: each sound loops at a length of its own, chosen so they all come round together in that time, to the nearest whole pass. Stop starts them together again`
}

/** What the "meets in" readout says when hovered: every lane and its length. */
export function meetsTitle(lanes: readonly TransportLane[]): string {
  if (lanes.length === 0) {
    return 'When every sound is next at its start together. Each sound gets a loop length of its own as it is painted; the first keeps the field\u2019s'
  }
  const listed = lanes.map((lane) => `${lane.name} ${laneLengthLabel(lane.lengthSec)}`).join(', ')
  return `When every sound is next at its start together. Loop lengths: ${listed}. A sound not listed loops with the field`
}

/** What the pass readout says: which pass it is, and what the count is for. */
export function passTitle(pass: number): string {
  const back = pass > 0 ? ' Click to go back to pass 1.' : ''
  return `Pass ${pass + 1} of the loop, counted from Stop. Strokes left to chance and drifting chords are the same on a pass every time, for one seed.${back}`
}

/** What the play button says it does, with the tape under it when there is one. */
export function playTitle(playing: boolean, tape: boolean): string {
  const click = playing ? 'Pause where it is (Shift+Space)' : 'Play from the playhead (Space)'
  if (!tape) return click
  return `${click}. Hold it and drag: right pushes the tape faster, left pulls it slower, and letting go brings it back up to speed`
}

/** Why a hand on the tape moves nothing, where the drift would be read out. */
export const TAPE_LOCKED_TITLE =
  'The tape stays at its own speed while a take is recorded, and until that take has played through once'

/** What the record button says it will do, by where the recording stands. */
export const RECORD_TITLES: Record<RecordingState, string> = {
  idle: `Record the live input onto the field (${shortcutKeys('transport.record')})`,
  arming: 'Opening the input…',
  recording: `Stop recording; the loop plays on (${shortcutKeys('transport.record')})`,
  finishing: 'Finishing the take…',
}

/** Where Keep stands, as the bar shows it. */
export interface KeepStatus {
  state: KeepState
  /** The channel the buffer listens to. */
  source: KeepSource
  /** Seconds of what Keep would keep right now; 0 when nothing has sounded in the last pass. */
  heldSec: number
}

/** What the keep button says it will do. */
export function keepTitle(keep: KeepStatus, isMac: boolean = isMacPlatform()): string {
  const keys = `${formatShortcutKeys(shortcutKeys('transport.keep'), isMac)}, or \``
  const channel = KEEP_SOURCE_LABELS[keep.source]
  if (keep.state === 'keeping') return 'Keeping: waiting for the sound to die away, or for the next note'
  const lands = keepLands(keep.source)
  if (keep.heldSec <= 0) {
    return lands
      ? `Keep: nothing is armed. Play, and what ${channel} sounds shows on the field; press this to keep all of it as strokes, or press one section there (${keys})`
      : `Keep: nothing is armed. Press this to keep what ${channel} sounded in the last pass as a new brush under Takes (${keys})`
  }
  const seconds = Math.max(1, Math.round(keep.heldSec))
  return lands
    ? `Keep everything drawn on the field, ${seconds} s of ${channel}, as strokes where it was played (${keys})`
    : `Keep the last ${seconds} s of ${channel} as a new brush under Takes (${keys})`
}

const FOLLOW_KEYS = shortcutKeys('view.follow')

/** What the follow button says, by where following stands. */
export function followTitle(follow: FollowState, isMac: boolean = isMacPlatform()): string {
  const keys = formatShortcutKeys(FOLLOW_KEYS, isMac)
  switch (follow) {
    case 'on':
      return `Follow is on: the timeline scrolls with the playhead in the middle (${keys})`
    case 'held':
      return 'Follow is waiting, because you scrolled or edited. Click to follow again; it also comes back on the next Play'
    case 'off':
      return `Follow is off: the timeline stays where you put it (${keys})`
  }
}

const NO_LANES: readonly TransportLane[] = []

/** Play/stop/record/loop, realign, follow, zoom and the playhead readout; sits centered in the control bar. */
export default function Transport({
  transport,
  playheadSec,
  loopEnabled,
  onTransportChange,
  onLoopEnabledChange,
  realign,
  onRealignChange,
  lanes = NO_LANES,
  meetsInSec,
  recording,
  recordEnabled = false,
  onRecordToggle,
  keep,
  keepEnabled = false,
  onKeep,
  onKeepSourceChange,
  follow,
  onFollowToggle,
  zoom,
  onZoomChange,
  pass,
  onPassChange,
  tape,
}: TransportProps) {
  const playing = transport === 'playing'
  const takingPlace = recording === 'recording' || recording === 'finishing'
  // Off its own speed, or with a hand on it: the bar says so until it is back.
  const drifting = tape !== undefined && (tape.held || tape.speed !== 1)
  return (
    <div className="flex items-stretch" role="group" aria-label="Transport">
      <button
        type="button"
        onClick={(event) => {
          if (tape?.answered(event)) return
          onTransportChange(playing ? 'paused' : 'playing')
        }}
        onPointerDown={tape?.onPointerDown}
        onPointerMove={tape?.onPointerMove}
        onPointerUp={tape?.onPointerUp}
        onPointerCancel={tape?.onPointerUp}
        onLostPointerCapture={tape?.onPointerUp}
        className={`al-cell relative w-10 ${playing ? 'al-cell--on' : ''} ${tape ? 'touch-none' : ''} ${tape?.held ? 'cursor-ew-resize' : ''}`}
        data-testid="transport-play-pause"
        data-tape={
          tape ? (tape.locked ? 'locked' : tape.held ? 'held' : drifting ? 'returning' : 'rest') : undefined
        }
        aria-label={playing ? 'Pause' : 'Play'}
        title={playTitle(playing, tape !== undefined)}
      >
        {drifting && (
          <span
            className="al-tape"
            style={{ '--al-tape-reach': tapeReach(tape.speed) } as CSSProperties}
            aria-hidden="true"
          />
        )}
        {playing ? (
          <svg viewBox="0 0 10 10" className="size-2.5" aria-hidden="true">
            <rect x="1.5" y="1" width="2.5" height="8" fill="currentColor" />
            <rect x="6" y="1" width="2.5" height="8" fill="currentColor" />
          </svg>
        ) : (
          <svg viewBox="0 0 10 10" className="size-2.5" aria-hidden="true">
            <path d="M2 1 L9 5 L2 9 Z" fill="currentColor" />
          </svg>
        )}
      </button>
      <button
        type="button"
        onClick={() => onTransportChange('stopped')}
        className="al-cell w-10"
        data-testid="transport-stop"
        aria-label="Stop"
        title="Stop and go back to where the playhead was put (Space); again for the start"
      >
        <svg viewBox="0 0 10 10" className="size-2.5" aria-hidden="true">
          <rect x="1.5" y="1.5" width="7" height="7" fill="currentColor" />
        </svg>
      </button>
      {recording !== undefined && (
        <button
          type="button"
          onClick={onRecordToggle}
          disabled={!recordEnabled || recording === 'arming' || recording === 'finishing'}
          className={`al-cell al-record w-10 ${takingPlace ? 'al-record--on' : ''}`}
          aria-pressed={takingPlace}
          aria-label="Record"
          data-testid="transport-record"
          data-recording={recording}
          title={RECORD_TITLES[recording]}
        >
          <svg viewBox="0 0 10 10" className="size-2.5" aria-hidden="true">
            <circle cx="5" cy="5" r="3.5" fill="currentColor" />
          </svg>
        </button>
      )}
      {keep !== undefined && (
        <>
          <button
            type="button"
            onClick={onKeep}
            disabled={!keepEnabled || keep.state === 'keeping'}
            className={`al-cell w-10 disabled:opacity-100 ${
              keep.state === 'keeping' ? 'al-cell--on' : keep.heldSec > 0 ? 'al-cell--target' : ''
            }`}
            aria-label="Keep what was just played"
            data-testid="transport-keep"
            data-keep={keep.state}
            data-held={keep.heldSec > 0}
            title={keepTitle(keep)}
          >
            {/* Corners round a dot: what just sounded, taken hold of. */}
            <svg viewBox="0 0 12 10" className="h-2.5 w-3" aria-hidden="true" fill="none" stroke="currentColor" strokeWidth="1.25">
              <path d="M1 3.5 V1 H3.5 M8.5 1 H11 V3.5 M11 6.5 V9 H8.5 M3.5 9 H1 V6.5" />
              <circle cx="6" cy="5" r="1.5" fill="currentColor" stroke="none" />
            </svg>
          </button>
          <select
            aria-label="Keep from"
            value={keep.source}
            disabled={!onKeepSourceChange || keep.state === 'keeping'}
            onChange={(event) => onKeepSourceChange?.(event.target.value as KeepSource)}
            className="al-field al-keep-source"
            data-testid="transport-keep-source"
            title={`What Keep listens to. ${KEEP_SOURCE_HINTS[keep.source]}`}
          >
            {KEEP_SOURCES.map((source) => (
              <option key={source} value={source} title={KEEP_SOURCE_HINTS[source]}>
                {KEEP_SOURCE_LABELS[source]}
              </option>
            ))}
          </select>
        </>
      )}
      <button
        type="button"
        onClick={() => onLoopEnabledChange(!loopEnabled)}
        className={`al-cell w-10 ${loopEnabled ? 'al-cell--on' : ''}`}
        aria-pressed={loopEnabled}
        aria-label="Loop"
        data-testid="transport-loop"
        title={`Loop (${shortcutLabel('loop.toggle')})`}
      >
        <svg viewBox="0 0 12 10" className="h-2.5 w-3" aria-hidden="true" fill="none" stroke="currentColor" strokeWidth="1.25">
          <path d="M2.5 6.5 V4 a1.5 1.5 0 0 1 1.5 -1.5 H9.5 M8 1 L9.5 2.5 L8 4" />
          <path d="M9.5 3.5 V6 a1.5 1.5 0 0 1 -1.5 1.5 H2.5 M4 9 L2.5 7.5 L4 6" />
        </svg>
      </button>
      {follow !== undefined && (
        <button
          type="button"
          onClick={onFollowToggle}
          className={`al-cell w-10 ${follow === 'on' ? 'al-cell--on' : follow === 'held' ? 'al-cell--target' : ''}`}
          aria-pressed={follow !== 'off'}
          aria-label="Follow"
          data-testid="transport-follow"
          data-follow={follow}
          title={followTitle(follow)}
        >
          <svg viewBox="0 0 12 10" className="h-2.5 w-3" aria-hidden="true" fill="none" stroke="currentColor" strokeWidth="1.25">
            <path d="M1 5 H7 M4.5 2.5 L7 5 L4.5 7.5" />
            <path d="M10 1 V9" />
          </svg>
        </button>
      )}
      <span
        className="flex items-center border-r border-al-border bg-al-sunken px-1.5 font-mono text-[10px] tabular-nums text-al-muted"
        data-testid="playhead-readout"
      >
        <span className="text-al-control-value">{playheadSec.toFixed(2).padStart(5, '0')}</span>
        <span className="px-1 text-al-dim">/</span>
        {drifting ? (
          // In the place of the loop's length, and as wide: how far off speed the tape runs.
          <span
            className={`w-[5ch] text-right ${tape.locked ? 'text-al-dim' : 'text-al-control-value'}`}
            data-testid="tape-speed"
            aria-live="off"
            title={
              tape.locked
                ? TAPE_LOCKED_TITLE
                : 'How much faster or slower than its own speed the tape is running'
            }
          >
            {tape.locked ? 'rec' : tapeLabel(tape.speed)}
          </span>
        ) : tape ? (
          // Room for the drift, so nothing in the bar moves when a hand takes the tape.
          <span className="w-[5ch] text-right">{LOOP_LENGTH_SEC}s</span>
        ) : (
          `${LOOP_LENGTH_SEC}s`
        )}
      </span>
      {realign !== undefined && onRealignChange && (
        <label
          className="flex items-stretch border-r border-al-border text-[10px] text-al-muted"
          title={realignTitle(realign, loopEnabled)}
        >
          <span className="flex items-center pl-1.5 pr-1 text-al-dim">Realign</span>
          <select
            aria-label="Realign"
            value={realign}
            disabled={!loopEnabled}
            onChange={(event) => onRealignChange(event.target.value as Realign)}
            className="al-field w-[5.5rem] bg-transparent px-1 disabled:opacity-45"
            data-testid="realign"
          >
            {REALIGN_CHOICES.map((choice) => (
              <option key={choice} value={choice}>
                {REALIGN_LABELS[choice]}
              </option>
            ))}
          </select>
        </label>
      )}
      {realign !== undefined && realign !== 'off' && loopEnabled && meetsInSec !== undefined && (
        <span
          className="flex items-center border-r border-al-border bg-al-sunken px-1.5 font-mono text-[10px] tabular-nums text-al-muted"
          title={meetsTitle(lanes)}
          data-testid="realign-meets"
        >
          <span className="pr-1 text-al-dim">meets in</span>
          <span className="text-al-control-value">{formatSpan(meetsInSec)}</span>
        </span>
      )}
      {pass !== undefined && onPassChange && (
        <>
          <button
            type="button"
            onClick={() => onPassChange(pass - 1)}
            disabled={pass <= 0}
            className="al-cell w-5 max-[1269px]:hidden"
            aria-label="Previous pass"
            data-testid="pass-back"
            title="Go back a pass: hear what it had"
          >
            −
          </button>
          <button
            type="button"
            onClick={() => onPassChange(0)}
            className="al-cell w-[52px] font-mono text-[10px] tabular-nums"
            aria-label={`Pass ${pass + 1}: go back to pass 1`}
            data-testid="pass-readout"
            data-pass={pass + 1}
            title={passTitle(pass)}
          >
            <span className="pr-1 text-al-dim">Pass</span>
            <span className="text-al-control-value">{pass + 1}</span>
          </button>
          <button
            type="button"
            onClick={() => onPassChange(pass + 1)}
            className="al-cell w-5 max-[1269px]:hidden"
            aria-label="Next pass"
            data-testid="pass-forward"
            title="Go on a pass: hear what it will have"
          >
            +
          </button>
        </>
      )}
      {zoom !== undefined && onZoomChange && (
        <>
          <button
            type="button"
            onClick={() => onZoomChange(stepZoom(zoom, -1))}
            disabled={zoom <= ZOOM_MIN}
            className="al-cell w-5"
            aria-label="Zoom out"
            data-testid="zoom-out"
            title="Zoom the timeline out (-)"
          >
            −
          </button>
          <button
            type="button"
            onClick={() => onZoomChange(ZOOM_MIN)}
            disabled={zoom <= ZOOM_MIN}
            className="al-cell w-9 font-mono text-[10px] tabular-nums disabled:opacity-100"
            aria-label={`Zoom ${zoomLabel(zoom)}: show the whole loop`}
            data-testid="zoom-readout"
            title="How far the timeline is zoomed in. Click to see the whole loop; Ctrl or Cmd and the wheel zooms where the pointer is"
          >
            {zoomLabel(zoom)}
          </button>
          <button
            type="button"
            onClick={() => onZoomChange(stepZoom(zoom, 1))}
            disabled={zoom >= ZOOM_MAX}
            className="al-cell w-5"
            aria-label="Zoom in"
            data-testid="zoom-in"
            title="Zoom the timeline in (+)"
          >
            +
          </button>
        </>
      )}
    </div>
  )
}
