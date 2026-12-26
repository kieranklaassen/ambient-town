import { useCallback, useEffect, useRef, useState } from 'react'

import type { PerformCue, PlanarAudio } from '@kieranklaassen/live-mix'

import { newTakeUid, openTakeStore, type TakeStore, type TakeSummary } from '@/audio/take-store'
import { isTakeSampleId, nextTakeSampleId, takeUrl } from '@/audio/takes'
import { cueSampleId } from './perform-view'
import type { SampleItem } from './sample-library'

/** A recorded take as the browser lists it: a sample like any other, with its length known. */
export interface TakeItem extends SampleItem {
  durationSec: number
  /** What was played in it, for a kept take of the keys. */
  notes?: TakeSummary['notes']
}

function takeItem(summary: TakeSummary): TakeItem {
  return {
    id: summary.id,
    name: summary.name,
    url: takeUrl(summary.id),
    durationSec: summary.durationSec,
    ...(summary.notes ? { notes: summary.notes } : {}),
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
  // The audio of the takes the store would not keep: held here until the page closes.
  const unkeptRef = useRef(new Map<number, PlanarAudio>())
  // The takes deleted here: a read of the store that was out when one went does not list it again.
  const deletedRef = useRef(new Set<number>())

  const store = useCallback((): Promise<TakeStore> => {
    storeRef.current ??= openTakeStore()
    return storeRef.current
  }, [])

  /**
   * Reads the stored takes into what this tab knows of them: their numbers, and
   * what the list shows. `again` is a read after the first, back at this tab. A
   * number held here with nothing behind it (the piece names a take whose audio
   * is not here) that is in the store by then was given out by another tab,
   * which could not know it was held: that is the other tab's recording, not
   * what the piece names, and it is not taken in.
   */
  const read = useCallback(
    (again = false): Promise<void> =>
      store()
        .then(async (opened) => {
          const listed = (await opened.list()).filter(
            (take) =>
              !deletedRef.current.has(take.id) &&
              !(again && idsRef.current.has(take.id) && !summariesRef.current.has(take.id)),
          )
          for (const take of listed) {
            idsRef.current.add(take.id)
            // A take recorded while the list was being read is already here.
            if (!summariesRef.current.has(take.id)) summariesRef.current.set(take.id, take)
          }
          if (!opened.persistent) setPersistent(false)
          setTakes((previous) => {
            const fresh = new Set(previous.map((take) => take.id))
            return [...listed.filter((take) => !fresh.has(take.id)).map(takeItem), ...previous]
          })
        })
        .catch(() => {
          // An unreadable store lists nothing; takes recorded now still play.
          setPersistent(false)
        }),
    [store],
  )

  /** Resolves once the stored takes are known, so the next take's number is safe to pick. */
  const ready = useCallback((): Promise<void> => {
    listedRef.current ??= read()
    return listedRef.current
  }, [read])

  useEffect(() => {
    void ready()
  }, [ready])

  // Back at this tab: another tab of this browser keeps its takes in the same
  // store, and one recorded there meanwhile has its number. Read again, so the
  // next take here gets another and is not written over that one.
  useEffect(() => {
    const look = () => {
      if (document.visibilityState === 'hidden') return
      listedRef.current = ready().then(() => read(true))
    }
    window.addEventListener('focus', look)
    document.addEventListener('visibilitychange', look)
    return () => {
      window.removeEventListener('focus', look)
      document.removeEventListener('visibilitychange', look)
    }
  }, [read, ready])

  // A take that is named here is in use even with nothing behind it (a session
  // opened without its audio, a made sound whose take is gone). The store does
  // not know it, so without this its number would be handed out again after a
  // reload, and what names it would start playing whatever is recorded next.
  useEffect(() => {
    for (const id of named) idsRef.current.add(id)
  }, [named])

  /**
   * The audio of a take this tab knows. A number that is only held here has
   * none, whatever another tab has since kept under it: what names it stays silent.
   */
  const audio = useCallback(
    async (id: number): Promise<PlanarAudio | null> => {
      const unkept = unkeptRef.current.get(id)
      if (unkept) return unkept
      await ready()
      return summariesRef.current.has(id) ? (await store()).audio(id) : null
    },
    [ready, store],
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
        // Out of room, or storage went away: the take plays until the page closes,
        // and a session saved meanwhile still has its audio. Not one that was
        // deleted while the store was being asked.
        if (summariesRef.current.has(summary.id)) unkeptRef.current.set(summary.id, take)
        setPersistent(false)
      }
    },
    [store],
  )

  const remove = useCallback(
    async (id: number): Promise<void> => {
      setTakes((previous) => previous.filter((item) => item.id !== id))
      summariesRef.current.delete(id)
      unkeptRef.current.delete(id)
      deletedRef.current.add(id)
      try {
        await (await store()).delete(id)
      } catch {
        // Nothing to do: it is off the list either way.
      }
    },
    [store],
  )

  /** Gives a take a uid, in place of any it had, and writes it down. */
  const giveUid = useCallback(
    async (summary: TakeSummary): Promise<TakeSummary & { uid: string }> => {
      const identified = { ...summary, uid: newTakeUid() }
      summariesRef.current.set(summary.id, identified)
      try {
        await (await store()).identify(summary.id, identified.uid)
      } catch {
        // Not written down: the take gets another uid next visit, and is uploaded again under it.
      }
      return identified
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
      return summary.uid ? { ...summary, uid: summary.uid } : giveUid(summary)
    },
    [giveUid, ready],
  )

  /**
   * A take with a uid given now in place of the one it was known by, which
   * it is known by from here on; null for a take this browser does not have.
   */
  const identifyAnew = useCallback(
    async (id: number): Promise<(TakeSummary & { uid: string }) | null> => {
      await ready()
      const summary = summariesRef.current.get(id)
      return summary ? giveUid(summary) : null
    },
    [giveUid, ready],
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
      await ready()
      // Looked for and listed with no wait between the two: brought twice at the same moment
      // (two sessions that name it, opened together), the second finds the first.
      for (const summary of summariesRef.current.values()) if (summary.uid === take.uid) return summary.id
      const id = nextTakeSampleId(idsRef.current)
      await add({ ...take, id }, samples)
      return id
    },
    [add, ready],
  )

  return { takes, persistent, ready, ids: idsRef, audio, add, remove, identify, identifyAnew, withUid, reserve, adopt }
}
