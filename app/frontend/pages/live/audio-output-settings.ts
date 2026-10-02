// Where the sound goes out and the buffer its device is asked for, kept
// between visits. They belong to this machine, not to a piece: neither is
// saved in an arrangement, and neither is an undo step.

import type { StorageLike } from '@kieranklaassen/live-mix'

import { DEFAULT_BUFFER, isBufferChoice, type BufferChoice } from '@/audio/audio-output'

export const OUTPUT_SETTINGS_KEY = 'ambient-live.output'

export interface OutputSettings {
  /** The device asked for; null plays to whatever the system plays to. */
  deviceId: string | null
  /** Its name when it was chosen, to say what is missing while it is unplugged. */
  deviceLabel: string | null
  buffer: BufferChoice
}

export const DEFAULT_OUTPUT_SETTINGS: OutputSettings = {
  deviceId: null,
  deviceLabel: null,
  buffer: DEFAULT_BUFFER,
}

export function readOutputSettings(storage: StorageLike | null): OutputSettings {
  try {
    const raw = storage?.getItem(OUTPUT_SETTINGS_KEY)
    if (!raw) return DEFAULT_OUTPUT_SETTINGS
    const stored = JSON.parse(raw) as Record<string, unknown>
    if (!stored || typeof stored !== 'object') return DEFAULT_OUTPUT_SETTINGS
    const deviceId = typeof stored.deviceId === 'string' && stored.deviceId ? stored.deviceId : null
    return {
      deviceId,
      deviceLabel:
        deviceId !== null && typeof stored.deviceLabel === 'string' && stored.deviceLabel
          ? stored.deviceLabel
          : null,
      buffer: isBufferChoice(stored.buffer) ? stored.buffer : DEFAULT_BUFFER,
    }
  } catch {
    return DEFAULT_OUTPUT_SETTINGS
  }
}

export function storeOutputSettings(storage: StorageLike | null, settings: OutputSettings): void {
  try {
    storage?.setItem(OUTPUT_SETTINGS_KEY, JSON.stringify(settings))
  } catch {
    // Full or blocked storage: the settings hold for this visit.
  }
}
