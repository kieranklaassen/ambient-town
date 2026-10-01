import { useCallback, useEffect, useRef, useState } from 'react'

import type { PlanarAudio } from '@kieranklaassen/live-mix'

import { openTakeStore, type TakeStore, type TakeSummary } from '@/audio/take-store'
import { takeUrl } from '@/audio/takes'
import type { SampleItem } from './sample-library'

/** A recorded take as the browser lists it: a sample like any other, with its length known. */
export interface TakeItem extends SampleItem {
  durationSec: number
}

function takeItem(summary: TakeSummary): TakeItem {
  return {
    id: summary.id,
    name: summary.name,
    url: takeUrl(summary.id),
    durationSec: summary.durationSec,
  }
}

/**
 * The takes recorded here, kept in the browser between visits. The list is
 * read once when the page opens; the audio of a take is read when it is first
 * played.
 */
export function useTakes() {
  const [takes, setTakes] = useState<TakeItem[]>([])
  // False once the browser has refused storage: takes then last as long as the page.
  const [persistent, setPersistent] = useState(true)
  const storeRef = useRef<Promise<TakeStore> | null>(null)
  const listedRef = useRef<Promise<void> | null>(null)
  // Every take id handed out or listed, so a new take never reuses one.
  const idsRef = useRef(new Set<number>())

  const store = useCallback((): Promise<TakeStore> => {
    storeRef.current ??= openTakeStore()
    return storeRef.current
  }, [])

  /** Resolves once the stored takes are known, so the next take's number is safe to pick. */
  const ready = useCallback((): Promise<void> => {
    listedRef.current ??= store()
      .then(async (opened) => {
        const listed = await opened.list()
        for (const take of listed) idsRef.current.add(take.id)
        setPersistent(opened.persistent)
        setTakes((previous) => {
          const fresh = new Set(previous.map((take) => take.id))
          return [...listed.filter((take) => !fresh.has(take.id)).map(takeItem), ...previous]
        })
      })
      .catch(() => {
        // An unreadable store lists nothing; takes recorded now still play.
        setPersistent(false)
      })
    return listedRef.current
  }, [store])

  useEffect(() => {
    void ready()
  }, [ready])

  const audio = useCallback(
    async (id: number): Promise<PlanarAudio | null> => (await store()).audio(id),
    [store],
  )

  /** Lists a take at once and writes it to the store behind that. */
  const add = useCallback(
    async (summary: TakeSummary, take: PlanarAudio): Promise<void> => {
      idsRef.current.add(summary.id)
      setTakes((previous) => [
        ...previous.filter((item) => item.id !== summary.id),
        takeItem(summary),
      ])
      try {
        await (await store()).put(summary, take)
      } catch {
        // Out of room, or storage went away: the take plays until the page closes.
        setPersistent(false)
      }
    },
    [store],
  )

  const remove = useCallback(
    async (id: number): Promise<void> => {
      setTakes((previous) => previous.filter((item) => item.id !== id))
      try {
        await (await store()).delete(id)
      } catch {
        // Nothing to do: it is off the list either way.
      }
    },
    [store],
  )

  return { takes, persistent, ready, ids: idsRef, audio, add, remove }
}
