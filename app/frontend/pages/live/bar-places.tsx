import type { ComponentProps, CSSProperties, ReactNode } from 'react'

import { infoProps, type MeterSource, SoundIcon } from '@kieranklaassen/live-mix/react'

import { KeysIcon, MicIcon, SpeakerIcon } from './channel-signs'
import { RECORD_MODES, type RecordModeId } from './record-modes'
import { Level } from './signal-flow'

/**
 * The tabs of the bottom bar: the Mix and the three chains a person plays into are always there; the
 * Master's chain and the plug-ins have a tab only while they show.
 */
export type BarPlace = 'mix' | 'sound' | 'instrument' | 'input' | 'master' | 'plugins'

const PLACES: readonly {
  id: BarPlace
  name: string
  title: string
  hue?: string
  /** It has a tab only while it shows. */
  passing?: true
}[] = [
  { id: 'mix', name: 'Mix', title: 'The Mix: every channel as a strip' },
  { id: 'sound', name: 'Sound', title: 'The chain of the sound in hand' },
  { id: 'instrument', name: 'Keys', title: 'The chain of the Keys', hue: 'var(--al-ch-keys)' },
  { id: 'input', name: 'Mic', title: 'The chain of the live input', hue: 'var(--al-ch-mic)' },
  { id: 'master', name: 'Master', title: 'The chain of the Master', hue: 'var(--al-ch-master)', passing: true },
  { id: 'plugins', name: 'Plug-ins', title: 'The plug-ins the desktop app found', passing: true },
]

/** The places that have a level of their own. */
type Leveled = Exclude<BarPlace, 'mix' | 'plugins'>

type SoundKind = ComponentProps<typeof SoundIcon>['kind']

/** Whose tab it is, by the sign its strip has in the Mix. A painted sound has that of its kind. */
const SIGNS: Record<Exclude<Leveled, 'sound'>, ReactNode> = {
  instrument: <KeysIcon />,
  input: <MicIcon />,
  master: <SpeakerIcon />,
}

const INFO: Record<BarPlace, { title: string; text: string }> = {
  mix: {
    title: 'Mix',
    text: 'The first tab of the bottom bar: every channel as a mixer strip, side by side, with its level, pan, mute and solo. Beside the word is how many painted sounds play through it. Sounds merged into one channel share a strip, so there can be fewer strips than sounds; the keys, the mic and the Master are always there and are not counted.',
  },
  sound: {
    title: 'Sound chain',
    text: 'A tab of the bottom bar: the chain of one painted sound, that of the selected stroke, else of the brush. Every stroke of it on the field runs through the effects there, after its own level. The sound is named beside the word. Before it are the sign and the colour of its strip in the Mix, with a thin meter that rises while it is heard.',
  },
  instrument: {
    title: 'Keys chain',
    text: 'A tab of the bottom bar: the chain of the Keys, from what plays them through the chords, the instrument and its effects. The instrument is named beside the word. Before it are the sign and the colour of their strip in the Mix, with a thin meter that rises while they are heard.',
  },
  input: {
    title: 'Mic chain',
    text: 'A tab of the bottom bar: the chain of the live input, a microphone or an instrument on the audio input, with Record and its effects. Beside the word is whether it is on, or which way of Record is at work: a moment held by a pedal is said here when Record is put away. Before it are the sign and the colour of its strip in the Mix, with a thin meter that rises while the input is heard.',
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
  /** The sound in hand by its whole name, for the title of its tab (the note cuts a long one), its colour and its kind. */
  sound?: { name: string; hue: string | null; kind?: SoundKind | null } | null
  onShow: (place: BarPlace) => void
}) {
  return (
    <nav className="al-bar-tabs__places" aria-label="Places of the bottom bar" data-testid="bar-places">
      {PLACES.filter(({ id, passing }) => !passing || id === here).map(({ id, name, title, passing, hue: own }) => {
        const hue = id === 'sound' ? (sound?.hue ?? undefined) : own
        const note = id === 'master' ? null : notes[id]
        const working = id === 'input' && atWork
        const on = here === id && !folded
        return (
          <button
            key={id}
            type="button"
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
            data-passing={passing}
            {...infoProps(INFO[id].title, INFO[id].text)}
          >
            {/* Before the word: between the word and its note a meter reads as a line that parts them. */}
            {id !== 'mix' && id !== 'plugins' && (
              <>
                <Level source={levels[id]} label={`${name} level`} />
                <span className="al-bar-tab__sign" aria-hidden="true">
                  {id === 'sound' ? sound?.kind ? <SoundIcon kind={sound.kind} /> : <i /> : SIGNS[id]}
                </span>
              </>
            )}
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
