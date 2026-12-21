// Where the Export panel's Publish page sends the exported piece: the
// person's SoundCloud account, or the site's own public place. What the two
// destinations are, which of them the page is turned to and where that is
// remembered, and the switch at the top of the page that turns it. The page
// (`./soundcloud/soundcloud-panel.tsx`) and its other side
// (`./publish/publish-panel.tsx`) both read from here, and this reads from
// neither. The little the two sides say and draw alike is at the end.

import { useCallback, useState, type ReactNode } from 'react'

import { infoProps, type InfoProps } from '@kieranklaassen/live-mix/react'

import { PLACE } from '@/lib/place'

import { PanelChoice, PanelRow } from './panel-parts'

/** Where the Publish page sends the piece: the person's SoundCloud account, or the site's public place. */
export type Destination = 'soundcloud' | 'place'

/** Where the side the person chose is remembered: in the browser, not in the piece. */
export const DESTINATION_KEY = 'ambient-live.upload-to'

const DESTINATIONS: readonly { destination: Destination; label: string; title: string; info: string }[] = [
  {
    destination: 'soundcloud',
    label: 'SoundCloud',
    title: 'SoundCloud',
    info: 'Turns the page to your SoundCloud account: the exported piece goes up there as a track, private unless you say otherwise. The cover and the text are the same on both sides.',
  },
  {
    destination: 'place',
    label: PLACE.label,
    title: PLACE.title,
    info: `Turns the page to ${PLACE.name}, the public place on this site: the exported piece is published there for anyone to listen to. The cover and the text are the same on both sides.`,
  },
]

function readDestination(storage: Pick<Storage, 'getItem'> | null): Destination | null {
  try {
    const stored = storage?.getItem(DESTINATION_KEY)
    return stored === 'soundcloud' || stored === 'place' ? stored : null
  } catch {
    return null
  }
}

function storeDestination(storage: Pick<Storage, 'setItem'> | null, destination: Destination): void {
  try {
    storage?.setItem(DESTINATION_KEY, destination)
  } catch {
    // Full or blocked storage: the choice holds for this visit.
  }
}

/**
 * Which side the Publish page is on, and the way to choose one. Until the
 * person has chosen, it is SoundCloud where an account is connected there
 * and the site's public place otherwise; a choice is kept in the browser and
 * holds from then on.
 */
export function useDestination(
  storage: Pick<Storage, 'getItem' | 'setItem'> | null,
  connected: boolean,
): [Destination, (destination: Destination) => void] {
  const [chosen, setChosen] = useState(() => readDestination(storage))
  const choose = useCallback(
    (destination: Destination) => {
      storeDestination(storage, destination)
      setChosen(destination)
    },
    [storage],
  )
  return [chosen ?? (connected ? 'soundcloud' : 'place'), choose]
}

/** The switch at the top of the page: which of its two destinations the piece goes to. */
export function DestinationSwitch({
  destination,
  onDestination,
}: {
  destination: Destination
  onDestination: (destination: Destination) => void
}) {
  return (
    <PanelRow label="Where it goes">
      <PanelChoice
        aria-label="Where the piece goes"
        value={destination}
        onChoose={onDestination}
        options={DESTINATIONS.map((entry) => ({
          value: entry.destination,
          label: entry.label,
          testId: `destination-${entry.destination}`,
          info: infoProps(entry.title, `${entry.info}${destination === entry.destination ? ' Chosen now.' : ''}`),
        }))}
      />
    </PanelRow>
  )
}

// What the two sides say and draw alike ----------------------------------------------

/** Under Upload and under Publish while the piece is not exported: the Publish page says the rest at its top. */
export const EXPORT_FIRST_NOTE = 'Export the piece first.'

/** How long Copy says Copied. */
export const COPIED_MS = 1500

/** How a link in the panel is drawn. */
export const LINK = 'al-panel__link'

/** How far over full scale a file is, as Export says it. */
export const clipsBy = (overDb: number): string => `${overDb.toFixed(1)} dB`

/** The exported file that is sent, by its name and how long and large it is; beside it, where an export wrote two, which of them. */
export function SentFile({
  name,
  facts,
  testId,
  info,
  children,
}: {
  name: string
  facts: string
  testId: string
  info: InfoProps
  children?: ReactNode
}) {
  return (
    <div className="al-panel__row">
      <p className="al-panel__name" title={`${name} · ${facts}`} data-testid={testId} {...info}>
        <span className="al-panel__label al-panel__words">{name}</span>
        <span className="al-panel__note">{facts}</span>
      </p>
      {children}
    </div>
  )
}
