// A lazy script of the library, fetched again after a fetch of it failed.
//
// The library's loaders say a fetch that failed is tried again by the next
// call, and they do call `import()` again. A browser keeps a dynamic import
// that failed for the whole visit, though: Chromium hands the same failure
// back without asking the network, however long the page has been online
// again. The failure names the script it could not fetch, and the same script
// under an address the browser has not failed yet is asked for anew.
//
// That mends a script which leans on no other script that failed with it. One
// that imports such a script fails again under any address, since the browser
// keeps that other failure too.

/** The address of the script a failed dynamic import names, as Chromium and Firefox word it; Safari names none. */
export function scriptOf(failure: unknown): string | undefined {
  const message = failure instanceof Error ? failure.message : String(failure)
  return /[a-z][a-z0-9+.-]*:\/\/\S+/i.exec(message)?.[0]
}

/** How often one script is asked for anew with the page online and does not arrive, before its failure stands for the visit. */
export const ANEW_LIMIT = 4

const imported = (address: string): Promise<Record<string, unknown>> => import(/* @vite-ignore */ address)

/** The page says it is offline: nothing would arrive. Where there is no saying (a worker of old, a test), it is not. */
const offline = () => typeof navigator !== 'undefined' && navigator.onLine === false

// One count for every script: no address is asked for twice.
let asked = 0

/**
 * `load`, one of the library's lazy loaders, as a loader whose later calls
 * fetch anew. The first failure stands: the page was offline as it opened,
 * and nothing has been tried twice yet. A call after that which fails as well
 * asks for the script the failure names under a fresh address, and answers
 * with what that script exports as `name`. The failure stands as it would
 * have where it names no script, the page says it is offline, the script
 * does not arrive either or has no such export: and for good after
 * `ANEW_LIMIT` such tries, so that a script which can never arrive this way
 * is not downloaded by every call that waits for it.
 */
export function fetchingAnew<T>(load: () => Promise<T>, name: string, importing = imported): () => Promise<T> {
  let failed = false
  let spent = 0
  return () =>
    load().catch(async (failure: unknown) => {
      const again = failed
      failed = true
      const address = again && spent < ANEW_LIMIT && !offline() ? scriptOf(failure) : undefined
      if (address === undefined) throw failure
      asked += 1
      const anew = await importing(`${address}${address.includes('?') ? '&' : '?'}again=${asked}`).catch(() => undefined)
      if (anew === undefined || !(name in anew)) {
        spent += 1
        throw failure
      }
      return anew[name] as T
    })
}
