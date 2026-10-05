// The addresses a file on this computer goes by in the page.
//
// A file of a folder opened under Local is a `blob:` the browser made for
// it. A file of the folder the desktop app watches is served by the app's own
// shell, under a key the shell made for it (`desktop/watched-folder.mjs`).
// Neither means anything after a restart or on another machine, so a piece
// never keeps one: it knows such a sound by its name. Boundary rule (plan
// KTD-8 / R16): this module imports nothing from Inertia, pages, or server
// state.

/** Where the desktop app serves a file of the watched folder from, under its own address: the file's key follows. */
export const WATCHED_ROUTE = '/watched-folder/'

/** True for the address of a file of the watched folder. */
export function isWatchedUrl(url: string): boolean {
  return url.startsWith(WATCHED_ROUTE)
}

/** True for the address of a file on this computer: one of an opened folder, or of the watched one. */
export function isLocalFileUrl(url: string): boolean {
  return url.startsWith('blob:') || isWatchedUrl(url)
}
