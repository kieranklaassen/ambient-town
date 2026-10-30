import { describe, expect, it } from 'vitest'

import { linkInputId, type LinkChannel } from '@/audio/link-receive'
import {
  LINK_OFFER_DISMISS_INFO,
  NO_LINK_OFFERS,
  dismissLinkOffers,
  linkOfferInfo,
  linkOfferText,
  linkOfferUseInfo,
  offerLinkChannels,
} from './link-offers'

const AUDIO: LinkChannel = { id: 'ch-1', name: '1-Audio', peerName: 'Studio' }
const DRUMS: LinkChannel = { id: 'ch-2', name: 'Drums', peerName: 'Studio' }
const MAIN: LinkChannel = { id: 'ch-3', name: 'Main', peerName: 'Ambient Town' }

/** The channels a note is up for, as the note names them. */
function shown(offers: { showing: readonly { name: string; peerName: string }[] }): string[] {
  return offers.showing.map((channel) => `${channel.peerName}: ${channel.name}`)
}

describe('a channel that appears on Link is announced', () => {
  it('once, when it comes into the session', () => {
    const offers = offerLinkChannels(NO_LINK_OFFERS, [AUDIO], null)
    expect(shown(offers)).toEqual(['Studio: 1-Audio'])
    expect(linkOfferText(offers.showing)).toBe('Studio: 1-Audio is on Link')
  })

  it('says nothing new when the same list is sent again', () => {
    const first = offerLinkChannels(NO_LINK_OFFERS, [AUDIO], null)
    // The same channels in a new list, as the host sends them whenever anything in the session moves.
    const again = offerLinkChannels(first, [{ ...AUDIO }], null)
    expect(again).toBe(first)
    // Put away, it stays away for as long as the channel is in the session.
    const away = dismissLinkOffers(first)
    expect(shown(away)).toEqual([])
    expect(offerLinkChannels(away, [{ ...AUDIO }], null)).toBe(away)
    expect(linkOfferText(away.showing)).toBeNull()
  })

  it('announces the channels that are already there at joining, in the order of the list', () => {
    const offers = offerLinkChannels(NO_LINK_OFFERS, [AUDIO, DRUMS, MAIN], null)
    expect(shown(offers)).toEqual(['Studio: 1-Audio', 'Studio: Drums', 'Ambient Town: Main'])
    expect(linkOfferText(offers.showing)).toBe('Studio: 1-Audio is on Link, and 2 more')
  })

  it('puts a channel that turns up later first, and keeps the ones before it', () => {
    const first = offerLinkChannels(NO_LINK_OFFERS, [AUDIO], null)
    const second = offerLinkChannels(first, [AUDIO, DRUMS], null)
    expect(shown(second)).toEqual(['Studio: Drums', 'Studio: 1-Audio'])
    expect(linkOfferText(second.showing)).toBe('Studio: Drums is on Link, and 1 more')
  })

  it('announces only the newcomer when the earlier note was put away', () => {
    const away = dismissLinkOffers(offerLinkChannels(NO_LINK_OFFERS, [AUDIO], null))
    expect(shown(offerLinkChannels(away, [AUDIO, DRUMS], null))).toEqual(['Studio: Drums'])
  })

  it('takes the note down with a channel that leaves, and says so again when it is back', () => {
    const both = offerLinkChannels(NO_LINK_OFFERS, [AUDIO, DRUMS], null)
    const one = offerLinkChannels(both, [DRUMS], null)
    expect(shown(one)).toEqual(['Studio: Drums'])
    // Back under a new id of the session's: the same two names, so the same channel to a person.
    const back = offerLinkChannels(one, [DRUMS, { ...AUDIO, id: 'ch-9' }], null)
    expect(shown(back)).toEqual(['Studio: 1-Audio', 'Studio: Drums'])
  })

  it('starts over in the next session: leaving Link empties the list', () => {
    const away = dismissLinkOffers(offerLinkChannels(NO_LINK_OFFERS, [AUDIO], null))
    const left = offerLinkChannels(away, [], null)
    expect(shown(left)).toEqual([])
    expect(shown(offerLinkChannels(left, [AUDIO], null))).toEqual(['Studio: 1-Audio'])
  })

  it('does not offer the channel that is the input already, playing or waited for', () => {
    const listening = linkInputId(AUDIO)
    const offers = offerLinkChannels(NO_LINK_OFFERS, [AUDIO, DRUMS], listening)
    expect(shown(offers)).toEqual(['Studio: Drums'])
    // It was there all along, so switching the input away from it is no arrival.
    expect(offerLinkChannels(offers, [AUDIO, DRUMS], null)).toBe(offers)
  })

  it('takes the note down for a channel that is taken as the input', () => {
    const offers = offerLinkChannels(NO_LINK_OFFERS, [AUDIO, DRUMS], null)
    const taken = offerLinkChannels(offers, [AUDIO, DRUMS], linkInputId(AUDIO))
    expect(shown(taken)).toEqual(['Studio: Drums'])
    const all = offerLinkChannels(offerLinkChannels(NO_LINK_OFFERS, [AUDIO], null), [AUDIO], linkInputId(AUDIO))
    expect(shown(all)).toEqual([])
  })

  it('counts two channels with the same two names as one', () => {
    const offers = offerLinkChannels(NO_LINK_OFFERS, [AUDIO, { ...AUDIO, id: 'ch-7' }], null)
    expect(shown(offers)).toEqual(['Studio: 1-Audio'])
  })

  it('keeps what it had while nothing is on offer and nothing changes', () => {
    expect(offerLinkChannels(NO_LINK_OFFERS, [], null)).toBe(NO_LINK_OFFERS)
    expect(dismissLinkOffers(NO_LINK_OFFERS)).toBe(NO_LINK_OFFERS)
  })
})

describe('what the note says', () => {
  it('names the program and the channel as the sender does', () => {
    const texts = [
      linkOfferText([AUDIO]),
      linkOfferText([AUDIO, DRUMS]),
      linkOfferText([{ name: 'Main', peerName: '' }]),
    ]
    expect(texts).toEqual(['Studio: 1-Audio is on Link', 'Studio: 1-Audio is on Link, and 1 more', 'Main is on Link'])
    for (const text of texts) expect(text).not.toMatch(/[—–]/)
  })

  it('has info text for the note and for both of its presses, short enough for the info view', () => {
    const texts = [
      linkOfferInfo([AUDIO]),
      linkOfferInfo([AUDIO, DRUMS]),
      linkOfferInfo([AUDIO, DRUMS, MAIN]),
      linkOfferInfo([{ name: 'Main', peerName: '' }]),
      linkOfferUseInfo(AUDIO),
      LINK_OFFER_DISMISS_INFO,
    ]
    for (const text of texts) {
      expect(text.length).toBeGreaterThan(40)
      expect(text.length).toBeLessThanOrEqual(300)
      expect(text).not.toMatch(/[—–]/)
    }
    expect(linkOfferInfo([AUDIO])).toContain('Studio sends the channel 1-Audio over Ableton Link.')
    expect(linkOfferInfo([AUDIO])).toContain('Link: 1-Audio (Studio)')
    expect(linkOfferInfo([AUDIO, DRUMS])).toContain('One more channel is in that list.')
    expect(linkOfferInfo([AUDIO, DRUMS, MAIN])).toContain('2 more channels are in that list.')
    expect(linkOfferInfo([{ name: 'Main', peerName: '' }])).toContain('Another program sends the channel Main')
    expect(linkOfferUseInfo(AUDIO)).toContain('Makes Studio: 1-Audio the live input')
  })
})
