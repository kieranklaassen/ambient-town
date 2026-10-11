import { createContext, useContext, useEffect, useMemo, useRef, useSyncExternalStore, type ReactNode } from 'react'

import type { DeviceDescriptor, PatchDevice, PresetSource } from '@kieranklaassen/live-mix'

import { describeFactoryDevice, type ChainPatch } from '@/audio/factory'
import { ownKey } from '@/audio/own-key'

import {
  EFFECT_PRESET_NAME_MAX,
  effectPresetName,
  sameEffectPresetName,
  type MadeEffectPreset,
  type MadeLibrary,
} from './made-library'
import { pickPrefs, presetKey } from './pick-prefs'

// The person's own presets of single effects, for whatever draws an effect's
// presets: the cell on a loaded effect, the Add effect list and the Effects
// list of the browser. They are kept with what else was made in the app
// (`made-library.ts`), in this browser. A saved preset is applied by value,
// every knob where it stood, so a piece never names one and opens the same on
// a device that has none of them.

export interface SavedEffectPresets {
  /**
   * Every saved preset, of every effect, in the order they were saved, each
   * with the knobs its effect has today (`fittedEffectPreset`).
   */
  all: readonly MadeEffectPreset[]
  /** The one saved last in this visit, for naming what an effect is on where two presets hold the same values. */
  last: MadeEffectPreset | null
  /** False once a save could not be written: what is saved then lasts for this visit only. */
  kept: boolean
  /** Keeps the preset, in the place of the one its effect has under the same name. */
  save: (preset: MadeEffectPreset) => void
  remove: (deviceId: string, name: string) => void
}

const NOTHING: readonly MadeEffectPreset[] = []

/** Where nothing provides them (a chain drawn without the page) there are none, and saving is not offered. */
const NONE: SavedEffectPresets = { all: NOTHING, last: null, kept: true, save: () => {}, remove: () => {} }

/** What an effect is today, as far as fitting a saved preset to it goes. */
type Describe = (deviceId: string) => Pick<DeviceDescriptor, 'params' | 'dynamicParams'> | undefined

/**
 * A saved preset with the knobs its effect has today: a knob the effect has
 * dropped since the preset was saved is left out, as a chain that names a
 * knob its effect does not have cannot be loaded. The same object when the
 * effect has them all, or is not one of the app's own.
 */
export function fittedEffectPreset(
  preset: MadeEffectPreset,
  describe: Describe = describeFactoryDevice,
): MadeEffectPreset {
  const effect = describe(preset.deviceId)
  if (!effect || effect.dynamicParams) return preset
  const names = Object.keys(preset.params)
  // A knob of its own, not a name every object answers to ("constructor"): storage can hold anything.
  const has = (name: string) => ownKey(effect.params, name)
  if (names.every(has)) return preset
  return {
    ...preset,
    params: Object.fromEntries(names.filter(has).map((name) => [name, preset.params[name]])),
  }
}

const Context = createContext<SavedEffectPresets | null>(null)

const NO_CHAINS: readonly ChainPatch[] = []

/** The chains made in the app, for the Add effect place's list of chains: none where nothing provides them. */
const MadeChains = createContext<readonly ChainPatch[]>(NO_CHAINS)

export function SavedEffectPresetsProvider({
  made,
  describe = describeFactoryDevice,
  children,
}: {
  made: MadeLibrary
  /** What an effect is today; left out, the app's own effects. */
  describe?: Describe
  children: ReactNode
}) {
  // The whole snapshot, not its effects: a write of anything else can turn
  // `saved` off, and that note belongs here too.
  const snapshot = useSyncExternalStore(
    (listener) => made.onChange(listener),
    () => made.snapshot,
  )
  const all = useMemo(
    () => snapshot.effects.map((preset) => fittedEffectPreset(preset, describe)),
    [snapshot.effects, describe],
  )
  // A preset that is gone takes its star and its place among the recent picks
  // with it, however it went: its cross, the agent, or another tab. A preset
  // saved later under the same name then starts without them.
  const before = useRef(snapshot.effects)
  useEffect(() => {
    const now = snapshot.effects
    for (const preset of before.current) {
      if (!savedPresetNamed(now, preset.deviceId, preset.name)) {
        pickPrefs().forget(presetKey(preset.deviceId, preset.name))
      }
    }
    before.current = now
  }, [snapshot.effects])
  const value = useMemo(
    (): SavedEffectPresets => ({
      all,
      last: made.lastEffectSaved,
      kept: made.saved,
      save: (preset) => made.saveEffectPreset(preset),
      remove: (deviceId, name) => {
        made.removeEffectPreset(deviceId, name)
      },
    }),
    // The snapshot too: `kept` and `last` are read from the library as each change is told.
    [made, snapshot, all],
  )
  return (
    <Context.Provider value={value}>
      <MadeChains.Provider value={snapshot.chains}>{children}</MadeChains.Provider>
    </Context.Provider>
  )
}

/** The chains made in the app and kept with the saved presets, in the order they were made. */
export function useMadeChains(): readonly ChainPatch[] {
  return useContext(MadeChains)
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
  const wanted = effectPresetName(name)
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
 * Run once as the page opens, over the effects the app ships. `moved` hears of
 * each, so what is kept by the name (a star) can go with it.
 */
export function moveOffShippedNames(
  made: MadeLibrary,
  describe: (deviceId: string) => PresetSource | undefined,
  moved?: (deviceId: string, from: string, to: string) => void,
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
    moved?.(preset.deviceId, preset.name, name)
  }
  // Nothing was saved by hand yet: no plate is to name one of these for it.
  made.lastEffectSaved = null
}

/** The star a preset had under the name its effect has taken goes with it to its new name. */
export function moveStar(deviceId: string, from: string, to: string): void {
  const prefs = pickPrefs()
  if (!prefs.getSnapshot().starred.has(presetKey(deviceId, from))) return
  prefs.setStarred(presetKey(deviceId, from), false)
  prefs.setStarred(presetKey(deviceId, to), true)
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
