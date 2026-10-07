/**
 * The public place for published pieces: its name and its address, written here once for
 * the page's side. The server's side is the route's path and `PublicPiecesController::TITLE`.
 * Everything else is named for what it is, so a new name is a change to these two places.
 */
export const PLACE = {
  /** In a sentence: "on the Square". */
  name: 'the Square',
  /** Where a sentence or a heading begins with it. */
  title: 'The Square',
  /** On a switch or a link, where there is room for a word. */
  label: 'Square',
  /** Where it is on the site. */
  path: '/square',
} as const
