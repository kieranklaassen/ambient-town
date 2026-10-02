import { infoProps, infoText } from '@kieranklaassen/live-mix/react'

import { keyLine } from './info-keys'
import { formatShortcutKeys, isMacPlatform, shortcutKeys, shortcutLabel } from './keymap'
import { LOOP_LENGTH_SEC } from './timeline-model'
import { ZOOM_MAX, ZOOM_MIN, stepZoom, zoomLabel, type FollowState } from './timeline-view'
import type { RecordingState } from './use-live-recording'

export type TransportState = 'stopped' | 'playing' | 'paused'

interface TransportProps {
  transport: TransportState
  playheadSec: number
  loopEnabled: boolean
  onTransportChange: (next: TransportState) => void
  onLoopEnabledChange: (enabled: boolean) => void
  /** Recording the live input; left out, the bar has no record button. */
  recording?: RecordingState
  /** Audio has started, so there is something to record with. */
  recordEnabled?: boolean
  onRecordToggle?: () => void
  /** Whether the timeline keeps the playhead in view; left out, the bar has no follow button. */
  follow?: FollowState
  onFollowToggle?: () => void
  /** How far the timeline is zoomed in; left out, the bar has no zoom. */
  zoom?: number
  onZoomChange?: (zoom: number) => void
}

/** What the record button says it will do, by where the recording stands. */
export const RECORD_TITLES: Record<RecordingState, string> = {
  idle: `Record the live input onto the field (${shortcutKeys('transport.record')})`,
  arming: 'Opening the input…',
  recording: `Stop recording; the loop plays on (${shortcutKeys('transport.record')})`,
  finishing: 'Finishing the take…',
}

/** What the info view says the record button does, by where the recording stands. */
const RECORD_INFO: Record<RecordingState, string> = {
  idle: 'Records the live input onto the field: it opens the input if needed and starts the loop if it is not playing. Each time the loop comes round, what was played lands as a stroke and the next layer starts on the rows below.',
  arming: 'Opening the live input. Recording starts as soon as it is open.',
  recording: 'Stops recording here and lays the take in progress on the field as a stroke. The loop plays on with it.',
  finishing: 'The last of the take is arriving. It lands on the field as a stroke in a moment.',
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
  playheadSec,
  loopEnabled,
  onTransportChange,
  onLoopEnabledChange,
  recording,
  recordEnabled = false,
  onRecordToggle,
  follow,
  onFollowToggle,
  zoom,
  onZoomChange,
}: TransportProps) {
  const playing = transport === 'playing'
  const takingPlace = recording === 'recording' || recording === 'finishing'
  return (
    <div className="flex items-stretch" role="group" aria-label="Transport">
      <button
        type="button"
        onClick={() => onTransportChange(playing ? 'paused' : 'playing')}
        className={`al-cell w-10 ${playing ? 'al-cell--on' : ''}`}
        data-testid="transport-play-pause"
        aria-label={playing ? 'Pause' : 'Play'}
        title={playing ? 'Pause where it is (Shift+Space)' : 'Play from the playhead (Space)'}
        {...infoProps(
          playing ? 'Pause' : 'Play',
          playing
            ? infoText(
                'Stops the sound and leaves the playhead where it is, so Play carries on from there.',
                keyLine('transport.continue'),
              )
            : transport === 'paused'
              ? infoText(
                  'Carries on from where it was paused. Space starts from where the playhead was last put instead.',
                  keyLine('transport.continue'),
                )
              : infoText(
                  'Plays the field from the playhead. To start somewhere else, click the ruler or the open field first.',
                  keyLine('transport.spaceStop'),
                ),
        )}
      >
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
          className={`al-cell al-record w-10 ${takingPlace ? 'al-record--on' : ''}`}
          aria-pressed={takingPlace}
          aria-label="Record"
          data-testid="transport-record"
          data-recording={recording}
          title={RECORD_TITLES[recording]}
          {...infoProps(
            'Record',
            infoText(
              recordEnabled
                ? RECORD_INFO[recording]
                : 'Waits for the audio engine: until it runs there is nothing to record with. After that it records the live input onto the field.',
              recordEnabled && (recording === 'idle' || recording === 'recording') && keyLine('transport.record'),
            ),
          )}
        >
          <svg viewBox="0 0 10 10" className="size-2.5" aria-hidden="true">
            <circle cx="5" cy="5" r="3.5" fill="currentColor" />
          </svg>
        </button>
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
            `Starts the field over each time playing reaches the end of its ${LOOP_LENGTH_SEC} seconds. Off, the field plays once and stops there.`,
            keyLine('loop.toggle'),
          ),
        )}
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
          {...infoProps('Follow', infoText(FOLLOW_INFO[follow], keyLine('view.follow')))}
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
        {...infoProps(
          'Playhead',
          'Where the playhead is, in seconds from the start of the loop, and after the slash how long the loop is. A click on the ruler or the open field puts the playhead there.',
        )}
      >
        <span className="text-al-control-value">{playheadSec.toFixed(2).padStart(5, '0')}</span>
        <span className="px-1 text-al-dim">/</span>
        {LOOP_LENGTH_SEC}s
      </span>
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
                `How far the timeline is zoomed in: 1× fits the whole loop in the pane, and it goes up to ${ZOOM_MAX}×.${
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
            onClick={() => onZoomChange(stepZoom(zoom, 1))}
            disabled={zoom >= ZOOM_MAX}
            className="al-cell w-5"
            aria-label="Zoom in"
            data-testid="zoom-in"
            title="Zoom the timeline in (+)"
            {...infoProps(
              'Zoom in',
              infoText(
                zoom >= ZOOM_MAX
                  ? `Zoomed in as far as it goes, ${ZOOM_MAX}×.`
                  : `Zooms the timeline in one step, to twice the size, up to ${ZOOM_MAX}×. With Follow on, the view keeps the playhead in sight.`,
                keyLine('view.zoomIn'),
              ),
            )}
          >
            +
          </button>
        </>
      )}
    </div>
  )
}
