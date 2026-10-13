// The addresses a file on this computer goes by in the page.
//
// A file of a folder a browser added under Local is a `blob:` the browser
// made for it. A file of the folder the desktop app watches, or of a folder
// added there, is served by the app's own shell, under a key the shell made
// for it (`desktop/watched-folder.mjs`, `desktop/local-folders.mjs`).
// Neither means anything after a restart or on another machine, so a piece
// never keeps one: it knows such a sound by its name. Boundary rule (plan
// KTD-8 / R16): this module imports nothing from Inertia, pages, or server
// state.

/** Where the desktop app serves a file of the watched folder, or of a folder added under Local, from, under its own address: the file's key follows. */
export const WATCHED_ROUTE = '/watched-folder/'

/** True for the address of a file the desktop app's shell serves: one of the watched folder or of a folder added under Local. */
export function isWatchedUrl(url: string): boolean {
  return url.startsWith(WATCHED_ROUTE)
}

/** True for the address of a file on this computer: one of an opened folder, or of the watched one. */
export function isLocalFileUrl(url: string): boolean {
  return url.startsWith('blob:') || isWatchedUrl(url)
}
