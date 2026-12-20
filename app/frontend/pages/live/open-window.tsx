import { useState } from 'react'

import { infoProps, infoText } from '@kieranklaassen/live-mix/react'

import { WINDOW_MOMENTS_MAX, WINDOW_MOMENT_MAX_SEC, WINDOW_STAND_OUT_DB } from '@/audio/window-listen'
import HeaderPanel from './header-panel'
import {
  CloseSign,
  PanelAction,
  PanelActionRow,
  PanelGroup,
  PanelHeading,
  PanelItem,
  PanelList,
  PanelRow,
  PanelStatus,
  PanelSwitch,
  PanelTitle,
} from './panel-parts'
import { NUMBER_DRAG_INFO } from './number-drag'
import { secondsShort } from './time-text'
import { clockTime, type WindowMomentRow } from './use-open-window'

/** The open window, as the page holds it and the header shows it. */
export interface OpenWindowTools {
  /** The live input is being listened to now. */
  listening: boolean
  /** When the listening began, by the clock; null while it is off. */
  sinceMs: number | null
  /** What stood out, oldest first. */
  moments: readonly WindowMomentRow[]
  /** How far above the room's steady level a sound must rise, in decibels. */
  standOut: number
  /** The moment being heard; null when none is. */
  hearing: number | null
  /** The input is being opened. */
  busy: boolean
  /** A Keep is landing. */
  keeping: boolean
  /** Why it did not open, or nothing was heard or kept; null when there is nothing to say. */
  note: string | null
  onListeningChange: (on: boolean) => void
  onStandOutChange: (db: number) => void
  onHear: (id: number) => void
  onKeep: (id: number) => void
  onDrop: (id: number) => void
  onToGrains: () => void
  onClear: () => void
}

/** The panel's width in px: a whole number of 20px cells. */
export const OPEN_WINDOW_WIDTH = 300

export const OPEN_WINDOW_INFO =
  `Leaves the live input listening for as long as it is on, and keeps only what stood out from the room's steady level: short moments, each with the time it happened. At most ${WINDOW_MOMENTS_MAX} moments of at most ${WINDOW_MOMENT_MAX_SEC} s are held; past that the one that stood out least is let go. Everything else it hears is let go as it passes. Nothing leaves this computer, and nothing is in the piece until a moment is kept.`
export const OPEN_WINDOW_SLEEP = 'A browser may put a tab in the background to sleep, and it then hears nothing: keep the tab in view, or use the Mac app, which suits long listening best.'

/** An open casement: the cell's sign. */
function WindowSign() {
  return (
    <svg viewBox="0 0 10 10" className="size-2.5" aria-hidden="true" fill="none" stroke="currentColor" strokeWidth="1">
      <rect x="1.5" y="1.5" width="7" height="7" />
      <path d="M5 1.5V8.5M1.5 5H8.5" />
    </svg>
  )
}

/**
 * The open window's cell in the header, beside Keep, and the panel under
 * it: the switch, how far a sound must stand out, and the moments it has
 * kept, each to hear, keep or let go. The cell is lit for as long as the
 * input is being listened to.
 */
