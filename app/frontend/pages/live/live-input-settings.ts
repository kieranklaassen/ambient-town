// What the live input is set to, kept between visits: which device, which of
// its channels, whether takes are recorded with the input's effects, how far
// earlier layers sink back as a recording loops, and the round trip last
// measured on that device.

import type { StorageLike } from '@kieranklaassen/live-mix'

import { isInputMode, type InputMode } from '@/audio/input-format'
import type { ContextLatency } from '@/audio/latency'
import { linkChannelPhrase, type LinkChannelName } from '@/audio/link-receive'
import type { LinkReceiveState } from '@/audio/link-sync'
import { isLayerFade, type LayerFadeDb } from './layer-fade'

export const INPUT_SETTINGS_KEY = 'ambient-live.input'

export interface InputSettings {
  /**
   * The device asked for; null takes whatever the browser offers first. A
   * Link Audio channel from another program is one too, under an id built
   * from its names (`linkInputId`).
   */
  deviceId: string | null
  mode: InputMode
  /** Takes are recorded after the input's effects and level. */
  recordWet: boolean
  /** How many dB the earlier layers of a recording drop each time the loop lays down a new one. */
  layerFadeDb: LayerFadeDb
  /**
   * A measured round trip, the input it was measured on and the way out it
   * went by (`outputPath`): it holds only while both are the same.
   */
  roundTrip: { deviceId: string | null; sec: number; output?: string } | null
}

export const DEFAULT_INPUT_SETTINGS: InputSettings = {
  deviceId: null,
  mode: 'stereo',
  recordWet: true,
  layerFadeDb: 0,
  roundTrip: null,
}

/** Longer than this is not a round trip a device has: a reading that long is thrown away. */
const MAX_ROUND_TRIP_SEC = 1

function roundTripFrom(value: unknown): InputSettings['roundTrip'] {
  if (!value || typeof value !== 'object') return null
  const { deviceId, sec, output } = value as Record<string, unknown>
  if (typeof sec !== 'number' || !Number.isFinite(sec) || sec <= 0 || sec > MAX_ROUND_TRIP_SEC) {
    return null
  }
  return {
    deviceId: typeof deviceId === 'string' ? deviceId : null,
    sec,
    ...(typeof output === 'string' ? { output } : {}),
  }
}

/**
 * The way out a round trip was timed through: the output device, its rate and
 * the buffer it gave. Another device or another buffer is another round trip.
 */
export function outputPath(outputId: string | null, context: ContextLatency | null): string | null {
  if (!context) return null
  const frames = Math.round(context.baseLatencySec * context.sampleRate)
  return `${outputId ?? 'system'}@${context.sampleRate}/${frames}`
}

export function readInputSettings(storage: StorageLike | null): InputSettings {
  try {
    const raw = storage?.getItem(INPUT_SETTINGS_KEY)
    if (!raw) return DEFAULT_INPUT_SETTINGS
    const stored = JSON.parse(raw) as Record<string, unknown>
    if (!stored || typeof stored !== 'object') return DEFAULT_INPUT_SETTINGS
    return {
      deviceId: typeof stored.deviceId === 'string' && stored.deviceId ? stored.deviceId : null,
      mode: isInputMode(stored.mode) ? stored.mode : DEFAULT_INPUT_SETTINGS.mode,
      recordWet: typeof stored.recordWet === 'boolean' ? stored.recordWet : true,
      layerFadeDb: isLayerFade(stored.layerFadeDb) ? stored.layerFadeDb : 0,
      roundTrip: roundTripFrom(stored.roundTrip),
    }
  } catch {
    return DEFAULT_INPUT_SETTINGS
  }
}

export function storeInputSettings(storage: StorageLike | null, settings: InputSettings): void {
  try {
    storage?.setItem(INPUT_SETTINGS_KEY, JSON.stringify(settings))
  } catch {
    // Full or blocked storage: the settings hold for this visit.
  }
}

/** What an input adds when the browser does not say: about one capture buffer. */
export const ASSUMED_INPUT_LATENCY_SEC = 0.01

export interface TakeLatency {
  /** Seconds a take is moved earlier by. */
  sec: number
  /**
   * Timed with the chirp on this device, added up from what the browser
   * reports, or known from the beat a Link Audio channel carries.
   */
  source: 'measured' | 'estimated' | 'link'
  /**
   * A Link channel whose delay is not known yet (no audio has arrived to
   * settle it): `sec` counts it as nothing until it is.
   */
  settling?: boolean
}

/** What places a take from a Link Audio channel. */
export interface LinkTakeLatency {
  /** How far behind its sender the channel plays, in seconds; null until its first audio has settled it. */
  delaySec: number | null
  /** How long the master's chain holds back what the transport plays, in seconds. */
  masterLatencySec: number
}

