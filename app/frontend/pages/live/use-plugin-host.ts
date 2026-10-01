import { useCallback, useEffect, useState, useSyncExternalStore } from 'react'

import {
  PluginHost,
  pluginHostAvailable,
  pluginHostProblem,
  type PluginHostState,
} from '@/audio/plugin-host'

interface StorageLike {
  getItem(key: string): string | null
  setItem(key: string, value: string): void
}

/**
 * The desktop app's plug-in host, for the page's life: null in a browser tab,
 * where there is none. Connecting needs no click, so the list of plug-ins is
 * usually in before audio is started. A desktop app whose host is not running
 * still gets one, so the Plug-ins tab can say why.
 */
export function usePluginHost(storage: StorageLike | null): {
  host: PluginHost | null
  state: PluginHostState | null
} {
  const [host] = useState(() => {
    if (pluginHostAvailable()) return new PluginHost({ storage })
    const problem = pluginHostProblem()
    return problem ? new PluginHost({ storage, address: null, problem }) : null
  })
  useEffect(() => {
    void host?.open()
  }, [host])
  const subscribe = useCallback(
    (listener: () => void) => (host ? host.onChange(listener) : () => {}),
    [host],
  )
  const read = useCallback(() => host?.state ?? null, [host])
  return { host, state: useSyncExternalStore(subscribe, read, read) }
}
