import type { ReactNode } from 'react'

import { infoProps, type MeterSource } from '@kieranklaassen/live-mix/react'

import { Places, type PlaceItem } from '@/kit'

import { RECORD_MODES, type RecordModeId } from './record-modes'
import { Level } from './signal-flow'

/** The four places of the bottom bar: the Mix, and the three chains a person plays into. */
export type BarPlace = 'mix' | 'sound' | 'instrument' | 'input'

const ICON = {
  width: 14,
  height: 14,
  viewBox: '0 0 14 14',
  fill: 'none',
  stroke: 'currentColor',
  strokeWidth: 1.2,
  strokeLinecap: 'round',
  strokeLinejoin: 'round',
  'aria-hidden': true,
} as const

const ICONS: Record<BarPlace, ReactNode> = {
  mix: <path d="M3 1.5V12.5M7 1.5V12.5M11 1.5V12.5M1.5 8H4.5V10H1.5ZM5.5 4H8.5V6H5.5ZM9.5 6.5H12.5V8.5H9.5Z" />,
  sound: <path d="M1 7C2 3.5 3.2 3.5 4.2 7S6.4 10.5 7.4 7 9.6 3.5 10.6 7 12 9 13 8" />,
  instrument: <path d="M1.5 3.5H12.5V10.5H1.5ZM5 3.5V10.5M9 3.5V10.5" />,
  input: <path d="M5.5 1.5H8.5V7.5H5.5ZM3 6V7C3 8.7 4.3 10 6 10H8C9.7 10 11 8.7 11 7V6M7 10V12.5" />,
}

const PLACES: readonly { id: BarPlace; name: string; title: string }[] = [
  { id: 'mix', name: 'Mix', title: 'The Mix: every channel as a strip' },
  { id: 'sound', name: 'Sound', title: 'The chain of the sound in hand' },
  { id: 'instrument', name: 'Keys', title: 'The chain of the Keys' },
  { id: 'input', name: 'Mic', title: 'The chain of the live input' },
]

const INFO: Record<BarPlace, { title: string; text: string }> = {
  mix: {
    title: 'Mix',
    text: 'One of the four places of the bottom bar, always here at its left edge: every channel as a mixer strip, with its level, pan, mute and solo. The place you are in is lit. The bar has a height of its own in the Mix and in a chain.',
  },
  sound: {
    title: 'Sound chain',
    text: 'One of the four places of the bottom bar: the chain of one painted sound, that of the selected stroke, else of the brush. Every stroke of it runs through the effects there. Its name is under the word, and the thin bar is its level.',
  },
  instrument: {
    title: 'Keys chain',
    text: 'One of the four places of the bottom bar: the chain of the Keys, from what plays them through the chords, the instrument and its effects. The instrument is named under the word, and the thin bar is its level.',
  },
  input: {
    title: 'Mic chain',
    text: 'One of the four places of the bottom bar: the chain of the live input, a microphone or an instrument on the audio input, with Record and its effects. Under the word is whether it is on, or which way of Record is at work, with a lamp at the corner: a moment held by a pedal is said here when Record is put away. The thin bar is its level.',
  },
}

/**
 * What stands under Mic: whether the input is on, unless a way of Record is at work, which is
 * said in its place. A moment can be held by a pedal with the Record panel put away, and nothing
 * else on the page would say so.
 */
export function inputPlaceNote(on: boolean, atWork: readonly RecordModeId[]): string {
  if (atWork.length === 0) return on ? 'On' : 'Off'
  if (atWork.length > 1) return `${atWork.length} ways at work`
  if (atWork[0] === 'freeze') return 'Holding'
  return `${RECORD_MODES.find((one) => one.id === atWork[0])?.label} at work`
}

/** The note of a way at work with its last words set apart, which a place too narrow for all of it leaves off: "Sing", "2 ways". */
function atWorkNote(note: string): ReactNode {
  const rest = ' at work'
  if (!note.endsWith(rest)) return note
  return (
    <>
      {note.slice(0, -rest.length)}
      <span className="al-places__rest">{rest}</span>
    </>
  )
}

/**
 * Where the bottom bar is, and the way to the other three places, at its left edge in every view:
 * a column of four where the bar has a side, a row of four across its first row where it is narrow.
 */
export default function BarPlaces({
  here,
  notes,
  levels,
  atWork = false,
  sound,
  onShow,
  across = false,
}: {
  /** The place that shows; null in the chain of the Master or among the plug-ins, which are neither. */
  here: BarPlace | null
  /** What stands under each word: how many sounds, which sound, which instrument, whether the input is on. */
  notes: Record<BarPlace, string>
  /** What each of the three chains sends on; the Mix has no level of its own. */
  levels: Record<Exclude<BarPlace, 'mix'>, MeterSource | null>
  /** A way of Record is at work: the note under Mic says which, and is lit. */
  atWork?: boolean
  /** The sound in hand by its whole name, for the Sound place's title: the note under the word cuts a long one. */
  sound?: string | null
  onShow: (place: BarPlace) => void
  /** Across the bar's first row, where it is narrow: the words alone. */
  across?: boolean
}) {
  const items: PlaceItem<BarPlace>[] = PLACES.map(({ id, name, title }) => ({
    id,
    name,
    note: (
      <span className="al-places__note" data-testid={`bar-place-${id}-note`} data-at-work={(id === 'input' && atWork) || undefined}>
        {id === 'input' && atWork ? atWorkNote(notes[id]) : notes[id]}
      </span>
    ),
    icon: <svg {...ICON}>{ICONS[id]}</svg>,
    level: id === 'mix' ? undefined : <Level source={levels[id]} label={`${name} level`} />,
    props: {
      // Where the note is not shown only the lamp says a way of Record is at work: the title says which.
      title: id === 'sound' && sound ? `${title}: ${sound}` : id === 'input' && atWork ? `${title}: ${notes.input}` : title,
      // The Mix view is labelled by its place, and the place keeps the name its way back had: tests and tools press it by this.
      id: id === 'mix' ? 'strip-view-mix' : undefined,
      'data-testid': id === 'mix' ? 'strip-view-mix' : `bar-place-${id}`,
      'data-at-work': (id === 'input' && atWork) || undefined,
      ...infoProps(INFO[id].title, INFO[id].text),
    },
  }))
  return (
    <Places
      items={items}
      value={here}
      onChange={onShow}
      label="Places of the bottom bar"
      across={across}
      className="al-places"
      data-testid="bar-places"
    />
  )
}
