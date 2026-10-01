import { useMemo } from 'react'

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
  /** The chord the arrows, the keys and Another change. */
  target: number
  /** One chord moves on by itself each time the loop comes round. */
  drift: boolean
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
const SIDE = 'al-cell h-5 w-full justify-start border-r-0 border-b border-al-border px-1.5'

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

function plural(count: number, word: string): string {
  return `${count} ${word}${count === 1 ? '' : 's'}`
}

function choiceTitle(choice: ChordChoice, before: string): string {
  const shared =
    choice.shared === null ? '' : ` Shares ${plural(choice.shared, 'note')} with ${before}.`
  return `${choice.label} (${choice.numeral}): ${choice.notes}.${shared}`
}

/**
 * Four chords that play the instrument, in front of it as a note source, and
 * the control that swaps them while they sound: a grid with the loop's four
 * places down the side and the key's seven chords across, in a ring of
 * thirds, so a chord's neighbours are the ones nearest to it. A click on the
 * grid puts that chord in that place.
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

  return (
    <DeviceFrame
      title="Chords"
      actions={
        <span
          className="text-[10px] text-al-dim"
          title="The chords are in the key of the Scale bar above the keys"
          data-testid="chords-key"
        >
          {chordKeyName(scale)}
        </span>
      }
      className="w-[500px] shrink-0"
      data-testid="device-chords"
    >
      <div className="flex h-full text-[11px]">
        <div className="flex w-20 shrink-0 flex-col border-r border-al-border">
          <button
            type="button"
            aria-pressed={playing}
            disabled={!enabled}
            title="Play the four chords on the instrument, in time with the timeline while it runs"
            onClick={() => onPlayingChange(!playing)}
            className={`${SIDE} ${playing ? 'al-cell--on' : ''}`}
            data-testid="chords-play"
          >
            Play
          </button>
          <button
            type="button"
            aria-pressed={hold !== null}
            title="Stay on one chord until you move on: click another of the four by name, or change it on the grid"
            onClick={() => onHoldChange(hold === null)}
            className={`${SIDE} ${hold !== null ? 'al-cell--on' : ''}`}
            data-testid="chords-hold"
          >
            Hold
          </button>
          <button
            type="button"
            aria-pressed={drift}
            title="Each time the loop comes round, one chord moves on by itself. The first stays as home."
            onClick={() => onDriftChange(!drift)}
            className={`${SIDE} ${drift ? 'al-cell--on' : ''}`}
            data-testid="chords-drift"
          >
            Drift
          </button>
          <button
            type="button"
            title="Compose four new chords"
            onClick={() => onGenerate(null)}
            className={SIDE}
            data-testid="chords-generate"
          >
            Generate
          </button>
          <button
            type="button"
            title={`A new chord in place ${target + 1}, chosen to fit its neighbours`}
            onClick={() => onGenerate(target)}
            className={SIDE}
            data-testid="chords-another"
          >
            Another
          </button>
          <div className="flex h-5 shrink-0 items-stretch">
            <button
              type="button"
              aria-label={`Chord ${target + 1} one step down the ring`}
              title={`Chord ${target + 1} moves to its nearest neighbour on the left ( [ )`}
              onClick={() => onNudge(-1)}
              className="al-cell flex-1 px-0"
              data-testid="chords-nudge-down"
            >
              <Chevron direction={-1} />
            </button>
            <button
              type="button"
              aria-label={`Chord ${target + 1} one step up the ring`}
              title={`Chord ${target + 1} moves to its nearest neighbour on the right ( ] )`}
              onClick={() => onNudge(1)}
              className="al-cell flex-1 border-r-0 px-0"
              data-testid="chords-nudge-up"
            >
              <Chevron direction={1} />
            </button>
          </div>
        </div>
        <div className="flex min-w-0 flex-1 flex-col">
          <div className={BAR}>
            <select
              aria-label="Feel"
              title={CHORD_FEELS.find(({ id }) => id === setup.feel)?.description ?? 'Feel'}
              value={setup.feel}
              onChange={(event) => onFeelChange(Number(event.target.value))}
              className="al-field w-[120px] shrink-0 border-r border-al-border"
              data-testid="chords-feel"
            >
              {CHORD_FEELS.map(({ id, label }) => (
                <option key={id} value={id}>
                  {label}
                </option>
              ))}
            </select>
            <select
              aria-label="Rhythm"
              title="Hold each chord, or pulse it"
              value={setup.rhythm}
              onChange={(event) => onSetupChange({ rhythm: Number(event.target.value) })}
              className="al-field w-[100px] shrink-0 border-r border-al-border"
              data-testid="chords-rhythm"
            >
              {CHORD_RHYTHMS.map(({ value, label }) => (
                <option key={value} value={value}>
                  {label}
                </option>
              ))}
            </select>
            <select
              aria-label="Chord length"
              title="How long each chord lasts"
              value={setup.length}
              onChange={(event) => onSetupChange({ length: Number(event.target.value) })}
              className="al-field w-[100px] shrink-0 border-r border-al-border"
              data-testid="chords-length"
            >
              {CHORD_LENGTHS.map(({ value, seconds }) => (
                <option key={value} value={value}>
                  {seconds} s
                </option>
              ))}
            </select>
            <select
              aria-label="Octave"
              title="The octave the chords are built in"
              value={setup.octave}
              onChange={(event) => onSetupChange({ octave: Number(event.target.value) })}
              className="al-field min-w-0 flex-1"
              data-testid="chords-octave"
            >
              {CHORD_OCTAVES.map((octave) => (
                <option key={octave} value={octave}>
                  Oct {octave}
                </option>
              ))}
            </select>
          </div>
          <div className={BAR} data-testid="chords-ring">
            <span className="w-[60px] shrink-0 border-r border-al-border" />
            {rows[0].map(({ degree, label, numeral }) => (
              <span
                key={degree}
                title={`${label} (${numeral})`}
                className="al-chord-head w-10 shrink-0 border-r border-al-border"
                data-testid={`chord-head-${degree}`}
              >
                {label}
              </span>
            ))}
            <select
              aria-label="Colour of all four chords"
              title="How many notes the chords have, and which: all four at once"
              value={shared ? setup.colours[0] : ''}
              onChange={(event) => onColourChange(null, Number(event.target.value))}
              className="al-field min-w-0 flex-1"
              data-testid="chords-colour"
            >
              {!shared && <option value="">Mixed</option>}
              {colours.map(({ value, label }) => (
                <option key={value} value={value}>
                  {label}
                </option>
              ))}
            </select>
          </div>
          {CHORD_SLOTS.map((slot) => {
            const before =
              hold === slot ? 'the chord it replaces' : `${names[(slot + 3) % 4].label} before it`
            return (
              <div
                key={slot}
                className={`${BAR} last:border-b-0`}
                data-testid={`chord-row-${slot}`}
                data-sounding={step === slot || undefined}
              >
                <button
                  type="button"
                  aria-current={step === slot ? 'step' : undefined}
                  aria-pressed={target === slot}
                  title={`${names[slot].detail}. ${
                    hold === null
                      ? 'Click to point the arrows, the keys and Another at this chord.'
                      : 'Click to move to this chord.'
                  }`}
                  onClick={() => onPick(slot)}
                  className={`al-cell w-[60px] justify-start gap-1.5 px-1.5 ${
                    step === slot ? 'al-cell--on' : ''
                  } ${target === slot ? 'al-cell--target' : ''}`}
                  data-testid={`chord-${slot}`}
                >
                  <span className="opacity-60" aria-hidden="true">
                    {slot + 1}
                  </span>
                  <span className="truncate" data-testid={`chord-name-${slot}`}>
                    {names[slot].label}
                  </span>
                </button>
                {rows[slot].map((choice) => (
                  <button
                    key={choice.degree}
                    type="button"
                    aria-pressed={choice.current}
                    aria-label={`Chord ${slot + 1}: ${choice.label}`}
                    title={choiceTitle(choice, before)}
                    onClick={() => onSwap(choice.degree, slot)}
                    className={`al-cell al-chord w-10 ${choice.current ? 'al-chord--on' : ''}`}
                    data-testid={`chord-cell-${slot}-${choice.degree}`}
                    data-shared={choice.shared ?? undefined}
                  >
                    {choice.current ? choice.numeral : null}
                  </button>
                ))}
                <select
                  aria-label={`Colour of chord ${slot + 1}`}
                  title="How many notes this chord has, and which"
                  value={setup.colours[slot]}
                  onChange={(event) => onColourChange(slot, Number(event.target.value))}
                  className="al-field min-w-0 flex-1"
                  data-testid={`chord-colour-${slot}`}
                >
                  {colours.map(({ value, label }) => (
                    <option key={value} value={value}>
                      {label}
                    </option>
                  ))}
                </select>
              </div>
            )
          })}
        </div>
      </div>
    </DeviceFrame>
  )
}