export default function OpenWindowCell({
  enabled,
  tools,
  plain = false,
  word = false,
  rank,
}: {
  enabled: boolean
  tools: OpenWindowTools
  /** In a bar of named groups: a plain action of the kit, and with `word` it says what it is for beside its sign. */
  plain?: boolean
  word?: boolean
  /** When it goes behind the bar's More (`pro/bar-row.tsx`). */
  rank?: number
}) {
  const { listening, sinceMs, moments, standOut, hearing, busy, keeping, note, onListeningChange, onStandOutChange, onHear, onKeep, onDrop, onToGrains, onClear } = tools
  const [open, setOpen] = useState(false)
  const [draft, setDraft] = useState<string | null>(null)
  const count = moments.length
  return (
    <HeaderPanel
      open={open}
      onOpenChange={setOpen}
      label={<WindowSign />}
      word={word ? 'Long listen' : undefined}
      title={listening ? `The window is open: listening since ${clockTime(sinceMs ?? 0)}` : 'Open window: listen for a long while and keep what stood out'}
      cellClassName={plain ? 'al-quiet-press' : `w-5 ${listening ? 'al-cell--on' : ''}`}
      plain={plain}
      lit={listening}
      name="Open window"
      width={OPEN_WINDOW_WIDTH}
      testId="open-window"
      // Where the cell says Long listen, a reader hears that word first.
      cellProps={{ 'aria-label': `${word ? 'Long listen: the open window' : 'Open window'}${listening ? (word ? ', listening' : ': listening') : ''}`, 'data-listening': listening ? '' : undefined, 'data-rank': rank === undefined ? undefined : String(rank) }}
      info={infoProps(
        'Open window',
        infoText(
          listening
            ? `The window is open: the live input has been listened to since ${clockTime(sinceMs ?? 0)}, and ${count === 0 ? 'nothing has stood out yet' : `${count} ${count === 1 ? 'moment has' : 'moments have'} stood out`}. This cell stays lit for as long as it listens. A press shows the switch and the moments.`
            : 'Shows the open window: a switch that leaves the live input listening and keeps only what stood out from the room. It is off, and listens to nothing until it is switched on.',
          OPEN_WINDOW_SLEEP,
        ),
      )}
    >
      <PanelTitle>Long listen</PanelTitle>
      <PanelGroup>
        <PanelSwitch
          label={busy ? 'Opening the input' : listening ? `Listening since ${clockTime(sinceMs ?? 0)}` : 'Open the window'}
          on={listening}
          disabled={!enabled || busy}
          onClick={() => onListeningChange(!listening)}
          data-testid="open-window-switch"
          data-autofocus
          {...infoProps(
            listening ? 'Close the window' : 'Open the window',
            !enabled
              ? 'Waits for the audio engine: until it runs there is nothing to listen with.'
              : infoText(
                  listening ? 'It is listening to the live input now. A press stops it; the moments it kept stay.' : 'Starts listening to the live input, and opens it if it is off, as Record does: the browser may ask for the microphone. It listens only while this is on.',
                  OPEN_WINDOW_INFO,
                  OPEN_WINDOW_SLEEP,
                ),
          )}
        />
        <PanelRow label="Stand out by">
          <span className="al-panel__figure">
            <input
              type="number"
              min={WINDOW_STAND_OUT_DB.min}
              max={WINDOW_STAND_OUT_DB.max}
              step={WINDOW_STAND_OUT_DB.step}
              value={draft ?? String(standOut)}
              onChange={(event) => {
                const typed = event.target.valueAsNumber
                const fits = Number.isFinite(typed) && typed >= WINDOW_STAND_OUT_DB.min && typed <= WINDOW_STAND_OUT_DB.max
                setDraft(fits ? null : event.target.value)
                if (fits) onStandOutChange(typed)
              }}
              onBlur={() => setDraft(null)}
              className="al-field"
              aria-label="Stand out by"
              data-testid="open-window-stand-out"
              {...infoProps(
                'Stand out by',
                infoText(
                  'How far above the room’s steady level a sound must rise to be kept, in decibels. Lower keeps fainter things, and more of them; higher keeps only what is plainly louder than the room.',
                  `${WINDOW_STAND_OUT_DB.min} to ${WINDOW_STAND_OUT_DB.max} dB. The steady level is followed slowly, so a sound that stays becomes the room.`,
                  NUMBER_DRAG_INFO,
                ),
              )}
            />
            <span aria-hidden="true">dB</span>
          </span>
        </PanelRow>
        {note !== null && (
          <PanelStatus tone="error" role="status" data-testid="open-window-note">
            {note}
          </PanelStatus>
        )}
      </PanelGroup>
      <PanelGroup data-testid="open-window-moments">
        <PanelHeading>What stood out</PanelHeading>
        {count === 0 ? (
          <PanelStatus testId="open-window-empty">{listening ? 'Nothing has stood out yet' : 'No moments'}</PanelStatus>
        ) : (
          <PanelList long>
            {moments.map((moment) => (
              <PanelItem
                key={moment.id}
                name={<span data-testid="open-window-time">{clockTime(moment.atMs)}</span>}
                figures={[secondsShort(moment.durationSec), `+${Math.round(moment.byDb)} dB`]}
                words={infoProps('A moment', `Something stood out at ${clockTime(moment.atMs)} by the clock: ${secondsShort(moment.durationSec)} long, ${Math.round(moment.byDb)} dB above the room at its loudest.`)}
                data-testid="open-window-moment"
                data-moment={moment.id}
              >
                <PanelAction
                  tone="bare"
                  disabled={!enabled}
                  aria-pressed={hearing === moment.id}
                  aria-label={hearing === moment.id ? `Stop the moment of ${clockTime(moment.atMs)}` : `Hear the moment of ${clockTime(moment.atMs)}`}
                  onClick={() => onHear(moment.id)}
                  data-testid="open-window-hear"
                  {...infoProps('Hear the moment', hearing === moment.id ? 'It plays now, beside the piece. A press stops it.' : `Plays what stood out at ${clockTime(moment.atMs)}, beside the piece.`)}
                >
                  {hearing === moment.id ? 'Stop' : 'Play'}
                </PanelAction>
                <PanelAction
                  tone="bare"
                  disabled={!enabled || keeping}
                  aria-label={`Keep the moment of ${clockTime(moment.atMs)} as a take`}
                  onClick={() => onKeep(moment.id)}
                  data-testid="open-window-keep"
                  {...infoProps('Keep the moment', 'Makes this moment a take of its own, listed under Takes and put in hand as the brush. It then leaves this list. Nothing is laid on the field.')}
                >
                  Keep
                </PanelAction>
                <PanelAction
                  tone="bare"
                  className="al-panel__action--sign"
                  aria-label={`Let the moment of ${clockTime(moment.atMs)} go`}
                  onClick={() => onDrop(moment.id)}
                  data-testid="open-window-drop"
                  {...infoProps('Let the moment go', 'Takes this moment off the list for good. Nothing brings it back.')}
                >
                  <CloseSign />
                </PanelAction>
              </PanelItem>
            ))}
          </PanelList>
        )}
        <PanelActionRow>
          <PanelAction
            disabled={!enabled || keeping || count === 0}
            onClick={onToGrains}
            data-testid="open-window-to-grains"
            {...infoProps(
              'All to Grains',
              count === 0
                ? 'Waits for a moment to have stood out.'
                : 'Joins every moment, oldest first with a short gap between, into one take, and opens it in Grains in the Record panel, to play grains from or scrub. The list stays as it is.',
            )}
          >
            All to Grains
          </PanelAction>
          <PanelAction
            disabled={count === 0}
            onClick={onClear}
            data-testid="open-window-clear"
            {...infoProps('Clear', count === 0 ? 'There are no moments to let go.' : 'Lets every moment go for good. The window goes on listening if it is open.')}
          >
            Clear
          </PanelAction>
        </PanelActionRow>
      </PanelGroup>
      <PanelStatus testId="open-window-words">
        Nothing leaves this computer. A tab in the background may be put to sleep; the Mac app suits long listening best.
      </PanelStatus>
    </HeaderPanel>
  )
}
