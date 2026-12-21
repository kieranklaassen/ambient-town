import { Fragment, memo, useEffect, useMemo, useRef, type CSSProperties, type ReactNode } from 'react'

import { Card, Chevron, Choice, DeviceFrame, Dropdown, Group, infoProps, infoText, MainAction, PlainAction, Room, Tick } from '@kieranklaassen/live-mix/react'


import {
  CHORD_FEELS,
  CHORD_LENGTHS,
  CHORD_OCTAVES,
  CHORD_RHYTHMS,
  CHORD_SLOTS,
  DEFAULT_CHORDS,
  chordColours,
  chordKeyName,
  chordNames,
  chordPalette,
  type ChordChoice,
  type ChordSetup,
} from '@/audio/chords'
import type { ScaleLock } from '@/audio/play-tools'
import { keyLine, keysLine } from './info-keys'
import { secondsShort } from './time-text'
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
  /** The chord the swaps, the step buttons, the keys and Any change. */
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
  /** Sends the swaps to another place while the loop is held on one: the hold stays where it is. */
  onAim: (slot: number) => void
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

/** A chord's name as the parts a narrow card may break it into: at its bracket, "C♯m" and "(add♭9)". */
function nameParts(label: string): string[] {
  const bracket = label.indexOf('(')
  return bracket > 0 ? [label.slice(0, bracket), label.slice(bracket)] : [label]
}

/** What the card's CSS sets a name's size by: its letters, those of its longest part, and those of the degree beside it. */
function nameFit(label: string, numeral: string): CSSProperties {
  return {
    '--al-name-chars': label.length,
    '--al-name-part': Math.max(...nameParts(label).map((part) => part.length)),
    '--al-numeral-chars': numeral.length,
  } as CSSProperties
}

/** As many dots as a swap has room for; a chord of more notes can share more. */
const PIPS = 3

/** The keys of an octave that are black, counted from C. */
const BLACK_KEYS = new Set([1, 3, 6, 8, 10])

/**
 * The keys all four chords are drawn on, so that what stays and what moves from one to the next is seen: from the C
 * or the F under the lowest note to the E or the B over the highest, where a white key has no black one beside it.
 */
function keysSpan(chords: readonly { keys: readonly number[] }[]): readonly [number, number] {
  const notes = chords.flatMap(({ keys }) => keys)
  let low = Math.min(...notes)
  let high = Math.max(...notes)
  while (low % 12 !== 0 && low % 12 !== 5) low -= 1
  while (high % 12 !== 4 && high % 12 !== 11) high += 1
  return [low, high]
}

/** What a click on Play does next: a triangle to start, a square to stop. */
function PlayGlyph({ playing }: { playing: boolean }) {
  return (
    <svg viewBox="0 0 10 10" className="size-2.5 shrink-0" aria-hidden="true" fill="currentColor">
      {playing ? <rect x="1.5" y="1.5" width="7" height="7" /> : <path d="M2 1 L9 5 L2 9 Z" />}
    </svg>
  )
}

/** A die: what is new is drawn, not chosen. */
function DiceGlyph() {
  return (
    <svg
      viewBox="0 0 16 16"
      className="size-3 shrink-0"
      aria-hidden="true"
      fill="none"
      stroke="currentColor"
      strokeWidth="1.3"
    >
      <rect x="2.5" y="2.5" width="11" height="11" rx="2" />
      <circle cx="5.8" cy="5.8" r="0.7" fill="currentColor" />
      <circle cx="8" cy="8" r="0.7" fill="currentColor" />
      <circle cx="10.2" cy="10.2" r="0.7" fill="currentColor" />
    </svg>
  )
}

/** A chord on the keys it is played on, at the height it is played: the keys of its notes are lit. */
const KeysPicture = memo(function KeysPicture({ notes, low, high }: { notes: readonly number[]; low: number; high: number }) {
  const white: ReactNode[] = []
  const black: ReactNode[] = []
  let end = 0
  const part = (kind: 'white' | 'black', note: number) =>
    `al-chord-keys__${kind}${notes.includes(note) ? ' al-chord-keys__lit' : ''}`
  for (let note = low; note <= high; note += 1) {
    if (BLACK_KEYS.has(note % 12)) {
      black.push(<rect key={note} x={end - 3} width="6" height="14" className={part('black', note)} />)
    } else {
      // Every C stands a little off the B before it, so the octaves are seen.
      if (note % 12 === 0 && end > 0) end += 4
      white.push(<rect key={note} x={end + 0.6} width="8.8" height="24" className={part('white', note)} />)
      end += 10
    }
  }
  return (
    <svg viewBox={`0 0 ${end} 24`} preserveAspectRatio="none" className="al-chord-keys" aria-hidden="true">
      {white}
      {black}
    </svg>
  )
})

