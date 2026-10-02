import { useEffect, useMemo, useRef, useState } from 'react'

import type { StorageLike } from '@kieranklaassen/live-mix'
import type { NativePluginInfo } from '@kieranklaassen/live-mix/native'

import type { LiveEngine } from '@/audio/live-engine'
import type { StartPlugin } from '@/audio/piece-start'
import {
  findMixParam,
  readKnownMixParams,
  startPluginsFrom,
  startReverbs,
  storeKnownMixParams,
} from '@/audio/start-plugins'

const NO_PLUGINS: readonly NativePluginInfo[] = []

/**
 * The hosted reverbs a new piece can start in (`audio/start-plugins.ts`):
 * none in a browser tab. A reverb the app has not looked at yet is loaded
 * once, when audio runs, to find its Mix parameter; from then on it is here
 * as soon as the host's list is.
 */
export function useStartPlugins(
  plugins: readonly NativePluginInfo[] | undefined,
  engine: LiveEngine | null,
  storage: StorageLike | null,
): readonly StartPlugin[] {
  const list = plugins ?? NO_PLUGINS
  const [known, setKnown] = useState(() => readKnownMixParams(storage))
  // The plug-ins being looked at, or looked at and not loaded: not asked twice in one visit.
  const asked = useRef(new Set<string>())

  useEffect(() => {
    if (!engine) return
    const unknown = startReverbs(list).filter(
      (plugin) => !(plugin.id in known) && !asked.current.has(plugin.id),
    )
    if (unknown.length === 0) return
    let gone = false
    void (async () => {
      // One after the other: each is a plug-in loaded in the host.
      for (const plugin of unknown) {
        if (gone) return
        asked.current.add(plugin.id)
        const mixParam = await findMixParam(engine.engine.devices, engine.context, plugin.id).catch(
          () => undefined,
        )
        if (mixParam === undefined) continue
        setKnown((before) => {
          const next = { ...before, [plugin.id]: mixParam }
          storeKnownMixParams(storage, next)
          return next
        })
      }
    })()
    return () => {
      gone = true
    }
  }, [engine, list, known, storage])

  return useMemo(() => startPluginsFrom(list, known), [list, known])
}
