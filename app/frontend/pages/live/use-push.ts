import { useEffect, useRef, useState, useSyncExternalStore, type RefObject } from 'react'

import type { StorageLike } from '@kieranklaassen/live-mix'

import type { AgentHost } from '@/agent/host'
import { PushConnection, type PushStatus } from '@/push/connection'
import type { PushHands } from '@/push/script'

import type { ChordTools } from './chords-panel'

export interface UsePushOptions {
  /** The page as the agent's tools hold it: the Push acts through the same functions. */
  pageRef: RefObject<AgentHost | null>
  chords: ChordTools
  /** Loading an instrument, a preset or a chain as the person's own hand does on the page. */
  hands: PushHands
  storage: StorageLike | null
}

export interface PushHandle {
  connection: PushConnection
  status: PushStatus
}

/**
 * An Ableton Push 2 or 3 on the page: one connection for the life of the
 * page, reading the page as it stands on every frame. A Push the person
 * connected on an earlier visit is taken up again when the browser still
 * allows it without asking.
 */
export function usePush({ pageRef, chords, hands, storage }: UsePushOptions): PushHandle {
  const chordsRef = useRef(chords)
  useEffect(() => {
    chordsRef.current = chords
  }, [chords])
  const handsRef = useRef(hands)
  useEffect(() => {
    handsRef.current = hands
  }, [hands])
  const [connection] = useState(
    () =>
      new PushConnection({
        host: {
          page: () => pageRef.current,
          chords: () => chordsRef.current,
          hands: () => handsRef.current,
        },
        storage,
      }),
  )
  useEffect(() => {
    void connection.resume()
    // A tab that closes gives the Push back its own colours on the way out;
    // one that is only put aside and shown again takes it up again.
    const leave = () => void connection.dispose()
    const back = (event: PageTransitionEvent) => {
      if (event.persisted) void connection.resume()
    }
    window.addEventListener('pagehide', leave)
    window.addEventListener('pageshow', back)
    return () => {
      window.removeEventListener('pagehide', leave)
      window.removeEventListener('pageshow', back)
      void connection.dispose()
    }
  }, [connection])
  const status = useSyncExternalStore(connection.onChange, connection.status)
  return { connection, status }
}
