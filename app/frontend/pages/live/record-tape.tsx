import { useEffect, useRef, useState, type KeyboardEvent as ReactKeyboardEvent, type PointerEvent as ReactPointerEvent, type ReactNode } from 'react'

import { Choice, Dropdown, Hint, infoProps, infoText, MainAction, Says, Tick, Well } from '@kieranklaassen/live-mix/react'


import type { ModeSource } from '@/audio/live-engine'
import { REEL_MAX_SEC, REEL_SPEED_MAX, speedSemitones } from '@/audio/reel'
import { SHADOW_AFTER, SHADOW_KINDS, SHADOW_KIND_LABELS, type ShadowKind } from '@/audio/shadow'
import { NUMBER_DRAG_INFO } from './number-drag'
import RecordNote from './record-mode-note'
import { KeepAction, WAY_ICONS, type WayState } from './record-way'
import { secondsShort } from './time-text'
import {
  TAPE_KEEPS,
  TAPE_KEEPS_LABELS,
  TAPE_SOURCES,
  TAPE_SOURCE_LABELS,
  type TapeKeeps,
  type TapeReel,
  type TapeView,
} from './use-reel'
import { useValue, type ReadableValue } from './value-store'

/** Tape, as the page holds it and the panel shows it. */
export interface TapeTools {
  recording: boolean
  playing: boolean
  /** The reel; null while it is empty. */
  reel: TapeReel | null
  /** The input is being opened, or a recording is becoming the reel. */
  busy: boolean
  from: ModeSource
  fast: boolean
  /** The speed the hand asks for, from twice backwards to twice forwards: read where it is drawn. */
  speed: ReadableValue<number>
  wobble: number
  shadow: boolean
  after: number
  kind: ShadowKind
  keeps: TapeKeeps
  /** Why nothing was recorded, played or kept; null when there is nothing to say. */
  note: string | null
  /** A Keep is landing. */
  keeping: boolean
  /** The reel and its head, read each frame by the readout. */
  view: TapeView
  onRecord: (on: boolean) => void
  onPlay: (on: boolean) => void
  onSpeed: (speed: number) => void
  /** Half, Normal or Double: how fast, the way the reel already runs. */
  onPace: (pace: number) => void
  onReverse: () => void
  onWobble: (wobble: number) => void
  onFromChange: (from: ModeSource) => void
  onFastChange: (fast: boolean) => void
  onShadowChange: (on: boolean) => void
  onAfterChange: (after: number) => void
  onKindChange: (kind: ShadowKind) => void
  onKeepsChange: (keeps: TapeKeeps) => void
  onKeep: () => void
  onNoteDismiss: () => void
}

const NUMBER_FIELD = 'al-field al-way__figure'

/** How far an arrow key moves the speed. */
export const TAPE_KEY_STEP = 0.05
/** The three presses, with what each is called. */
export const TAPE_PACES = [
  { pace: 0.5, label: 'Half', id: 'half' },
  { pace: 1, label: 'Normal', id: 'normal' },
  { pace: 2, label: 'Double', id: 'double' },
] as const

/** A speed as the readout writes it: "1.00×", "−0.50×". */
export function speedFigure(speed: number): string {
  return `${speed < 0 ? '−' : ''}${Math.abs(speed).toFixed(2)}×`
}

/** A speed in words: how fast, which way, and how far from the reel's own pitch. */
export function speedWords(speed: number): string {
  const away = speedSemitones(speed)
  if (away === null) return 'The reel stands still: nothing is heard.'
  const pitch =
    Math.abs(away) < 0.05
      ? 'at its own pitch'
      : `${Math.abs(away).toFixed(1)} semitones ${away > 0 ? 'above' : 'below'} its own pitch`
  return `The reel runs at ${Math.abs(speed).toFixed(2)} times its speed${speed < 0 ? ', backwards' : ''}, ${pitch}.`
}

/** What each place the reel records from is, said of its choice. */
const SOURCE_INFO: Record<ModeSource, string> = {
  input: 'The reel records the live input, and opens it if it is off.',
  keys: 'The reel records the keys as they are heard, after their effects.',
  piece: "The reel records the piece's own output, strokes and all.",
}

