import type { CSSProperties, ReactNode } from 'react'

import { infoProps, type MeterSource } from '@kieranklaassen/live-mix/react'

import { RECORD_MODES, type RecordModeId } from './record-modes'
import { Level } from './signal-flow'

/**
 * The tabs of the bottom bar: the Mix and the three chains a person plays into are always there; the
 * Master's chain and the plug-ins have a tab only while they show.
 */
export type BarPlace = 'mix' | 'sound' | 'instrument' | 'input' | 'master' | 'plugins'

const PLACES: readonly { id: BarPlace; name: string; title: string; level?: Leveled; hue?: string }[] = [
  { id: 'mix', name: 'Mix', title: 'The Mix: every channel as a strip' },
  { id: 'sound', name: 'Sound', title: 'The chain of the sound in hand', level: 'sound' },
  { id: 'instrument', name: 'Keys', title: 'The chain of the Keys', level: 'instrument', hue: 'var(--al-ch-keys)' },
  { id: 'input', name: 'Mic', title: 'The chain of the live input', level: 'input', hue: 'var(--al-ch-mic)' },
  { id: 'master', name: 'Master', title: 'The chain of the Master', level: 'master', hue: 'var(--al-ch-master)' },
  { id: 'plugins', name: 'Plug-ins', title: 'The plug-ins the desktop app found' },
]

/** The places that have a level of their own. */
type Leveled = Exclude<BarPlace, 'mix' | 'plugins'>
/** The two that have a tab only while they show. */
const PASSING: readonly BarPlace[] = ['master', 'plugins']

const INFO: Record<BarPlace, { title: string; text: string }> = {
  mix: {
    title: 'Mix',
    text: 'The first tab of the bottom bar: every channel as a mixer strip, side by side, with its level, pan, mute and solo. Beside the word is how many painted sounds play through it. Sounds merged into one channel share a strip, so there can be fewer strips than sounds; the keys, the mic and the Master are always there and are not counted.',
  },
  sound: {
    title: 'Sound chain',
    text: 'A tab of the bottom bar: the chain of one painted sound, that of the selected stroke, else of the brush. Every stroke of it on the field runs through the effects there, after its own level. The sound is named beside the word, and the thin bar is its level.',
  },
  instrument: {
    title: 'Keys chain',
    text: 'A tab of the bottom bar: the chain of the Keys, from what plays them through the chords, the instrument and its effects. The instrument is named beside the word, and the thin bar is its level.',
  },
  input: {
    title: 'Mic chain',
    text: 'A tab of the bottom bar: the chain of the live input, a microphone or an instrument on the audio input, with Record and its effects. Beside the word is whether it is on, or which way of Record is at work: a moment held by a pedal is said here when Record is put away. The thin bar is its level.',
  },
  master: {
    title: 'Master chain',
    text: 'The chain of the Master: every channel added together, through the reverb, on the way to the speakers. It has a tab while it shows; the arrow of the Master\'s strip in the Mix opens it.',
  },
  plugins: {
    title: 'Plug-ins',
    text: 'The VST3 and Audio Unit plug-ins the desktop app found, which the instrument list and every Add effect list offer. They have a tab while they show; Plug-ins at the end of the Mix\'s row opens them.',
  },
}

/**
 * What stands beside Mic: whether the input is on, unless a way of Record is at work, which is
 * said in its place. A moment can be held by a pedal with the Record panel put away, and nothing
 * else on the page would say so.
 */
export function inputPlaceNote(on: boolean, atWork: readonly RecordModeId[]): string {
  if (atWork.length === 0) return on ? 'On' : 'Off'
  if (atWork.length > 1) return `${atWork.length} ways at work`
  if (atWork[0] === 'freeze') return 'Holding'
  return `${RECORD_MODES.find((one) => one.id === atWork[0])?.label} at work`
}

/** The note of a way at work with its last words set apart, which a row too narrow for all of it leaves off: "Sing", "2 ways". */
function atWorkNote(note: string): ReactNode {
  const rest = ' at work'
  if (!note.endsWith(rest)) return note
  return (
    <>
      {note.slice(0, -rest.length)}
      <span className="al-bar-tab__rest">{rest}</span>
    </>
  )
}

/** Where the bottom bar is, and the way to its other places: a row of tabs over it in every view, and all that is left of it folded. */
export default function BarPlaces({
  here,
  folded = false,
  notes,
  levels,
  atWork = false,
  sound = null,
  onShow,
}: {
  /** The place the bar is in. */
  here: BarPlace
  /** The bar is folded to this row: it opens at `here`, and no place shows, so no tab is underlined. */
  folded?: boolean
  /** What stands beside each word: how many sounds, which sound, which instrument, whether the input is on, how many plug-ins. */
  notes: Record<Exclude<BarPlace, 'master'>, string>
  /** What each channel sends on; the Mix has no level of its own. */
  levels: Record<Leveled, MeterSource | null>
  /** A way of Record is at work: the note beside Mic says which, and is lit. */
  atWork?: boolean
  /** The sound in hand by its whole name, for the title of its tab (the note cuts a long one), and its colour. */
  sound?: { name: string; hue: string | null } | null
  onShow: (place: BarPlace) => void
}) {
  return (
    <nav className="al-bar-tabs__places" aria-label="Places of the bottom bar" data-testid="bar-places">
      {PLACES.filter(({ id }) => !PASSING.includes(id) || id === here).map(({ id, name, title, level, hue: own }) => {
        const hue = id === 'sound' ? (sound?.hue ?? undefined) : own
        const note = id === 'master' ? null : notes[id]
        const working = id === 'input' && atWork
        const on = here === id && !folded
        return (
          <button
            key={id}
            type="button"
            // The Mix view is labelled by its tab, and the tab keeps the name its way back had: tests and tools press it by this.
            id={id === 'mix' ? 'strip-view-mix' : undefined}
            aria-pressed={on}
            // Where the note is not shown only its colour says a way of Record is at work: the title says which.
            title={id === 'sound' && sound ? `${title}: ${sound.name}` : working ? `${title}: ${notes.input}` : title}
            onClick={() => onShow(id)}
            className={`al-tab al-bar-tab ${on ? 'al-tab--on' : ''}`}
            style={hue ? ({ '--al-tab-hue': hue } as CSSProperties) : undefined}
            data-testid={id === 'mix' ? 'strip-view-mix' : `bar-place-${id}`}
            data-at-work={working || undefined}
            // The list of channels beside the tabs names such a place too: a row too narrow for both leaves this out.
            data-passing={PASSING.includes(id) || undefined}
            {...infoProps(INFO[id].title, INFO[id].text)}
          >
            {/* Before the word, as the mark of whose tab it is: between the word and its note it reads as a line that parts them. */}
            {level && <Level source={levels[level]} label={`${name} level`} />}
            <span className="al-bar-tab__name">{name}</span>
            {note && (
              <span className="al-bar-tab__note" data-testid={`bar-place-${id}-note`} data-at-work={working || undefined}>
                {working ? atWorkNote(note) : note}
              </span>
            )}
          </button>
        )
      })}
    </nav>
  )
}
