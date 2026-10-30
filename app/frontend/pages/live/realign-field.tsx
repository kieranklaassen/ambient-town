// Repeats, on the bar above the ruler beside Length: how long before the
// piece comes round to the same place (`audio/realign.ts`), and a readout of
// when every sound is next at its start together. It is a property of the
// piece, like the groups beside it, and the header has no room left for it.
// The choice opens as a list, where each time says in a sentence what it does.

import { useEffect, useId, useRef, useState } from 'react'

import { BarGroup, BlockHead, ChoiceList, DropdownButton, Figure, Hint, infoProps, infoText, PickerPanel } from '@kieranklaassen/live-mix/react'

import { REALIGN_CHOICES, REALIGN_LABELS, formatSpan, nextMeetSec, type Realign } from '@/audio/realign'

import { LOOP_WHOLE_HOW } from './loop-selection'
import { usePlayheadSelector, type PlayheadStore } from './playhead-store'

/** One sound's lane, as the readout names it. */
export interface RealignLane {
  name: string
  lengthSec: number
}

/** A lane length as the readout writes it: `32 s`, `36.94 s`. */
export function laneLengthLabel(lengthSec: number): string {
  return `${Number(lengthSec.toFixed(2))} s`
}

/** What the realign choice says, by what is chosen and whether the loop is on. */
export function realignTitle(realign: Realign, loopEnabled: boolean, braced = false): string {
  if (!loopEnabled) return 'Repeats needs the loop on: played through once, there is nothing to come round to'
  if (braced) return `Repeats waits while the loop is around a part of the piece: every sound comes round with that part. ${LOOP_WHOLE_HOW}`
  if (realign === 'off') {
    return 'Repeats: how long before the piece comes round to the same place. Every pass, each sound repeats with the field. Pick a time and each sound loops at a length of its own, so they slide apart and only meet again then'
  }
  if (realign === 'never') {
    return 'Repeats never: each sound loops at a length of its own, chosen so they do not all meet again while anyone is listening. Stop starts them together again'
  }
  return `Repeats in ${REALIGN_LABELS[realign]}: each sound loops at a length of its own, chosen so they all come round together in that time, to the nearest whole pass. Stop starts them together again`
}

/** What the "meets in" readout says when hovered: every lane and its length. */
export function meetsTitle(lanes: readonly RealignLane[]): string {
  if (lanes.length === 0) {
    return 'When every sound is next at its start together. Each sound gets a loop length of its own as it is painted; the first keeps the field’s'
  }
  const listed = lanes.map((lane) => `${lane.name} ${laneLengthLabel(lane.lengthSec)}`).join(', ')
  return `When every sound is next at its start together. Loop lengths: ${listed}. A sound not listed loops with the field`
}

/** What the realign choice does, for the info view: the choice as it stands, and what Stop and pause do to it. */
export function realignInfo(realign: Realign, loopEnabled: boolean, braced = false): string {
  return infoText(
    'How long before the piece comes round to the same place. Every pass, each sound repeats with the field. With a time, each sound loops at a length of its own, a little longer than the field, so the sounds slide apart and are all back at their start together only then.',
    !loopEnabled && 'Locked while the loop is off: played through once, there is nothing to come round to.',
    loopEnabled &&
      braced &&
      `Locked while the loop is around a part of the piece: every sound comes round with that part, and the choice is kept for the whole piece. ${LOOP_WHOLE_HOW}.`,
    loopEnabled && realign === 'never' && 'Set to Never: the lengths share no factor, so the sounds do not all meet again while anyone is listening.',
    loopEnabled &&
      realign !== 'off' &&
      realign !== 'never' &&
      `Set to ${REALIGN_LABELS[realign]}, to the nearest whole pass of the field.`,
    'Stop starts the sounds together again; pause and a click on the ruler keep them as far apart as they had slid.',
  )
}

/** What the "meets in" readout counts, for the info view, with every lane's length. */
export function meetsInfo(lanes: readonly RealignLane[]): string {
  return infoText(
    'Counts down to when every sound is next at its start together, as when the piece began.',
    lanes.length === 0
      ? 'Each sound gets a loop length of its own as it is painted; the first keeps the field’s.'
      : `Loop lengths: ${lanes.map((lane) => `${lane.name} ${laneLengthLabel(lane.lengthSec)}`).join(', ')}. A sound not listed loops with the field.`,
    'Each of those sounds has a playhead in its own colour on the field.',
  )
}

/** What a choice of the list says under its name: what the piece does with it. */
export function realignLine(choice: Realign): string {
  if (choice === 'off') return 'Every sound repeats with the piece, pass after pass.'
  if (choice === 'never') return 'Lengths chosen so the sounds do not all meet again while anyone is listening.'
  return `Each sound loops at a length of its own. All are back together in ${REALIGN_LABELS[choice]}.`
}

/** What a choice of the list does, for the info view. */
function choiceInfo(choice: Realign): string {
  if (choice === 'off') {
    return 'Each sound repeats with the field: the piece is the same every pass, and nothing slides apart.'
  }
  if (choice === 'never') {
    return 'Each sound loops at a length of its own, a little longer than the field. The lengths share no factor, so the sounds do not all meet again while anyone is listening.'
  }
  return `Each sound loops at a length of its own, a little longer than the field, so the sounds slide apart and are all back at their start together in ${REALIGN_LABELS[choice]}, to the nearest whole pass of the field.`
}

