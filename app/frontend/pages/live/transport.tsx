import { useCallback, useEffect, useLayoutEffect, useRef, useState, type CSSProperties, type ReactNode } from 'react'

import { BarGroup, Dropdown, infoProps, infoText, Joined, PlainAction, Tick } from '@kieranklaassen/live-mix/react'

import type { LinkAudioState } from '@/audio/link-sync'
import { TAPE_MAX_DRIFT, tapeLabel, tapeReach } from '@/audio/tape'
import HeaderPanel from './header-panel'
import { PanelLine, PanelMenu, PanelTick } from './panel-parts'
import OpenWindowCell, { type OpenWindowTools } from './open-window'
import { keyLine } from './info-keys'
import { DEFAULT_BPM, FIELD_BARS, MAX_BPM, MIN_BPM, barBeatsOf, barPlaceLabel, beatSecAt, bpmLabel, loopLengthAt, type TimeSignature } from '@/audio/tempo'
import { formatShortcutKeys, isMacPlatform, shortcutKeys, shortcutLabel } from './keymap'
import { ChevronDown } from './picker'
import type { PlayheadStore } from './playhead-store'
import RecordNote from './record-note'
import { TOP_BAR_RANKS } from './top-bar-ranks'
import { ZOOM_MIN, stepZoom, zoomLabel, zoomMax, type FollowState } from './timeline-view'
import {
  KEEP_SOURCES,
  KEEP_SOURCE_HINTS,
  KEEP_SOURCE_LABELS,
  KEEP_SOURCE_ROWS,
  KEEP_SOURCE_SAID,
  keepLands,
  type KeepSource,
  type KeepState,
} from './use-keep'
import { clockText } from './time-text'
import { TOOL_RANKS } from './tool-ranks'
import { useValue, type ReadableValue } from './value-store'
import type { RecordFault, RecordingState } from './use-live-recording'
import type { TapeHold } from './use-tape'
import { useSwitchedOff } from './use-station-notes'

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

/**
 * What the arrow beside the Link cell opens: Link's
 * two switches, the programs in the session that have a name, and the way to
 * the rest of Link in the settings.
 */
export interface LinkMenu {
  /** Play and Stop are shared with the session. */
  startStopSync: boolean
  /** Sending the master to the session as a channel. */
  audio: LinkAudioState
  /** Why it is not sending, when the host said so. */
  audioError: string | null
  /** The programs that send a channel, by the names they send under: Link names no other. */
  named: readonly string[]
  onStartStopSyncChange: (on: boolean) => void
  onAudioChange: (on: boolean) => void
  /** Opens the settings, where Link's rows are. */
  onConfigure: () => void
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
  /** A voice plays the Keys and is not itself recorded (Voice, in the Play block): a take is of what it plays. */
  recordsKeys?: boolean
  onRecordToggle?: () => void
  /** Why the last press on Record did not record; said under the button until it is shut or the next press. */
  recordError?: string | null
  /** The note under the button was shut: the reason has been read, and is let go. */
  onRecordErrorDismiss?: () => void
  /** What that press ran into: it names the note under the button, and only an input the Mic tab can help with is sent there. */
  recordFault?: RecordFault | null
  /** Shows the Mic tab, from the note under the button. */
  onShowInput?: () => void
  /** Keeping what was just played; left out, the bar has no keep button. */
  keep?: KeepShown
  /** Audio has started, so the buffer Keep cuts from is listening. */
  keepEnabled?: boolean
  onKeep?: () => void
  onKeepSourceChange?: (source: KeepSource) => void
  /** The open window beside Keep: the input left listening, and what stood out; left out, the bar has no such cell. */
  openWindow?: OpenWindowTools
  /** Whether the timeline keeps the playhead in view; left out, the bar has no follow button. */
  follow?: FollowState
  onFollowToggle?: () => void
  /** How far the timeline is zoomed in; left out, the bar has no zoom. */
  zoom?: ReadableValue<number>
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
  /**
   * The field's tempo, in beats a minute: how long the loop reads, and what
   * the Link cell says the tempo is. The bar has no cell that sets it: Find
   * and the agent do.
   */
  bpm?: number
  /** How many bars the piece is; left out, the field's own. */
  bars?: number
  /**
   * The piece's time signature, while it is read by tempo: the playhead is
   * then said in bars and beats, and the loop's length in bars. Left out, the
   * piece is read by time and the bar says seconds.
   */
  signature?: TimeSignature
  /** Ableton Link; left out, the bar has no Link cell. */
  link?: LinkCell
  onLinkToggle?: () => void
  /** What the arrow beside the Link cell opens; left out where Link cannot run, and the arrow is there and does nothing. */
  linkMenu?: LinkMenu
  /** A small screen's one row and the menu under it: Play, Stop, Record and Keep lead the row, each a cell by itself. */
  menu?: boolean
}

