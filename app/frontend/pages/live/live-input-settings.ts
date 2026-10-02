// What the live input is set to, kept between visits: which device, which of
// its channels, whether takes are recorded with the input's effects, how far
// earlier layers sink back as a recording loops, and the round trip last
// measured on that device.

import type { StorageLike } from '@kieranklaassen/live-mix'

import { isInputMode, type InputMode } from '@/audio/input-format'
import type { ContextLatency } from '@/audio/latency'
import { isLayerFade, type LayerFadeDb } from './layer-fade'

export const INPUT_SETTINGS_KEY = 'ambient-live.input'

export interface InputSettings {
  /** The device asked for; null takes whatever the browser offers first. */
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
  /** Timed with the chirp on this device, or added up from what the browser reports. */
  source: 'measured' | 'estimated'
}

/**
 * How far a take is moved earlier so it sits where it was played. A measured
 * round trip is the whole answer; without one it is what the browser reports
 * for the way out plus the way in.
 */
export function takeLatency(input: {
  measuredSec: number | null
  context: ContextLatency | null
  trackLatencySec: number | null
}): TakeLatency {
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

/** The browser's names for the ways a microphone is refused. */
const NOT_ALLOWED = new Set(['NotAllowedError', 'SecurityError', 'PermissionDeniedError'])
const NOT_FOUND = new Set(['NotFoundError', 'OverconstrainedError', 'DevicesNotFoundError'])
const NOT_STARTED = new Set(['NotReadableError', 'AbortError', 'TrackStartError'])

/**
 * Why a microphone could not be opened, in the app's own words: a browser's
 * own text ("Requested device not found") is not written for the person
 * playing. A message the app wrote itself passes through.
 */
export function microphoneRefusal(failure: unknown): string {
  const name = failure instanceof Error || failure instanceof DOMException ? failure.name : ''
  if (NOT_ALLOWED.has(name)) return MICROPHONE_NOT_ALLOWED
  if (NOT_FOUND.has(name)) return MICROPHONE_NOT_FOUND
  if (NOT_STARTED.has(name)) return MICROPHONE_NOT_STARTED
  if (name === 'Error' && failure instanceof Error && failure.message) return failure.message
  return 'The microphone could not be opened.'
}

/** Where the app runs, as far as that decides who allows it a microphone. */
export type MicrophonePlace = 'browser' | 'frame' | 'desktop'

/** A page inside another page is given a microphone only if that page passes one on. */
export function microphonePlace(
  page: { ambientLiveDesktop?: unknown; self?: unknown; top?: unknown } = globalThis,
): MicrophonePlace {
  if (page.ambientLiveDesktop) return 'desktop'
  try {
    if (page.self !== undefined && page.top != null && page.self !== page.top) return 'frame'
  } catch {
    // A page that may not look at the one round it is inside one.
    return 'frame'
  }
  return 'browser'
}

/** What to do about an input that could not be opened. */
function inputAdvice(reason: string | null, place: MicrophonePlace): string {
  if (reason === MICROPHONE_NOT_ALLOWED) {
    if (place === 'frame') {
      return 'It is shown inside another page, which does not pass a microphone on: open the app in a tab of its own, or in the desktop app.'
    }
    if (place === 'desktop') {
      return 'Allow this app under System Settings, Privacy & Security, Microphone, then press Record again.'
    }
    return 'Allow the microphone for this page in the browser, beside the address, then press Record again.'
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
