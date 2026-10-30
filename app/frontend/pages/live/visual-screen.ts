// The picture in a window of its own: where that window's page is, and the line the picture is sent down.
//
// The page with the piece works the picture out and sends its frames (live-mix's `sendVisuals`); the screen's
// page (`standalone/screen.ts`) only paints them. The two find each other by a name that is this page's alone,
// made when a screen is first opened and handed over after the # of the screen's address: two pieces open in
// two tabs each have a screen of their own, and neither shows the other's.

/** The window a screen is opened in, by its name: asked for again, the same window is brought forward. */
export const SCREEN_WINDOW = 'ambient-town-screen'
/** How a screen's window is opened: a window of its own, not a tab, at a size a screen share takes well. */
export const SCREEN_FEATURES = 'popup=yes,width=1280,height=720'

/** The place in the screen's page that is kept for what the page with the piece draws over the picture: the pedals. */
export const SCREEN_PEDALS = 'pedals'
/** The canvas in the screen's page that its picture is painted on. */
export const SCREEN_PICTURE = 'picture'

/** What comes after the # of a screen's address: letters and digits, and nothing else is taken for one. */
const ID = /^[a-z0-9]{8,32}$/
const LINE_PREFIX = 'ambient-town.visuals.'

/** A name no other page has: twelve letters and digits. */
export function newScreenId(fill: (bytes: Uint8Array<ArrayBuffer>) => void = (bytes) => void crypto.getRandomValues(bytes)): string {
  const bytes = new Uint8Array(12)
  fill(bytes)
  return Array.from(bytes, (byte) => (byte % 36).toString(36)).join('')
}

/** The line a page of that name sends its picture down. */
export const screenLine = (id: string): string => `${LINE_PREFIX}${id}`

/** The line a screen at this address listens on; null where the address names none. */
export function screenLineOf(hash: string): string | null {
  const id = hash.startsWith('#') ? hash.slice(1) : hash
  return ID.test(id) ? screenLine(id) : null
}

/**
 * The address of the screen for the page of that name. `page` is where the screen's page stands as seen from
 * `here`: beside the instrument in the static build and in the desktop app, at the site's root on the site.
 */
export function screenAddress(page: string, id: string, here: string): string {
  const address = new URL(page, here)
  address.hash = id
  return address.href
}

/** Where the screen's page stands: on the site, and beside the page everywhere else. */
export const screenPage = (hosted: boolean): string => (hosted ? '/screen.html' : './screen.html')

/** How a screen stands: what it can draw, whether it was told where to listen, and whether the picture is coming. */
export type ScreenStanding = 'undrawn' | 'unnamed' | 'waiting' | 'live' | 'lost'

/** What a screen says over its picture; nothing while the picture is coming. */
export function screenSays(standing: ScreenStanding, undrawn: string): string {
  switch (standing) {
    case 'undrawn':
      return undrawn
    case 'unnamed':
      return 'This window shows the picture of a piece. Open it from Ambient Town: the Visuals tab of the browser, Screen.'
    case 'waiting':
      return 'Waiting for the piece.'
    case 'lost':
      return 'The window with the piece is closed or was loaded again. Screen, in its Visuals tab, shows the picture here again.'
    case 'live':
      return ''
  }
}
