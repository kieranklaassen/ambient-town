import { infoProps } from '@kieranklaassen/live-mix/react'

import { CONTROL_MODE, PLAY_HERE, controlModeInfo, offerNote, playHereInfo, type SwitchedOff } from './station-words'
import { useSwitchedOff, type StationNotes } from './use-station-notes'

interface StationOfferProps {
  /** The page's station as it is shown (`useStationNotes`). */
  station: StationNotes
  /**
   * The offer stands over the field: in focus mode, and under the one-row bar
   * of a small screen. Under a finger it is then 40px tall, with its words on
   * two lines. In the two-row bar it keeps the row's height, since that bar
   * gains no row.
   */
  overField: boolean
}

/**
 * One of the top bar's notes: another station of the account plays, and this
 * one is asked whether to control it or to play as well. It names that
 * station, and stays until one of the two is pressed or the main station
 * goes. The answer is remembered for the browser, so under a finger each of
 * the two is as wide as a tab of the focus bar: a wrong press here stays.
 */
export default function StationOffer({ station, overField }: StationOfferProps) {
  if (station.role !== 'offered') return null
  const note = offerNote(station.main)
  const cell = 'al-cell border-l border-r-0 pointer-coarse:min-w-16'
  return (
    <div
      className={`al-note-cells gap-1 pl-1.5 text-[10px] text-al-text ${overField ? 'pointer-coarse:h-10!' : ''}`}
      role="status"
      data-testid="station-offer"
      {...infoProps(note.heading, note.info)}
    >
      {/* Under a finger the offer is two rows tall, and the question is read whole on two lines. */}
      <span
        className={`min-w-0 truncate ${overField ? 'pointer-coarse:line-clamp-2 pointer-coarse:leading-[13px] pointer-coarse:whitespace-normal' : ''}`}
        title={note.text}
      >
        {note.text}
      </span>
      <button
        type="button"
        onClick={() => station.choose('control')}
        className={`${cell} text-al-accent`}
        data-testid="station-offer-control"
        {...infoProps(CONTROL_MODE, controlModeInfo(station.main))}
      >
        {CONTROL_MODE}
      </button>
      <button
        type="button"
        onClick={() => station.choose('play')}
        className={cell}
        data-testid="station-offer-play"
        {...infoProps(PLAY_HERE, playHereInfo('offered', station.main))}
      >
        {PLAY_HERE}
      </button>
    </div>
  )
}

/**
 * The note that holds, among the top bar's notes: a line that passes for its
 * few seconds, and otherwise the one that stays while its condition does.
 * Which one is decided in `useStationNotes`.
 */
export function StationNoteLine({ station }: { station: StationNotes }) {
  const { note } = station
  if (!note) return null
  return (
    <p
      className="truncate px-1.5 text-[10px] text-al-muted"
      role="status"
      data-testid={note.passing ? 'station-passing' : 'station-note'}
      title={note.text}
      {...infoProps(note.heading, note.info)}
    >
      {note.text}
    </p>
  )
}

/**
 * The line of a pane that is switched off on a remote, for a pane with no
 * place of its own to say it. Nothing on a station that plays.
 */
export function SwitchedOffLine({ what, className = '' }: { what: SwitchedOff; className?: string }) {
  const off = useSwitchedOff(what)
  if (!off) return null
  return (
    <p
      className={`px-1.5 py-0.5 text-[10px] leading-4 text-al-muted ${className}`}
      data-testid={`switched-off-${what}`}
      {...infoProps(off.heading, off.info)}
    >
      {off.text}
    </p>
  )
}
