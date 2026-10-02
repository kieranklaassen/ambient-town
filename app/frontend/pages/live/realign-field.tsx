// Realign, on the bar above the ruler beside Depth and Age: how long before
// the piece comes round to the same place (`audio/realign.ts`), and a readout
// of when every sound is next at its start together. It is a property of the
// piece, like the two beside it, and the header has no room left for it.

import { infoProps, infoText } from '@kieranklaassen/live-mix/react'

import { REALIGN_CHOICES, REALIGN_LABELS, formatSpan, nextMeetSec, type Realign } from '@/audio/realign'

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
export function realignTitle(realign: Realign, loopEnabled: boolean): string {
  if (!loopEnabled) return 'Realign needs the loop on: played through once, there is nothing to come round to'
  if (realign === 'off') {
    return 'Realign: how long before the piece comes round to the same place. Every pass, each sound repeats with the field. Pick a time and each sound loops at a length of its own, so they slide apart and only meet again then'
  }
  if (realign === 'never') {
    return 'Realign never: each sound loops at a length of its own, chosen so they do not all meet again while anyone is listening. Stop starts them together again'
  }
  return `Realign in ${REALIGN_LABELS[realign]}: each sound loops at a length of its own, chosen so they all come round together in that time, to the nearest whole pass. Stop starts them together again`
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
export function realignInfo(realign: Realign, loopEnabled: boolean): string {
  return infoText(
    'How long before the piece comes round to the same place. Every pass, each sound repeats with the field. With a time, each sound loops at a length of its own, a little longer than the field, so the sounds slide apart and are all back at their start together only then.',
    !loopEnabled && 'Locked while the loop is off: played through once, there is nothing to come round to.',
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

const NO_LANES: readonly RealignLane[] = []

interface RealignFieldProps {
  realign: Realign
  onChange: (realign: Realign) => void
  /** Played through once there is nothing to come round to: the choice is locked. */
  loopEnabled: boolean
  /** How long the timeline has run is read from here: the countdown listens to it. */
  playhead: PlayheadStore
  /** How often the lanes are all at their start together, in seconds. */
  meetsEverySec: number
  /** The sounds whose lanes have a length of their own, with that length: what the readout's hint lists. */
  lanes?: readonly RealignLane[]
}

/** The realign choice, and while one is set, the countdown to when the sounds next meet. */
export default function RealignField({
  realign,
  onChange,
  loopEnabled,
  playhead,
  meetsEverySec,
  lanes = NO_LANES,
}: RealignFieldProps) {
  return (
    <>
      <label
        className="flex shrink-0 items-stretch border-l border-al-border text-al-muted"
        title={realignTitle(realign, loopEnabled)}
        {...infoProps('Realign', realignInfo(realign, loopEnabled))}
      >
        <span className="flex items-center whitespace-nowrap pl-1 pr-1">Realign</span>
        <select
          aria-label="Realign"
          value={realign}
          disabled={!loopEnabled}
          onChange={(event) => onChange(event.target.value as Realign)}
          className="al-field w-[4.75rem] bg-transparent px-1 text-[10px] disabled:opacity-45"
          data-testid="realign"
        >
          {REALIGN_CHOICES.map((choice) => (
            <option key={choice} value={choice}>
              {REALIGN_LABELS[choice]}
            </option>
          ))}
        </select>
      </label>
      {realign !== 'off' && loopEnabled && (
        <span
          className="flex shrink-0 items-center whitespace-nowrap border-l border-al-border bg-al-sunken px-1.5 font-mono text-[10px] tabular-nums text-al-muted"
          title={meetsTitle(lanes)}
          data-testid="realign-meets"
          {...infoProps('Meets in', meetsInfo(lanes))}
        >
          <span className="pr-1 text-al-dim">meets in</span>
          <MeetsIn playhead={playhead} everySec={meetsEverySec} />
        </span>
      )}
    </>
  )
}

/**
 * How long until the lanes are all at their start together again. It counts
 * down as the playhead moves, so it listens to it itself: this is rendered
 * again when the time it shows changes, and the bar around it is not.
 */
function MeetsIn({ playhead, everySec }: { playhead: PlayheadStore; everySec: number }) {
  const meetsIn = usePlayheadSelector(playhead, (_sec, elapsedSec) => formatSpan(nextMeetSec(everySec, elapsedSec)))
  return <span className="text-al-control-value">{meetsIn}</span>
}
