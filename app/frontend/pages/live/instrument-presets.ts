import { FACTORY_PRESETS, isKitInstrument } from '@kieranklaassen/live-mix/dsp'

import type { PresetPatch } from '@/audio/factory'

// A device's own presets, as the Instrument block, an effect's preset cell
// and their pickers read them. A device does not say which preset it is on:
// a preset is a set of knob values, so the one that is "on" is the one whose
// values the knobs still have. Which one that is, is live-mix's to say, so
// every app that draws its preset cell reads it the same way.
export { atDefaults, currentPreset, presetIsOn, retiredPresets, stepPreset } from '@kieranklaassen/live-mix'

/** The id a preview of an instrument's own preset goes by: what its play cell lights up for. */
export function presetPreviewId(deviceId: string, preset: string): string {
  return `device-preset:${deviceId}:${preset}`
}

let bassInstruments: ReadonlySet<string> | null = null

/**
 * True for an instrument the bank files under Bass more often than under any
 * other group: Sub Bass, Ladder Bass. Counted from the bank, so an instrument
 * that arrives with the library is a bass here without being named.
 */
export function isBassInstrument(deviceId: string): boolean {
  if (bassInstruments === null) {
    const filed = new Map<string, Map<string, number>>()
    for (const preset of FACTORY_PRESETS) {
      const id = preset.instrument?.deviceId
      if (id === undefined) continue
      const groups = filed.get(id) ?? new Map<string, number>()
      groups.set(preset.category, (groups.get(preset.category) ?? 0) + 1)
      filed.set(id, groups)
    }
    bassInstruments = new Set(
      [...filed]
        .filter(([, groups]) => [...groups].every(([group, count]) => group === 'bass' || count < (groups.get('bass') ?? 0)))
        .map(([id]) => id),
    )
  }
  return bassInstruments.has(deviceId)
}

/**
 * An instrument on one of its own presets, with no effects, as a patch: what
 * the preview renders to let a preset be heard before it is loaded.
 */
export function devicePresetPatch(device: { id: string; name: string }, preset: string): PresetPatch {
  return {
    id: presetPreviewId(device.id, preset),
    name: `${device.name} · ${preset}`,
    // Which phrase the preview plays: the pad's, which every instrument can hold. A kit has drums
    // for keys, and a held chord on one is five drums struck at once: it plays the kit's own beat.
    // A bass plays one voice, the newest key, so of the pad's chord it gives the top note, two
    // octaves over where it is played: it plays the bass's own line.
    category: isKitInstrument(device.id) ? 'drum' : isBassInstrument(device.id) ? 'bass' : 'pad',
    description: '',
    instrument: { deviceId: device.id, preset },
    effects: [],
  }
}

/** A preset's name as part of a test id or an element id. */
export function presetSlug(preset: string): string {
  return preset
    .toLowerCase()
    .replace(/[^a-z0-9]+/g, '-')
    .replace(/^-|-$/g, '')
}
