/**
 * The radio: its name and its address, written here once for the page's side. The server's
 * side is the route's path and `RadiosController::TITLE`. Everything else is named for what
 * it is, so a new name is a change to these two places.
 */
export const RADIO = {
  /** In a sentence: "on the Radio". */
  name: 'the Radio',
  /** Where a sentence or a heading begins with it, and on a link. */
  title: 'Radio',
  /** Where it is on the site. */
  path: '/radio',
} as const
