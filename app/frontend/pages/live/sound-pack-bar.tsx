// The Pack row of the Factory source: which factory sounds the list holds.
// Every pack that has sounds, the bank's own hundred, or one pack. It is the
// Presets list's Pack bar (factory-browser.tsx) for sounds, and keeps its
// own choice.

import { useEffect, useState } from 'react'

import type { FactoryPack } from '@kieranklaassen/live-mix/dsp'
import { Dropdown, Hint, infoProps } from '@kieranklaassen/live-mix/react'

import { CrossMark } from './browser-list'

/** Which factory sounds the list holds: every one, the bank's own, or one pack's by its id. */
export type SoundPackChoice = string
export const ALL_SOUND_PACKS: SoundPackChoice = 'all'
export const BANK_ONLY: SoundPackChoice = 'factory'
export const SOUND_PACK_STORAGE_KEY = 'ambient-live.sound-pack'

/** The pack chosen on the last visit, if it is still one that has sounds. */
export function storedSoundPack(packs: readonly FactoryPack[]): SoundPackChoice {
  if (packs.length === 0) return ALL_SOUND_PACKS
  try {
    const stored = localStorage.getItem(SOUND_PACK_STORAGE_KEY)
    if (stored === BANK_ONLY || (stored !== null && packs.some((pack) => pack.id === stored))) return stored
  } catch {
    // Storage blocked: the list starts on every pack.
  }
  return ALL_SOUND_PACKS
}

export function keepSoundPack(choice: SoundPackChoice): void {
  try {
    if (choice === ALL_SOUND_PACKS) localStorage.removeItem(SOUND_PACK_STORAGE_KEY)
    else localStorage.setItem(SOUND_PACK_STORAGE_KEY, choice)
  } catch {
    // Storage blocked: the choice lasts as long as the page.
  }
}

/** The sounds of a list that the choice leaves: `packOf` says which pack one is from, if any. */
export function inSoundPack<T>(sounds: readonly T[], choice: SoundPackChoice, packOf: (sound: T) => string | undefined): readonly T[] {
  if (choice === ALL_SOUND_PACKS) return sounds
  return sounds.filter((sound) => (choice === BANK_ONLY ? packOf(sound) === undefined : packOf(sound) === choice))
}

interface SoundPackBarProps {
  /** The packs that have sounds. */
  packs: readonly FactoryPack[]
  value: SoundPackChoice
  onChange: (choice: SoundPackChoice) => void
  /** How many sounds the bank itself has. */
  bankCount: number
  /** The packs' sounds are not here yet. */
  waiting: boolean
  /** Fetches the packs' sounds: asked when the bar shows before they have arrived, and again by a press after a fetch that failed. */
  onFetch: () => Promise<unknown>
}

