import { useCallback, useEffect, useLayoutEffect, useRef, useState, type CSSProperties } from 'react'

import { infoProps, infoText } from '@kieranklaassen/live-mix/react'

import { tapeLabel, tapeReach } from '@/audio/tape'
import { keyLine } from './info-keys'
import {
  DEFAULT_BPM,
  FIELD_BARS,
  MAX_BPM,
  MIN_BPM,
  barsLabel,
  bpmLabel,
  clampBpm,
  loopLengthAt,
} from '@/audio/tempo'
import { formatShortcutKeys, isMacPlatform, shortcutKeys, shortcutLabel } from './keymap'
import { NUMBER_DRAG_INFO } from './number-drag'
import type { PlayheadStore } from './playhead-store'
import RecordNote from './record-note'
import { ZOOM_MIN, stepZoom, zoomLabel, zoomMax, type FollowState } from './timeline-view'
import {
  KEEP_SOURCES,
  KEEP_SOURCE_HINTS,
  KEEP_SOURCE_LABELS,
  KEEP_SOURCE_SAID,
  keepLands,
  type KeepSource,
  type KeepState,
} from './use-keep'
import { useValue, type ReadableValue } from './value-store'
import type { RecordFault, RecordingState } from './use-live-recording'
import type { TapeHold } from './use-tape'

export type TransportState = 'stopped' | 'playing' | 'paused'

/** Ableton Link, as the bar's Link cell shows it. */
export interface LinkCell {
  /**
   * `absent`: a browser tab, where Link cannot run. `unavailable`: the desktop
   * app, with a plug-in host that is missing or was built without Link.
   */
  status: 'absent' | 'unavailable' | 'off' | 'on'
  /** Other programs in the session. */
  peers: number
  /** Play was pressed and the transport is waiting for its place in the session's bar. */
  waiting: boolean
  /** The session's tempo when the field cannot take it; null otherwise. */
  unfollowedBpm: number | null
  /** How far ahead of the session's bar a hand on the tape left the field, in beats. */
  offsetBeats: number
}

interface TransportProps {
  transport: TransportState
  /** Where the playhead is: the readout listens to it, and the bar is not rendered again as it moves. */
  playhead: PlayheadStore
  loopEnabled: boolean
  onTransportChange: (next: TransportState) => void
  onLoopEnabledChange: (enabled: boolean) => void
  /** Recording the live input; left out, the bar has no record button. */
  recording?: RecordingState
  /** Audio has started, so there is something to record with. */
  recordEnabled?: boolean
  onRecordToggle?: () => void
  /** Why the last press on Record did not record; said under the button until it is shut or the next press. */
  recordError?: string | null
  /** The note under the button was shut: the reason has been read, and is let go. */
  onRecordErrorDismiss?: () => void
  /** What that press ran into: it names the note under the button, and only an input the Input tab can help with is sent there. */
  recordFault?: RecordFault | null
  /** Shows the Input tab, from the note under the button. */
  onShowInput?: () => void
  /** Keeping what was just played; left out, the bar has no keep button. */
  keep?: KeepShown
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
   * has no pass counter. A click on the count goes back to the first pass.
   */
  pass?: number
  onPassChange?: (pass: number) => void
  /** Play held as tape: pushed and pulled by a drag; left out, Play is only a button. */
  tape?: TapeHold
  /** The timeline's markers; left out, the bar has no cells to step between them. */
  markers?: { count: number; onPrevious: () => void; onNext: () => void }
  /** The field's tempo, in beats a minute; left out, the bar has no tempo. */
  bpm?: number
  onBpmChange?: (bpm: number) => void
  /** How many bars the piece is; left out, the field's own. */
  bars?: number
  /** Ableton Link; left out, the bar has no Link cell. */
  link?: LinkCell
  onLinkToggle?: () => void
}

/** What the Link cell says in it: "Link" while it is off, and the count of other programs in the session while it is on. */
export function linkLabel(link: LinkCell): string {
  if (link.status !== 'on') return 'Link'
  return link.peers === 1 ? '1 Link' : `${link.peers} Links`
}

