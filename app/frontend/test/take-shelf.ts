// A browser's recorded takes, in memory, for tests of saving and opening
// sessions: what `useTakes` keeps, without the page or a take store.

import type { PlanarAudio } from '@kieranklaassen/live-mix'

import { newTakeUid, type TakeSummary } from '@/audio/take-store'
import { nextTakeSampleId, takeSampleId } from '@/audio/takes'
import type { TakeShelf } from '@/pages/live/saved-sessions'

export interface RecordedTake {
  /** The take's number here: "Take 2" is sample id `takeSampleId(2)`. */
  number: number
  /** Null for a take whose audio this browser has lost. */
  audio: PlanarAudio | null
  /** Set for a take that was saved to the account before. */
  uid?: string
}

/** Mono audio at 48 kHz with these samples. */
export const tone = (...values: number[]): PlanarAudio => ({
  sampleRate: 48_000,
  channels: [Float32Array.from(values)],
})

/**
 * A shelf holding `recorded`; a take given a uid here gets `<prefix>-1`, `<prefix>-2`, in the order they are asked
 * for. One given a uid in place of its own gets a UUID, as it does on the page: someone else's account keeps a
 * take under nothing else.
 */
export function memoryTakeShelf(recorded: readonly RecordedTake[] = [], prefix = 'uid') {
  const summaries = new Map<number, TakeSummary>()
  const audio = new Map<number, PlanarAudio>()
  const ids = new Set<number>()
  let uids = 0
  for (const take of recorded) {
    const id = takeSampleId(take.number)
    ids.add(id)
    summaries.set(id, {
      id,
      name: `Take ${take.number}`,
      durationSec: 1,
      channelCount: 1,
      sampleRate: 48_000,
      createdAt: 1_000 + take.number,
      ...(take.uid ? { uid: take.uid } : {}),
    })
    if (take.audio) audio.set(id, take.audio)
  }
  const shelf: TakeShelf = {
    async identify(id) {
      const summary = summaries.get(id)
      if (!summary) return null
      const identified = { ...summary, uid: summary.uid ?? `${prefix}-${(uids += 1)}` }
      summaries.set(id, identified)
      return identified
    },
    async identifyAnew(id) {
      const summary = summaries.get(id)
      if (!summary) return null
      const identified = { ...summary, uid: newTakeUid() }
      summaries.set(id, identified)
      return identified
    },
    audio: async (id) => audio.get(id) ?? null,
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
  return { shelf, summaries, audio }
}
