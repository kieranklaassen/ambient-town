import { createContext, useContext, useMemo, useSyncExternalStore, type ReactNode } from 'react'

import type { PatchDevice, PresetSource } from '@kieranklaassen/live-mix'

import {
  EFFECT_PRESET_NAME_MAX,
  sameEffectPresetName,
  type MadeEffectPreset,
  type MadeLibrary,
} from './made-library'

// The person's own presets of single effects, for whatever draws an effect's
// presets: the cell on a loaded effect, the Add effect list and the Effects
// list of the browser. They are kept with what else was made in the app
// (`made-library.ts`), in this browser. A saved preset is applied by value,
// every knob where it stood, so a piece never names one and opens the same on
// a device that has none of them.

export interface SavedEffectPresets {
  /** Every saved preset, of every effect, in the order they were saved. */
  all: readonly MadeEffectPreset[]
  /** False once a save could not be written: what is saved then lasts for this visit only. */
  kept: boolean
  /** Keeps the preset, in the place of the one its effect has under the same name. */
  save: (preset: MadeEffectPreset) => void
  remove: (deviceId: string, name: string) => void
}

const NOTHING: readonly MadeEffectPreset[] = []

/** Where nothing provides them (a chain drawn without the page) there are none, and saving is not offered. */
const NONE: SavedEffectPresets = { all: NOTHING, kept: true, save: () => {}, remove: () => {} }

const Context = createContext<SavedEffectPresets | null>(null)

export function SavedEffectPresetsProvider({ made, children }: { made: MadeLibrary; children: ReactNode }) {
  // The whole snapshot, not its effects: a write of anything else can turn
  // `saved` off, and that note belongs here too.
  const snapshot = useSyncExternalStore(
    (listener) => made.onChange(listener),
    () => made.snapshot,
  )
  const value = useMemo(
    (): SavedEffectPresets => ({
      all: snapshot.effects,
      kept: made.saved,
      save: (preset) => made.saveEffectPreset(preset),
      remove: (deviceId, name) => {
        made.removeEffectPreset(deviceId, name)
      },
    }),
    [made, snapshot],
  )
  return <Context.Provider value={value}>{children}</Context.Provider>
}

/** The saved presets and the way to save one; `canSave` is false where the page does not provide them. */
export function useSavedEffectPresets(): SavedEffectPresets & { canSave: boolean } {
  const provided = useContext(Context)
  return useMemo(() => ({ ...(provided ?? NONE), canSave: provided !== null }), [provided])
}

/** The saved presets of one effect, in the order they were saved. */
export function savedPresetsOf(all: readonly MadeEffectPreset[], deviceId: string): MadeEffectPreset[] {
  return all.filter((preset) => preset.deviceId === deviceId)
}

/** The saved preset of an effect that goes by this name, if it has one. */
export function savedPresetNamed(
  all: readonly MadeEffectPreset[],
  deviceId: string,
  name: string,
): MadeEffectPreset | undefined {
  return all.find((preset) => preset.deviceId === deviceId && sameEffectPresetName(preset.name, name))
}

/**
 * An effect on one of its presets as a chain or a piece takes it: one of the
 * person's own by its knob values, one the effect came with by its name.
 */
export function effectOnPreset(
  all: readonly MadeEffectPreset[],
  deviceId: string,
  preset: string | null,
): PatchDevice {
  if (preset === null) return { deviceId }
  const own = savedPresetNamed(all, deviceId, preset)
  return own ? { deviceId, params: { ...own.params } } : { deviceId, preset }
}

/**
 * Why a name cannot be given to a saved preset of this effect, or null when
 * it can. A name the effect ships, shipped once (a retired preset) or shipped
 * under (a former name) stays the effect's own: it never changes what it loads.
 */
export function effectPresetNameFault(source: PresetSource | null | undefined, name: string): string | null {
  const wanted = name.trim()
  if (wanted === '') return 'Give it a name.'
  if (wanted.length > EFFECT_PRESET_NAME_MAX) return `A name has ${EFFECT_PRESET_NAME_MAX} letters at most.`
  if (sameEffectPresetName(wanted, 'Default') || sameEffectPresetName(wanted, 'No preset')) {
    return `"${wanted}" is what the cell says when no preset is on: pick another name.`
  }
  if (!source) return null
  const own = [
    ...Object.keys(source.presets ?? {}),
    ...Object.keys(source.retiredPresets ?? {}),
    ...Object.keys(source.formerPresets ?? {}),
  ]
  const taken = own.find((entry) => sameEffectPresetName(entry, wanted))
  return taken === undefined ? null : `"${taken}" is one of this effect's own presets: pick another name.`
}

/**
 * A saved preset whose name its effect has since taken for one of its own
 * moves to a free name, with a number. The effect's name then loads what the
 * effect ships, as it always does, and what the person saved is still listed.
 * Run once as the page opens, over the effects the app ships.
 */
export function moveOffShippedNames(
  made: MadeLibrary,
  describe: (deviceId: string) => PresetSource | undefined,
): void {
  for (const preset of made.snapshot.effects) {
    const source = describe(preset.deviceId)
    if (!source || effectPresetNameFault(source, preset.name) === null) continue
    const others = made.effectPresets(preset.deviceId).filter((entry) => entry !== preset)
    const base = preset.name.slice(0, EFFECT_PRESET_NAME_MAX - 3).trim()
    let name: string | null = null
    for (let n = 2; n < 1000 && name === null; n += 1) {
      const wanted = `${base} ${n}`
      const free =
        effectPresetNameFault(source, wanted) === null &&
        !others.some((entry) => sameEffectPresetName(entry.name, wanted))
      if (free) name = wanted
    }
    if (name === null) continue
    made.removeEffectPreset(preset.deviceId, preset.name)
    made.saveEffectPreset({ ...preset, name })
  }
}

/**
 * A name to start from when the knobs are saved: the saved preset they are
 * on (to keep it under its name), else the preset they started from with a
 * number, else "My" and the effect, each time the first one that is free.
 */
export function suggestedPresetName(
  source: PresetSource | null | undefined,
  saved: readonly MadeEffectPreset[],
  effectName: string,
  on: string | null,
): string {
  if (on !== null && saved.some((preset) => sameEffectPresetName(preset.name, on))) return on
  const base = (on ?? `My ${effectName}`).slice(0, EFFECT_PRESET_NAME_MAX - 3).trim()
  const free = (name: string) =>
    effectPresetNameFault(source, name) === null && !saved.some((preset) => sameEffectPresetName(preset.name, name))
  if (on === null && free(base)) return base
  for (let n = 2; n < 1000; n += 1) if (free(`${base} ${n}`)) return `${base} ${n}`
  return base
}
