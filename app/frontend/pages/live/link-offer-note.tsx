import { useCallback, useEffect, useState } from 'react'

import { infoProps } from '@kieranklaassen/live-mix/react'

import { linkInputId, type LinkChannelName } from '@/audio/link-receive'
import {
  LINK_OFFER_DISMISS_INFO,
  NO_LINK_OFFERS,
  dismissLinkOffers,
  linkOfferInfo,
  linkOfferText,
  linkOfferUseInfo,
  offerLinkChannels,
} from './link-offers'

/**
 * The channels the top bar's note is up for, kept as the session's channels
 * come and go (`link-offers.ts` has the rules). `channels` changes when the
 * list does and at no other time, so nothing here runs with the frames.
 */
export function useLinkOffers(channels: readonly LinkChannelName[], listeningId: string | null) {
  const [offers, setOffers] = useState(NO_LINK_OFFERS)
  useEffect(() => {
    setOffers((before) => offerLinkChannels(before, channels, listeningId))
  }, [channels, listeningId])
  const dismiss = useCallback(() => setOffers(dismissLinkOffers), [])
  return { showing: offers.showing, dismiss }
}

interface LinkOfferNoteProps {
  /** The channels on offer, the newest first; nothing is drawn for none. */
  showing: readonly LinkChannelName[]
  /** Makes the channel with this input id the live input, switched on. */
  onUse: (deviceId: string) => void
  onDismiss: () => void
}

/**
 * One of the top bar's notes: a channel another program sends over Link has
 * appeared, and one press makes it the live input. It stays until the channel
 * is taken, the note is put away or the channel leaves, since the program
 * that sends it is likely the window in front when it appears.
 */
export function LinkOfferNote({ showing, onUse, onDismiss }: LinkOfferNoteProps) {
  const [first] = showing
  const text = linkOfferText(showing)
  if (!first || !text) return null
  return (
    <div
      className="al-note-cells gap-1 pl-1.5 text-[10px] text-al-text"
      role="status"
      data-testid="link-offer"
      {...infoProps('Audio on Link', linkOfferInfo(showing))}
    >
      <span className="truncate" title={text}>
        {text}
      </span>
      <button
        type="button"
        onClick={() => onUse(linkInputId(first))}
        className="al-cell border-l border-r-0 text-al-accent"
        data-testid="link-offer-use"
        {...infoProps('Use as input', linkOfferUseInfo(first))}
      >
        Use as input
      </button>
      <button
        type="button"
        onClick={onDismiss}
        aria-label="Not now"
        className="al-cell w-5 border-l border-r-0 text-al-muted"
        data-testid="link-offer-dismiss"
        {...infoProps('Not now', LINK_OFFER_DISMISS_INFO)}
      >
        ×
      </button>
    </div>
  )
}