/** How many notes a chord shares with the one it follows: a dot a note. */
function Pips({ count }: { count: number }) {
  return (
    <span className="al-pips" aria-hidden="true">
      {Array.from({ length: Math.min(count, PIPS) }, (_, pip) => (
        <span key={pip} className="al-pip" />
      ))}
    </span>
  )
}

/**
 * How far the chord that sounds is through its length, written on its card frame by frame as the
 * variable its lower edge is drawn from: nothing of React is told.
 */
function useCardProgress(step: number, read: () => number) {
  const cards = useRef<(HTMLButtonElement | null)[]>([])
  const readRef = useRef(read)
  readRef.current = read

  useEffect(() => {
    const card = cards.current[step]
    if (!card || typeof requestAnimationFrame === 'undefined') return
    let frame = 0
    const draw = () => {
      card.style.setProperty('--lm-card-progress', readRef.current().toFixed(3))
      frame = requestAnimationFrame(draw)
    }
    draw()
    return () => {
      cancelAnimationFrame(frame)
      card.style.removeProperty('--lm-card-progress')
    }
  }, [step])

  return cards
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
 * the control that swaps them while they sound. A row on top plays the loop,
 * says how it goes on and draws four new chords;
 * under it the loop as four cards, left to right in the order they sound;
 * under the cards the key's seven chords in a ring of thirds, so a chord's
 * neighbours are the ones nearest to it: a press puts that chord in the place
 * of the picked card. The settings are named pickers along the bottom. How
 * much of this a lower bar or a phone shows is said in the stylesheet
 * (`al-chords`).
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
  onAim,
  onGenerate,
  onSwap,
  onNudge,
  onColourChange,
  onFeelChange,
  onSetupChange,
}: ChordsPanelProps) {
  // A held loop plays its chord voiced for itself: the notes a place names are the ones it sounds with then.
  const names = useMemo(() => chordNames(setup, scale, hold), [setup, scale, hold])
  const [low, high] = keysSpan(names)
  // While the loop stays on a chord, a swap is heard against that chord itself.
  const rows = useMemo(
    () =>
      CHORD_SLOTS.map((slot) => chordPalette(setup, scale, slot, hold === slot ? slot : undefined)),
    [setup, scale, hold],
  )
  const colours = chordColours(setup.feel)
  const shared = setup.colours.every((colour) => colour === setup.colours[0])
  // The Steps feel counts no shared notes: its swaps have no dots.
  const counted = rows[0][0].shared !== null
  // A chord of four or five notes can share more than the three dots show.
  const crowded = rows[target].some((choice) => (choice.shared ?? 0) > PIPS)
  // The chord a swap is heard after: the one before the picked place, or the held chord itself.
  const before = hold === target ? 'the chord it replaces' : `${names[(target + 3) % 4].label} before it`
  // What the info view says about each setting, on its name and on its picker alike.
  const feel = CHORD_FEELS.find(({ id }) => id === setup.feel)
  // A chord's length in seconds, at the tempo as it is now: read when it is shown.
  const chordSec = (CHORD_LENGTHS.find(({ value }) => value === setup.length) ?? CHORD_LENGTHS[0]).seconds
  const cards = useCardProgress(step, progress)
  const settingInfo = {
    feel: `The style the four chords are composed and voiced in. ${
      feel ? `${feel.label}: ${feel.description}. ` : ''
    }Choosing a feel brings its own rhythm with it.`,
    rhythm:
      'Whether each chord sounds for its whole length (Sustain) or is struck again and again at an even pace: Halves is the slowest, Eighths the fastest, and Offbeats strikes between the pulses.',
    length: `How long each chord lasts before the next one starts: ${secondsShort(chordSec)} now, so the four chords take ${secondsShort(chordSec * 4)} to come round.`,
    octave: 'How high the chords sit: the octave they are built in, from 2 (low) to 5 (high).',
    colour: `Which notes all four chords are made of: ${colours
      .map(({ label }) => label)
      .join(', ')}. Mixed says that the four differ; a choice here makes them alike.`,
    one: `Which notes chord ${target + 1} alone is made of; the other three keep theirs. It is the card with the frame, the one edits go to.`,
  }

  return (
    <DeviceFrame
      title="Chords"
      info={infoText(
        'A note source in front of the instrument: a loop of four chords in the key set in Play, which plays the instrument by itself.',
        'The row on top plays and renews the chords, the cards are the loop from left to right, the row under them swaps the picked chord while it sounds, and the settings along the bottom shape them.',
      )}
      actions={
        <span
          className="al-chords__key"
          title="The chords are in the key set in Play"
          data-testid="chords-key"
          {...infoProps(
            'Key of the chords',
            'The seven chords of the row of swaps come from this key and scale. It is set in the Play block: change it there and all four chords follow.',
          )}
        >
          In {chordKeyName(scale)}
        </span>
      }
      // The body is as tall as the strip leaves it, and lays itself out by that height.
      className={`al-chords-frame ${LIST_FRAME}`}
      data-testid="device-chords"
    >
      <Room className="al-chords">
        <div className="al-chords__sheet">
          <div className="al-chords__bar">
            <MainAction
              icon={<PlayGlyph playing={playing} />}
              tone={playing ? 'fill' : 'line'}
              aria-label="Play"
              aria-pressed={playing}
              disabled={!enabled}
              title="Play the four chords on the instrument, in time with the timeline while it runs"
              onClick={() => onPlayingChange(!playing)}
              data-testid="chords-play"
              {...infoProps(
                playing ? 'Stop chords' : 'Play chords',
                !enabled
                  ? 'Waits for the audio engine: until it runs there is no instrument for the chords to play.'
                  : playing
                    ? 'Stops the chords and lets go of the notes they hold.'
                    : 'Plays the four chords on the instrument, one after the other and round again. While the field plays they keep time with it, and an export has them in it.',
              )}
            >
              {playing ? 'Stop' : <span>Play<span className="al-chords__loop-word"> the loop</span></span>}
            </MainAction>
            <Tick
              on={hold !== null}
              onChange={onHoldChange}
              title="Stay on one chord until you move on: press another card, or swap it in the row under the cards"
              data-testid="chords-hold"
              {...infoProps(
                'Hold',
                hold !== null
                  ? `On: the loop stays on chord ${hold + 1}. Press another card to move there, or swap the held chord in the row under the cards. Off, the four go round again.`
                  : `Stays on one chord instead of going round: chord ${target + 1}, the card with the frame. From there you move on by hand, with a press on another card or on a swap.`,
              )}
            >
              Hold<span className="al-chords__says"> one chord</span>
            </Tick>
            <Tick
              on={drift}
              onChange={onDriftChange}
              title="Each time the loop comes round, one chord moves on by itself. The first stays as home."
              data-testid="chords-drift"
              {...infoProps(
                'Drift',
                infoText(
                  drift
                    ? 'On: each time the loop has come round, one chord is replaced by a new one that fits its neighbours. The second, third and fourth take turns and the first stays as home. Nothing drifts while Hold is on.'
                    : 'Lets the chords move on by themselves: each time the loop has come round, one of them is replaced by a new one that fits its neighbours. The first chord stays as home.',
                  'The piece keeps this switch and the chords the drift starts from, and turning it is an undo step. Where the chords have got to is worked out from the seed of the piece each time and not saved.',
                ),
              )}
            >
              Drift<span className="al-chords__says"> one changes each round</span>
            </Tick>
            <PlainAction
              className="al-chords__new"
              icon={<DiceGlyph />}
              title="Compose four new chords"
              onClick={() => onGenerate(null)}
              data-testid="chords-generate"
              {...infoProps(
                'New four',
                'Composes four new chords in the current feel and key, in place of all four. One undo step.',
              )}
            >
              New four
            </PlainAction>
          </div>
          <div
            className="al-chords__loop"
            data-testid="chords-loop"
            {...infoProps(
              'The loop',
              'The four chords play from left to right, then start again at the first. The card that sounds is marked, and the card with the frame is the one the swaps go to.',
            )}
          >
            {CHORD_SLOTS.map((slot) => {
              const current = rows[slot].find((choice) => choice.current)
              return (
                <Fragment key={slot}>
                  {slot > 0 && (
                    <span className="al-chords__then" aria-hidden="true">
                      <Chevron />
                    </span>
                  )}
                  <Card
                    ref={(card) => {
                      cards.current[slot] = card
                    }}
                    picked={target === slot}
                    active={step === slot}
                    aria-current={step === slot ? 'step' : undefined}
                    title={`${names[slot].detail}. ${
                      hold === null ? 'Press to pick this chord for swapping.' : 'Press to move to this chord.'
                    }`}
                    onClick={() => onPick(slot)}
                    className="al-chord-card"
                    data-testid={`chord-${slot}`}
                    {...infoProps(
                      `Chord ${slot + 1}`,
                      infoText(
                        hold === slot
                          ? 'The loop is held on this chord: it sounds until you move on. A press on another of the four moves there.'
                          : hold !== null
                            ? 'Moves the held loop to this chord: it sounds from now on and stays.'
                            : target === slot
                              ? `The swaps under the cards, the step buttons and the notes of chord ${slot + 1} work on this chord now. A press keeps them on it or, if they were kept on it already, lets them follow the chord that sounds again.`
                              : `Picks this chord: the swaps under the cards, the step buttons, the [ and ] keys and the notes of chord ${slot + 1} go to it.`,
                        `${names[slot].detail}.${
                          step === slot ? ' It sounds now: the line along its lower edge shows how far through it is.' : ''
                        }`,
                        `Each chord lasts ${secondsShort(chordSec)}.`,
                      ),
                    )}
                  >
                    <span className="al-chord-card__face">
                      <span className="al-chord-card__place" aria-hidden="true">
                        {slot + 1}
                      </span>
                      <span className="al-chord-card__state" data-testid={`chord-state-${slot}`}>
                        {step === slot ? (
                          <span className="al-chord-card__sounding">sounding</span>
                        ) : (
                          hold === slot && 'held'
                        )}
                      </span>
                      <span className="al-chord-card__chord">
                        <span
                          className="al-chord-card__name"
                          // How many letters the name and the degree have: a name too long for its card is set smaller by them, so the degree stays.
                          style={nameFit(names[slot].label, current?.numeral ?? '')}
                          data-testid={`chord-name-${slot}`}
                        >
                          {/* A narrow card breaks the name at its bracket. */}
                          {nameParts(names[slot].label).map((part, index) => (
                            <Fragment key={index}>
                              {index > 0 && <wbr />}
                              {part}
                            </Fragment>
                          ))}
                        </span>
                        <span className="al-chord-card__numeral" data-testid={`chord-numeral-${slot}`}>
                          {current?.numeral}
                        </span>
                      </span>
                      <span className="al-chord-card__notes" data-testid={`chord-notes-${slot}`}>
                        {spelled(current?.notes ?? '')}
                      </span>
                      <KeysPicture notes={names[slot].keys} low={low} high={high} />
                    </span>
                  </Card>
                </Fragment>
              )
            })}
          </div>
          <div
            className="al-chords__swaps"
            data-held={hold !== null || undefined}
            data-testid="chords-ring"
            {...infoProps(
              `Swaps for chord ${target + 1}`,
              counted
                ? infoText(
                    `The seven chords of the key in a ring of thirds: neighbours share two of their three notes. A press puts that chord in place ${target + 1} of the loop, the card with the frame, also while it sounds.`,
                    `Each dot is a note it shares with ${
                      hold === target ? 'the chord it replaces' : 'the chord before'
                    }: the more, the smoother the change.${crowded ? ' Three dots stand for three or more.' : ''}`,
                  )
                : `The seven notes of the scale, step by step: in this feel one voice moves over the home chord. A press puts that note in place ${target + 1} of the loop, the card with the frame, also while it sounds.`,
            )}
          >
            {/* All of the chord in hand is in this row: its notes, the seven it may be swapped for, and one nobody chose. */}
            <Group
              name={`Chord ${target + 1}`}
              className="al-chords__one"
              {...infoProps(`Chord ${target + 1}`, `All of this row goes to chord ${target + 1}, the card with the frame: its own notes, then the chord that stands there.`)}
            >
              {hold !== null && (
                <Choice
                  label="The chord the swaps go to"
                  value={target}
                  onChange={onAim}
                  options={CHORD_SLOTS.map((slot) => ({
                    value: slot,
                    label: slot + 1,
                    props: {
                      'aria-label': `Swaps go to chord ${slot + 1}`,
                      'data-testid': `chords-aim-${slot}`,
                      ...infoProps(
                        `Swaps go to chord ${slot + 1}`,
                        slot === hold
                          ? `The swaps, the step buttons and Any go to chord ${slot + 1}, the one the loop is held on.`
                          : `Sends the swaps, the step buttons and Any to chord ${slot + 1} while the loop stays held on chord ${hold + 1}. A press on a card moves the loop there.`,
                      ),
                    },
                  }))}
                />
              )}
              <Dropdown
                label={`Colour of chord ${target + 1}`}
                title={`How many notes chord ${target + 1} has, and which`}
                value={setup.colours[target]}
                onChange={(event) => onColourChange(target, Number(event.target.value))}
                data-testid={`chord-colour-${target}`}
                data-usual={shared ? '' : undefined}
                {...infoProps(`Notes of chord ${target + 1}`, settingInfo.one)}
              >
                {colours.map(({ value, label }) => (
                  <option key={value} value={value}>
                    {label}
                  </option>
                ))}
              </Dropdown>
            </Group>
            {/* What the row of swaps is, line by line: the chords on its first, what their dots count on its second. */}
            <span className="al-chords__for">
              <span data-testid="chords-swap-title">Swap for</span>
              {counted && (
                <span
                  className="al-chords__legend"
                  data-testid="chords-legend"
                  {...infoProps(
                    'Dots',
                    `Each dot is a note the chord shares with ${
                      hold === target ? 'the chord it replaces' : 'the chord before'
                    }: the more, the smoother the change.${crowded ? ' Three dots stand for three or more.' : ''}`,
                  )}
                >
                  <i aria-hidden="true" /> shared<span> note</span>
                </span>
              )}
            </span>
            <PlainAction
              className="al-chords__step"
              icon={<Chevron back />}
              aria-label={`Chord ${target + 1} one step down the ring`}
              title={`Chord ${target + 1} moves to its nearest neighbour on the left ( [ )`}
              onClick={() => onNudge(-1)}
              data-testid="chords-nudge-down"
              {...infoProps(
                'Step left',
                infoText(
                  `Moves chord ${target + 1} one step to the left in the row of swaps: to its nearest relative, the gentlest change there is. From the first it goes round to the last.`,
                  keyLine('chord.nudgeDown'),
                ),
              )}
            />
            <Choice
              fill
              tall
              label={`Swaps for chord ${target + 1}`}
              className="al-chords__ring"
              value={setup.degrees[target]}
              onChange={(degree) => onSwap(degree, target)}
              options={rows[target].map((choice) => ({
                value: choice.degree,
                label: (
                  <span className="al-chord">
                    <span className="al-chord__head" data-testid={`chord-head-${choice.degree}`}>
                      <span>{choice.label}</span>
                      <span className="al-chord__numeral">{choice.numeral}</span>
                    </span>
                    {choice.shared !== null && <Pips count={choice.shared} />}
                  </span>
                ),
                props: {
                  'aria-label': `Chord ${target + 1}: ${choice.label}`,
                  title: choiceTitle(choice, before),
                  'data-testid': `chord-cell-${target}-${choice.degree}`,
                  'data-shared': choice.shared ?? undefined,
                  ...infoProps(
                    `Chord ${target + 1}: ${choice.label}`,
                    infoText(
                      choice.current
                        ? `${choice.label} (${choice.numeral}) is the chord in place ${target + 1} now: ${choice.notes}.`
                        : `Puts ${choice.label} (${choice.numeral}: ${choice.notes}) in place ${target + 1} of the loop; the other three stay. One undo step.`,
                      choice.shared !== null && `The dots: it shares ${plural(choice.shared, 'note')} with ${before}.`,
                      keysLine(`Shift+${choice.degree + 1}`),
                    ),
                  ),
                },
              }))}
            />
            <PlainAction
              className="al-chords__step"
              icon={<Chevron />}
              aria-label={`Chord ${target + 1} one step up the ring`}
              title={`Chord ${target + 1} moves to its nearest neighbour on the right ( ] )`}
              onClick={() => onNudge(1)}
              data-testid="chords-nudge-up"
              {...infoProps(
                'Step right',
                infoText(
                  `Moves chord ${target + 1} one step to the right in the row of swaps: to its nearest relative on that side. From the last it goes round to the first.`,
                  keyLine('chord.nudgeUp'),
                ),
              )}
            />
            <PlainAction
              className="al-chords__any"
              icon={<DiceGlyph />}
              aria-label={`New chord ${target + 1}`}
              title={`A new chord in place ${target + 1}, chosen to fit its neighbours`}
              onClick={() => onGenerate(target)}
              data-testid="chords-another"
              {...infoProps(
                'New chord',
                `Replaces chord ${target + 1} alone with a new one chosen to fit its neighbours; the other three stay. Chord ${target + 1} is the card with the frame.`,
              )}
            >
              Any
            </PlainAction>
          </div>
          <div
            className="al-chords__settings"
            data-testid="chords-settings"
            {...infoProps(
              'Chord settings',
              'What goes for all four chords: the notes they are made of, their feel, rhythm, length and octave. Each change is saved with the arrangement and is one undo step.',
            )}
          >
            <Group beside name="All four" className="al-chords__all" {...infoProps('Notes of all four', settingInfo.colour)}>
              <Dropdown
                label="Colour of all four chords"
                title="How many notes the chords have, and which: all four at once"
                value={shared ? setup.colours[0] : ''}
                onChange={(event) => onColourChange(null, Number(event.target.value))}
                data-testid="chords-colour"
                data-usual={shared && setup.colours[0] === DEFAULT_CHORDS.colours[0] ? '' : undefined}
                {...infoProps('Notes of all four', settingInfo.colour)}
              >
                {!shared && <option value="">Mixed</option>}
                {colours.map(({ value, label }) => (
                  <option key={value} value={value}>
                    {label}
                  </option>
                ))}
              </Dropdown>
            </Group>
            <Group beside name="Feel" {...infoProps('Feel', settingInfo.feel)}>
              <Dropdown
                label="Feel"
                title={feel?.description ?? 'Feel'}
                value={setup.feel}
                onChange={(event) => onFeelChange(Number(event.target.value))}
                data-testid="chords-feel"
                data-usual={setup.feel === DEFAULT_CHORDS.feel ? '' : undefined}
                {...infoProps('Feel', settingInfo.feel)}
              >
                {CHORD_FEELS.map(({ id, label }) => (
                  <option key={id} value={id}>
                    {label}
                  </option>
                ))}
              </Dropdown>
            </Group>
            <Group beside name="Rhythm" {...infoProps('Rhythm', settingInfo.rhythm)}>
              <Dropdown
                label="Rhythm"
                title="Hold each chord, or pulse it"
                value={setup.rhythm}
                onChange={(event) => onSetupChange({ rhythm: Number(event.target.value) })}
                data-testid="chords-rhythm"
                data-usual={setup.rhythm === DEFAULT_CHORDS.rhythm ? '' : undefined}
                {...infoProps('Rhythm', settingInfo.rhythm)}
              >
                {CHORD_RHYTHMS.map(({ value, label }) => (
                  <option key={value} value={value}>
                    {label}
                  </option>
                ))}
              </Dropdown>
            </Group>
            <Group beside name="Each chord" {...infoProps('Each chord', settingInfo.length)}>
              <Dropdown
                label="Chord length"
                title="How long each chord lasts"
                value={setup.length}
                onChange={(event) => onSetupChange({ length: Number(event.target.value) })}
                className="font-mono"
                data-testid="chords-length"
                data-usual={setup.length === DEFAULT_CHORDS.length ? '' : undefined}
                {...infoProps('Each chord', settingInfo.length)}
              >
                {CHORD_LENGTHS.map(({ value, seconds }) => (
                  <option key={value} value={value}>
                    {secondsShort(seconds)}
                  </option>
                ))}
              </Dropdown>
            </Group>
            <Group beside name="Octave" {...infoProps('Octave', settingInfo.octave)}>
              <Dropdown
                label="Octave"
                title="The octave the chords are built in"
                value={setup.octave}
                onChange={(event) => onSetupChange({ octave: Number(event.target.value) })}
                className="font-mono"
                data-testid="chords-octave"
                data-usual={setup.octave === DEFAULT_CHORDS.octave ? '' : undefined}
                {...infoProps('Octave', settingInfo.octave)}
              >
                {CHORD_OCTAVES.map((octave) => (
                  <option key={octave} value={octave}>
                    {octave}
                  </option>
                ))}
              </Dropdown>
            </Group>
          </div>
        </div>
      </Room>
    </DeviceFrame>
  )
}