/** The most figures the tape's drift is written with: "+6.0%". */
const DRIFT_FIGURES = tapeLabel(1 + TAPE_MAX_DRIFT).length

/** What the Link cell says in it: "Link" while it is off, and the count of other programs in the session while it is on. */
export function linkLabel(link: LinkCell): string {
  if (link.status !== 'on') return 'Link'
  return link.peers === 1 ? '1 Link' : `${link.peers} Links`
}

/** A program in the Link session, as the menu's row says it. */
export interface LinkPeerRow {
  name: string
  /** What the row says at its right edge. */
  stands: string
}

/**
 * The session's other programs, a row each. Link counts its peers and names
 * none; a program that sends a channel names itself there. So the named ones
 * come first, each once, and the rest of the count is one row.
 */
export function linkPeerRows(peers: number, named: readonly string[]): LinkPeerRow[] {
  const names = [...new Set(named)]
  const rows = names.map((name) => ({ name, stands: 'Connected' }))
  const others = Math.max(0, peers - names.length)
  if (others > 0) {
    const programs = others === 1 ? 'program' : 'programs'
    rows.push({ name: names.length > 0 ? `${others} other ${programs}` : `${others} ${programs}`, stands: 'In time' })
  }
  return rows
}

/** What the Link Audio row says at its right edge: nothing while it does what its tick says. */
export function linkAudioStands(audio: LinkAudioState): string {
  switch (audio) {
    case 'off':
    case 'open':
      return ''
    case 'closed':
      return 'Stopped'
    case 'waiting':
    case 'connecting':
      return 'Waiting'
  }
}

/**
 * What the tempo is and where it is set. Nothing on screen holds the tempo,
 * so the Link cell, which is about it, says it.
 */
export function tempoLine(bpm: number, isMac: boolean = isMacPlatform()): string {
  const find = formatShortcutKeys(shortcutKeys('overlay.palette'), isMac)
  return `The tempo is ${bpmLabel(bpm)} bpm. Find (${find}) sets it, typed as "tempo 96", and so does the agent`
}