/** What Keep keeps under each choice. */
const KEEPS_INFO: Record<TapeKeeps, string> = {
  reel: 'Reel: Keep keeps the pass of the reel that was heard, with its speed moves.',
  line: 'Line: Keep keeps what you played under the shadow, without the shadow.',
  shadow: 'Shadow: Keep keeps the shadow as it sounded, without your line.',
  both: 'Both: Keep keeps your line and its shadow as two takes, each with its stroke.',
}

/** One of Tape's three steps: its number and name, its controls on a line, and under them what to do. */
function Step({ number, name, hint, children }: { number: number; name: string; hint: string; children: ReactNode }) {
  return (
    <div className="al-way__step" role="group" aria-label={name}>
      <i aria-hidden="true">{number}</i>
      <span className="al-way__step-name">{name}</span>
      {children}
      <Hint className="al-way__step-hint">{hint}</Hint>
    </div>
  )
}

/**
 * How fast the reel runs, as presses: Half, Normal, Double and Reverse. The
 * speed moves with every drag of the strip, so this listens for it itself.
 */
function Paces({ tape }: { tape: TapeTools }) {
  const { onPace, onReverse } = tape
  const speed = useValue(tape.speed)
  return (
    <>
      <Choice
        label="Speed of the reel"
        value={TAPE_PACES.find(({ pace }) => Math.abs(Math.abs(speed) - pace) < 0.005)?.pace ?? null}
        onChange={onPace}
        options={TAPE_PACES.map(({ pace, label, id }) => ({
          value: pace,
          label,
          props: {
            title: `${label}: the reel runs at ${pace === 1 ? 'its own speed' : pace < 1 ? 'half speed, an octave down' : 'double speed, an octave up'}`,
            'data-testid': `tape-${id}`,
            ...infoProps(
              label,
              infoText(
                pace === 1
                  ? 'Sets the reel to its own speed, at its own pitch, in the direction it already runs.'
                  : pace < 1
                    ? 'Sets the reel to half speed: everything on it is twice as long and an octave lower, as on a machine.'
                    : 'Sets the reel to double speed: everything on it is half as long and an octave higher.',
                'The reel glides to it, as a reel with weight does. Heard at once while it plays.',
              ),
            ),
          },
        }))}
      />
      <Tick
        on={speed < 0}
        onChange={onReverse}
        title="Reverse: the reel runs the other way"
        data-testid="tape-reverse"
        {...infoProps(
          'Reverse',
          speed < 0
            ? 'The reel runs backwards, at the speed it has. A press turns it forwards again: it slows, stops and comes up the other way.'
            : 'Turns the reel the other way at the speed it has: it slows, stops and comes up backwards. A second press turns it forwards again.',
        )}
      >
        Reverse
      </Tick>
    </>
  )
}

/**
 * The speed of the reel as a strip the hand drags, with the speed as a
 * figure over it, and Wobble beside it. The speed moves with every drag, so
 * this listens for it itself.
 */
