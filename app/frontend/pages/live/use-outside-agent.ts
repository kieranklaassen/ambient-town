import { useCallback, useEffect, useState, useSyncExternalStore } from 'react'

import type { StorageLike } from '@kieranklaassen/live-mix'

import { BridgeLink, DEFAULT_BRIDGE_URL, findBridge, type BridgeState } from '@/agent/bridge'
import type { AgentHost } from '@/agent/host'
import { onToolActivity } from '@/agent/run'

export const OUTSIDE_AGENT_KEY = 'ambient-live.outside-agent'

/** How long the header says what an outside agent just did. */
const NOTE_MS = 4000

export interface OutsideAgent extends BridgeState {
  /** The page looks for the bridge. */
  on: boolean
  setOn: (on: boolean) => void
  /** The desktop app: it runs the bridge itself, so there is nothing to start by hand. */
  desktop: boolean
  /** What an outside agent did a moment ago, in a few words; null once the moment has passed. */
  note: string | null
}

interface UseOutsideAgentOptions {
  /** The page as it is now; null until it has rendered once. */
  host: () => AgentHost | null
  storage: StorageLike | null
}

/**
 * In the desktop app the bridge is there, so the page is on it unless the
 * person switched it off. In a browser nothing listens until they start the
 * bridge, so the page only looks once they have switched it on.
 */
export function readStoredOutsideAgent(storage: StorageLike | null, desktop: boolean): boolean {
  try {
    const stored = storage?.getItem(OUTSIDE_AGENT_KEY)
    return desktop ? stored !== 'off' : stored === 'on'
  } catch {
    return desktop
  }
}

/**
 * The way in for an agent outside the app: the page's link to the local
 * bridge, the switch for it, and a word in the header when such an agent
 * acts, since it has no window of its own to say so in.
 */
export function useOutsideAgent({ host, storage }: UseOutsideAgentOptions): OutsideAgent {
  const [address] = useState(findBridge)
  const desktop = address !== null
  const [link] = useState(() => new BridgeLink({ url: address?.url ?? DEFAULT_BRIDGE_URL, host }))
  const state = useSyncExternalStore(
    useCallback((listener: () => void) => link.onChange(listener), [link]),
    () => link.state,
  )
  const [on, setOnState] = useState(() => readStoredOutsideAgent(storage, desktop))

  useEffect(() => {
    if (!on) return
    link.open()
    return () => link.close()
  }, [link, on])

  const setOn = useCallback(
    (next: boolean) => {
      setOnState(next)
      try {
        storage?.setItem(OUTSIDE_AGENT_KEY, next ? 'on' : 'off')
      } catch {
        // Storage is full or blocked: the choice holds for this visit only.
      }
    },
    [storage],
  )

  const [note, setNote] = useState<string | null>(null)
  useEffect(() => {
    let timer: ReturnType<typeof setTimeout> | null = null
    const stop = onToolActivity((activity) => {
      if (activity.caller !== 'bridge') return
      setNote(`${activity.agent ?? 'Outside agent'}: ${activity.title}${activity.outcome.ok ? '' : ' (refused)'}`)
      if (timer !== null) clearTimeout(timer)
      timer = setTimeout(() => setNote(null), NOTE_MS)
    })
    return () => {
      stop()
      if (timer !== null) clearTimeout(timer)
    }
  }, [])

  return { ...state, on, setOn, desktop, note }
}
