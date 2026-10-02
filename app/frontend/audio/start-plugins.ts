// The hosted plug-in reverbs a new piece can start in, in the desktop app.
//
// A start may land on a plug-in instead of one of the app's own reverbs
// (`piece-start.ts`). Not on any plug-in: loading one the person did not pick
// can put a licence dialog on their screen, and an unknown reverb can come up
// fully wet. So the list is short and by name, and a plug-in is only on it
// once the page has loaded it and found a Mix parameter to set. That look is
// taken once per plug-in and kept in the browser's storage, so from then on a
// start can name the plug-in before it is loaded.
//
// Boundary rule (plan KTD-8 / R16): this module imports nothing from Inertia,
// pages, or server-derived state.

import type { DeviceRegistry, StorageLike } from '@kieranklaassen/live-mix'
import { nativeDeviceId, type NativePluginInfo } from '@kieranklaassen/live-mix/native'

import type { StartPlugin } from './piece-start'

/** Where it is kept which parameter of each plug-in is its Mix. */
export const START_PLUGINS_STORAGE_KEY = 'ambient-live:start-plugins'

/**
 * The plug-ins a start may land on, by the name the host reports: three
 * reverbs with a Mix knob, a decay that stays in the room, and no dialog.
 */
const START_REVERBS = /^valhalla\s*(vintage\s*verb|room|plate)$/i

/** The parameter that sets how much of the reverb is mixed in, by the plug-in's own name for it. */
const MIX_PARAM = /^(mix|dry\s*\/?\s*wet|wet\s*\/?\s*dry)$/i

export function isStartReverb(plugin: Pick<NativePluginInfo, 'name' | 'isInstrument'>): boolean {
  return !plugin.isInstrument && START_REVERBS.test(plugin.name.trim())
}

/** The reverbs among `plugins` a start may land on, one per name: the VST3 where a plug-in is there in two formats. */
export function startReverbs(plugins: readonly NativePluginInfo[]): NativePluginInfo[] {
  const byName = new Map<string, NativePluginInfo>()
  for (const plugin of plugins) {
    if (!isStartReverb(plugin)) continue
    const name = plugin.name.trim().toLowerCase()
    const there = byName.get(name)
    if (!there || (there.format !== 'VST3' && plugin.format === 'VST3')) byName.set(name, plugin)
  }
  return [...byName.values()]
}

/** What has been found out about each plug-in, by the host's id: the key of its Mix parameter, or null when it has none. */
export type KnownMixParams = Readonly<Record<string, string | null>>

export function readKnownMixParams(storage: StorageLike | null): KnownMixParams {
  try {
    const stored = JSON.parse(storage?.getItem(START_PLUGINS_STORAGE_KEY) ?? 'null') as unknown
    if (typeof stored !== 'object' || stored === null || Array.isArray(stored)) return {}
    return Object.fromEntries(
      Object.entries(stored).filter(([, value]) => value === null || typeof value === 'string'),
    ) as KnownMixParams
  } catch {
    return {}
  }
}

export function storeKnownMixParams(storage: StorageLike | null, known: KnownMixParams): void {
  try {
    storage?.setItem(START_PLUGINS_STORAGE_KEY, JSON.stringify(known))
  } catch {
    // Storage is full or blocked: the plug-in is looked at again next time.
  }
}

/** The reverbs a start can land on right now: on the short list, in the host's list, and with a Mix parameter known. */
export function startPluginsFrom(
  plugins: readonly NativePluginInfo[],
  known: KnownMixParams,
): StartPlugin[] {
  return startReverbs(plugins).flatMap((plugin) => {
    const mixParam = known[plugin.id]
    return mixParam ? [{ id: plugin.id, name: plugin.name, mixParam }] : []
  })
}

/**
 * Loads a plug-in for a moment, connected to nothing, to read which of its
 * parameters is its Mix. Null when it has none; undefined when it did not
 * load, which is not an answer and is asked again another time.
 */
export async function findMixParam(
  devices: DeviceRegistry,
  context: BaseAudioContext,
  pluginId: string,
): Promise<string | null | undefined> {
  const id = nativeDeviceId(pluginId)
  if (!devices.has(id)) return undefined
  const device = await devices.create(id, context)
  try {
    if ((device as { unavailable?: boolean }).unavailable) return undefined
    const found = Object.entries(device.params).find(([, spec]) => MIX_PARAM.test(spec.name.trim()))
    return found ? found[0] : null
  } finally {
    device.dispose()
  }
}
