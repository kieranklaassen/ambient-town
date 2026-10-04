import { useCallback, useEffect, useRef, useState } from 'react'

import type { PerformCue, PlanarAudio } from '@kieranklaassen/live-mix'

import { newTakeUid, openTakeStore, type TakeStore, type TakeSummary } from '@/audio/take-store'
import { isTakeSampleId, nextTakeSampleId, takeUrl } from '@/audio/takes'
import { cueSampleId } from './perform-view'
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
 * The takes this browser names, whether or not it has their audio: the ones
 * the piece has a sound for, the ones its cues play, and the ones a made
 * sound is made from.
 */
export function takesNamed(
  sounds: readonly { sampleId: number }[],
  made: readonly { source: number | null }[],
  cues: readonly PerformCue[] = [],
): number[] {
  const named = new Set<number>()
  for (const { sampleId } of sounds) if (isTakeSampleId(sampleId)) named.add(sampleId)
  for (const { source } of made) if (source !== null && isTakeSampleId(source)) named.add(source)
  // A cue's sound need not be on the field: it names the take by its number alone.
  for (const cue of cues) {
    const sampleId = cueSampleId(cue)
    if (sampleId !== null && isTakeSampleId(sampleId)) named.add(sampleId)
  }
  return [...named]
}

/**
 * The takes recorded here, kept in the browser between visits. The list is
 * read once when the page opens; the audio of a take is read when it is first
 * played. `named` is what `takesNamed` gives for the piece and the made
 * sounds as they stand.
 */
export function useTakes(named: readonly number[] = []) {
  const [takes, setTakes] = useState<TakeItem[]>([])
  // False once the browser has refused storage: takes then last as long as the page.
  const [persistent, setPersistent] = useState(true)
  const storeRef = useRef<Promise<TakeStore> | null>(null)
  const listedRef = useRef<Promise<void> | null>(null)
  // Every take id handed out or listed, so a new take never reuses one.
  const idsRef = useRef(new Set<number>())
  // What is known of each take besides what the list shows: its uid, its rate.
  const summariesRef = useRef(new Map<number, TakeSummary>())

  const store = useCallback((): Promise<TakeStore> => {
    storeRef.current ??= openTakeStore()
    return storeRef.current
  }, [])

  /** Resolves once the stored takes are known, so the next take's number is safe to pick. */
  const ready = useCallback((): Promise<void> => {
    listedRef.current ??= store()
      .then(async (opened) => {
        const listed = await opened.list()
        for (const take of listed) {
          idsRef.current.add(take.id)
          // A take recorded while the list was being read is already here.
          if (!summariesRef.current.has(take.id)) summariesRef.current.set(take.id, take)
        }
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

  // A take that is named here is in use even with nothing behind it (a session
  // opened without its audio, a made sound whose take is gone). The store does
  // not know it, so without this its number would be handed out again after a
  // reload, and what names it would start playing whatever is recorded next.
  useEffect(() => {
    for (const id of named) idsRef.current.add(id)
  }, [named])

  const audio = useCallback(
    async (id: number): Promise<PlanarAudio | null> => (await store()).audio(id),
    [store],
  )

  /** Lists a take at once and writes it to the store behind that. */
  const add = useCallback(
    async (summary: TakeSummary, take: PlanarAudio): Promise<void> => {
      idsRef.current.add(summary.id)
      summariesRef.current.set(summary.id, summary)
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
      summariesRef.current.delete(id)
      try {
        await (await store()).delete(id)
      } catch {
        // Nothing to do: it is off the list either way.
      }
    },
    [store],
  )

  /**
   * A take with the uid it is known by outside this browser, given now if it
   * had none; null for a take this browser does not have.
   */
  const identify = useCallback(
    async (id: number): Promise<(TakeSummary & { uid: string }) | null> => {
      await ready()
      const summary = summariesRef.current.get(id)
      if (!summary) return null
      if (summary.uid) return { ...summary, uid: summary.uid }
      const identified = { ...summary, uid: newTakeUid() }
      summariesRef.current.set(id, identified)
      try {
        await (await store()).identify(id, identified.uid)
      } catch {
        // Not written down: the take gets another uid next visit, and is uploaded again under it.
      }
      return identified
    },
    [ready, store],
  )

  /** The take here that has this uid, or null. */
  const withUid = useCallback(
    async (uid: string): Promise<number | null> => {
      await ready()
      for (const summary of summariesRef.current.values()) if (summary.uid === uid) return summary.id
      return null
    },
    [ready],
  )

  /** An id no take here has had: for a take that comes from elsewhere. */
  const reserve = useCallback(async (): Promise<number> => {
    await ready()
    const id = nextTakeSampleId(idsRef.current)
    idsRef.current.add(id)
    return id
  }, [ready])

  /**
   * Takes in a take recorded in another browser, under an id that is free
   * here, and answers with that id; one already here is left as it is.
   */
  const adopt = useCallback(
    async (take: Omit<TakeSummary, 'id'> & { uid: string }, samples: PlanarAudio): Promise<number> => {
      const here = await withUid(take.uid)
      if (here !== null) return here
      const id = await reserve()
      await add({ ...take, id }, samples)
      return id
    },
    [add, reserve, withUid],
  )

  return { takes, persistent, ready, ids: idsRef, audio, add, remove, identify, withUid, reserve, adopt }
}