/**
 * How far a take is moved earlier so it sits where it was played. A measured
 * round trip is the whole answer; without one it is what the browser reports
 * for the way out plus the way in.
 *
 * A Link Audio channel needs neither, because nothing about it is a guess.
 * Link keeps the field in step with the session where the sound is heard, so
 * a sound heard at the sender at a moment T belongs to the place the
 * transport renders at the context time that is heard at T, less what the
 * master's chain holds back. The receiver plays that sound `delaySec` later
 * than the context time heard at T. A take is therefore moved earlier by the
 * channel's delay plus the master chain's latency.
 */
export function takeLatency(input: {
  measuredSec: number | null
  context: ContextLatency | null
  trackLatencySec: number | null
  /** Set while the input is a Link Audio channel; left out or null for a device. */
  link?: LinkTakeLatency | null
}): TakeLatency {
  if (input.link) {
    const { delaySec, masterLatencySec } = input.link
    const master = Number.isFinite(masterLatencySec) && masterLatencySec > 0 ? masterLatencySec : 0
    const settled = delaySec !== null && Number.isFinite(delaySec) && delaySec >= 0
    return {
      sec: (settled ? delaySec : 0) + master,
      source: 'link',
      ...(settled ? {} : { settling: true }),
    }
  }
  if (input.measuredSec !== null && input.measuredSec > 0) {
    return { sec: input.measuredSec, source: 'measured' }
  }
  const out = input.context ? input.context.baseLatencySec + input.context.outputLatencySec : 0
  const into = input.trackLatencySec ?? ASSUMED_INPUT_LATENCY_SEC
  return { sec: Math.max(0, out + into), source: 'estimated' }
}

const MICROPHONE_NOT_ALLOWED = 'The microphone is not allowed on this page.'
const MICROPHONE_NOT_FOUND = 'No microphone was found.'
const MICROPHONE_NOT_STARTED = 'The microphone is in use elsewhere or could not be started.'
/** The browser has no way to ask for one at all: a page not served over https, or a page shown inside another app. */
export const MICROPHONE_NONE = 'No audio input in this browser.'

/** The browser's names for the ways a microphone is refused. */
const NOT_ALLOWED = new Set(['NotAllowedError', 'SecurityError', 'PermissionDeniedError'])
const NOT_FOUND = new Set(['NotFoundError', 'OverconstrainedError', 'DevicesNotFoundError'])
const NOT_STARTED = new Set(['NotReadableError', 'AbortError', 'TrackStartError'])

/**
 * Why a microphone could not be opened, in the app's own words: a browser's
 * own text ("Requested device not found") is not written for the person
 * playing. A message the app wrote itself passes through. A refusal the app
 * has no words for keeps the browser's name for it: a picture of the line
 * then says what it was.
 */
export function microphoneRefusal(failure: unknown): string {
  const name = failure instanceof Error || failure instanceof DOMException ? failure.name : ''
  if (NOT_ALLOWED.has(name)) return MICROPHONE_NOT_ALLOWED
  if (NOT_FOUND.has(name)) return MICROPHONE_NOT_FOUND
  if (NOT_STARTED.has(name)) return MICROPHONE_NOT_STARTED
  if (name === 'Error' && failure instanceof Error && failure.message) return failure.message
  return name && name !== 'Error' ? `The microphone could not be opened (${name}).` : 'The microphone could not be opened.'
}

/**
 * Where the app runs, as far as that decides who allows it a microphone.
 * `touch` is a browser on a phone or a tablet: there is no cell beside the
 * address to allow it in, the browser asks again once the page is loaded
 * again, and the device's own settings can refuse the browser altogether.
 */
export type MicrophonePlace = 'browser' | 'touch' | 'frame' | 'desktop'

/** A finger works the screen: a phone or a tablet, where the speaker stands beside the microphone. */
function fingerScreen(page: { matchMedia?: (query: string) => { matches: boolean } }): boolean {
  try {
    return page.matchMedia?.('(pointer: coarse)').matches ?? false
  } catch {
    return false
  }
}

/**
 * Whether what the app plays is taken to reach its own microphone: on a
 * phone or a tablet, where nobody can be assumed to wear headphones. The
 * live input is then asked for with the browser's echo cancelling
 * (`liveInputConstraints`).
 */
export function speakerBesideMicrophone(page: { matchMedia?: (query: string) => { matches: boolean } } = globalThis): boolean {
  return fingerScreen(page)
}

/** A page inside another page is given a microphone only if that page passes one on. */
export function microphonePlace(
  page: { ambientLiveDesktop?: unknown; self?: unknown; top?: unknown; matchMedia?: (query: string) => { matches: boolean } } = globalThis,
): MicrophonePlace {
  if (page.ambientLiveDesktop) return 'desktop'
  try {
    if (page.self !== undefined && page.top != null && page.self !== page.top) return 'frame'
  } catch {
    // A page that may not look at the one round it is inside one.
    return 'frame'
  }
  return fingerScreen(page) ? 'touch' : 'browser'
}

