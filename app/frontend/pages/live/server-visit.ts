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
