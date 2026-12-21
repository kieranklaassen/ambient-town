import { useEffect, useRef, type PointerEvent as ReactPointerEvent, type ReactNode } from 'react'

import { SoundIcon, infoProps, infoText } from '@kieranklaassen/live-mix/react'

import { GENERATED_KIND_LABELS } from '@/audio/generated-sounds'

import { HAND_KINDS, type HandPick, type HandSound } from './focus-hand'
import { keyLine, keysLine } from './info-keys'
import { shortcutLabel } from './keymap'
import { PAINT_TOOLS, TOOL_HINTS, type PaintTool } from './paint-tools'
import { useSwitchedOff } from './use-station-notes'

// Focus mode's one bar: the hand, under the field. Play, then the five
// sounds there are to draw with and Any, which takes them in turn; Deal,
// Scatter and New, which change what is in the hand or throw it on the field;
// the three tools a finger needs, undo and redo, and the way out. Everything
// else of the app is one press on Leave away.
//
// Its rows are two cells of the module tall, so a finger finds every cell.
// On a screen too narrow for one row the sounds keep the first and the rest
// goes onto a second.

/** A slot of the hand as the bar draws it. */
export interface HandSlot {
  sound: HandSound | null
  held: boolean
  /** The colour its strokes have on the field, 1 … 6; null until it has been painted or picked. */
  colour: number | null
}

interface FocusStripProps {
  slots: readonly HandSlot[]
  pick: HandPick
  /** The slot the next stroke takes: the picked one, or the one Any has come to. */
  next: number | null
  /** A slot was pressed, or Any: it is the brush, and a slot's sound is heard. */
  onPick: (pick: HandPick) => void
  onHold: (slot: number, held: boolean) => void
  /** A slot's sound was taken hold of and carried off it: the field draws it from here, and takes it where it is let go. */
  onCarry: (slot: number, pointerId: number) => void
  /** The pointer that carried a slot's sound off was lifted or lost: whatever became of the sound, the carry is over. */
  onCarryEnd?: () => void
  /** The sound being auditioned, and the one asked for and still being read. */
  soundingId: number | null
  readingId: number | null
  playing: boolean
  onPlay: () => void
  onDeal: () => void
  onScatter: () => void
  onNew: () => void
  /** A new sound is being made: New waits for it. */
  making: boolean
  /**
   * Says a line over the field's edge, as `say` shows it. New says through it
   * why it makes nothing on a remote: the info view is put away in focus
   * mode, so the bar is where a switched-off cell says so.
   */
  onSay?: (line: string) => void
  tool: PaintTool
  onToolChange: (tool: PaintTool) => void
  canUndo: boolean
  canRedo: boolean
  onUndo: () => void
  onRedo: () => void
  onLeave: () => void
  /** What the bar has to say about the last press, over the field's edge; null says nothing. */
  say: string | null
  /** What the top bar would say (the audio waiting, an export): it has no top bar to say it in. */
  notes?: ReactNode
  /** The switch to focus mode's other bar (`perform-strip.tsx`), on this bar's top edge under the notes. */
  tab?: ReactNode
  /** A narrow screen: the tools are glyphs, and a slot shows its kind as an icon alone. */
  compact?: boolean
}

/** A finger or a pen held on a slot this long holds its sound. */
export const HOLD_PRESS_MS = 500
/** A pressed slot moved this far is being carried, not pressed. */
export const CARRY_PX = 8
/** How long after a lift the click that press makes may still come. */
export const PRESS_OVER_MS = 400

const FOCUS_TOOLS = PAINT_TOOLS.filter((entry) => entry.tool !== 'automate')

function Glyph({ children }: { children: ReactNode }) {
  return (
    <svg
      viewBox="0 0 12 10"
      className="h-2.5 w-3"
      aria-hidden="true"
      fill="none"
      stroke="currentColor"
      strokeWidth="1.25"
      strokeLinecap="square"
    >
      {children}
    </svg>
  )
}

