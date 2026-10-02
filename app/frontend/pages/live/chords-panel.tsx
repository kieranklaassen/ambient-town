import { useEffect, useMemo, useRef, type ReactNode } from 'react'

import { DeviceFrame } from '@kieranklaassen/live-mix/react'

import {
  CHORD_FEELS,
  CHORD_LENGTHS,
  CHORD_OCTAVES,
  CHORD_RHYTHMS,
  CHORD_SLOTS,
  chordColours,
  chordKeyName,
  chordNames,
  chordPalette,
  type ChordChoice,
  type ChordSetup,
} from '@/audio/chords'
import type { ScaleLock } from '@/audio/play-tools'
import { LIST_FRAME } from './instrument-rack'

/** The chord control's state, as the page holds it and the panel shows it. */
export interface ChordTools {
  setup: ChordSetup
  /** The scale bar's key: the chords are in it too. */
  scale: ScaleLock
  playing: boolean
  /** Which of the four chords sounds; -1 when none does. */
  step: number
  /** The chord the loop stays on; null while it runs. */
  hold: number | null
  /** The chord the arrows, the keys and New chord change. */
  target: number
  /** One chord moves on by itself each time the loop comes round. */
  drift: boolean
  /** How far the chord that sounds is through its length, 0 to 1. */
  progress: () => number
  onPlayingChange: (playing: boolean) => void
  onHoldChange: (hold: boolean) => void
  onDriftChange: (drift: boolean) => void
  /** One of the four was clicked by name: edits go to it, and a held loop moves to it. */
  onPick: (slot: number) => void
  /** Four new chords, or with a place (0 to 3) a new chord there only. */
  onGenerate: (replace: number | null) => void
  /** A place takes this chord of the key (a scale degree, 0 to 6); with no place, the target does. */
  onSwap: (degree: number, slot?: number) => void
  /** The target moves one step round the ring: -1 or 1. */
  onNudge: (direction: number) => void
  /** With `slot` null, all four chords take the colour. */
  onColourChange: (slot: number | null, colour: number) => void
  onFeelChange: (feel: number) => void
  onSetupChange: (patch: Partial<Pick<ChordSetup, 'rhythm' | 'length' | 'octave'>>) => void
}

interface ChordsPanelProps extends ChordTools {
  enabled: boolean
}

const BAR = 'al-bar flex h-5 shrink-0 items-stretch border-b border-al-border'
/** A sunken gap in the action bar, between one kind of action and the next. */
const GAP = 'w-2.5 shrink-0 border-r border-al-border bg-al-sunken'
const VALUE = 'al-field al-field--value min-w-0 flex-1'

/** As many pips as a cell has room for; a chord of more notes can share more. */
const PIPS = [0, 1, 2] as const

function Chevron({ direction }: { direction: -1 | 1 }) {
  return (
    <svg
      viewBox="0 0 6 10"
      className="h-2.5 w-1.5"
      aria-hidden="true"
      fill="none"
      stroke="currentColor"
      strokeWidth="1.25"
    >
      <path d={direction < 0 ? 'M5 1 L1 5 L5 9' : 'M1 1 L5 5 L1 9'} />
    </svg>
  )
}

/** What a click on Play does next: a triangle to start, a square to stop. */
function PlayGlyph({ playing }: { playing: boolean }) {
  return (
    <svg viewBox="0 0 10 10" className="size-2 shrink-0" aria-hidden="true" fill="currentColor">
      {playing ? <rect x="1.5" y="1.5" width="7" height="7" /> : <path d="M2 1 L9 5 L2 9 Z" />}
    </svg>
  )
}

/** How many notes a chord shares with the one it follows: a pip a note, filled from the left. */
function Pips({ count }: { count: number }) {
  return (
    <span className="al-pips" aria-hidden="true">
      {PIPS.map((pip) => (
        <span key={pip} className={`al-pip ${pip < count ? 'al-pip--on' : ''}`} />
      ))}
    </span>
  )
}