/** What the Link cell says when it is pointed at. */
export function linkTitle(link: LinkCell): string {
  switch (link.status) {
    case 'absent':
      return 'Ableton Link keeps the tempo and the bar in time with Live and other apps on your network. It runs in the desktop app: a browser tab cannot reach the network Link uses'
    case 'unavailable':
      return 'Ableton Link needs the desktop app\'s plug-in host, built with Link. Build it with npm run desktop:host'
    case 'off':
      return 'Ableton Link is off. Click to keep the tempo and the bar in time with Live and other Link apps on your network'
    case 'on': {
      const others =
        link.peers === 0
          ? 'Nobody else is in the session yet'
          : `In time with ${link.peers} other ${link.peers === 1 ? 'program' : 'programs'}`
      if (link.unfollowedBpm !== null) {
        return `Ableton Link is on, but the session is at ${bpmLabel(link.unfollowedBpm)} bpm and the field goes from ${MIN_BPM} to ${MAX_BPM}: it is not following`
      }
      if (link.waiting) return `Ableton Link is on. ${others}; waiting for the bar to start`
      if (link.offsetBeats !== 0) {
        const beats = Math.abs(link.offsetBeats).toFixed(2)
        return `Ableton Link is on. ${others}, ${beats} of a beat ${link.offsetBeats > 0 ? 'ahead of' : 'behind'} the bar, where the tape was left. Play again to start on the bar`
      }
      return `Ableton Link is on. ${others}. Click to leave the session`
    }
  }
}

/** What the info view says of the Link cell: what the tooltip does, and what being in a session changes. */
export function linkInfo(link: LinkCell): string {
  return infoText(
    `${linkTitle(link)}.`,
    link.status === 'on' &&
      'In a session a tempo set on either side is everyone\'s, and Play waits for the bar the others are on.',
  )
}

/** Pixels of a drag on the tempo for one beat a minute. */
const TEMPO_DRAG_PX = 3

interface TempoFieldProps {
  bpm: number
  bars: number
  onChange: (bpm: number) => void
}

/** The field's tempo. Typing a tempo and the arrow keys both set it; the strokes keep their beats. */
function TempoField({ bpm, bars, onChange }: TempoFieldProps) {
  // What is being typed, so "98." is not rewritten to "98" under the caret.
  const [draft, setDraft] = useState<string | null>(null)
  const shown = draft ?? bpmLabel(bpm)
  return (
    <label
      className="al-gap flex shrink-0 items-center border-r border-al-border bg-al-sunken pr-1.5 font-mono text-[10px] text-al-dim"
      title={`Tempo, ${MIN_BPM} to ${MAX_BPM} beats a minute. The piece is ${barsLabel(bars)}, so the loop is ${formatSeconds(loopLengthAt(bpm, bars))} seconds long at this tempo. Strokes keep their bar and beat when it changes, and play at their own speed`}
      {...infoProps(
        'Tempo',
        infoText(
          `The field's tempo, ${MIN_BPM} to ${MAX_BPM} beats a minute. The piece is ${barsLabel(bars)} at any tempo: ${formatSeconds(loopLengthAt(bpm, bars))} seconds at this one.`,
          'Strokes keep their bar and beat when it changes, and play at the speed and pitch they always had. Type a tempo, or step it with the arrow keys. In a Link session it is the session\'s tempo.',
          NUMBER_DRAG_INFO,
        ),
      )}
    >
      <input
        type="number"
        min={MIN_BPM}
        max={MAX_BPM}
        step={1}
        data-drag-px={TEMPO_DRAG_PX}
        value={shown}
        onChange={(event) => {
          const typed = event.target.valueAsNumber
          const inRange = Number.isFinite(typed) && typed >= MIN_BPM && typed <= MAX_BPM
          // Out of range while it is typed ("9" on the way to "98") waits for the rest.
          setDraft(inRange && clampBpm(typed) === typed ? null : event.target.value)
          if (inRange) onChange(clampBpm(typed))
        }}
        onBlur={() => setDraft(null)}
        onKeyDown={(event) => {
          if (event.key === 'Enter' || event.key === 'Escape') event.currentTarget.blur()
        }}
        aria-label="Tempo"
        // No spinner: it would take half the cell. The arrow keys still step.
        className="al-field [appearance:textfield] px-1 text-right font-mono text-[10px] tabular-nums text-al-control-value [&::-webkit-inner-spin-button]:appearance-none"
        // As wide as what it says, and never narrower than three figures.
        style={{ width: `calc(${Math.max(3, shown.length)}ch + 8px)` }}
        data-testid="tempo"
      />
      <span className="pl-1">bpm</span>
    </label>
  )
}