/** The list as it opens under its cell, and in a window too narrow for a sentence on one line, where the long ones take two. */
const LIST = { width: 468, height: 227, narrowBelow: 380, narrowHeight: 282 } as const

const NO_LANES: readonly RealignLane[] = []
const nothing = () => {}

interface RealignFieldProps {
  realign: Realign
  onChange: (realign: Realign) => void
  /** Played through once there is nothing to come round to: the choice is locked. */
  loopEnabled: boolean
  /** The loop is around a part of the piece (a loop brace): every sound comes round with it, and the choice waits. */
  braced?: boolean
  /** How long the timeline has run is read from here: the countdown listens to it. */
  playhead: PlayheadStore
  /** How often the lanes are all at their start together, in seconds. */
  meetsEverySec: number
  /** The sounds whose lanes have a length of their own, with that length: what the readout's hint lists. */
  lanes?: readonly RealignLane[]
}

/** The Repeats group: the choice, which opens as a list, and while a time is set, the countdown to when the sounds next meet. */
export default function RealignField({
  realign,
  onChange,
  loopEnabled,
  braced = false,
  playhead,
  meetsEverySec,
  lanes = NO_LANES,
}: RealignFieldProps) {
  const [open, setOpen] = useState(false)
  const listId = useId()
  const cellRef = useRef<HTMLButtonElement | null>(null)
  // The list has no search field: the keys stay on its rows.
  const noSearch = useRef<HTMLInputElement | null>(null)
  // The loop switched off under an open list locks the choice: the list goes with it, and stays closed when the loop is on again.
  const inForce = loopEnabled && !braced
  if (open && !inForce) setOpen(false)
  const narrow = typeof document !== 'undefined' && (document.documentElement.clientWidth || LIST.width) < LIST.narrowBelow
  return (
    <>
      <BarGroup
        ruled
        name="Repeats"
        className="al-piece__repeats"
        title={realignTitle(realign, loopEnabled, braced)}
        {...infoProps('Repeats', realignInfo(realign, loopEnabled, braced))}
      >
        <DropdownButton
          ref={cellRef}
          aria-haspopup="dialog"
          aria-expanded={open}
          aria-controls={open ? listId : undefined}
          disabled={!inForce}
          onClick={() => setOpen(!open)}
          data-testid="realign"
          data-realign={realign}
        >
          {REALIGN_LABELS[realign]}
        </DropdownButton>
        <PickerPanel
          open={open}
          anchorRef={cellRef}
          onClose={() => setOpen(false)}
          label="Repeats"
          id={listId}
          width={LIST.width}
          height={narrow ? LIST.narrowHeight : LIST.height}
          side="below"
          searchRef={noSearch}
          onType={nothing}
          onMove={nothing}
          onEnter={nothing}
          className="al-repeats"
          data-testid="realign-list"
          info={infoProps('Repeats', realignInfo(realign, loopEnabled, braced))}
        >
          <BlockHead title="Repeats">
            <Hint className="al-repeats__says">How long before the piece comes round to the same place</Hint>
          </BlockHead>
          <RepeatsList
            realign={realign}
            onPick={(choice) => {
              setOpen(false)
              if (choice !== realign) onChange(choice)
            }}
          />
          <Hint className="al-repeats__foot">Stop starts the sounds together again. The loop must be on for this.</Hint>
        </PickerPanel>
      </BarGroup>
      {realign !== 'off' && inForce && (
        // After its group, in what room the row has left: the time first, its two words where there is room for them
        // too, and neither where there is not. It never costs the bar a row.
        <span
          className="al-wrapbar__spare al-piece__meets"
          title={meetsTitle(lanes)}
          data-testid="realign-meets"
          {...infoProps('Meets in', meetsInfo(lanes))}
        >
          <span />
          <Hint className="al-piece__meets-words">meets in</Hint>
          <span className="al-piece__meets-time">
            <Figure>
              <MeetsIn playhead={playhead} everySec={meetsEverySec} />
            </Figure>
          </span>
        </span>
      )}
    </>
  )
}

/** The choices as rows, each with its sentence. The keys go to the picked row as the list opens. */
function RepeatsList({ realign, onPick }: { realign: Realign; onPick: (choice: Realign) => void }) {
  const list = useRef<HTMLDivElement>(null)
  useEffect(() => {
    list.current?.querySelector<HTMLElement>('[aria-checked="true"]')?.focus()
  }, [])
  return (
    <ChoiceList
      ref={list}
      label="Repeats"
      className="al-repeats__list"
      value={realign}
      onChange={onPick}
      options={REALIGN_CHOICES.map((choice) => ({
        value: choice,
        name: REALIGN_LABELS[choice],
        line: realignLine(choice),
        props: { 'data-testid': `realign-${choice}`, ...infoProps(REALIGN_LABELS[choice], choiceInfo(choice)) },
      }))}
    />
  )
}

/**
 * How long until the lanes are all at their start together again. It counts
 * down as the playhead moves, so it listens to it itself: this is rendered
 * again when the time it shows changes, and the bar around it is not.
 */
function MeetsIn({ playhead, everySec }: { playhead: PlayheadStore; everySec: number }) {
  const meetsIn = usePlayheadSelector(playhead, (_sec, elapsedSec) => formatSpan(nextMeetSec(everySec, elapsedSec)))
  return <span>{meetsIn}</span>
}