/** The line along the foot of the chord that sounds: as far across as the chord is through its length. */
function Progress({ read }: { read: () => number }) {
  const fillRef = useRef<HTMLSpanElement>(null)
  const readRef = useRef(read)
  readRef.current = read

  useEffect(() => {
    const fill = fillRef.current
    if (!fill || typeof requestAnimationFrame === 'undefined') return
    let frame = 0
    const draw = () => {
      fill.style.transform = `scaleX(${readRef.current().toFixed(3)})`
      frame = requestAnimationFrame(draw)
    }
    draw()
    return () => cancelAnimationFrame(frame)
  }, [])

  return <span ref={fillRef} className="al-chord-fill" aria-hidden="true" data-testid="chord-progress" />
}

/** One setting, a row: what it is on the left, its value on the right. */
function Setting({ label, children }: { label: string; children: ReactNode }) {
  return (
    <label className="flex h-5 shrink-0 items-stretch border-b border-al-border">
      <span className="flex shrink-0 items-center pl-1.5 text-[10px] whitespace-nowrap text-al-muted">
        {label}
      </span>
      {children}
    </label>
  )
}

function plural(count: number, word: string): string {
  return `${count} ${word}${count === 1 ? '' : 's'}`
}

/** A chord's notes by name, each once: the octaves it doubles a note in are for the ear. */
function spelled(notes: string): string {
  return [...new Set(notes.split(' '))].join(' ')
}

function choiceTitle(choice: ChordChoice, before: string): string {
  const shared =
    choice.shared === null ? '' : ` Shares ${plural(choice.shared, 'note')} with ${before}.`
  return `${choice.label} (${choice.numeral}): ${choice.notes}.${shared}`
}

/**
 * Four chords that play the instrument, in front of it as a note source, and
 * the control that swaps them while they sound. One bar of actions on top;
 * under it a grid with the loop's four places down the side and the key's
 * seven chords across, in a ring of thirds, so a chord's neighbours are the
 * ones nearest to it. A click on the grid puts that chord in that place. The
 * settings are a row each at the right (`al-chords` says where the three go).
 */