/** Seconds as the bar shows them: whole when they are, to two places otherwise. */
function formatSeconds(sec: number): string {
  return String(Math.round(sec * 100) / 100)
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

/** What the info view says the record button does, by where the recording stands. */
const RECORD_INFO: Record<RecordingState, string> = {
  idle: 'Records the live input onto the field: it opens the input if needed and starts the loop if it is not playing. Press it on and off as often as you like while the loop plays: the music never stops for it. Each time the loop comes round, what was played lands as a stroke and the next layer starts on the rows below. Played something with it off? Keep has it.',
  arming: 'Opening the live input. Recording starts as soon as it is open.',
  recording: 'Stops recording here and lays the take in progress on the field as a stroke. The loop plays on with it, and the button is ready to record again. Moving the playhead or changing the tempo does not end the recording: the next layer starts where the playhead is.',
  finishing: 'The last of the take is arriving. It lands on the field as a stroke in a moment.',
}

/** Where Keep stands, as the bar shows it. */
export interface KeepStatus {
  state: KeepState
  /** What Keep listens to. */
  source: KeepSource
  /** Seconds of what Keep would keep right now; 0 when nothing has sounded in the last pass. */
  heldSec: number
}

/** Keep as the bar is handed it: the seconds are read and listened for by the button, which alone shows them. */
export type KeepShown = Omit<KeepStatus, 'heldSec'> & { heldSec: ReadableValue<number> }

/** "What Keys sounds", or for everything played "what you play, on the keys or into the live input,". */
function whatSounds(source: KeepSource): string {
  return source === 'played'
    ? 'what you play, on the keys or into the live input,'
    : `what ${KEEP_SOURCE_LABELS[source]} sounds`
}

/** What the keep button says it will do. */
export function keepTitle(keep: KeepStatus, isMac: boolean = isMacPlatform()): string {
  const keys = `${formatShortcutKeys(shortcutKeys('transport.keep'), isMac)}, or \``
  const channel = KEEP_SOURCE_SAID[keep.source]
  if (keep.state === 'keeping') return 'Keeping: waiting for the sound to die away, or for the next note'
  const lands = keepLands(keep.source)
  if (keep.heldSec <= 0) {
    return lands
      ? `Keep: nothing is armed. Play, and ${whatSounds(keep.source)} shows on the field; press this to keep all of it as strokes, or press one section there (${keys})`
      : `Keep: nothing is armed. Press this to keep what ${channel} sounded in the last pass as a new brush under Takes (${keys})`
  }
  const seconds = Math.max(1, Math.round(keep.heldSec))
  return lands
    ? `Keep everything drawn on the field, ${seconds} s of ${channel}, as strokes where it was played (${keys})`
    : `Keep the last ${seconds} s of ${channel} as a new brush under Takes (${keys})`
}

/** What the info view says the keep button does, by what there is to keep. */
export function keepInfo(keep: KeepStatus, enabled: boolean): string {
  const channel = KEEP_SOURCE_SAID[keep.source]
  const keys = infoText(keyLine('transport.keep'), 'The key left of 1 and the middle or left pedal of a MIDI keyboard keep too.')
  if (!enabled) {
    return infoText(
      'Keeps what was just played, with nothing armed beforehand. It listens once the sound is on: press Play or a key first.',
      keys,
    )
  }
  if (keep.state === 'keeping') {
    return 'Keeping: it waits for the sound to die away, or for the next note, so the tail is not cut off. The section then lands as a stroke.'
  }
  const lands = keepLands(keep.source)
  const seconds = Math.max(1, Math.round(keep.heldSec))
  return infoText(
    lands
      ? keep.heldSec > 0
        ? `Keeps everything drawn on the field as played, ${seconds} s of ${channel}, as strokes where it shows. Press one section on the field to keep only that one.`
        : `Nothing to keep yet. Play, and ${whatSounds(keep.source)} shows on the field as you go; this keeps all of it as strokes, with nothing armed beforehand.`
      : keep.heldSec > 0
        ? `Keeps the last ${seconds} s of ${channel} as a new brush under Takes.`
        : `Nothing to keep yet. It keeps what ${channel} sounded in the last pass of the loop as a new brush under Takes.`,
    keys,
  )
}

const FOLLOW_KEYS = shortcutKeys('view.follow')

/** What the info view says about following, by where it stands. */
const FOLLOW_INFO: Record<FollowState, string> = {
  on: 'The timeline moves with the playhead, so it stays in view when the field is zoomed in. Turn it off and the view stays where you put it.',
  held: 'Following is waiting, because you scrolled the timeline or edited a stroke while it played. A press makes the view follow the playhead again, as the next Play does.',
  off: 'The timeline stays where you put it while the playhead runs on. Turn it on and the view moves with the playhead.',
}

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

/** Play/stop/record/loop, follow, zoom and the playhead readout; sits centered in the control bar. */
export default function Transport({
  transport,
  playhead,
  loopEnabled,
  onTransportChange,
  onLoopEnabledChange,
  recording,
  recordEnabled = false,
  onRecordToggle,
  recordError = null,
  recordFault = null,
  onRecordErrorDismiss,
  onShowInput,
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
  markers,
  bpm,
  onBpmChange,
  bars = FIELD_BARS,
  link,
  onLinkToggle,
}: TransportProps) {
  const playing = transport === 'playing'
  const takingPlace = recording === 'recording' || recording === 'finishing'
  const recordRef = useRef<HTMLButtonElement>(null)
  // The note under the button can be shut; the next refusal opens it again.
  const [noteShut, setNoteShut] = useState(false)
  useEffect(() => {
    if (!recordError) setNoteShut(false)
  }, [recordError])
  // Shutting the note lets go of the reason, ring and all: it has been read.
  const shutNote = useCallback(() => {
    setNoteShut(true)
    onRecordErrorDismiss?.()
  }, [onRecordErrorDismiss])
  const refused = recordError !== null && recording === 'idle' && !noteShut
  // A take that was cut short did start: only a press that never got one going did not.
  const cutShort = recordFault === 'take'
  const recordHeading = cutShort ? 'Recording was cut short' : 'Recording did not start'
  // Off its own speed, or with a hand on it: the bar says so until it is back.
  const drifting = tape !== undefined && (tape.held || tape.speed !== 1)
  const linkable = link?.status === 'on' || link?.status === 'off'
  // The loop's length at this tempo: the piece's bars, however many seconds that is.
  const loopLabel = `${formatSeconds(loopLengthAt(bpm ?? DEFAULT_BPM, bars))}s`
  return (
    <div className="al-topbar__cells" role="group" aria-label="Transport">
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
        className={`al-cell al-gap relative w-10 in-data-menu:w-[30px] ${playing ? 'al-cell--on' : ''} ${tape ? 'touch-none' : ''} ${tape?.held ? 'cursor-ew-resize' : ''}`}
        data-testid="transport-play-pause"
        data-lead=""
        data-tape={
          tape ? (tape.locked ? 'locked' : tape.held ? 'held' : drifting ? 'returning' : 'rest') : undefined
        }
        aria-label={playing ? 'Pause' : 'Play'}
        title={playTitle(playing, tape !== undefined)}
        {...infoProps(
          playing ? 'Pause' : 'Play',
          infoText(
            playing
              ? 'Stops the sound and leaves the playhead where it is, so Play carries on from there.'
              : transport === 'paused'
                ? 'Carries on from where it was paused. Space starts from where the playhead was last put instead.'
                : 'Plays the field from the playhead. To start somewhere else, click the ruler or the open field first.',
            tape !== undefined &&
              (tape.locked
                ? 'The tape stays at its own speed while a take is recorded.'
                : 'Held, it is a hand on the tape: drag right to push the strokes faster and higher, left to pull them slower and lower. Letting go brings it back up to speed.'),
            keyLine(playing || transport === 'paused' ? 'transport.continue' : 'transport.spaceStop'),
          ),
        )}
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
        className="al-cell w-10 in-data-menu:w-[30px]"
        data-testid="transport-stop"
        data-lead=""
        aria-label="Stop"
        title="Stop and go back to where the playhead was put (Space); again for the start"
        {...infoProps(
          'Stop',
          transport === 'stopped'
            ? infoText('Stopped already: a press now sends the playhead back to the start of the loop.', keyLine('transport.home'))
            : infoText(
                'Stops playing and puts the playhead back where it was last put on the ruler or the field. A second Stop sends it to the start.',
                playing && keyLine('transport.spaceStop'),
              ),
        )}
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
          ref={recordRef}
          className={`al-cell al-record w-10 in-data-menu:w-[30px] ${takingPlace ? 'al-record--on' : ''} ${refused ? 'al-record--refused' : ''}`}
          aria-pressed={takingPlace}
          aria-label="Record"
          data-testid="transport-record"
          data-lead=""
          data-recording={recording}
          data-refused={refused ? '' : undefined}
          title={refused ? `${recordHeading}: ${recordError}` : RECORD_TITLES[recording]}
          {...infoProps(
            'Record',
            infoText(
              recordEnabled
                ? RECORD_INFO[recording]
                : 'Waits for the audio engine: until it runs there is nothing to record with. After that it records the live input onto the field.',
              refused && `${cutShort ? 'The last take was cut short.' : 'The last press did not record.'} ${recordError}`,
              recordEnabled && (recording === 'idle' || recording === 'recording') && keyLine('transport.record'),
            ),
          )}
        >
          <svg viewBox="0 0 10 10" className="size-2.5" aria-hidden="true">
            <circle cx="5" cy="5" r="3.5" fill="currentColor" />
          </svg>
        </button>
      )}
      {recording !== undefined && refused && (
        <RecordNote
          buttonRef={recordRef}
          heading={recordHeading}
          text={recordError}
          onShowInput={recordFault === 'input' ? onShowInput : undefined}
          onDismiss={shutNote}
        />
      )}
      {keep !== undefined && (
        <>
          <KeepButton keep={keep} enabled={keepEnabled} onKeep={onKeep} />
          <select
            aria-label="Keep from"
            value={keep.source}
            disabled={!onKeepSourceChange || keep.state === 'keeping'}
            onChange={(event) => onKeepSourceChange?.(event.target.value as KeepSource)}
            className="al-field al-keep-source"
            data-testid="transport-keep-source"
            title={`What Keep listens to. ${KEEP_SOURCE_HINTS[keep.source]}`}
            {...infoProps(
              'Keep from',
              infoText(
                `What Keep listens to, ${KEEP_SOURCE_LABELS[keep.source]} now. ${KEEP_SOURCE_HINTS[keep.source]}`,
                keep.state === 'keeping' && 'Held while a section is being kept.',
              ),
            )}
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
        {...infoProps(
          'Loop',
          infoText(
            `Starts the piece over each time playing reaches the end of its ${barsLabel(bars)} (${formatSeconds(loopLengthAt(bpm ?? DEFAULT_BPM, bars))} seconds at this tempo): the brace along the top of the ruler is lit while it is on. Off, the piece plays once and stops there.`,
            keyLine('loop.toggle'),
          ),
        )}
      >
        <svg viewBox="0 0 12 10" className="h-2.5 w-3" aria-hidden="true" fill="none" stroke="currentColor" strokeWidth="1.25">
          <path d="M2.5 6.5 V4 a1.5 1.5 0 0 1 1.5 -1.5 H9.5 M8 1 L9.5 2.5 L8 4" />
          <path d="M9.5 3.5 V6 a1.5 1.5 0 0 1 -1.5 1.5 H2.5 M4 9 L2.5 7.5 L4 6" />
        </svg>
      </button>
      {follow !== undefined && <FollowCell follow={follow} onToggle={onFollowToggle} />}
      {markers && (
        <>
          <button
            type="button"
            onClick={markers.onPrevious}
            disabled={markers.count === 0}
            className="al-cell al-gap w-5"
            aria-label="Previous marker"
            data-testid="marker-previous"
            data-map-target="marker.previous"
            title={`Send the playhead to the marker before it, or to the start (${shortcutLabel('marker.previous')})`}
            {...infoProps(
              'Previous marker',
              infoText(
                markers.count === 0
                  ? 'Sends the playhead to the marker before it. There are no markers yet: Set, at the left of the lane under the ruler, sets one.'
                  : 'Sends the playhead to the marker before it, and to the start when there is none. Playing, it carries on from there; just after a marker it goes to the one before that.',
                keyLine('marker.previous'),
              ),
            )}
          >
            <svg viewBox="0 0 10 10" className="size-2.5" aria-hidden="true">
              <path d="M1.5 1 V9" fill="none" stroke="currentColor" strokeWidth="1.25" />
              <path d="M9 1 L3.5 5 L9 9 Z" fill="currentColor" />
            </svg>
          </button>
          <button
            type="button"
            onClick={markers.onNext}
            disabled={markers.count === 0}
            className="al-cell w-5"
            aria-label="Next marker"
            data-testid="marker-next"
            data-map-target="marker.next"
            title={`Send the playhead to the next marker (${shortcutLabel('marker.next')})`}
            {...infoProps(
              'Next marker',
              infoText(
                markers.count === 0
                  ? 'Sends the playhead to the next marker. There are no markers yet: Set, at the left of the lane under the ruler, sets one.'
                  : 'Sends the playhead to the next marker along the timeline. Playing, it carries on from there. After the last marker it stays where it is.',
                keyLine('marker.next'),
              ),
            )}
          >
            <svg viewBox="0 0 10 10" className="size-2.5" aria-hidden="true">
              <path d="M1 1 L6.5 5 L1 9 Z" fill="currentColor" />
              <path d="M8.5 1 V9" fill="none" stroke="currentColor" strokeWidth="1.25" />
            </svg>
          </button>
        </>
      )}
      <span
        className="flex items-center border-r border-al-border bg-al-sunken px-1.5 font-mono text-[10px] tabular-nums text-al-muted"
        data-testid="playhead-readout"
        {...infoProps(
          'Playhead',
          'Where the playhead is, in seconds from the start of the loop, and after the slash how long the loop is. A click on the ruler or the open field puts the playhead there.',
        )}
      >
        <PlayheadSeconds playhead={playhead} />
        <span className="px-1 text-al-dim">/</span>
        {drifting ? (
          // In the place of the loop's length, and as wide: how far off speed the tape runs.
          <span
            className={`w-[6ch] text-right ${tape.locked ? 'text-al-dim' : 'text-al-control-value'}`}
            data-testid="tape-speed"
            aria-live="off"
            {...infoProps(
              'Tape speed',
              tape.locked
                ? `${TAPE_LOCKED_TITLE}.`
                : 'How much faster or slower than its own speed the tape is running, while Play is held and dragged and until it is back up to speed. It stands where the length of the loop is otherwise.',
            )}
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
          <span className="w-[6ch] text-right">{loopLabel}</span>
        ) : (
          loopLabel
        )}
      </span>
      {pass !== undefined && onPassChange && (
        <>
          <button
            type="button"
            onClick={() => onPassChange(pass - 1)}
            disabled={pass <= 0}
            className="al-cell w-5"
            aria-label="Previous pass"
            data-testid="pass-back"
            {...infoProps(
              'Previous pass',
              pass <= 0
                ? 'This is the first pass of the loop: there is none before it.'
                : 'Goes back a pass of the loop, to hear what it had: the strokes left to chance that sounded on it, and where the chords had drifted to.',
            )}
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
            {...infoProps(
              'Pass',
              infoText(
                'Which pass of the loop is playing, counted from Stop. Strokes left to chance and drifting chords are the same on a pass every time, for one seed.',
                pass > 0 ? 'A press goes back to pass 1.' : 'It is the first pass now.',
              ),
            )}
            title={passTitle(pass)}
          >
            <span className="pr-1 text-al-dim">Pass</span>
            <span className="text-al-control-value">{pass + 1}</span>
          </button>
          <button
            type="button"
            onClick={() => onPassChange(pass + 1)}
            className="al-cell w-5"
            aria-label="Next pass"
            data-testid="pass-forward"
            {...infoProps(
              'Next pass',
              'Goes on a pass of the loop, to hear what it will have: the strokes left to chance that sound on it, and where the chords will have drifted to.',
            )}
            title="Go on a pass: hear what it will have"
          >
            +
          </button>
        </>
      )}
      {/* The tempo and what keeps it in time with others, after where the piece is. */}
      {bpm !== undefined && onBpmChange && <TempoField bpm={bpm} bars={bars} onChange={onBpmChange} />}
      {link !== undefined && (
        <button
          type="button"
          onClick={onLinkToggle}
          disabled={!linkable}
          className={`al-cell min-w-10 ${link.status === 'on' ? 'al-cell--on' : ''} ${
            link.status === 'on' && (link.unfollowedBpm !== null || link.offsetBeats !== 0) ? 'al-cell--target' : ''
          }`}
          aria-pressed={link.status === 'on'}
          aria-label="Ableton Link"
          data-testid="transport-link"
          data-link={link.status}
          data-peers={link.peers}
          title={linkTitle(link)}
          {...infoProps('Ableton Link', linkInfo(link))}
        >
          {linkLabel(link)}
        </button>
      )}
      {zoom !== undefined && onZoomChange && <ZoomCells zoom={zoom} onZoomChange={onZoomChange} bars={bars} />}
    </div>
  )
}

/**
 * Follow: whether the timeline keeps the playhead in view. A cell of the
 * view, at the end of the row over the field; in a small screen's menu, of
 * the transport.
 */
export function FollowCell({
  follow,
  onToggle,
  className = '',
}: {
  follow: FollowState
  onToggle?: () => void
  className?: string
}) {
  return (
    <button
      type="button"
      onClick={onToggle}
      className={`al-cell w-[30px] px-0 ${className} ${follow === 'on' ? 'al-cell--on' : follow === 'held' ? 'al-cell--target' : ''}`}
      aria-pressed={follow !== 'off'}
      aria-label="Follow"
      data-testid="transport-follow"
      data-follow={follow}
      title={followTitle(follow)}
      {...infoProps('Follow', infoText(FOLLOW_INFO[follow], keyLine('view.follow')))}
    >
      <svg viewBox="0 0 12 10" className="h-2.5 w-3" aria-hidden="true" fill="none" stroke="currentColor" strokeWidth="1.25">
        <path d="M1 5 H7 M4.5 2.5 L7 5 L4.5 7.5" />
        <path d="M10 1 V9" />
      </svg>
    </button>
  )
}

/** How far the timeline is zoomed in, and the two cells that step it: beside Follow, since both are about what of the piece is in view. */
export function ZoomCells({
  zoom,
  onZoomChange,
  bars = FIELD_BARS,
  lead = true,
}: {
  zoom: number
  onZoomChange: (zoom: number) => void
  bars?: number
  /** They start a group of their own; beside Follow they are part of its group. */
  lead?: boolean
}) {
  // How far in the zoom goes: a sixteenth of the piece, and in a long one on to a single bar.
  const mostZoom = zoomMax(bars)
  return (
    <>
      <button
        type="button"
        onClick={() => onZoomChange(stepZoom(zoom, -1, mostZoom))}
        disabled={zoom <= ZOOM_MIN}
        className={`al-cell w-5 ${lead ? 'al-gap' : ''}`}
        aria-label="Zoom out"
        data-testid="zoom-out"
        title="Zoom the timeline out (-)"
        {...infoProps(
          'Zoom out',
          infoText(
            zoom <= ZOOM_MIN
              ? 'The whole loop is in view already, so there is no further out to go.'
              : 'Zooms the timeline out one step, to half the size, until the whole loop is in view at 1×.',
            keyLine('view.zoomOut'),
          ),
        )}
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
        {...infoProps(
          'Zoom',
          infoText(
            `How far the timeline is zoomed in: 1× fits the whole loop in the pane, and it goes up to ${mostZoom}×.${
              zoom > ZOOM_MIN ? ' A press shows the whole loop again.' : ''
            }`,
            'Ctrl or Cmd with the wheel zooms where the pointer is.',
          ),
        )}
      >
        {zoomLabel(zoom)}
      </button>
      <button
        type="button"
        onClick={() => onZoomChange(stepZoom(zoom, 1, mostZoom))}
        disabled={zoom >= mostZoom}
        className="al-cell w-5"
        aria-label="Zoom in"
        data-testid="zoom-in"
        title="Zoom the timeline in (+)"
        {...infoProps(
          'Zoom in',
          infoText(
            zoom >= mostZoom
              ? `Zoomed in as far as it goes, ${mostZoom}×.`
              : `Zooms the timeline in one step, to twice the size, up to ${mostZoom}×. With Follow on, the view keeps the playhead in sight.`,
            keyLine('view.zoomIn'),
          ),
        )}
      >
        +
      </button>
    </>
  )
}

/**
 * The keep button. It listens for how much there is to keep itself: the
 * buffer counts on many times a second while something is played, and this
 * alone is rendered again for it.
 */
function KeepButton({ keep: shown, enabled, onKeep }: { keep: KeepShown; enabled: boolean; onKeep?: () => void }) {
  const keep: KeepStatus = { state: shown.state, source: shown.source, heldSec: useValue(shown.heldSec) }
  return (
    <button
      type="button"
      onClick={onKeep}
      disabled={!enabled || keep.state === 'keeping'}
      className={`al-cell w-10 in-data-menu:w-[30px] disabled:opacity-100 ${
        keep.state === 'keeping' ? 'al-cell--on' : keep.heldSec > 0 ? 'al-cell--target' : ''
      }`}
      aria-label="Keep what was just played"
      data-testid="transport-keep"
      data-lead=""
      data-keep={keep.state}
      data-held={keep.heldSec > 0}
      title={keepTitle(keep)}
      {...infoProps('Keep', keepInfo(keep, enabled))}
    >
      {/* Corners round a dot: what just sounded, taken hold of. */}
      <svg viewBox="0 0 12 10" className="h-2.5 w-3" aria-hidden="true" fill="none" stroke="currentColor" strokeWidth="1.25">
        <path d="M1 3.5 V1 H3.5 M8.5 1 H11 V3.5 M11 6.5 V9 H8.5 M3.5 9 H1 V6.5" />
        <circle cx="6" cy="5" r="1.5" fill="currentColor" stroke="none" />
      </svg>
    </button>
  )
}

const readoutOf = (sec: number) => sec.toFixed(2).padStart(5, '0')

/**
 * The playhead's seconds in the readout. They change with every hundredth
 * while the transport plays, so they are written to the page as the playhead
 * moves, with no render, into a cell that is as wide as its figures and is
 * laid out and painted by itself: counting on lays out nothing else in the bar.
 */
function PlayheadSeconds({ playhead }: { playhead: PlayheadStore }) {
  const cellRef = useRef<HTMLSpanElement>(null)
  const figuresRef = useRef<HTMLSpanElement>(null)
  useLayoutEffect(() => {
    const cell = cellRef.current
    const figures = figuresRef.current
    if (!cell || !figures) return
    let shown = ''
    const move = () => {
      const next = readoutOf(playhead.get())
      if (next === shown) return
      // The cell is as wide as this many figures: every figure of the bar's type is as wide as a nought.
      if (next.length !== shown.length) cell.dataset.figures = next.replace(/\d/g, '0')
      shown = next
      figures.textContent = next
    }
    move()
    return playhead.subscribe(move)
  }, [playhead])
  return (
    <span ref={cellRef} className="al-ticking text-al-control-value">
      <span ref={figuresRef} />
    </span>
  )
}
