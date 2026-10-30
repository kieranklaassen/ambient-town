// Types alone: nothing of the engine is in the pages' own script. It is asked for by its address.
import type { StageOpening, StageOptions } from '@/player/stage'

/**
 * The script that plays a playable piece (entrypoints/playable.ts, player/stage.ts), as a
 * page is handed it. It is a script of its own that the server names by its address, so the
 * list, an audio piece's page and the process that renders them on the server carry none of
 * the engine, and it is fetched only where a playable piece is shown.
 */
export interface StageEngine {
  beginStage(options: StageOptions): StageOpening
}

/** Each script is asked for once, and is at hand from then on. */
const asking = new Map<string, Promise<StageEngine>>()
const engines = new Map<string, StageEngine>()

/** The script at `url`, fetched the first time it is asked for. */
export function engineAt(url: string): Promise<StageEngine> {
  let engine = asking.get(url)
  if (!engine) {
    engine = (import(/* @vite-ignore */ url) as Promise<StageEngine>).then(
      (loaded) => {
        engines.set(url, loaded)
        return loaded
      },
      (failure: unknown) => {
        // A fetch that failed is tried again by the next press.
        asking.delete(url)
        throw failure
      },
    )
    asking.set(url, engine)
  }
  return engine
}

/**
 * The script at `url` if it has arrived, without waiting: a press that finds it opens the
 * piece inside the press itself, which is where some browsers want an audio context made.
 */
export function engineAtHand(url: string): StageEngine | null {
  return engines.get(url) ?? null
}

/**
 * Whether a piece may be made ready before its Play is pressed: its file fetched and its
 * sounds rendered while the visitor is still reading the page, so that the press starts it at
 * once. Not where the visitor has asked the browser to spare their data: the file is fetched
 * then only for a press, as an audio piece's is.
 */
export function opensAhead(): boolean {
  const connection = typeof navigator === 'undefined' ? undefined : (navigator as { connection?: { saveData?: boolean } }).connection
  return connection?.saveData !== true
}

/** How long a press of play in the list still counts once its piece's page is there, in milliseconds. */
const ASKED_MS = 4000

/** The piece whose play was pressed in the list, and when: its page starts it when it comes. */
let asked: { slug: string; at: number } | null = null

/** Play was pressed on a playable piece somewhere other than its stage: its page is on its way. */
export function askToPlay(slug: string) {
  asked = { slug, at: Date.now() }
}

/** Whether play was pressed on this piece a moment ago, in the list. */
export function askedToPlay(slug: string): boolean {
  return asked !== null && asked.slug === slug && Date.now() - asked.at <= ASKED_MS
}

/** The press was answered, or another took its place. */
export function forgetAsked() {
  asked = null
}
