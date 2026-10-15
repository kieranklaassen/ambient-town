// When the page's process dies the shell loads the page again, so nobody is
// left with an empty window in the middle of a piece: the page brings back
// what it had kept. Not in a loop: a page that dies more than three times in
// a minute is left as it is.
//
// Nothing here knows Electron.

/** How many times within `WITHIN_MS` a page that died is loaded again. */
export const RELOADS = 3
export const WITHIN_MS = 60_000

export class PageWatch {
  #gone = []

  /** The page's process ended at `now`. Answers what to do about it: `reload`, or `stop`. */
  gone(now = Date.now()) {
    this.#gone = this.#gone.filter((at) => now - at < WITHIN_MS)
    this.#gone.push(now)
    return this.#gone.length > RELOADS ? 'stop' : 'reload'
  }
}
