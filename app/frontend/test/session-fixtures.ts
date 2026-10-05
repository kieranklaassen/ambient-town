// What the tests of a piece shared between two accounts start from: a stroke,
// a piece made of some, a browser with no sounds, a disk, and the second
// person's piece shared with the first (`fake-session-server.ts`).

import { act } from '@testing-library/react'

import { parseScore } from '@kieranklaassen/live-mix'

import { Arrangement } from '@/pages/live/arrangement'
import { MadeLibrary } from '@/pages/live/made-library'
import { packSession, type SessionDraft } from '@/pages/live/saved-sessions'
import { decodeSoundFile, type SoundFileHost } from '@/pages/live/session-audio-files'
import type { SessionFiles } from '@/pages/live/session-files'
import { createSampleRegion, type SampleRegion } from '@/pages/live/timeline-model'

import type { fakeServer } from './fake-session-server'

export function stroke(id: string, sampleId = 7, url = '/rain.wav'): SampleRegion {
  return {
    ...createSampleRegion({ sampleId, name: 'Rain', url, startSec: 3, sourceDurationSec: 10 }),
    id,
  }
}

/** A piece with these strokes, as the browser keeps the one on the field. */
export function field(ids: readonly string[]): string {
  const arrangement = new Arrangement()
  arrangement.commit(ids.map((id) => stroke(id)), 'Paint')
  return arrangement.serialize()
}

/** The same, packed to be saved under `name`. */
export function draft(name: string, ids: readonly string[]): SessionDraft {
  return { name, ...packSession(field(ids), new MadeLibrary()) }
}

export const strokesOf = (score: unknown) => new Arrangement(parseScore(score as object)).strokes.map((each) => each.id)

/** A browser that lists no sound and reaches no file: a carried file is decoded where it can be with no audio context. */
export const NO_SOUND_FILES: SoundFileHost = {
  listed: () => null,
  fetch: async () => {
    throw new Error('Sound fetch failed (404)')
  },
  decode: (bytes) => decodeSoundFile(bytes),
}

export const PLACE = '/music/Evening.ambient'

/** A disk as the desktop app's shell gives it, where every dialog is answered with `PLACE`. */
export function disk(): SessionFiles {
  const kept = new Map<string, Uint8Array>()
  const name = (path: string) => path.split('/').pop()!.replace(/\.ambient$/, '')
  return {
    keepsPaths: true,
    async save({ path, bytes }) {
      kept.set(path ?? PLACE, bytes)
      return { path: path ?? PLACE, name: name(path ?? PLACE) }
    },
    async open(path = PLACE) {
      const bytes = kept.get(path)
      return bytes ? { path, name: name(path), bytes } : null
    },
    recent: async () => [],
  }
}

/** Lets the requests a render started be answered, and what they set be rendered. */
export async function settle() {
  await act(async () => {
    await new Promise((resolve) => setTimeout(resolve, 0))
  })
}

/** The second person's piece "Evening", shared with the first. */
export async function sharedWithMe(account: ReturnType<typeof fakeServer>, strokes: readonly string[] = ['a']) {
  const robin = account.as('other')
  const piece = await robin.save(draft('Evening', strokes))
  await robin.share(piece.id, account.people.me.email)
  return { robin, piece }
}
