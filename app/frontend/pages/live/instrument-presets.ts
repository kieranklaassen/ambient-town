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

/**
 * An instrument on one of its own presets, with no effects, as a patch: what
 * the preview renders to let a preset be heard before it is loaded.
 */
export function devicePresetPatch(device: { id: string; name: string }, preset: string): PresetPatch {
  return {
    id: presetPreviewId(device.id, preset),
    name: `${device.name} · ${preset}`,
    // Which phrase the preview plays: the pad's, which every instrument can hold.
    category: 'pad',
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