/** A tool as a glyph, where the bar has no room for its name. A tool with none here shows its name. */
const TOOL_GLYPHS: Readonly<Record<string, ReactNode>> = {
  // An arrow, a brush laid at a slant, a rubber, and a line drawn over a box: a sound that is not there yet.
  select: <path d="M3 1V8.5L5 6.8L6.4 9.4L7.5 8.8L6.2 6.2H8.8Z" />,
  paint: <path d="M1.5 9L3 6L8.5 0.8L10.8 3L5.2 8.2Z M3 6L5.2 8.2" />,
  erase: <path d="M1.5 6.2L6 1.2L10.5 4.6L7 9H4Z M3.8 3.6L8.4 7.2" />,
  sketch: <path d="M1 8.5H11 M1.5 8.5V6 M10.5 8.5V4.5 M1.5 6L4.5 2.5L7.5 5L10.5 1.5" />,
}

interface Press {
  pointerId: number
  slot: number
  x: number
  y: number
  timer: ReturnType<typeof setTimeout> | null
  /** The press has done something already (held the slot, carried its sound): the click that follows it is not a pick. */
  spent: boolean
  /** It carried the slot's sound off. */
  carried: boolean
}

export default function FocusStrip({
  slots,
  pick,
  next,
  onPick,
  onHold,
  onCarry,
  onCarryEnd,
  soundingId,
  readingId,
  playing,
  onPlay,
  onDeal,
  onScatter,
  onNew,
  making,
  onSay,
  tool,
  onToolChange,
  canUndo,
  canRedo,
  onUndo,
  onRedo,
  onLeave,
  say,
  notes,
  tab,
  compact = false,
}: FocusStripProps) {
  // On a remote New makes nothing: a sound is made where the piece sounds.
  const newOff = useSwitchedOff('new')
  const pressRef = useRef<Press | null>(null)
  const slotsRef = useRef(slots)
  slotsRef.current = slots
  const onHoldRef = useRef(onHold)
  onHoldRef.current = onHold

  function clearTimer() {
    const press = pressRef.current
    if (press?.timer != null) clearTimeout(press.timer)
    if (press) press.timer = null
  }
  useEffect(() => clearTimer, [])

  function toggleHold(slot: number) {
    onHoldRef.current(slot, !slotsRef.current[slot]?.held)
  }

  function pressSlot(event: ReactPointerEvent<HTMLElement>, slot: number) {
    if (event.button !== 0 || !slots[slot]?.sound) return
    clearTimer()
    const press: Press = { pointerId: event.pointerId, slot, x: event.clientX, y: event.clientY, timer: null, spent: false, carried: false }
    // A mouse has its own way to hold (the cell beside the slot, Alt, the other button): only a finger or a pen waits.
    if (event.pointerType !== 'mouse') {
      press.timer = setTimeout(() => {
        press.timer = null
        if (pressRef.current !== press || press.spent) return
        press.spent = true
        toggleHold(slot)
      }, HOLD_PRESS_MS)
    }
    pressRef.current = press
    // A mouse moved fast is off the slot before it has gone far enough to carry: its moves still come here.
    try {
      event.currentTarget.setPointerCapture(event.pointerId)
    } catch {
      // No such pointer to hold (a press made by a script): the moves over the slot are enough.
    }
  }

  function moveSlot(event: ReactPointerEvent) {
    const press = pressRef.current
    if (!press || press.pointerId !== event.pointerId || press.spent) return
    if (Math.hypot(event.clientX - press.x, event.clientY - press.y) < CARRY_PX) return
    clearTimer()
    press.spent = true
    press.carried = true
    onCarry(press.slot, press.pointerId)
  }

  function liftSlot(event: ReactPointerEvent) {
    const press = pressRef.current
    if (!press || press.pointerId !== event.pointerId) return
    clearTimer()
    // The field hears of the lift first and takes the sound where it lands. A lift it could not hear (one that
    // came before it had begun to listen, after a flick) still ends the carry here.
    if (press.carried) onCarryEnd?.()
    // The click this press makes follows the lift at once, where there is one. After that the press is over:
    // left standing, it would take the next click or right click for its own.
    setTimeout(() => {
      if (pressRef.current === press) pressRef.current = null
    }, PRESS_OVER_MS)
  }

  function clickSlot(event: { altKey: boolean }, slot: number) {
    const press = pressRef.current
    pressRef.current = null
    if (press?.spent) return
    if (event.altKey) {
      toggleHold(slot)
      return
    }
    onPick(slot)
  }

  const nextSound = next === null ? null : (slots[next]?.sound ?? null)

  return (
    <div
      className="al-hand"
      data-testid="focus-strip"
      data-compact={compact ? '' : undefined}
      // As on the perform bar: Return held down is one press of the cell in focus, not the loop started and stopped,
      // a hand dealt or a throw taken back and thrown again for every repeat of the key. Undo and Redo step on
      // while it is held, as their keys do.
      onKeyDown={(event) => {
        const cell = (event.target as Element).closest('button')
        if (event.key === 'Enter' && event.repeat && cell !== null && cell.dataset.stepsOnHold === undefined) {
          event.preventDefault()
        }
      }}
      {...infoProps(
        'The hand',
        'Focus mode shows the field and this bar. The five cells in the middle are the hand: one sound of each kind, dealt by lot from the factory sounds and what has been made. Draw on the field and each stroke is a sound of the hand. Deal brings five others, Scatter throws the hand onto the field, and Leave brings the rest of the app back.',
      )}
    >
      {(say || notes || tab) && (
        <div className="al-hand__over">
          {say && (
            <p className="al-hand__say" role="status" data-testid="focus-say" {...infoProps('What just happened', 'Names the sound that was pressed, or says what Deal, Scatter and New did. It goes away by itself.')}>
              {say}
            </p>
          )}
          {(notes || tab) && (
            <div className="al-hand__notes">
              {notes}
              {tab}
            </div>
          )}
        </div>
      )}
      <div className="al-hand__group al-hand__sounds">
        <button
          type="button"
          onClick={onPlay}
          aria-pressed={playing}
          aria-label={playing ? 'Stop' : 'Play'}
          title={`${playing ? 'Stop' : 'Play the loop'} (${shortcutLabel('transport.spaceStop')})`}
          className={`al-cell al-hand__square ${playing ? 'al-cell--on' : ''}`}
          data-testid="focus-play"
          {...infoProps(
            playing ? 'Stop' : 'Play',
            infoText(
              playing
                ? 'Stops the loop, and the playhead goes back to where it started.'
                : 'Plays the loop from where the playhead was put. What is drawn while it plays is heard as the playhead comes to it.',
              keyLine('transport.spaceStop'),
            ),
          )}
        >
          <svg viewBox="0 0 10 10" className="size-2.5" aria-hidden="true" fill="currentColor">
            {playing ? <path d="M1.5 1.5H8.5V8.5H1.5Z" /> : <path d="M2 1L9 5L2 9Z" />}
          </svg>
        </button>
        {/* One choice of six: Any, or one of the five slots. */}
        <div className="al-hand__slots" role="radiogroup" aria-label="The hand">
          <button
            type="button"
            role="radio"
            aria-checked={pick === 'any'}
            onClick={() => onPick('any')}
            title={
              pick === 'any'
                ? 'Any is the brush: each stroke is the next sound of the hand. Press again to skip one'
                : 'Draw with the whole hand: each stroke is the next of its sounds'
            }
            className={`al-cell al-hand__square al-hand__gap ${pick === 'any' ? 'al-cell--on al-cell--here' : ''}`}
            data-testid="hand-any"
            {...infoProps(
              'Any',
              infoText(
                'Draws with the whole hand: each stroke is the next of its five sounds, in an order drawn by lot, and every sound has its turn before one comes round again. The slot that is next is marked along its top.',
                pick === 'any'
                  ? nextSound
                    ? `Next: ${nextSound.name}. A press here skips to the one after it.`
                    : 'The hand is empty, so there is nothing to draw with.'
                  : 'A press on one slot draws with that sound alone.',
              ),
            )}
          >
            Any
          </button>
          {HAND_KINDS.map((kind, slot) => {
            const { sound, held } = slots[slot] ?? { sound: null, held: false, colour: null }
            const colour = slots[slot]?.colour ?? null
            const label = GENERATED_KIND_LABELS[kind]
            const picked = pick === slot
            const reading = sound !== null && readingId === sound.id
            const sounding = sound !== null && soundingId === sound.id
            return (
              <div key={kind} className="al-hand__slot" data-held={held ? '' : undefined}>
                <button
                  type="button"
                  role="radio"
                  aria-checked={picked}
                  disabled={!sound}
                  onPointerDown={(event) => pressSlot(event, slot)}
                  onPointerMove={moveSlot}
                  onPointerUp={liftSlot}
                  onPointerCancel={liftSlot}
                  onClick={(event) => clickSlot(event, slot)}
                  onContextMenu={(event) => {
                    event.preventDefault()
                    const press = pressRef.current
                    // A finger held down long enough for the browser's own menu: the hold has been toggled, or is now.
                    if (press) {
                      if (press.spent) return
                      press.spent = true
                      clearTimer()
                    }
                    if (sound) toggleHold(slot)
                  }}
                  title={
                    sound
                      ? `${label}: ${sound.name}. Press to draw with it and hear it; drag it onto the field to lay it`
                      : `No ${label.toLowerCase()} to deal`
                  }
                  className={`al-cell al-hand__sound ${picked ? 'al-cell--on al-cell--here' : ''}`}
                  data-testid={`hand-slot-${kind}`}
                  data-slot={slot}
                  data-sound={sound?.id}
                  data-next={next === slot && pick === 'any' ? '' : undefined}
                  data-sounding={sounding ? '' : undefined}
                  data-reading={reading ? '' : undefined}
                  {...infoProps(
                    label,
                    infoText(
                      sound
                        ? `${sound.name}, the ${label.toLowerCase()} of the hand. A press makes it the brush and plays it; a press while it plays stops it. Dragged onto the field, it is laid where it is let go, at its own length.`
                        : `The hand has no ${label.toLowerCase()}: there is none among the factory sounds and what has been made.`,
                      sound &&
                        (held
                          ? 'It is held: Deal leaves it where it is.'
                          : 'Held down with a finger or a pen for half a second, it is held, and Deal leaves it where it is.'),
                      sound && !compact && 'The cell beside it holds it too, as do Alt and a click, and the other mouse button.',
                    ),
                  )}
                >
                  <span className="al-hand__kind">
                    {colour !== null && (
                      <span aria-hidden="true" className="al-hand__dot" style={{ background: `var(--lm-brush-${colour})` }} />
                    )}
                    <SoundIcon kind={kind} label={compact ? label : undefined} className="shrink-0" />
                    {!compact && <span className="truncate">{reading ? 'Reading' : label}</span>}
                    {held && compact && <span aria-hidden="true" className="al-hand__pin" />}
                  </span>
                  <span className="al-hand__name">{sound?.name ?? 'None'}</span>
                  {held && compact && <span className="sr-only">, held</span>}
                </button>
                {!compact && (
                  <button
                    type="button"
                    aria-pressed={held}
                    aria-label={`Hold the ${label.toLowerCase()}`}
                    disabled={!sound}
                    onClick={() => onHold(slot, !held)}
                    title={held ? 'Held: Deal leaves this sound where it is. Press to let go' : 'Hold this sound: Deal leaves it where it is'}
                    className={`al-cell al-hand__hold ${held ? 'al-cell--on' : ''}`}
                    data-testid={`hand-hold-${kind}`}
                    {...infoProps(
                      'Hold',
                      held
                        ? `The ${label.toLowerCase()} is held: Deal changes the other sounds of the hand and leaves this one. A press lets go of it.`
                        : `Holds the ${label.toLowerCase()}: Deal then changes the other sounds of the hand and leaves this one. For a hand that is nearly right.`,
                    )}
                  >
                    <svg viewBox="0 0 8 10" className="h-2.5 w-2" aria-hidden="true" fill={held ? 'currentColor' : 'none'} stroke="currentColor" strokeWidth="1.25">
                      <path d="M1.5 4.5H6.5V8.5H1.5Z" />
                      <path d="M2.5 4.5V2.8a1.5 1.5 0 0 1 3 0V4.5" fill="none" />
                    </svg>
                  </button>
                )}
              </div>
            )
          })}
        </div>
      </div>
      <div className="al-hand__group al-hand__acts">
        <button
          type="button"
          onClick={onDeal}
          title="Deal: five other sounds, one of each kind. A held sound stays"
          className="al-cell al-hand__act al-hand__gap"
          data-testid="hand-deal"
          {...infoProps(
            'Deal',
            'Deals the hand again: every slot that is not held gets the next sound of its kind, by lot. A kind goes through every sound it has before one comes round again, so dealing on is a walk through all of them. What is on the field stays as it is.',
          )}
        >
          Deal
        </button>
        <button
          type="button"
          onClick={onScatter}
          title="Scatter: throw the hand onto the field. Again throws it another way"
          className="al-cell al-hand__act al-hand__act--wide"
          data-testid="hand-scatter"
          {...infoProps(
            'Scatter',
            'Throws the hand onto the field: each of its sounds lands as a few strokes, placed by lot. The drone lies long at the back, the pad and the texture across a stretch of it, the hit and the phrase near the front, more than once and not on every pass. Nothing lands on a stroke that is there, and the loop starts if it was stopped. Pressed again straight away, the same strokes are thrown another way; after anything else, a press adds to what is there. One undo takes a throw back.',
          )}
        >
          Scatter
        </button>
        <button
          type="button"
          // Switched off it still takes the press, and says why over the bar.
          onClick={newOff ? () => onSay?.(newOff.text) : onNew}
          disabled={making}
          aria-disabled={newOff ? true : undefined}
          title={
            newOff
              ? newOff.text
              : making
                ? 'Making a new sound'
                : 'New: make a sound nobody has heard, in the place of the one that is the brush'
          }
          className={`al-cell al-hand__act ${newOff ? 'opacity-45' : ''}`}
          data-testid="hand-new"
          data-making={making ? '' : undefined}
          {...infoProps(
            'New',
            newOff
              ? newOff.info
              : infoText(
                  'Makes a new sound from a fresh seed, in the key of the piece, of the kind of the slot that is the brush (with Any, the one that is next), and puts it in that slot. It is kept with the made sounds, so it is dealt again later like any other.',
                  making && 'One is being made now.',
                ),
          )}
        >
          {making ? '…' : 'New'}
        </button>
        <div className="al-hand__tools al-hand__gap" role="radiogroup" aria-label="Tool">
          {FOCUS_TOOLS.map((entry) => (
            <button
              key={entry.tool}
              type="button"
              role="radio"
              aria-checked={tool === entry.tool}
              aria-label={entry.label}
              onClick={() => onToolChange(entry.tool)}
              title={`${entry.hint} (${entry.usualKey ? `${entry.key}, or ${entry.usualKey}` : entry.key})`}
              className={`al-cell ${compact && TOOL_GLYPHS[entry.tool] ? 'al-hand__glyph' : 'al-hand__tool'} ${tool === entry.tool ? 'al-cell--on' : ''}`}
              data-testid={`focus-tool-${entry.tool}`}
              {...infoProps(
                entry.label,
                infoText(TOOL_HINTS[entry.tool], keysLine(entry.usualKey ? `${entry.key}, or ${entry.usualKey}` : entry.key)),
              )}
            >
              {compact && TOOL_GLYPHS[entry.tool] ? <Glyph>{TOOL_GLYPHS[entry.tool]}</Glyph> : entry.label}
            </button>
          ))}
        </div>
        <button
          type="button"
          onClick={onUndo}
          disabled={!canUndo}
          aria-label="Undo"
          title={`Undo (${shortcutLabel('history.undo')})`}
          className="al-cell al-hand__glyph al-hand__gap"
          data-testid="focus-undo"
          data-steps-on-hold=""
          {...infoProps(
            'Undo',
            infoText(
              canUndo
                ? 'Takes back the last change to the piece: a stroke, a throw of the hand, an erase. Press again to go further back.'
                : 'There is nothing to take back yet.',
              keyLine('history.undo'),
            ),
          )}
        >
          <Glyph>
            <path d="M4.5 1 L2 3.5 L4.5 6 M2 3.5 H7.5 a2.5 2.5 0 0 1 0 5 H5" />
          </Glyph>
        </button>
        <button
          type="button"
          onClick={onRedo}
          disabled={!canRedo}
          aria-label="Redo"
          title={`Redo (${shortcutLabel('history.redo')})`}
          className="al-cell al-hand__glyph"
          data-testid="focus-redo"
          data-steps-on-hold=""
          {...infoProps(
            'Redo',
            infoText(
              canRedo ? 'Brings back the change that was just undone.' : 'Nothing has been undone, so there is nothing to bring back.',
              keyLine('history.redo'),
            ),
          )}
        >
          <Glyph>
            <path d="M7.5 1 L10 3.5 L7.5 6 M10 3.5 H4.5 a2.5 2.5 0 0 0 0 5 H7" />
          </Glyph>
        </button>
        <button
          type="button"
          onClick={onLeave}
          title="Leave focus mode: the top bar, the browser and the bottom bar come back"
          className="al-cell al-hand__act al-hand__leave al-hand__gap"
          data-testid="focus-leave"
          {...infoProps(
            'Leave',
            infoText(
              'Leaves focus mode: the top bar, the browser, the bottom bar and the rest come back as they were, and the piece stays as it is. The app then opens that way until focus mode is switched on again, with the Focus cell (in the status bar beside Mix, or at the end of the tool row on a small screen) or from Find.',
              keysLine(`Esc, or ${shortcutLabel('view.fullScreen')} twice`),
            ),
          )}
        >
          Leave
        </button>
      </div>
    </div>
  )
}