export default function ChordsPanel({
  enabled,
  setup,
  scale,
  playing,
  step,
  hold,
  target,
  drift,
  progress,
  onPlayingChange,
  onHoldChange,
  onDriftChange,
  onPick,
  onGenerate,
  onSwap,
  onNudge,
  onColourChange,
  onFeelChange,
  onSetupChange,
}: ChordsPanelProps) {
  const names = useMemo(() => chordNames(setup, scale), [setup, scale])
  // While the loop stays on a chord, a swap is heard against that chord itself.
  const rows = useMemo(
    () =>
      CHORD_SLOTS.map((slot) => chordPalette(setup, scale, slot, hold === slot ? slot : undefined)),
    [setup, scale, hold],
  )
  const colours = chordColours(setup.feel)
  const shared = setup.colours.every((colour) => colour === setup.colours[0])
  // The Pärt feel counts no shared notes: its grid has no pips to explain.
  const counted = rows[0][0].shared !== null
  // A chord of four or five notes can share more than the three pips show.
  const crowded = rows.some((row) => row.some((choice) => (choice.shared ?? 0) > PIPS.length))

  return (
    <DeviceFrame
      title="Chords"
      // The body is as tall as the strip leaves it, and lays itself out by that height.
      className={`w-[620px] shrink-0 ${LIST_FRAME}`}
      data-testid="device-chords"
    >
      <div className="al-chords text-[11px]">
        <div className={`${BAR} al-chords__bar`}>
          <button
            type="button"
            aria-label="Play"
            aria-pressed={playing}
            disabled={!enabled}
            title="Play the four chords on the instrument, in time with the timeline while it runs"
            onClick={() => onPlayingChange(!playing)}
            className={`al-cell w-[60px] gap-1.5 ${playing ? 'al-cell--on' : ''}`}
            data-testid="chords-play"
          >
            <PlayGlyph playing={playing} />
            {playing ? 'Stop' : 'Play'}
          </button>
          <button
            type="button"
            aria-pressed={hold !== null}
            title="Stay on one chord until you move on: click another of the four by name, or change it on the grid"
            onClick={() => onHoldChange(hold === null)}
            className={`al-cell w-[50px] ${hold !== null ? 'al-cell--on' : ''}`}
            data-testid="chords-hold"
          >
            Hold
          </button>
          <button
            type="button"
            aria-pressed={drift}
            title="Each time the loop comes round, one chord moves on by itself. The first stays as home."
            onClick={() => onDriftChange(!drift)}
            className={`al-cell w-[50px] ${drift ? 'al-cell--on' : ''}`}
            data-testid="chords-drift"
          >
            Drift
          </button>
          <span className={GAP} />
          <button
            type="button"
            title="Compose four new chords"
            onClick={() => onGenerate(null)}
            className="al-cell w-[70px]"
            data-testid="chords-generate"
          >
            New four
          </button>
          <button
            type="button"
            title={`A new chord in place ${target + 1}, chosen to fit its neighbours`}
            onClick={() => onGenerate(target)}
            className="al-cell w-[90px]"
            data-testid="chords-another"
          >
            New chord {target + 1}
          </button>
          <span className={GAP} />
          <button
            type="button"
            aria-label={`Chord ${target + 1} one step down the ring`}
            title={`Chord ${target + 1} moves to its nearest neighbour on the left ( [ )`}
            onClick={() => onNudge(-1)}
            className="al-cell w-6 px-0"
            data-testid="chords-nudge-down"
          >
            <Chevron direction={-1} />
          </button>
          <button
            type="button"
            aria-label={`Chord ${target + 1} one step up the ring`}
            title={`Chord ${target + 1} moves to its nearest neighbour on the right ( ] )`}
            onClick={() => onNudge(1)}
            className="al-cell w-6 px-0"
            data-testid="chords-nudge-up"
          >
            <Chevron direction={1} />
          </button>
          <span
            className="flex min-w-0 flex-1 items-center justify-end truncate px-1.5 text-[10px] text-al-muted"
            title="The chords are in the key set in Play"
            data-testid="chords-key"
          >
            in {chordKeyName(scale)}
          </span>
        </div>
        <div className="al-chords__grid flex min-h-0 flex-col overflow-hidden border-r border-al-border">
          <div className={BAR} data-testid="chords-ring">
            <span className="flex w-[160px] shrink-0 items-center truncate border-r border-al-border px-1.5 text-[9px] text-al-dim">
              The loop, top to bottom
            </span>
            {rows[0].map(({ degree, label, numeral }) => (
              <span
                key={degree}
                title={`${label} (${numeral})`}
                className="al-chord-head w-11 shrink-0 border-r border-al-border last:border-r-0"
                data-testid={`chord-head-${degree}`}
              >
                <span>{label}</span>
                <span className="al-chord-head__numeral">{numeral}</span>
              </span>
            ))}
          </div>
          {CHORD_SLOTS.map((slot) => {
            const before =
              hold === slot ? 'the chord it replaces' : `${names[(slot + 3) % 4].label} before it`
            return (
              <div
                key={slot}
                className={BAR}
                data-testid={`chord-row-${slot}`}
                data-sounding={step === slot || undefined}
              >
                <button
                  type="button"
                  aria-current={step === slot ? 'step' : undefined}
                  aria-pressed={target === slot}
                  title={`${names[slot].detail}. ${
                    hold === null
                      ? 'Click to point the arrows, the keys and New chord at this chord.'
                      : 'Click to move to this chord.'
                  }`}
                  onClick={() => onPick(slot)}
                  className={`al-cell al-chord-place w-[160px] ${
                    step === slot ? 'al-chord-place--on' : ''
                  } ${target === slot ? 'al-cell--target' : ''}`}
                  data-testid={`chord-${slot}`}
                >
                  <span className="font-mono text-[10px] text-al-dim" aria-hidden="true">
                    {slot + 1}
                  </span>
                  <span
                    className="min-w-[26px] shrink-0 text-start text-al-text"
                    data-testid={`chord-name-${slot}`}
                  >
                    {names[slot].label}
                  </span>
                  <span
                    className="min-w-0 truncate font-mono text-[9px] text-al-muted"
                    data-testid={`chord-notes-${slot}`}
                  >
                    {spelled(rows[slot].find((choice) => choice.current)?.notes ?? '')}
                  </span>
                  {step === slot && <Progress read={progress} />}
                </button>
                {rows[slot].map((choice) => (
                  <button
                    key={choice.degree}
                    type="button"
                    aria-pressed={choice.current}
                    aria-label={`Chord ${slot + 1}: ${choice.label}`}
                    title={choiceTitle(choice, before)}
                    onClick={() => onSwap(choice.degree, slot)}
                    className={`al-cell al-chord w-11 last:border-r-0 ${
                      choice.current ? 'al-chord--on' : ''
                    }`}
                    data-testid={`chord-cell-${slot}-${choice.degree}`}
                    data-shared={choice.shared ?? undefined}
                  >
                    {choice.current
                      ? choice.numeral
                      : choice.shared !== null && <Pips count={choice.shared} />}
                  </button>
                ))}
              </div>
            )
          })}
          {/* Under the grid when the bar is taller than its five rows: what the pips say. */}
          {counted && (
            <div
              className="flex min-h-0 flex-1 items-center gap-2.5 overflow-hidden px-1.5 text-[9px] whitespace-nowrap text-al-dim"
              data-testid="chords-legend"
            >
              <span className="flex items-center gap-1">
                <Pips count={3} />
                shares 3 notes{crowded ? ' or more' : ''} with the chord before
              </span>
              <span className="flex items-center gap-1">
                <Pips count={1} />
                shares 1
              </span>
            </div>
          )}
        </div>
        <div
          className="al-chords__settings flex min-h-0 min-w-0 flex-col overflow-y-auto"
          data-testid="chords-settings"
        >
          <Setting label="Feel">
            <select
              aria-label="Feel"
              title={CHORD_FEELS.find(({ id }) => id === setup.feel)?.description ?? 'Feel'}
              value={setup.feel}
              onChange={(event) => onFeelChange(Number(event.target.value))}
              className={VALUE}
              data-testid="chords-feel"
            >
              {CHORD_FEELS.map(({ id, label }) => (
                <option key={id} value={id}>
                  {label}
                </option>
              ))}
            </select>
          </Setting>
          <Setting label="Rhythm">
            <select
              aria-label="Rhythm"
              title="Hold each chord, or pulse it"
              value={setup.rhythm}
              onChange={(event) => onSetupChange({ rhythm: Number(event.target.value) })}
              className={VALUE}
              data-testid="chords-rhythm"
            >
              {CHORD_RHYTHMS.map(({ value, label }) => (
                <option key={value} value={value}>
                  {label}
                </option>
              ))}
            </select>
          </Setting>
          <Setting label="Each chord">
            <select
              aria-label="Chord length"
              title="How long each chord lasts"
              value={setup.length}
              onChange={(event) => onSetupChange({ length: Number(event.target.value) })}
              className={`${VALUE} font-mono`}
              data-testid="chords-length"
            >
              {CHORD_LENGTHS.map(({ value, seconds }) => (
                <option key={value} value={value}>
                  {seconds} s
                </option>
              ))}
            </select>
          </Setting>
          <Setting label="Octave">
            <select
              aria-label="Octave"
              title="The octave the chords are built in"
              value={setup.octave}
              onChange={(event) => onSetupChange({ octave: Number(event.target.value) })}
              className={`${VALUE} font-mono`}
              data-testid="chords-octave"
            >
              {CHORD_OCTAVES.map((octave) => (
                <option key={octave} value={octave}>
                  {octave}
                </option>
              ))}
            </select>
          </Setting>
          <Setting label="Notes">
            <select
              aria-label="Colour of all four chords"
              title="How many notes the chords have, and which: all four at once"
              value={shared ? setup.colours[0] : ''}
              onChange={(event) => onColourChange(null, Number(event.target.value))}
              className={VALUE}
              data-testid="chords-colour"
            >
              {!shared && <option value="">Mixed</option>}
              {colours.map(({ value, label }) => (
                <option key={value} value={value}>
                  {label}
                </option>
              ))}
            </select>
          </Setting>
          {/* The same chord the arrows and New chord change. */}
          <Setting label={`Chord ${target + 1} only`}>
            <select
              aria-label={`Colour of chord ${target + 1}`}
              title={`How many notes chord ${target + 1} has, and which`}
              value={setup.colours[target]}
              onChange={(event) => onColourChange(target, Number(event.target.value))}
              className={VALUE}
              data-testid={`chord-colour-${target}`}
            >
              {colours.map(({ value, label }) => (
                <option key={value} value={value}>
                  {label}
                </option>
              ))}
            </select>
          </Setting>
        </div>
      </div>
    </DeviceFrame>
  )
}
