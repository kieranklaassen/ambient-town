import { useEffect, useRef, useState, useSyncExternalStore, type RefObject } from 'react'

import { LinkSync, type LinkField, type LinkSyncState } from '@/audio/link-sync'
import type { PluginHost, PluginHostState } from '@/audio/plugin-host'

interface StorageLike {
  getItem(key: string): string | null
  setItem(key: string, value: string): void
}

interface UseLinkOptions {
  /** The desktop app's plug-in host; null in a browser tab. */
  host: PluginHost | null
  hostState: PluginHostState | null
  storage: StorageLike | null
  /** What Link reads from the field and may change on it; read afresh each time it is used. */
  field: LinkField
  /**
   * Whether this station is a remote, read when the session asks for a change. The piece on a remote's
   * field is the main station's: a session this machine is in sets neither its tempo nor its timeline.
   */
  remote?: () => boolean
}

/**
 * Ableton Link for the page's life. The plug-in host is the Link peer, so
 * this waits for the host's connection and follows it: a host that goes away
 * takes Link with it, and one that comes back brings it back. `ref` is what
 * the transport asks when Play and Stop are pressed. `state` is null while
 * there is no connection to ask: in a browser tab, which has no host, always.
 */
export function useLink({ host, hostState, storage, field, remote }: UseLinkOptions): {
  link: LinkSync | null
  ref: RefObject<LinkSync | null>
  state: LinkSyncState | null
} {
  const fieldRef = useRef(field)
  fieldRef.current = field
  const remoteRef = useRef(remote)
  remoteRef.current = remote
  const ref = useRef<LinkSync | null>(null)
  const [link, setLink] = useState<LinkSync | null>(null)

  const connected = hostState?.status === 'ready' || hostState?.status === 'scanning'
  useEffect(() => {
    const client = connected ? (host?.connection ?? null) : null
    if (!client) return
    let closed = false
    let opened: LinkSync | null = null
    const live: LinkField = {
      engine: () => fieldRef.current.engine(),
      bpm: () => fieldRef.current.bpm(),
      setTempo: (bpm) => {
        if (!remoteRef.current?.()) fieldRef.current.setTempo(bpm)
      },
      setPlaying: (playing) => {
        if (!remoteRef.current?.()) fieldRef.current.setPlaying(playing)
      },
    }
    void LinkSync.open(client, live, { storage })
      .then((sync) => {
        if (closed) {
          sync.dispose()
          return
        }
        opened = sync
        ref.current = sync
        setLink(sync)
      })
      .catch((error: unknown) => {
        console.warn('Ambient Town: Ableton Link could not be reached through the plug-in host', error)
      })
    return () => {
      closed = true
      opened?.dispose()
      if (ref.current === opened) ref.current = null
      setLink((current) => (current === opened ? null : current))
    }
  }, [connected, host, storage])

  const state = useSyncExternalStore(
    (listener) => (link ? link.onChange(listener) : () => {}),
    () => link?.state ?? null,
    () => null,
  )
  return { link, ref, state }
}