function Speed({ tape, enabled }: { tape: TapeTools; enabled: boolean }) {
  const { onSpeed, onWobble, wobble, reel } = tape
  const speed = useValue(tape.speed)
  const down = useRef(false)
  const [draft, setDraft] = useState<string | null>(null)
  /** The speed under a pointer: twice backwards at the left end, still in the middle, twice forwards at the right. */
  const at = (event: ReactPointerEvent<HTMLDivElement>) => {
    const box = event.currentTarget.getBoundingClientRect()
    const share = box.width > 0 ? Math.min(1, Math.max(0, (event.clientX - box.left) / box.width)) : 0.75
    return (share * 2 - 1) * REEL_SPEED_MAX
  }
  const key = (event: ReactKeyboardEvent<HTMLDivElement>) => {
    if (event.key === 'ArrowLeft' || event.key === 'ArrowDown') onSpeed(speed - TAPE_KEY_STEP)
    else if (event.key === 'ArrowRight' || event.key === 'ArrowUp') onSpeed(speed + TAPE_KEY_STEP)
    else if (event.key === 'Home') onSpeed(1)
    else return
    event.preventDefault()
  }
  const mark = ((speed / REEL_SPEED_MAX + 1) / 2) * 100
  return (
    <div className="al-way__reel">
      <Well className="al-way__well" caption={reel ? 'Drag along it to move the speed by hand.' : 'Record a reel, then drag here to move its speed.'}>
        <div
          role="slider"
          tabIndex={enabled ? 0 : -1}
          aria-label="Speed"
          aria-valuemin={-REEL_SPEED_MAX}
          aria-valuemax={REEL_SPEED_MAX}
          aria-valuenow={Number(speed.toFixed(2))}
          aria-valuetext={speedFigure(speed)}
          className="absolute inset-0 cursor-ew-resize touch-none select-none"
          onPointerDown={(event) => {
            if (event.button !== 0) return
            // The drag is the strip's until the pointer comes up, wherever it has drifted to.
            event.currentTarget.setPointerCapture?.(event.pointerId)
            down.current = true
            onSpeed(at(event))
          }}
          onPointerMove={(event) => {
            if (down.current) onSpeed(at(event))
          }}
          onPointerUp={() => (down.current = false)}
          onPointerCancel={() => (down.current = false)}
          onDoubleClick={() => onSpeed(1)}
          onKeyDown={key}
          data-testid="tape-speed"
          data-speed={speed.toFixed(3)}
          {...infoProps(
            'Speed',
            infoText(
              'Drag along it to move the speed of the reel by hand, while it plays: the left end is twice as fast backwards, the middle stands still, the right end twice as fast forwards. Pitch follows speed, as on a machine.',
              speedWords(speed),
              'A double-click, or Home, puts it back to its own speed; the arrow keys move it a little.',
            ),
          )}
        >
          <svg viewBox="0 0 100 100" preserveAspectRatio="none" className="absolute inset-0 size-full" aria-hidden="true" fill="none">
            {/* Still in the middle; half, normal and double either side. */}
            <path d="M50 0V100" stroke="var(--lm-muted)" strokeWidth="1" vectorEffect="non-scaling-stroke" />
            <path d="M12.5 60V100M37.5 60V100M62.5 60V100M75 30V100M25 30V100M100 60V100M0 60V100" stroke="var(--lm-border)" strokeWidth="1" vectorEffect="non-scaling-stroke" />
            <path d={`M${mark.toFixed(2)} 0V100`} stroke="var(--lm-accent)" strokeWidth="3" vectorEffect="non-scaling-stroke" data-testid="tape-speed-mark" />
          </svg>
        </div>
        <span className="al-way__ends" aria-hidden="true">
          <span>2× back</span>
          <span>still</span>
          <span>2× forward</span>
        </span>
      </Well>
      <div className="al-way__beside">
        <span className="al-way__speed" data-testid="tape-speed-figure" {...infoProps('Speed, now', speedWords(speed))}>
          {speedFigure(speed)}
        </span>
        <label className="al-way__number" title="Wobble: how unsteady the reel runs">
          <span>Wobble</span>
          <input
            type="number"
            min={0}
            max={1}
            step={0.05}
            value={draft ?? String(wobble)}
            onChange={(event) => {
              const typed = event.target.valueAsNumber
              const fits = Number.isFinite(typed) && typed >= 0 && typed <= 1
              setDraft(fits ? null : event.target.value)
              if (fits) onWobble(typed)
            }}
            onBlur={() => setDraft(null)}
            className={NUMBER_FIELD}
            aria-label="Wobble"
            data-testid="tape-wobble"
            {...infoProps(
              'Wobble',
              infoText(
                'How unsteady the reel runs: a slow drift of the pitch with a quick shiver in it, as a worn machine has. At 0 it runs true; at 1 it sways by about half a semitone.',
                '0 to 1. Heard at once while the reel plays, and kept with what is kept.',
                NUMBER_DRAG_INFO,
              ),
            )}
          />
        </label>
      </div>
    </div>
  )
}

/**
 * Where the head is in the reel, or how long the recording is. It counts on
 * every frame, so it is written straight onto the page and React is not told.
 */
