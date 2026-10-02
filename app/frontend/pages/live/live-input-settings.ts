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
  if (NOT_ALLOWED.has(name)) return 'The microphone is not allowed on this page.'
  if (NOT_FOUND.has(name)) return 'No microphone was found.'
  if (NOT_STARTED.has(name)) return 'The microphone is in use elsewhere or could not be started.'
  if (name === 'Error' && failure instanceof Error && failure.message) return failure.message
  return 'The microphone could not be opened.'
}
