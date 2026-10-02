// Where a new piece's start is drawn from (`piece-start.ts`).
//
// The app draws from `Math.random`. Where a piece has to start the same every
// time, chance is taken away and a new piece is the plain one (its limiter
// alone on the master, C major, seed 1):
//
//   the test runner   `test/setup.ts`, so that a test which counts on what a
//                     piece starts with gets the plain piece; a test of the
//                     start itself hands its own numbers in
//   a measuring page  `ambient-live.start` set to "plain" in the browser's
//                     storage before the page's script runs (`script/perf`)
//   the desktop app   launched with AMBIENT_LIVE_START=plain, which the shell
//                     passes on as `ambientLiveDesktop.start` (`desktop/`)
//
// None of these is a setting of the app: there is no control for it.

/** The browser storage key under which a measuring page asks for the plain piece. */
export const START_STORAGE_KEY = 'ambient-live.start'
/** What that key, and the desktop shell's `start`, say to ask for it. */
export const PLAIN_START = 'plain'

let chance: (() => number) | null = Math.random

/** Whether the page's surroundings ask for the plain piece. */
export function plainStartAsked(): boolean {
  const surroundings = globalThis as {
    ambientLiveDesktop?: { start?: unknown }
    localStorage?: { getItem(key: string): string | null }
  }
  if (surroundings.ambientLiveDesktop?.start === PLAIN_START) return true
  try {
    return surroundings.localStorage?.getItem(START_STORAGE_KEY) === PLAIN_START
  } catch {
    // Storage that cannot be read asks for nothing.
    return false
  }
}

/** Numbers from 0 up to 1 to draw a start from, or null where a new piece is to be the plain one. */
export function startChance(): (() => number) | null {
  return chance && !plainStartAsked() ? chance : null
}

export function setStartChance(next: (() => number) | null): void {
  chance = next
}
