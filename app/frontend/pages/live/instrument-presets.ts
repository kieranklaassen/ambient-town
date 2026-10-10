import type { ParamSpec, Preset, PresetSource } from '@kieranklaassen/live-mix'
import { FACTORY_PRESETS, isKitInstrument } from '@kieranklaassen/live-mix/dsp'

import type { PresetPatch } from '@/audio/factory'
import { ownKey } from '@/audio/own-key'

// A device's own presets, as the Instrument block, an effect's preset cell
// and their pickers read them. A device does not say which preset it is on:
// a preset is a set of knob values, so the one that is "on" is the one whose
// values the knobs still have.

type Values = Readonly<Record<string, number>>
type Specs = Readonly<Record<string, ParamSpec>>

function near(spec: ParamSpec, a: number, b: number): boolean {
  // A device keeps its values in single precision; a ten-thousandth of the range is the same value.
  return Math.abs(a - b) <= (spec.max - spec.min) * 1e-4 + 1e-9
}

/**
 * Whether the knobs are where the preset puts them: the ones it names at its
 * values, and the rest where the device starts them. A preset lists only what
 * it changes, and loading it sets every knob, so a knob it does not name that
 * has been turned has left the preset behind as much as one it names.
 */
export function presetIsOn(preset: Preset, values: Values, specs: Specs): boolean {
  // One that names nothing is the device as it starts; one that names only knobs the device lacks is not its preset.
  const named = Object.keys(preset.params)
  if (named.length > 0 && !named.some((name) => ownKey(specs, name))) return false
  return Object.entries(specs).every(([name, spec]) => {
    // A knob the preset does not name can still be called what every object has.
    const value = (ownKey(preset.params, name) ? preset.params[name] : null) ?? spec.default
    return near(spec, values[name], Math.min(spec.max, Math.max(spec.min, value)))
  })
}

/**
 * The presets a device no longer lists: ones that were retuned, under the
 * name and with the settings they had. A piece saved with one opens on those
 * settings, so the knobs can still be on one, and its name says where they are.
 */
export function retiredPresets(descriptor: PresetSource | null | undefined): Preset[] {
  if (!descriptor) return []
  return Object.entries(descriptor.retiredPresets ?? {}).map(([name, params]) => ({
    name,
    deviceId: descriptor.id,
    deviceVersion: descriptor.version,
    params: { ...(params as Record<string, number>) },
  }))
}

/** Whether every knob is where the device starts it. */
export function atDefaults(values: Values, specs: Specs): boolean {
  return Object.entries(specs).every(([name, spec]) => near(spec, values[name], spec.default))
}

/**
 * The preset the knobs are on, or null once one of them has been turned.
 * Two presets can put every knob in the same place (one of them naming a
 * knob at the value it starts on): the one picked last wins, then the one
 * that names the most knobs.
 */
export function currentPreset(
  presets: readonly Preset[],
  values: Values,
  specs: Specs,
  last: string | null = null,
): Preset | null {
  const fitting = presets.filter((preset) => presetIsOn(preset, values, specs))
  if (fitting.length === 0) return null
  return (
    fitting.find((preset) => preset.name === last) ??
    fitting.reduce((best, preset) =>
      Object.keys(preset.params).length > Object.keys(best.params).length ? preset : best,
    )
  )
}

/** The preset `delta` steps from the current one, round the ends; from none, the first or the last. */
export function stepPreset(
  presets: readonly Preset[],
  current: string | null,
  delta: 1 | -1,
): Preset | null {
  if (presets.length === 0) return null
  const at = presets.findIndex((preset) => preset.name === current)
  if (at < 0) return delta > 0 ? presets[0] : presets[presets.length - 1]
  return presets[(at + delta + presets.length) % presets.length]
}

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
