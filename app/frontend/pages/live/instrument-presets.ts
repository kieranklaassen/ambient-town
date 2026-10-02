import type { ParamSpec, Preset } from '@kieranklaassen/live-mix'

import type { PresetPatch } from '@/audio/factory'

// An instrument's own presets, as the Instrument block and its picker read
// them. A device does not say which preset it is on: a preset is a set of
// knob values, so the one that is "on" is the one whose values the knobs
// still have.

type Values = Readonly<Record<string, number>>
type Specs = Readonly<Record<string, ParamSpec>>

function near(spec: ParamSpec, a: number, b: number): boolean {
  // A device keeps its values in single precision; a ten-thousandth of the range is the same value.
  return Math.abs(a - b) <= (spec.max - spec.min) * 1e-4 + 1e-9
}

/** Whether every knob a preset names still has the preset's value. */
export function presetIsOn(preset: Preset, values: Values, specs: Specs): boolean {
  const named = Object.entries(preset.params).filter(([name]) => name in specs)
  if (named.length === 0) return false
  return named.every(([name, value]) => {
    const spec = specs[name]
    return near(spec, values[name], Math.min(spec.max, Math.max(spec.min, value)))
  })
}

/** Whether every knob is where the device starts it. */
export function atDefaults(values: Values, specs: Specs): boolean {
  return Object.entries(specs).every(([name, spec]) => near(spec, values[name], spec.default))
}

/**
 * The preset the knobs are on, or null once one of its knobs has been turned.
 * A preset names only the knobs it sets, so two can fit at once: the one
 * picked last wins, then the one that names the most knobs.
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
