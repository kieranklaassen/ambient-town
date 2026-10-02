// Link Audio in: a channel another Link program sends, as the live input.
//
// The desktop app's plug-in host hears the channels of the Link session it is
// in, and one of them can be played into the page: a receiver hands its sound
// over as an audio node, which goes where a microphone's stream goes. This
// module holds what the rest of the app needs to name such a channel and to
// open it; `link-sync.ts` follows the session and keeps the receiver, and
// `pages/live/use-live-input.ts` makes it the input.
//
// A channel's id changes from session to session, so what is remembered and
// shown is built from the two names a person knows it by: the channel's and
// the program's that sends it ("Main" from "Live").
//
// Boundary rule (plan KTD-8 / R16): this module imports nothing from Inertia,
// pages, or server-derived state.

import type { NativeHostClient, NativeLink } from '@kieranklaassen/live-mix/native'

/** A Link Audio channel by the names a person knows it by. */
export interface LinkChannelName {
  /** What the channel is called, "Main" for instance. */
  name: string
  /** What the program that sends it is called, "Live" for instance. */
  peerName: string
}

/** A channel in the session now: its names, and the id it has for as long as this session lasts. */
export interface LinkChannel extends LinkChannelName {
  id: string
}

/** What every Link channel's input id starts with; no device a browser lists is named so. */
export const LINK_INPUT_PREFIX = 'link:'

/** A name with nothing in it that `encodeURIComponent` refuses: half of a surrogate pair on its own. */
function wellFormed(text: string): string {
  return text.replace(/[\uD800-\uDBFF](?![\uDC00-\uDFFF])|(?<![\uD800-\uDBFF])[\uDC00-\uDFFF]/g, '�')
}

/**
 * The id a Link channel has among the input devices. It is built from the two
 * names, so the same channel has the same id in the next session, and is kept
 * with the input settings like any other device.
 */
export function linkInputId({ peerName, name }: LinkChannelName): string {
  return `${LINK_INPUT_PREFIX}${encodeURIComponent(wellFormed(peerName))}/${encodeURIComponent(wellFormed(name))}`
}

/** The channel an input id names; null for a device of the browser's, or an id that is not whole. */
export function parseLinkInputId(id: string | null | undefined): LinkChannelName | null {
  if (!id || !id.startsWith(LINK_INPUT_PREFIX)) return null
  const parts = id.slice(LINK_INPUT_PREFIX.length).split('/')
  if (parts.length !== 2) return null
  try {
    return { peerName: decodeURIComponent(parts[0]), name: decodeURIComponent(parts[1]) }
  } catch {
    return null
  }
}

export function isLinkInputId(id: string | null | undefined): boolean {
  return parseLinkInputId(id) !== null
}

/** Whether two names are the same channel: a new id with the same two names is. */
export function sameLinkChannel(one: LinkChannelName, other: LinkChannelName): boolean {
  return one.name === other.name && one.peerName === other.peerName
}

/** A channel as a list of input devices names it: "Link: Main (Live)". */
export function linkInputLabel({ peerName, name }: LinkChannelName): string {
  return peerName ? `Link: ${name} (${peerName})` : `Link: ${name}`
}

/** A channel as a sentence names it: "Main from Live". */
export function linkChannelPhrase({ peerName, name }: LinkChannelName): string {
  return peerName ? `${name} from ${peerName}` : name
}

/** A channel as its sender names it, the program first: "Live: 1-Audio". */
export function linkSenderLabel({ peerName, name }: LinkChannelName): string {
  return peerName ? `${peerName}: ${name}` : name
}

export type LinkAudioReceiverStatus = 'connecting' | 'open' | 'closed'

/** The slice of live-mix's `LinkAudioReceiver` this app uses. */
export interface LinkAudioReceiverLike {
  /** Stereo. A mono channel comes out of both sides. Silent until audio arrives. */
  readonly output: AudioNode
  /** The channel's id, as in the session's list. */
  readonly channel: string
  readonly status: LinkAudioReceiverStatus
  /**
   * How far behind the sender the channel plays, in seconds; null until the
   * first audio has settled it. A sound heard at the sender at one moment
   * leaves `output` at the context time that is heard here `delaySec` after
   * that moment. It only grows, never shrinks.
   */
  readonly delaySec: number | null
  onStatus: ((status: LinkAudioReceiverStatus, reason?: string) => void) | null
  /** Called when `delaySec` is first known and whenever it grows. */
  onDelay: ((delaySec: number) => void) | null
  dispose(): void
}

/**
 * Whether the plug-in host can receive Link Audio. A host binary built before
 * it could does not say so, and offers nothing to listen to until it is built
 * again (`npm run desktop:host`).
 */
export function hostReceivesLinkAudio(client: NativeHostClient): boolean {
  // `linkAudioReceive` is not in the pinned live-mix's `NativeHostInfo` yet: this cast goes when the pin moves.
  return (client.info as { linkAudioReceive?: boolean }).linkAudioReceive === true
}

/** Opens the receiver for one channel. Filled in when the live-mix pin carries LinkAudioReceiver. */
export async function openLinkReceiver(
  _context: BaseAudioContext,
  _client: NativeHostClient,
  _link: NativeLink,
  _channelId: string,
): Promise<LinkAudioReceiverLike> {
  // PIN: replace with `LinkAudioReceiver.create(context, client, link, { channel: channelId })`.
  throw new Error('This build of the app cannot receive Link audio yet.')
}
