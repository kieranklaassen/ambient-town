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
// the program's that sends it ("Main" from "Studio").
//
// Boundary rule (plan KTD-8 / R16): this module imports nothing from Inertia,
// pages, or server-derived state.

import {
  LinkAudioReceiver,
  type LinkAudioReceiverStatus,
  type NativeHostClient,
  type NativeLink,
} from '@kieranklaassen/live-mix/native'

/** A Link Audio channel by the names a person knows it by. */
export interface LinkChannelName {
  /** What the channel is called, "Main" for instance. */
  name: string
  /** What the program that sends it is called, "Studio" for instance. */
  peerName: string
}

/** A channel in the session now: its names, and the id it has for as long as this session lasts. */
export interface LinkChannel extends LinkChannelName {
  id: string
}

/** What every Link channel's input id starts with; no device a browser lists is named so. */
export const LINK_INPUT_PREFIX = 'link:'

/** Half of a surrogate pair on its own, which `encodeURIComponent` refuses. */
const LONE_SURROGATE = /[\uD800-\uDBFF](?![\uDC00-\uDFFF])|(?<![\uD800-\uDBFF])[\uDC00-\uDFFF]/g

/**
 * A name with nothing in it that `encodeURIComponent` refuses. The language's
 * own `toWellFormed` (ES2024, which the ES2020 typings here do not list) puts
 * U+FFFD where half a pair stands alone; where a browser lacks it, the half is
 * left out. U+FFFD is not written here in any form: as a literal, an escape
 * or anything else that is known at build time, the bundler prints the
 * character itself into the built file, and publishing the built page (the
 * try-it page) refuses a file with it as one that was decoded wrongly.
 */
function wellFormed(text: string): string {
  const own = (text as string & { toWellFormed?: () => string }).toWellFormed
  return own ? own.call(text) : text.replace(LONE_SURROGATE, '')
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

/** A channel as a list of input devices names it: "Link: Main (Studio)". */
export function linkInputLabel({ peerName, name }: LinkChannelName): string {
  return peerName ? `Link: ${name} (${peerName})` : `Link: ${name}`
}

/** A channel as a sentence names it: "Main from Studio". */
export function linkChannelPhrase({ peerName, name }: LinkChannelName): string {
  return peerName ? `${name} from ${peerName}` : name
}

/** A channel as its sender names it, the program first: "Studio: 1-Audio". */
export function linkSenderLabel({ peerName, name }: LinkChannelName): string {
  return peerName ? `${peerName}: ${name}` : name
}

export type { LinkAudioReceiverStatus }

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
  return client.info.linkAudioReceive === true
}

/**
 * Opens the receiver for one channel: the host starts listening to it, and
 * its sound comes out of the receiver's node a steady delay behind its
 * sender, which the receiver chooses from how the first audio arrives.
 */
export function openLinkReceiver(
  context: BaseAudioContext,
  client: NativeHostClient,
  link: NativeLink,
  channelId: string,
): Promise<LinkAudioReceiverLike> {
  return LinkAudioReceiver.create(context, client, link, { channel: channelId })
}
