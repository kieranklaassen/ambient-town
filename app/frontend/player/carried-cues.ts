// A cue names its sound by number. When a file is opened, the Local and
// Library sounds whose audio it carries become takes (`adoptSoundFiles`) and
// are renumbered: the strokes go with them, and a cue has to as well, or it
// plays a number that is no sound here.

import { PERFORM_META_KEY } from '@kieranklaassen/live-mix'

import { isRecord } from '@/pages/live/saved-sessions'

function sourceIds(score: unknown): (string | null)[] {
  const sources = isRecord(score) && Array.isArray(score.sources) ? score.sources : []
  return sources.map((source: unknown) => (isRecord(source) && typeof source.id === 'string' ? source.id : null))
}

/**
 * Where the sounds of a saved score went when it was brought in: the number
 * each was saved under, to the number it has now, for the ones that moved.
 * The sources keep their order, so a sound that became a take has another
 * number in the same place.
 */
export function renumberedSounds(saved: unknown, brought: unknown): Map<string, string> {
  const was = sourceIds(saved)
  const now = sourceIds(brought)
  const moved = new Map<string, string>()
  if (was.length !== now.length) return moved
  was.forEach((id, index) => {
    const here = now[index]
    if (id !== null && here !== null && id !== here) moved.set(id, here)
  })
  return moved
}

/** The score as brought in, with each cue on the sound it was saved with, wherever that sound went. */
export function cuesWithTheirSounds(saved: unknown, brought: unknown): unknown {
  const moved = renumberedSounds(saved, brought)
  if (moved.size === 0 || !isRecord(brought) || !isRecord(brought.meta)) return brought
  const set = brought.meta[PERFORM_META_KEY]
  if (!isRecord(set) || !Array.isArray(set.cues)) return brought
  const cues = set.cues.map((cue: unknown) => {
    const sound = isRecord(cue) && typeof cue.sample === 'string' ? moved.get(cue.sample) : undefined
    return isRecord(cue) && sound !== undefined ? { ...cue, sample: sound } : cue
  })
  return { ...brought, meta: { ...brought.meta, [PERFORM_META_KEY]: { ...set, cues } } }
}
