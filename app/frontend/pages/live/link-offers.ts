// Audio on Link, said out loud: the note that a channel has appeared.
//
// A channel another program sends over Ableton Link is in the input's device
// list from the moment it is in the session, but a list is only seen by
// whoever opens it. So a channel that appears is also said in the top bar,
// where the app says what else has happened, with one press that makes it
// the live input.
//
// This module is the reckoning and the words; `link-offer-note.tsx` draws
// them. It is told the session's channels each time they change and answers
// which of them the note is up for:
//
// - A channel is announced once, when it comes into the list: at joining for
//   the ones already there, and later for each that turns up. The list being
//   sent again says nothing new.
// - A channel that leaves takes its announcement with it, and one that comes
//   back is new again. Leaving Link empties the list, so the next session
//   starts over.
// - The channel that is already the input, playing or waited for, is not
//   offered: there is nothing left to press.

import { linkInputId, linkInputLabel, linkSenderLabel, type LinkChannelName } from '@/audio/link-receive'

export interface LinkOffers {
  /** The input ids of the channels that were in the session when it was last looked at. */
  readonly present: ReadonlySet<string>
  /** The channels the note is up for, the newest first. */
  readonly showing: readonly LinkChannelName[]
}

export const NO_LINK_OFFERS: LinkOffers = { present: new Set<string>(), showing: [] }

/**
 * What the note is up for now that the session's channels are `channels`.
 * `listeningId` is the input id of the Link channel that is the input, or
 * null. The same object comes back while nothing changed, so a list that is
 * sent again redraws nothing.
 */
export function offerLinkChannels(
  before: LinkOffers,
  channels: readonly LinkChannelName[],
  listeningId: string | null,
): LinkOffers {
  const present = new Set<string>()
  const arrived: LinkChannelName[] = []
  for (const channel of channels) {
    const id = linkInputId(channel)
    // Two channels with the same two names are one entry in every list.
    if (present.has(id)) continue
    present.add(id)
    if (!before.present.has(id) && id !== listeningId) arrived.push({ name: channel.name, peerName: channel.peerName })
  }
  const kept = before.showing.filter((channel) => {
    const id = linkInputId(channel)
    return present.has(id) && id !== listeningId
  })
  const samePresent = present.size === before.present.size && [...present].every((id) => before.present.has(id))
  if (samePresent && arrived.length === 0 && kept.length === before.showing.length) return before
  return {
    present,
    showing: arrived.length === 0 && kept.length === before.showing.length ? before.showing : [...arrived, ...kept],
  }
}

/** The note put away: the channels stay in the lists, and are not announced again while they stay in the session. */
export function dismissLinkOffers(before: LinkOffers): LinkOffers {
  return before.showing.length === 0 ? before : { present: before.present, showing: [] }
}

/** The note's line: the newest channel as its sender names it, and how many more there are. */
export function linkOfferText(showing: readonly LinkChannelName[]): string | null {
  const [first, ...rest] = showing
  if (!first) return null
  const line = `${linkSenderLabel(first)} is on Link`
  return rest.length === 0 ? line : `${line}, and ${rest.length} more`
}

/** What the info view says of the note. */
export function linkOfferInfo(showing: readonly LinkChannelName[]): string {
  const [first, ...rest] = showing
  if (!first) return ''
  const sender = first.peerName ? `${first.peerName} sends` : 'Another program sends'
  const more =
    rest.length === 0
      ? ''
      : rest.length === 1
        ? ' One more channel is in that list.'
        : ` ${rest.length} more channels are in that list.`
  return `${sender} the channel ${first.name} over Ableton Link. Use as input plays it in where a microphone would, on the shared beat. It is in the Mic tab's device list too, as ${linkInputLabel(first)}.${more}`
}

/** What the info view says of the press that takes the channel. */
export function linkOfferUseInfo(channel: LinkChannelName): string {
  return `Makes ${linkSenderLabel(channel)} the live input and switches the input on. No microphone is asked for. The device strip turns to the Mic tab, with its level, its monitor and how far its takes are moved.`
}

export const LINK_OFFER_DISMISS_INFO =
  'Puts this note away. The channel stays in the Mic tab\'s device list, and in Settings under Audio. A channel that leaves Link and comes back is said here again.'