function Readout({ view, running, reel }: { view: TapeView; running: boolean; reel: TapeReel | null }) {
  const ref = useRef<HTMLSpanElement>(null)
  const viewRef = useRef(view)
  viewRef.current = view
  useEffect(() => {
    const put = () => {
      const { reelSec, headSec, recordingSec } = viewRef.current.read()
      const text =
        recordingSec > 0
          ? `Rec ${recordingSec.toFixed(1)} s`
          : reelSec > 0
            ? `${headSec.toFixed(1)} / ${reelSec.toFixed(1)} s`
            : 'No reel'
      if (ref.current && ref.current.textContent !== text) ref.current.textContent = text
    }
    put()
    if (!running || typeof requestAnimationFrame === 'undefined') return
    let frame = 0
    const draw = () => {
      put()
      frame = requestAnimationFrame(draw)
    }
    draw()
    return () => {
      cancelAnimationFrame(frame)
      put()
    }
  }, [running, reel])
  return <span ref={ref} className="truncate" />
}

/** What Tape is doing now: at the head of its controls, and on its row in the list. */
export function tapeState(tape: TapeTools): WayState {
  const { recording, playing, shadow, reel } = tape
  return {
    text: recording ? 'Recording' : playing ? 'Playing' : shadow ? 'Shadow on' : reel ? `Reel ${secondsShort(reel.durationSec)}` : 'No reel yet',
    lit: recording || playing || shadow || reel !== null,
    title: 'Tape, now',
    info: infoText(
      recording ? 'The reel records.' : playing ? 'The reel plays, round and round, heard with the piece.' : shadow && 'Shadow is on: what is played comes back later.',
      reel
        ? `The reel is ${secondsShort(reel.durationSec)} long at normal speed${reel.fast ? ', recorded fast' : ''}. It is the page's, not the piece's: it is gone when the page is, unless it is kept.`
        : 'No reel yet. Rec records one.',
    ),
  }
}

/**
 * Tape, in the Record panel, as three steps: Record, with where it records
 * from and Fast; Play, with the speed as presses and Reverse; and Shadow
 * with After and its kind. Under them the strip the hand drags the speed
 * on, with Wobble, and Keep with what it keeps.
 */
