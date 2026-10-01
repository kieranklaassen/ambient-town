import { useCallback, useSyncExternalStore } from 'react'

import type { LiveEngine } from '@/audio/live-engine'

/**
 * Re-renders when the engine's graph has caught up with the arrangement. The
 * brush tracks are made from the document a moment after it changes, and a
 * ref to the engine does not tell React when they arrive; this number does.
 */
export function useRenderCount(live: LiveEngine | null): number {
  const subscribe = useCallback(
    (listener: () => void) => (live ? live.onRendered(listener) : () => {}),
    [live],
  )
  const count = useCallback(() => live?.renderCount ?? 0, [live])
  return useSyncExternalStore(subscribe, count, count)
}