interface FocusCellProps {
  on: boolean
  onChange: (on: boolean) => void
  className?: string
  /** The word it is written as, where the bar has room for one; else it is a sign. */
  children?: ReactNode
}

/** The way into focus mode by pointer: a cell of the status bar, beside Mix; on a small screen, which has no status bar, at the end of the field's tool row. */
export function FocusCell({ on, onChange, className = '', children }: FocusCellProps) {
  return (
    <button
      type="button"
      onClick={() => onChange(!on)}
      aria-pressed={on}
      aria-label="Focus mode"
      title={`Focus mode: the field alone, with a hand of five sounds under it (${shortcutLabel('view.fullScreen')} twice)`}
      className={`al-cell ${children ? '' : 'w-[30px] px-0'} ${on ? 'al-cell--on' : ''} ${className}`}
      data-testid="focus-toggle"
      data-view-switch={children ? '' : undefined}
      {...infoProps(
        'Focus mode',
        infoText(
          'Puts the top bar, the browser, the bottom bar and the status bar away, and leaves the field with one bar under it: a hand of five sounds to draw with, dealt by lot. Leave, at the end of that bar, brings everything back as it was.',
          'On a phone and an iPad the app opens this way until it is left once.',
          keysLine(`${shortcutLabel('view.fullScreen')} twice; once is full screen`),
        ),
      )}
    >
      {children ?? (
        // A pane with nothing round it but a bar along its foot.
        <Glyph>
          <path d="M1 1H11V9H1Z" />
          <path d="M2.5 6.5H9.5V7.5H2.5Z" fill="currentColor" />
        </Glyph>
      )}
    </button>
  )
}