export function SoundPackBar({ packs, value, onChange, bankCount, waiting, onFetch }: SoundPackBarProps) {
  const [failed, setFailed] = useState(false)
  // A press that failed too, with the page online: some browsers do not ask twice for a script that did not
  // load, and give the same failure without going to the network. Only a reload fetches the packs then, so the
  // line says that and stops offering a press that does nothing. Offline, a press is still what there is to try.
  const [stuck, setStuck] = useState(false)
  const fetch = (pressed = false) => {
    setFailed(false)
    onFetch().catch(() => {
      setFailed(true)
      if (pressed && (typeof navigator === 'undefined' || navigator.onLine !== false)) setStuck(true)
    })
  }
  // The packs are fetched when the page is up (index.tsx); a list that opens before that, or after a fetch that failed, asks again.
  useEffect(() => {
    if (waiting) fetch()
  }, [])
  const chosen = packs.find((pack) => pack.id === value)
  const packCount = packs.reduce((sum, pack) => sum + pack.sounds, 0)
  // A count is of the sounds that are here. Until the packs' have arrived every pack's list is the bank alone and one pack's is empty: counted as they will be, the field said 2,600 over a search of 100.
  const listed = waiting ? bankCount : bankCount + packCount
  return (
    <div className="al-head__pack" data-testid="sound-packs" data-pack={value}>
      <div className="al-head__field" data-one={value === ALL_SOUND_PACKS ? undefined : ''} title="Which factory sounds the list holds: every pack, the factory bank, or one pack">
        <Dropdown
          label="Pack"
          value={value}
          onChange={(event) => onChange(event.target.value)}
          // In a phone's drawer at 320 wide a long pack's name and count are wider than the field. Cut plainly, "· 100" read "· 10": the cut ends in dots.
          data-testid="sound-pack"
          {...infoProps(
            'Pack',
            chosen
              ? `The list ${waiting ? 'will hold' : 'holds'} the ${chosen.sounds} sounds of ${chosen.name}${waiting ? ' once the packs have arrived' : ''}: ${chosen.description} All packs shows every factory sound again.`
              : value === BANK_ONLY
                ? `The list holds the ${bankCount} sounds of the factory bank alone, which are made ready when the page starts. All packs adds the packs, a hundred sounds each.`
                : `Which factory sounds the list holds. A pack is a hundred sounds played on its own presets, so they share one idea of sound; ${packs.length === 1 ? 'one pack has' : `${packs.length} packs have`} sounds. ${waiting ? `They have not arrived yet, so the list holds the ${bankCount} of the factory bank; with them it holds ${bankCount + packCount}.` : `All packs shows them with the factory bank, ${bankCount + packCount} in all.`} A pack's sound is rendered the first time it is played or painted with, and kept.`,
          )}
        >
          <option value={ALL_SOUND_PACKS}>All packs · {listed}</option>
          <option value={BANK_ONLY}>Factory · {bankCount}</option>
          {packs.map(({ id, name, sounds }) => (
            <option key={id} value={id}>
              {waiting ? name : `${name} · ${sounds}`}
            </option>
          ))}
        </Dropdown>
        {/* As the Presets' Pack bar: on one pack, or on the bank alone, a cross in the place of the field's arrow is the way back to every sound. */}
        {value !== ALL_SOUND_PACKS && (
          <button
            type="button"
            className="al-cell"
            onClick={() => onChange(ALL_SOUND_PACKS)}
            data-testid="sound-pack-all"
            {...infoProps(
              'All packs',
              `The list holds ${chosen ? "one pack's sounds" : 'the factory bank alone'}. A press shows every factory sound again${waiting ? '' : `, ${bankCount + packCount} in all`}.`,
            )}
          >
            <CrossMark />
            <span className="sr-only">All{!waiting && ` ${bankCount + packCount}`}</span>
          </button>
        )}
      </div>
      {chosen && (
        <Hint className="al-head__line" title={chosen.description} data-testid="sound-pack-note" {...infoProps(chosen.name, `What this pack is: ${chosen.description}`)}>
          <span className="line-clamp-2">{chosen.description}</span>
        </Hint>
      )}
      {waiting && value !== BANK_ONLY && (
        // The words of a fetch that failed are what says a press mends it, so where the pane is too narrow for them on one row they take a second.
        <Hint className="al-head__line" data-testid="sound-packs-waiting">
          {failed && stuck ? (
            <span
              data-testid="sound-packs-reload"
              {...infoProps('Reload for the packs', 'The sounds of the packs did not arrive, and a press did not fetch them: a browser that failed to load them once does not ask again until the page is loaded anew. Reload the page to fetch them. The factory bank is here meanwhile.')}
            >
              The packs did not arrive. Reload the page to fetch them.
            </span>
          ) : failed ? (
            <button
              type="button"
              onClick={() => fetch(true)}
              className="al-head__retry"
              data-testid="sound-packs-retry"
              {...infoProps('Fetch the packs', 'The sounds of the packs did not arrive, as when the page is offline. A press fetches them again. The factory bank is here meanwhile.')}
            >
              The packs did not arrive. Press to fetch them again.
            </button>
          ) : (
            <span {...infoProps('Fetching the packs', 'The sounds of the packs are fetched once the page is up, and kept from then on. The factory bank is here meanwhile.')}>
              Fetching the packs…
            </span>
          )}
        </Hint>
      )}
    </div>
  )
}
