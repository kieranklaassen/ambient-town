// Leaving the app ends in time. What the shell must finish before it goes
// (the plug-in host closing its plug-ins, the bridge telling a waiting agent,
// a session that is being saved reaching its file)
// is waited for here with a limit, so one of them that never comes back
// cannot keep the app running with no window, where a second launch would
// find it and do nothing.
//
// Nothing here knows Electron.

/** How long the last things get. The plug-in host ends itself sooner than this. */
export const QUIT_WITHIN_MS = 5_000

/**
 * Runs every step of `last`, each given its chance whatever the others do,
 * and answers `done` when all have ended or failed, or `in_time` when the
 * limit came first.
 *
 * @param {Array<() => unknown>} last
 * @param {{ within?: number, timers?: { setTimeout: typeof setTimeout, clearTimeout: typeof clearTimeout } }} [options]
 * @returns {Promise<'done' | 'in_time'>}
 */
export function quitWhenDone(last, { within = QUIT_WITHIN_MS, timers = { setTimeout, clearTimeout } } = {}) {
  return new Promise((resolve) => {
    const limit = timers.setTimeout(() => resolve('in_time'), within)
    void Promise.allSettled(last.map((step) => Promise.resolve().then(step))).then(() => {
      timers.clearTimeout(limit)
      resolve('done')
    })
  })
}