export default function TapeBody({ enabled, tape }: { enabled: boolean; tape: TapeTools }) {
  const {
    recording,
    playing,
    reel,
    busy,
    from,
    fast,
    shadow,
    after,
    kind,
    keeps,
    note,
    keeping,
    view,
    onRecord,
    onPlay,
    onFromChange,
    onFastChange,
    onShadowChange,
    onAfterChange,
    onKindChange,
    onKeepsChange,
    onKeep,
    onNoteDismiss,
  } = tape
  const [afterDraft, setAfterDraft] = useState<string | null>(null)
  const source = TAPE_SOURCE_LABELS[from]
  const hears = from === 'input' ? 'the live input' : from === 'keys' ? 'the keys, as they are heard' : "the piece's own output"

  return (
    <div className="al-way al-way--steps">
      <Says>A reel you record onto, then play at any speed. Pitch follows speed.</Says>
      <Step number={1} name="Record" hint={fast ? 'Fast is on: the reel records at double speed.' : 'Press Rec, play or sing, then press it again.'}>
        <MainAction
          small
          tone={recording ? 'fill' : 'line'}
          icon={recording ? WAY_ICONS.stop : WAY_ICONS.record}
          aria-pressed={recording}
          disabled={!enabled || (busy && !recording)}
          title={recording ? 'Stop recording: what sounded is the reel' : `Record ${hears} onto the reel`}
          onClick={() => onRecord(!recording)}
          className="al-way__rec"
          data-testid="tape-record"
          {...infoProps(
            'Rec',
            !enabled
              ? 'Waits for the audio engine: until it runs there is nothing to record.'
              : infoText(
                  recording
                    ? `Recording ${hears} onto the reel. A press ends it, and what sounded is the reel; it ends by itself after ${secondsShort(REEL_MAX_SEC)}.`
                    : `Records ${hears} onto the reel, in place of what is on it, until it is pressed again: at most ${secondsShort(REEL_MAX_SEC)}.`,
                  from === 'input' && !recording && 'It opens the live input if it is off, as Record does.',
                  fast && 'Fast is on: the reel runs at double speed while it records.',
                ),
          )}
        >
          {recording ? 'Stop' : 'Rec'}
        </MainAction>
        <span className="al-way__word">from</span>
        <Choice
          label="Record from"
          value={from}
          onChange={onFromChange}
          disabled={recording}
          options={TAPE_SOURCES.map((one) => ({
            value: one,
            label: TAPE_SOURCE_LABELS[one],
            props: {
              'data-testid': `tape-from-${one}`,
              ...infoProps(
                `From ${TAPE_SOURCE_LABELS[one]}`,
                infoText(SOURCE_INFO[one], one !== 'piece' ? 'Shadow follows the same.' : 'Shadow follows what is played: for it, pick Input or Keys.', recording && 'Held while the reel records.'),
              ),
            },
          }))}
          title="What the reel records, and what Shadow follows"
          data-testid="tape-from"
          data-value={from}
          {...infoProps(
            'From',
            infoText(
              `What the reel records, ${source} now: the live input, the keys as they are heard after their effects, or the piece's own output, strokes and all.`,
              'Shadow follows the same, where it is the input or the keys.',
              recording && 'Held while the reel records.',
            ),
          )}
        />
        <Tick
          on={fast}
          onChange={onFastChange}
          disabled={recording}
          title="Fast: record with the reel running at double speed, so normal playback is slow and low"
          data-testid="tape-fast"
          {...infoProps(
            'Fast',
            infoText(
              fast
                ? 'On: the next recording is made with the reel running at double speed. Played at Normal it is twice as long and an octave lower; at Double it is as it was played.'
                : 'Off: the reel records at its own speed. On, it records at double speed, so playing it back at Normal is slow and low, the old trick of recording fast.',
              recording && 'Held while the reel records.',
            ),
          )}
        >
          Fast
        </Tick>
      </Step>
      <Step number={2} name="Play" hint="Drag the strip below to move the speed by hand. Wobble makes it sway.">
        <MainAction
          small
          tone={playing ? 'fill' : 'line'}
          icon={playing ? WAY_ICONS.stop : WAY_ICONS.start}
          aria-pressed={playing}
          disabled={!enabled || reel === null}
          title={playing ? 'Stop the reel' : 'Play the reel, round and round, with the piece'}
          onClick={() => onPlay(!playing)}
          data-testid="tape-play"
          {...infoProps(
            'Play',
            reel === null
              ? 'Waits for a reel: press Rec, play or sing, and press it again.'
              : infoText(
                  playing
                    ? 'The reel plays, round and round, heard with the piece. A press stops it where it is.'
                    : 'Plays the reel from where its head stands, round and round, heard with the piece, until it is pressed again.',
                  'While it plays, the speed is yours to move. Keep keeps what was heard, speed moves and all.',
                ),
          )}
        >
          {playing ? 'Stop' : 'Play'}
        </MainAction>
        <Paces tape={tape} />
      </Step>
      <Step number={3} name="Shadow" hint={`What you play comes back ${secondsShort(after)} later, made over.`}>
        <Tick
          on={shadow}
          onChange={onShadowChange}
          disabled={!enabled || (busy && !shadow)}
          title="Shadow: what you play comes back a few seconds later, made over"
          data-testid="tape-shadow"
          {...infoProps(
            'Shadow',
            !enabled
              ? 'Waits for the audio engine.'
              : infoText(
                  shadow
                    ? `On: what is played on ${source} comes back ${secondsShort(after)} later, ${SHADOW_KIND_LABELS[kind].toLowerCase()}, and keeps coming back as you play on.`
                    : `Off. On, what is played on ${source} comes back ${secondsShort(after)} later, ${SHADOW_KIND_LABELS[kind].toLowerCase()}, and keeps coming back as you play on.`,
                  from === 'piece' && 'It follows what is played: set From to Input or Keys first.',
                  'Keep then keeps your line, the shadow, or both as two strokes.',
                ),
          )}
        >
          On
        </Tick>
        <label className="al-way__number" title="After: how many seconds later the shadow comes back">
          <span>after</span>
          <input
            type="number"
            min={SHADOW_AFTER.min}
            max={SHADOW_AFTER.max}
            step={SHADOW_AFTER.step}
            value={afterDraft ?? String(after)}
            onChange={(event) => {
              const typed = event.target.valueAsNumber
              const fits = Number.isFinite(typed) && typed >= SHADOW_AFTER.min && typed <= SHADOW_AFTER.max
              setAfterDraft(fits ? null : event.target.value)
              if (fits) onAfterChange(typed)
            }}
            onBlur={() => setAfterDraft(null)}
            className={NUMBER_FIELD}
            aria-label="After"
            data-testid="tape-after"
            {...infoProps(
              'After',
              infoText(
                'How many seconds after it was played a stretch of your line comes back as its shadow. The line is taken a stretch of this length at a time.',
                `${SHADOW_AFTER.min} to ${SHADOW_AFTER.max} seconds. Changing it begins the line afresh.`,
                NUMBER_DRAG_INFO,
              ),
            )}
          />
          <span>s, at</span>
        </label>
        <Dropdown
          label="Shadow kind"
          value={kind}
          onChange={(event) => onKindChange(event.target.value as ShadowKind)}
          className="al-way__pick"
          data-testid="tape-kind"
          title="How the shadow comes back"
          {...infoProps(
            'How it comes back',
            infoText(
              kind === 'half'
                ? 'Half speed: each stretch comes back twice as long and an octave lower, so shadows overlap.'
                : kind === 'back'
                  ? 'Backwards: each stretch comes back reversed, in its own length and at its own pitch.'
                  : 'Octave down: each stretch comes back in its own time, an octave lower.',
              'Changing it begins the line afresh.',
            ),
          )}
        >
          {SHADOW_KINDS.map((one) => (
            <option key={one} value={one}>
              {SHADOW_KIND_LABELS[one]}
            </option>
          ))}
        </Dropdown>
      </Step>
      <Speed tape={tape} enabled={enabled} />
      <div className="al-way__keeps">
        <span className="al-way__keeps-name">Keep</span>
        <Choice
          label="Keep what"
          value={keeps}
          onChange={onKeepsChange}
          options={TAPE_KEEPS.map((one) => ({
            value: one,
            label: TAPE_KEEPS_LABELS[one],
            props: { 'data-testid': `tape-keeps-${one}`, ...infoProps(`Keep: ${TAPE_KEEPS_LABELS[one].toLowerCase()}`, KEEPS_INFO[one]) },
          }))}
          title="What Keep keeps"
          data-testid="tape-keeps"
          data-value={keeps}
          {...infoProps('Keep what', infoText(KEEPS_INFO[keeps], 'The other choices stand beside it.'))}
        />
        <span
          className="al-way__read"
          data-testid="tape-readout"
          {...infoProps(
            'The reel',
            reel
              ? infoText(
                  `The reel is ${secondsShort(reel.durationSec)} long at normal speed${reel.fast ? ', recorded fast' : ''}. The first figure is where its head stands.`,
                  'It is the page\'s, not the piece\'s: it is gone when the page is, unless it is kept.',
                )
              : 'No reel yet. Rec records one; this then shows where its head stands and how long it is.',
          )}
        >
          <Readout view={view} running={recording || playing} reel={reel} />
        </span>
        <KeepAction
          keeping={keeping}
          disabled={!enabled || keeping}
          title="Keep what was heard as a take with its stroke"
          onClick={onKeep}
          data-testid="tape-keep"
          {...infoProps(
            'Keep what was heard',
            infoText(
              keeps === 'reel'
                ? 'Lays what the reel just played on the field: the sound as it was heard, speed moves, Reverse and Wobble included, as a take with its stroke where Play was pressed. A reel that still plays is stopped first.'
                : 'Lays what was played under the shadow on the field, as the choice beside it says: your line, the shadow as it sounded, or both as two takes with their strokes. The line then begins afresh.',
              'At most one pass of the loop long. One undo step.',
            ),
          )}
        />
      </div>
      <RecordNote note={note} testId="tape-note" closes="Shuts this note and shows the controls it stands over again. The next press tries again." onDismiss={onNoteDismiss} />
    </div>
  )
}
