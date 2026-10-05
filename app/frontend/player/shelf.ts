// The takes a piece brings with it, held in memory for as long as the player
// has the piece open. The app keeps takes in the browser (`use-takes.ts`,
// IndexedDB); the player keeps nothing anywhere: it runs in another site's
// page, where there is nobody's library to add to.

import type { PlanarAudio } from '@kieranklaassen/live-mix'

import { newTakeUid, type TakeSummary } from '@/audio/take-store'
import { nextTakeSampleId } from '@/audio/takes'
import type { TakeShelf } from '@/pages/live/saved-sessions'

/** A shelf with nothing on it; what a session file carries is put there as it is opened. */
export function memoryShelf(): TakeShelf {
  const summaries = new Map<number, TakeSummary>()
  const audio = new Map<number, PlanarAudio>()
  const ids = new Set<number>()
  const shelf: TakeShelf = {
    async identify(sampleId) {
      const summary = summaries.get(sampleId)
      if (!summary) return null
      const identified = { ...summary, uid: summary.uid ?? newTakeUid() }
      summaries.set(sampleId, identified)
      return identified
    },
    async identifyAnew(sampleId) {
      const summary = summaries.get(sampleId)
      if (!summary) return null
      const identified = { ...summary, uid: newTakeUid() }
      summaries.set(sampleId, identified)
      return identified
    },
    audio: async (sampleId) => audio.get(sampleId) ?? null,
    async withUid(uid) {
      for (const summary of summaries.values()) if (summary.uid === uid) return summary.id
      return null
    },
    async reserve() {
      const id = nextTakeSampleId(ids)
      ids.add(id)
      return id
    },
    async adopt(take, samples) {
      const here = await shelf.withUid(take.uid)
      if (here !== null) return here
      const id = await shelf.reserve()
      summaries.set(id, { ...take, id })
      audio.set(id, samples)
      return id
    },
  }
  return shelf
}