/** What Link is doing, by where it stands. */
function linkStands(link: LinkCell): string {
  switch (link.status) {
    case 'absent':
      return 'Ableton Link keeps the tempo and the bar in time with other Link apps on your network. It runs in the desktop app: a browser tab cannot reach the network Link uses'
    case 'unavailable':
      return 'Ableton Link needs the desktop app\'s plug-in host, built with Link. Build it with npm run desktop:host'
    case 'off':
      return 'Ableton Link is off. Click to keep the tempo and the bar in time with other Link apps on your network'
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

/** What the Link cell says when it is pointed at: what Link is doing, and with a tempo handed over, what the tempo is. */
export function linkTitle(link: LinkCell, bpm?: number): string {
  return bpm === undefined ? linkStands(link) : `${linkStands(link)}. ${tempoLine(bpm)}`
}

/** What the info view says of the Link cell: what the tooltip does, what being in a session changes, and the tempo. */
export function linkInfo(link: LinkCell, bpm?: number): string {
  return infoText(
    `${linkStands(link)}.`,
    link.status === 'on' &&
      'In a session a tempo set on either side is everyone\'s, and Play waits for the bar the others are on.',
    bpm !== undefined &&
      `${tempoLine(bpm)}, anywhere from ${MIN_BPM} to ${MAX_BPM}. Strokes keep their place in the piece when it changes, and play at the speed and pitch they always had.`,
  )
}

/** A length as the bar shows it: minutes and seconds as the ruler writes them, and to the hundredth where it is not whole. */
function lengthText(sec: number): string {
  return clockText(sec, Number.isInteger(Math.round(sec * 100) / 100) ? 0 : 2)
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

/** The record button while a voice plays the Keys and is not itself recorded: what it says in place of the above while it waits. */
export const RECORD_KEYS_TITLE = `Record what your voice plays onto the field (${shortcutKeys('transport.record')})`
/** What the info view adds to the record button then. */
export const RECORD_KEYS_INFO =
  'Your voice plays the Keys now (Voice, in the Play block), so the take is of what the instrument plays, where you sang it, and not of the microphone itself. Keep my voice too, in Sing, records the microphone again.'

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

/**
 * The transport's row of the top bar: Play, Stop, Loop and Record in one frame, the time, Keep with
 * what it keeps, and then what is seldom pressed, the long listen, the markers, the pass and Link.
 */
export default function Transport({
  transport,
  playhead,
  loopEnabled,
  onTransportChange,
  onLoopEnabledChange,
  recording,
  recordEnabled = false,
  recordsKeys = false,
  onRecordToggle,
  recordError = null,
  recordFault = null,
  onRecordErrorDismiss,
  onShowInput,
  keep,
  keepEnabled = false,
  onKeep,
  onKeepSourceChange,
  openWindow,
  follow,
  onFollowToggle,
  zoom,
  onZoomChange,
  pass,
  onPassChange,
  tape,
  markers,
  bpm,
  bars = FIELD_BARS,
  signature,
  link,
  onLinkToggle,
  linkMenu,
  menu = false,
}: TransportProps) {
  // On a remote Record waits for no audio engine: a recording is made on the main station.
  const recordOff = useSwitchedOff('recording')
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
  const loopSec = loopLengthAt(bpm ?? DEFAULT_BPM, bars)
  const loopLabel = signature ? `${bars} ${bars === 1 ? 'bar' : 'bars'}` : lengthText(loopSec)
  // One room for the length and for the drift in its place, as wide as the longer: nothing beside it moves when a hand takes the tape.
  const loopRoom = { minWidth: `${Math.max(DRIFT_FIGURES, loopLabel.length)}ch` }
  return (
    <div className="al-topbar__cells al-transport" role="group" aria-label="Transport">
      <Frame name="Play" menu={menu} className="al-transport__play">
        <PlainAction
          onClick={(event) => {
            if (tape?.answered(event)) return
            onTransportChange(playing ? 'paused' : 'playing')
          }}
          onPointerDown={tape?.onPointerDown}
          onPointerMove={tape?.onPointerMove}
          onPointerUp={tape?.onPointerUp}
          onPointerCancel={tape?.onPointerUp}
          onLostPointerCapture={tape?.onPointerUp}
          on={playing}
          className={`relative ${tape ? 'touch-none' : ''}`}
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
          icon={
            <>
              {drifting && (
                <span
                  className="al-tape"
                  style={{ '--al-tape-reach': tapeReach(tape.speed) } as CSSProperties}
                  aria-hidden="true"
                />
              )}
              {playing ? (
                <svg viewBox="0 0 10 10" className="size-3" aria-hidden="true">
                  <rect x="1.5" y="1" width="2.5" height="8" fill="currentColor" />
                  <rect x="6" y="1" width="2.5" height="8" fill="currentColor" />
                </svg>
              ) : (
                <svg viewBox="0 0 10 10" className="size-3" aria-hidden="true">
                  <path d="M2 1 L9 5 L2 9 Z" fill="currentColor" />
                </svg>
              )}
            </>
          }
        />
        <PlainAction
          onClick={() => onTransportChange('stopped')}
          data-testid="transport-stop"
          // With nothing to stop it is quiet: a press still sends the playhead home.
          data-usual={transport === 'stopped' || undefined}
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
          icon={
            <svg viewBox="0 0 10 10" className="size-3" aria-hidden="true">
              <rect x="1.5" y="1.5" width="7" height="7" fill="currentColor" />
            </svg>
          }
        />
        <PlainAction
          onClick={() => onLoopEnabledChange(!loopEnabled)}
          on={loopEnabled}
          aria-pressed={loopEnabled}
          aria-label="Loop"
          data-testid="transport-loop"
          title={`Loop (${shortcutLabel('loop.toggle')})`}
          {...infoProps(
            'Loop',
            infoText(
              `Starts the piece over each time playing reaches its end, at ${lengthText(loopSec)}: the brace on the ruler is lit while it is on. Off, the piece plays once and stops there.`,
              'With the loop brace around a part of the piece, the loop comes round on that part alone, and off, the piece plays through whole.',
              keyLine('loop.toggle'),
              'With a stroke or a part of one selected, the key puts the brace around it and switches the loop on.',
            ),
          )}
          icon={
            <svg viewBox="0 0 12 10" className="h-3 w-3.5" aria-hidden="true" fill="none" stroke="currentColor" strokeWidth="1.25">
              <path d="M2.5 6.5 V4 a1.5 1.5 0 0 1 1.5 -1.5 H9.5 M8 1 L9.5 2.5 L8 4" />
              <path d="M9.5 3.5 V6 a1.5 1.5 0 0 1 -1.5 1.5 H2.5 M4 9 L2.5 7.5 L4 6" />
            </svg>
          }
        >
          {menu ? undefined : <span data-rank={TOP_BAR_RANKS.words}>Loop</span>}
        </PlainAction>
        {recording !== undefined && (
          <PlainAction
            onClick={onRecordToggle}
            disabled={!recordEnabled || recording === 'arming' || recording === 'finishing'}
            ref={recordRef}
            className={`al-record ${takingPlace ? 'al-record--on' : ''} ${refused ? 'al-record--refused' : ''}`}
            aria-pressed={takingPlace}
            aria-label="Record"
            data-testid="transport-record"
            data-lead=""
            data-recording={recording}
            data-refused={refused ? '' : undefined}
            title={
              recordOff
                ? recordOff.text
                : refused
                  ? `${recordHeading}: ${recordError}`
                  : recordsKeys && recording === 'idle'
                    ? RECORD_KEYS_TITLE
                    : RECORD_TITLES[recording]
            }
            {...infoProps(
              'Record',
              infoText(
                recordEnabled
                  ? RECORD_INFO[recording]
                  : (recordOff?.info ??
                      'Waits for the audio engine: until it runs there is nothing to record with. After that it records the live input onto the field.'),
                recordEnabled && recordsKeys && RECORD_KEYS_INFO,
                refused && `${cutShort ? 'The last take was cut short.' : 'The last press did not record.'} ${recordError}`,
                recordEnabled && (recording === 'idle' || recording === 'recording') && keyLine('transport.record'),
              ),
            )}
            icon={
              // A ring that is filled while a take runs, and half filled while one is asked for or is arriving.
              <svg viewBox="0 0 12 12" className="size-3" aria-hidden="true">
                <circle cx="6" cy="6" r="4.75" fill="none" stroke="currentColor" strokeWidth="1.5" />
                {recording !== 'idle' && <circle cx="6" cy="6" r={recording === 'recording' ? 4.75 : 2} fill="currentColor" />}
              </svg>
            }
          >
            {menu ? undefined : <span data-rank={TOP_BAR_RANKS.words}>Record</span>}
          </PlainAction>
        )}
      </Frame>
      {recording !== undefined && refused && (
        <RecordNote
          buttonRef={recordRef}
          heading={recordHeading}
          text={recordError}
          onShowInput={recordFault === 'input' ? onShowInput : undefined}
          onDismiss={shutNote}
        />
      )}
      {follow !== undefined && <FollowCell follow={follow} onToggle={onFollowToggle} />}
      <div className="al-gap al-time" role="group" aria-label="Playhead">
        <span
          className="al-time__at"
          data-testid="playhead-readout"
          {...infoProps(
            'Playhead',
            signature
              ? 'Where the playhead is, as bar, beat and sixteenth from the start of the piece, and after it how many bars the piece is. A click on the ruler or the open field puts the playhead there.'
              : 'Where the playhead is, in minutes and seconds from the start of the piece, and after it how long the piece is. A click on the ruler or the open field puts the playhead there.',
          )}
        >
          {signature ? (
            <PlayheadBars playhead={playhead} bpm={bpm ?? DEFAULT_BPM} bars={bars} signature={signature} />
          ) : (
            <PlayheadClock playhead={playhead} loopSec={loopSec} />
          )}
          <span className="al-time__of">
            {'/ '}
            {drifting ? (
              <span
                className={tape.locked ? '' : 'al-time__drift'}
                style={loopRoom}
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
            ) : (
              <span style={tape ? loopRoom : undefined}>{loopLabel}</span>
            )}
          </span>
        </span>
      </div>
      {keep !== undefined && (
        <Keeping
          menu={menu}
          longListen={
            openWindow && (
              <OpenWindowCell enabled={keepEnabled} tools={openWindow} plain word={!menu} rank={TOP_BAR_RANKS.longListen} />
            )
          }
        >
          <KeepButton keep={keep} enabled={keepEnabled} onKeep={onKeep} worded={!menu} />
          {/* The list stands apart from the sign there, so it says what it is a list for. */}
          {menu && (
            <span className="al-transport__source-name" aria-hidden="true">
              Keep
            </span>
          )}
          <Dropdown
            label="Keep from"
            value={keep.source}
            disabled={!onKeepSourceChange || keep.state === 'keeping'}
            onChange={(event) => onKeepSourceChange?.(event.target.value as KeepSource)}
            className="al-transport__source"
            data-rank={TOP_BAR_RANKS.keepSource}
            data-testid="transport-keep-source"
            data-usual={keep.source === 'played' || undefined}
            title={`What Keep listens to. ${KEEP_SOURCE_HINTS[keep.source]}`}
            {...infoProps(
              'Keep from',
              infoText(
                `What Keep listens to, ${KEEP_SOURCE_ROWS[keep.source]} now. ${KEEP_SOURCE_HINTS[keep.source]}`,
                keep.state === 'keeping' && 'Held while a section is being kept.',
              ),
            )}
          >
            {KEEP_SOURCES.map((source) => (
              <option key={source} value={source} title={KEEP_SOURCE_HINTS[source]}>
                {KEEP_SOURCE_ROWS[source]}
              </option>
            ))}
          </Dropdown>
        </Keeping>
      )}
      {markers && (
        <BarGroup low name="Marker" bare={menu} className="al-gap al-says-itself" data-rank={TOP_BAR_RANKS.markers}>
          <PlainAction
            onClick={markers.onPrevious}
            disabled={markers.count === 0}
            aria-label="Previous marker"
            data-testid="marker-previous"
            data-map-target="marker.previous"
            title={`Send the playhead to the marker before it, or to the start (${shortcutLabel('marker.previous')})`}
            {...infoProps(
              'Previous marker',
              infoText(
                markers.count === 0
                  ? 'Sends the playhead to the marker before it. There are no markers yet: the flag at the left of the lane under the ruler sets one.'
                  : 'Sends the playhead to the marker before it, and to the start when there is none. Playing, it carries on from there; just after a marker it goes to the one before that.',
                keyLine('marker.previous'),
              ),
            )}
            icon={
              <svg viewBox="0 0 10 10" className="size-2.5" aria-hidden="true">
                <path d="M1.5 1 V9" fill="none" stroke="currentColor" strokeWidth="1.25" />
                <path d="M9 1 L3.5 5 L9 9 Z" fill="currentColor" />
              </svg>
            }
          />
          <PlainAction
            onClick={markers.onNext}
            disabled={markers.count === 0}
            aria-label="Next marker"
            data-testid="marker-next"
            data-map-target="marker.next"
            title={`Send the playhead to the next marker (${shortcutLabel('marker.next')})`}
            {...infoProps(
              'Next marker',
              infoText(
                markers.count === 0
                  ? 'Sends the playhead to the next marker. There are no markers yet: the flag at the left of the lane under the ruler sets one.'
                  : 'Sends the playhead to the next marker along the timeline. Playing, it carries on from there. After the last marker it stays where it is.',
                keyLine('marker.next'),
              ),
            )}
            icon={
              <svg viewBox="0 0 10 10" className="size-2.5" aria-hidden="true">
                <path d="M1 1 L6.5 5 L1 9 Z" fill="currentColor" />
                <path d="M8.5 1 V9" fill="none" stroke="currentColor" strokeWidth="1.25" />
              </svg>
            }
          />
        </BarGroup>
      )}
      {pass !== undefined && onPassChange && (
        // The one group that keeps its name wherever it stands: a count says nothing by itself.
        <BarGroup low name="Pass" className="al-gap" data-rank={TOP_BAR_RANKS.pass}>
          <Joined className="al-quiet-group">
            <PlainAction
              onClick={() => onPassChange(pass - 1)}
              disabled={pass <= 0}
              aria-label="Previous pass"
              data-testid="pass-back"
              {...infoProps(
                'Previous pass',
                pass <= 0
                  ? 'This is the first pass of the loop: there is none before it.'
                  : 'Goes back a pass of the loop, to hear what it had: the strokes left to chance that sounded on it, and where the chords had drifted to.',
              )}
              title="Go back a pass: hear what it had"
              icon={<span aria-hidden="true">−</span>}
            />
            <PlainAction
              onClick={() => onPassChange(0)}
              className="al-transport__count font-mono"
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
              {pass + 1}
            </PlainAction>
            <PlainAction
              onClick={() => onPassChange(pass + 1)}
              aria-label="Next pass"
              data-testid="pass-forward"
              {...infoProps(
                'Next pass',
                'Goes on a pass of the loop, to hear what it will have: the strokes left to chance that sound on it, and where the chords will have drifted to.',
              )}
              title="Go on a pass: hear what it will have"
              icon={<span aria-hidden="true">+</span>}
            />
          </Joined>
        </BarGroup>
      )}
      {/* What keeps the piece in time with others, after where it is. The tempo has no cell: this one says what it is. */}
      {link !== undefined && (
        <BarGroup
          low
          name="In time with"
          bare={menu}
          className="al-gap al-says-itself"
          // Where Link cannot run nothing can be pressed here: it is the first to go behind More, with the markers.
          data-rank={linkable ? TOP_BAR_RANKS.link : TOP_BAR_RANKS.markers}
        >
          <Joined>
            <Tick
              on={link.status === 'on'}
              onChange={() => onLinkToggle?.()}
              disabled={!linkable}
              className="al-transport__link"
              aria-label="Ableton Link"
              data-testid="transport-link"
              data-link={link.status}
              data-peers={link.peers}
              title={linkTitle(link, bpm)}
              {...infoProps('Ableton Link', linkInfo(link, bpm))}
            >
              {linkLabel(link)}
            </Tick>
            <LinkMenuCell link={link} menu={linkable ? linkMenu : undefined} />
          </Joined>
        </BarGroup>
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
      data-view-switch=""
      data-rank={TOOL_RANKS.follow}
      data-follow={follow}
      title={followTitle(follow)}
      {...infoProps('Follow', infoText(FOLLOW_INFO[follow], keyLine('view.follow')))}
    >
      <svg viewBox="0 0 12 10" className="h-2.5 w-3" aria-hidden="true" fill="none" stroke="currentColor" strokeWidth="1.25">
        <path d="M1 5 H7 M4.5 2.5 L7 5 L4.5 7.5" />
        <path d="M10 1 V9" />
      </svg>
      {/* Over the field the sign has its word beside it where there is room for it, and behind More. */}
      <span className="al-more-word">Follow</span>
    </button>
  )
}

/** How far the timeline is zoomed in, and the two cells that step it: beside Follow, since both are about what of the piece is in view. */
export function ZoomCells({
  zoom: zoomed,
  onZoomChange,
  bars = FIELD_BARS,
  lead = true,
}: {
  zoom: ReadableValue<number>
  onZoomChange: (zoom: number) => void
  bars?: number
  /** They start a group of their own; beside Follow they are part of its group. */
  lead?: boolean
}) {
  const zoom = useValue(zoomed)
  // How far in the zoom goes: a sixteenth of the piece, and in a long one on to a single bar.
  const mostZoom = zoomMax(bars)
  return (
    // The three are one control, in one edge: they go behind More together.
    <div className="al-joined flex shrink-0 items-stretch" data-rank={TOOL_RANKS.zoom}>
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
    </div>
  )
}

/**
 * The keep button. It listens for how much there is to keep itself: the
 * buffer counts on many times a second while something is played, and this
 * alone is rendered again for it.
 */
function KeepButton({
  keep: shown,
  enabled,
  onKeep,
  worded,
}: {
  keep: KeepShown
  enabled: boolean
  onKeep?: () => void
  /** It says Keep beside its sign. */
  worded: boolean
}) {
  const keep: KeepStatus = { state: shown.state, source: shown.source, heldSec: useValue(shown.heldSec) }
  // On a remote there is nothing to keep here: what was played was played on the main station.
  const keepOff = useSwitchedOff('keep')
  return (
    <PlainAction
      onClick={onKeep}
      disabled={!enabled || keep.state === 'keeping'}
      on={keep.state === 'keeping'}
      className="al-gap al-transport__keep"
      data-rank={TOP_BAR_RANKS.keep}
      aria-label="Keep what was just played"
      data-testid="transport-keep"
      data-lead=""
      data-keep={keep.state}
      data-held={keep.heldSec > 0}
      title={keepOff ? keepOff.text : keepTitle(keep)}
      {...infoProps('Keep', keepOff ? keepOff.info : keepInfo(keep, enabled))}
      icon={
        // Corners round a dot: what just sounded, taken hold of.
        <svg viewBox="0 0 12 10" className="h-2.5 w-3" aria-hidden="true" fill="none" stroke="currentColor" strokeWidth="1.25">
          <path d="M1 3.5 V1 H3.5 M8.5 1 H11 V3.5 M11 6.5 V9 H8.5 M3.5 9 H1 V6.5" />
          <circle cx="6" cy="5" r="1.5" fill="currentColor" stroke="none" />
        </svg>
      }
    >
      {worded ? 'Keep' : undefined}
    </PlainAction>
  )
}

/** Controls in one frame, a rule between them; in a small screen's menu they are the bar's own cells, one by one. */
function Frame({ name, menu, className, children }: { name: string; menu: boolean; className: string; children: ReactNode }) {
  return menu ? (
    <BarGroup low bare name={name} className="al-transport__loose">
      {children}
    </BarGroup>
  ) : (
    <Joined role="group" aria-label={name} className={`al-gap ${className}`}>
      {children}
    </Joined>
  )
}

/**
 * Keep, what it keeps, and the long listen. Each goes behind More on its own, so each is a cell of the
 * row; that Keep and its picker are one control is drawn under the pointer (`look/top.css`).
 */
function Keeping({ menu, longListen, children }: { menu: boolean; longListen: ReactNode; children: ReactNode }) {
  return menu ? (
    <BarGroup low bare name="Keep" className="al-transport__loose">
      {children}
      {longListen}
    </BarGroup>
  ) : (
    <div className="contents" role="group" aria-label="Keep">
      <div className="contents al-quiet-group">{children}</div>
      {longListen}
    </div>
  )
}

const readoutOf = (sec: number) => clockText(sec, 2)

/** Writes over what an element says without making a new text node of it, and only what has changed. */
function write(el: HTMLElement, text: string): void {
  const node = el.firstChild
  if (!node) el.textContent = text
  else if (node.nodeValue !== text) node.nodeValue = text
}

/**
 * The time, large: `read` says where the playhead is as two parts, what is read at a glance and the
 * finest figures after it, which are quieter. It changes with every hundredth while the transport plays,
 * so it is written to the page as the playhead moves, with no render, into a cell that is as wide as its
 * figures (`widest`) and is laid out by itself: counting on lays out nothing else in the bar, and the
 * first part is written only when it has moved on.
 */
function Ticking({
  playhead,
  read,
  widest,
  testId,
}: {
  playhead: PlayheadStore
  read: (sec: number) => readonly [string, string]
  /** The most the cell ever says, with a nought for each figure: every figure of the bar's type is as wide as one. */
  widest: string
  testId?: string
}) {
  const cellRef = useRef<HTMLSpanElement>(null)
  const wholeRef = useRef<HTMLSpanElement>(null)
  const restRef = useRef<HTMLSpanElement>(null)
  useLayoutEffect(() => {
    const cell = cellRef.current
    const whole = wholeRef.current
    const rest = restRef.current
    if (!cell || !whole || !rest) return
    let room = widest.length
    cell.dataset.figures = widest
    const move = () => {
      const [first, last] = read(playhead.get())
      // A playhead past what the cell was made for: a figure more, and the cell with it.
      if (first.length + last.length > room) {
        room = first.length + last.length
        cell.dataset.figures = `${first}${last}`.replace(/\d/g, '0')
      }
      write(whole, first)
      write(rest, last)
    }
    move()
    return playhead.subscribe(move)
  }, [playhead, read, widest])
  return (
    <span ref={cellRef} className="al-ticking al-time__now" data-testid={testId}>
      <span>
        <span ref={wholeRef} />
        <span ref={restRef} className="al-time__rest" />
      </span>
    </span>
  )
}

/** The playhead as minutes and seconds, in a cell as wide as the end of the loop is written. */
function PlayheadClock({ playhead, loopSec }: { playhead: PlayheadStore; loopSec: number }) {
  return <Ticking playhead={playhead} read={clockParts} widest={readoutOf(loopSec).replace(/\d/g, '0')} />
}

function clockParts(sec: number): readonly [string, string] {
  const text = readoutOf(sec)
  return [text.slice(0, -3), text.slice(-3)]
}

/** How fine a place the playhead is kept to after it is put somewhere, in seconds (`use-clip-transport.ts`). */
const PLAYHEAD_GRAIN_SEC = 0.01

function PlayheadBars({ playhead, bpm, bars, signature }: { playhead: PlayheadStore; bpm: number; bars: number; signature: TimeSignature }) {
  const { beats, unit } = signature
  const read = useCallback(
    (sec: number): readonly [string, string] => {
      const beatSec = beatSecAt(bpm)
      // The playhead is kept to a hundredth of a second, which at most tempos is no whole part of a beat: half
      // of that is added, so a playhead put on a line reads as on it and not as a sixteenth before.
      // Never past the last sixteenth of the piece: there is no bar after its last.
      const at = Math.min(sec + PLAYHEAD_GRAIN_SEC / 2, Math.max(0, bars * barBeatsOf({ beats, unit }) * beatSec - 1e-6))
      const text = barPlaceLabel(at / beatSec, { beats, unit })
      const cut = text.lastIndexOf('.')
      return [text.slice(0, cut), text.slice(cut)]
    },
    [bpm, bars, beats, unit],
  )
  // The widest the place is ever written: the last sixteenth of the last bar.
  return <Ticking playhead={playhead} read={read} widest={`${bars}.${beats}.4`.replace(/\d/g, '0')} testId="playhead-bars" />
}

const LINK_MENU_INFO =
  'Opens Link\'s menu: whether Play and Stop are shared with the session, whether the master is sent to it as audio, the programs in it, and the way to the rest of Link in the settings.'

/**
 * The arrow beside the Link cell and the menu under it:
 * lit with the cell while Link is on, and a button of its own in the
 * cell's frame, so a press on Link still joins and leaves the session. Where Link cannot run the arrow
 * is there and does nothing, like the cell.
 */
function LinkMenuCell({ link, menu }: { link: LinkCell; menu: LinkMenu | undefined }) {
  const [open, setOpen] = useState(false)
  // Link gone (its host went away) takes the menu with it. Left open underneath, it would come
  // up by itself when Link is back, and take the keys from whatever had them.
  const there = menu !== undefined
  useEffect(() => {
    if (!there) setOpen(false)
  }, [there])
  const on = link.status === 'on'
  const peers = menu && on ? linkPeerRows(link.peers, menu.named) : []
  const audioOn = menu !== undefined && menu.audio !== 'off'
  const audioStands = menu ? linkAudioStands(menu.audio) : ''
  const whenOn = on ? '' : ' It takes effect once Link is on.'
  return (
    <HeaderPanel
      open={open && menu !== undefined}
      onOpenChange={setOpen}
      label={<ChevronDown />}
      title={menu ? 'Link: start and stop, audio, who is in the session' : linkTitle(link)}
      plain
      lit={on}
      disabled={menu === undefined}
      name="Ableton Link"
      width={260}
      testId="transport-link-menu"
      cellProps={{ 'aria-label': 'Link menu' }}
      info={infoProps('Link menu', LINK_MENU_INFO)}
    >
      {menu && (
        <PanelMenu>
          <li>
            <PanelLine
              onClick={() => menu.onStartStopSyncChange(!menu.startStopSync)}
              tick={menu.startStopSync}
              aria-pressed={menu.startStopSync}
              title={`Play and Stop here start and stop other Link apps that have Start Stop Sync on too, and theirs start and stop this.${whenOn}`}
              data-testid="link-menu-start-stop"
              data-autofocus
              {...infoProps(
                'Link Start Stop Sync',
                infoText(
                  'Play and Stop here start and stop other Link apps that have Start Stop Sync on, and theirs start and stop this.',
                  !on && 'It takes effect once Link is on: the Link cell beside the arrow.',
                ),
              )}
            >
              Link Start Stop Sync
            </PanelLine>
          </li>
          <li>
            <PanelLine
              onClick={() => menu.onAudioChange(menu.audio === 'off')}
              tick={audioOn}
              aside={audioStands === '' ? undefined : audioStands}
              aria-pressed={audioOn}
              title={
                menu.audioError ??
                `Link Audio: the master goes to the session as a channel named Main, on the beat, for another Link program to monitor or record.${on ? '' : ' It sends once Link is on.'}`
              }
              data-testid="link-menu-audio"
              data-audio={menu.audio}
              {...infoProps(
                'Link Audio',
                infoText(
                  'The master goes to the Link session as a channel named Main, on the beat, for another Link program to monitor or record.',
                  menu.audioError !== null && `It is not sending: ${menu.audioError}`,
                  !on && 'It sends once Link is on: the Link cell beside the arrow.',
                ),
              )}
            >
              Link Audio
            </PanelLine>
          </li>
          {peers.map((peer) => (
            <li key={peer.name} className="al-panel__line" data-testid="link-menu-peer">
              <PanelTick on={false} />
              <span className="al-panel__words">{peer.name}</span>
              <span className="al-panel__aside">{peer.stands}</span>
            </li>
          ))}
          <li className="al-panel__apart">
            <PanelLine
              onClick={() => {
                setOpen(false)
                menu.onConfigure()
              }}
              tick={false}
              title="Opens the settings at Link, where the rest of it is"
              data-testid="link-menu-configure"
              {...infoProps(
                'Configure Link',
                'Opens the settings at their Link section, where the rest of Link is: its two switches again, and where audio from the session comes in.',
              )}
            >
              Configure Link…
            </PanelLine>
          </li>
        </PanelMenu>
      )}
    </HeaderPanel>
  )
}