/** What to do about an input that could not be opened. */
function inputAdvice(reason: string | null, place: MicrophonePlace, again = 'press Record again'): string {
  if (reason === MICROPHONE_NOT_ALLOWED) {
    if (place === 'frame') {
      return 'It is shown inside another page, which does not pass a microphone on: open the app in a tab of its own, or in the desktop app.'
    }
    if (place === 'desktop') {
      return `Allow this app under System Settings, Privacy & Security, Microphone, then ${again}. In the Mac app, Permissions in Settings, General opens it there.`
    }
    if (place === 'touch') {
      return `Load the page again and allow it when asked, or allow this browser the microphone in the device's settings, then ${again}.`
    }
    return `Allow the microphone for this page in the browser, beside the address, then ${again}.`
  }
  if (reason === MICROPHONE_NONE && place === 'touch') {
    return 'Open the page in the phone\'s own browser, at an address that begins with https.'
  }
  if (reason === MICROPHONE_NOT_FOUND) {
    return 'Plug an input in or switch it on, then pick it under Device on the Input tab.'
  }
  if (reason === MICROPHONE_NOT_STARTED) {
    return 'Close what is holding it, or pick another under Device on the Input tab.'
  }
  return 'The Input tab has the device to pick and says more.'
}

/**
 * Why a press on Record did not record, when the live input could not be
 * opened for it: what Record needs, what the browser said, and what to do.
 * `reason` is the input's own refusal, null when it gave none.
 */
export function recordRefusal(reason: string | null, place: MicrophonePlace = microphonePlace()): string {
  return `Record needs the live input. ${reason ?? 'It could not be opened.'} ${inputAdvice(reason, place)}`
}

/**
 * Why Sing was not switched on, when the live input could not be opened for
 * it: said as Record says it, with the switch to press again.
 */
export function singRefusal(reason: string | null, place: MicrophonePlace = microphonePlace()): string {
  return `Sing listens to the live input. ${reason ?? 'It could not be opened.'} ${inputAdvice(reason, place, 'switch Sing on again')}`
}

/**
 * Why a way of recording that needs the live input did nothing, when the
 * input could not be opened for it: `needs` says what it wanted the input
 * for, `again` the press to make once the input can be had.
 */
export function modeInputRefusal(needs: string, again: string, reason: string | null, place: MicrophonePlace = microphonePlace()): string {
  return `${needs} ${reason ?? 'It could not be opened.'} ${inputAdvice(reason, place, again)}`
}

/**
 * How a Link Audio channel that was asked for as the input stands, as Link
 * says it, or with no plug-in host connected to ask (`no-host`).
 */
export type LinkInputStanding = LinkReceiveState | { status: 'no-host' }

/** Where the plug-in host is built again, for a host that cannot receive Link Audio. */
export const HOST_REBUILD_COMMAND = 'npm run desktop:host'

/** Why a Link channel cannot be the input here at all, in the app's own words. */
export const LINK_INPUT_REFUSALS = {
  /** A browser tab: there is no plug-in host to be the Link peer. */
  browser: 'Link audio comes in through the desktop app.',
  /** The plug-in host was built before it could receive, or without Link. */
  unsupported: `The plug-in host cannot receive Link audio. Build it again: ${HOST_REBUILD_COMMAND}.`,
} as const

/**
 * Whether a Link channel can be the input here. A host that has not been
 * heard from about Link yet, or that is away, is not one that cannot receive:
 * the input is switched on and waits for it, and says so. Only a host that
 * has said it cannot receive is refused.
 */
export function linkInputsHere(
  hosted: boolean,
  presence: { canReceive: boolean } | null,
): 'absent' | 'unsupported' | 'available' {
  if (!hosted) return 'absent'
  return presence && !presence.canReceive ? 'unsupported' : 'available'
}

/** What the list of input devices says of a Link channel in it, in the info view. */
export function linkEntryInfo({ name, peerName }: LinkChannelName): string {
  const what = peerName
    ? `The channel ${name}, which ${peerName} sends over Ableton Link.`
    : `The channel ${name}, which another program sends over Ableton Link.`
  return `${what} Picked, it plays in where a microphone would, on the beat the two programs share, and no microphone is asked for.`
}

/**
 * What a Link input that is switched on and not playing is waiting for, in
 * the app's own words; null while it plays or is being opened. The library's
 * own text for a failure is not written for the person playing, and never
 * reaches the screen.
 */
export function linkInputNotice(channel: LinkChannelName, standing: LinkInputStanding): string | null {
  const named = linkChannelPhrase(channel)
  switch (standing.status) {
    case 'playing':
    case 'opening':
    case 'unsupported':
      return null
    case 'no-host':
      return `The plug-in host is not running. ${named} plays in once it is back.`
    case 'link-off':
      return `Link is off. ${named} plays in once it is on.`
    case 'waiting':
      return `Waiting for ${named} on Link.`
    case 'failed':
      return standing.during === 'opening'
        ? `${named} could not be opened on Link. It is tried again when the channel comes back.`
        : `${named} stopped on Link. It plays in again when the channel comes back.`
  }
}
