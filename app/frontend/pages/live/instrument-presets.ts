import { FACTORY_PRESETS, isKitInstrument, type FactoryPhraseName, type Phrase } from '@kieranklaassen/live-mix/dsp'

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

/** One slow line that never lets go before the next note: what a voice that slides from key to key is for. `low` is its lowest key. */
const slidingLine = (low: number): Phrase => ({
  notes: [
    { atSec: 0, durSec: 1.7, note: low },
    { atSec: 1.5, durSec: 1.6, note: low + 7 },
    { atSec: 2.9, durSec: 1.3, note: low + 10, gain: 0.7 },
    { atSec: 4, durSec: 1.8, note: low + 3, gain: 0.7 },
  ],
})

/**
 * What the instruments are heard on that none of the phrases of the families
 * shows: a voice that slides plays a line that joins, in the range it is
 * played in, and a drum that is tuned plays few keys far apart, where a kit's
 * beat would run twelve half steps of one drum up and down.
 */
const PRESET_PHRASES: Readonly<Record<string, FactoryPhraseName | Phrase>> = {
  'three-waves': 'bass',
  'solo-cello': slidingLine(43),
  'solo-viola': slidingLine(55),
  'solo-violin': slidingLine(62),
  'double-bass': slidingLine(33),
  ribbon: slidingLine(55),
  fingertip: slidingLine(55),
  'struck-filters': {
    notes: [
      { atSec: 0, durSec: 0.1, note: 36, gain: 1 },
      { atSec: 0.5, durSec: 0.1, note: 60, gain: 0.6 },
      { atSec: 1, durSec: 0.1, note: 48 },
      { atSec: 1.25, durSec: 0.1, note: 60, gain: 0.4 },
      { atSec: 1.5, durSec: 0.1, note: 55, gain: 0.6 },
      { atSec: 2, durSec: 0.1, note: 36, gain: 1 },
      { atSec: 2.75, durSec: 0.1, note: 36, gain: 0.6 },
      { atSec: 3, durSec: 0.1, note: 48 },
      { atSec: 3.5, durSec: 0.1, note: 72, gain: 0.6 },
      { atSec: 3.75, durSec: 0.1, note: 67, gain: 0.5 },
      { atSec: 4, durSec: 0.1, note: 36, gain: 1 },
    ],
  },
}

/**
 * An instrument on one of its own presets, with no effects, as a patch: what
 * the preview renders to let a preset be heard before it is loaded.
 */
export function devicePresetPatch(
  device: { id: string; name: string },
  preset: string,
): PresetPatch & { preview?: FactoryPhraseName | Phrase } {
  const phrase = PRESET_PHRASES[device.id]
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
    ...(phrase === undefined ? {} : { preview: phrase }),
  }
}

/** A preset's name as part of a test id or an element id. */
export function presetSlug(preset: string): string {
  return preset
    .toLowerCase()
    .replace(/[^a-z0-9]+/g, '-')
    .replace(/^-|-$/g, '')
}
