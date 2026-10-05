// A visit to the server (an upload to the library, a delete from it) as a
// promise a caller can wait on: the agent's tools do.

/** What a visit is handed, under the names Inertia's router calls them by. */
export interface VisitEnds {
  onSuccess: () => void
  onError: (errors: Record<string, unknown>) => void
  onFinish: () => void
}

/** What a visit that ended with no answer of Inertia's is refused with. */
export const NO_ANSWER =
  'The server did not answer in a way the page can read: it could not be reached, or what was asked for is no longer there. Nothing is known to have changed.'

/**
 * Starts a visit and resolves when the server took it, or rejects with what
 * it said was wrong. Inertia calls `onSuccess` or `onError` only for an
 * answer of its own kind. A page of the server's own (the 404 for a sound
 * another tab already deleted), no answer at all (offline) and a visit that a
 * later one took the place of end with `onFinish` alone, which comes after
 * the other two: without it such a visit is waited on for ever.
 */
export function visitSettled(start: (ends: VisitEnds) => void): Promise<void> {
  return new Promise((resolve, reject) => {
    start({
      onSuccess: () => resolve(),
      onError: (errors) => reject(new Error(Object.values(errors).join(' '))),
      onFinish: () => reject(new Error(NO_ANSWER)),
    })
  })
}

// The page's own visits wait here: each has its turn once the one asked before it is over.
let turn: Promise<void> = Promise.resolve()

// The visits Inertia has on their way, whoever asked for them, counted from what it tells the
// document of each, and who waits for there to be none.
let onTheirWay = 0
const waiting: (() => void)[] = []
if (typeof document !== 'undefined') {
  document.addEventListener('inertia:start', () => {
    onTheirWay += 1
  })
  document.addEventListener('inertia:finish', () => {
    // One that started before this was listening ends here too.
    onTheirWay = Math.max(0, onTheirWay - 1)
    if (onTheirWay === 0) for (const tell of waiting.splice(0)) tell()
  })
}

/**
 * `visitSettled` for the page's own visits, one after another in the order
 * they were asked for. Inertia lets go of a visit when the next one starts,
 * so two side by side (two calls of an agent at once) ended the first with
 * `NO_ANSWER`, though the server may have taken it. Each waits until Inertia
 * is done with the one before it (`onFinish`), however that one ended, and
 * is then started. A visit made past this (the Library tab's own Upload)
 * still takes the place of the one that is on its way, and is waited for in
 * its turn: started at once, the next in line would take its place before
 * it was sent, and the person's press would come to nothing.
 */
export function visitInTurn(start: (ends: VisitEnds) => void): Promise<void> {
  let over = () => {}
  const visit = turn.then(async () => {
    while (onTheirWay > 0) await new Promise<void>((resolve) => waiting.push(resolve))
    return visitSettled((ends) => {
      try {
        start({
          ...ends,
          onFinish: () => {
            ends.onFinish()
            over()
          },
        })
      } catch (error) {
        // Never started: there is no end of it to wait for.
        over()
        throw error
      }
    })
  })
  turn = new Promise((resolve) => (over = resolve))
  return visit
}
