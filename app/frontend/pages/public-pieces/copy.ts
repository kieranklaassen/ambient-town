import { PLACE } from '@/lib/place'

/**
 * The words of the public place for published pieces. A piece's own words (its title, its
 * description, its tags, its maker's name) come from the server and are shown as they are.
 */

/** Where these pages lead back to: a plain link, since the landing page has an entry of its own. */
export const HOME = { name: 'Ambient Town', path: '/' }

export const LIST = {
  lead: 'Pieces people made in Ambient Town, newest first.',
  empty: 'Nothing has been published yet.',
  /** Ends with the link home. */
  where: 'A piece is exported and then published from the Export panel in',
}

export const PAGER = { label: 'Pages', newest: 'Newest', newer: 'Newer', older: 'Older', page: 'Page' }

export const PIECE = {
  by: 'by',
  published: 'Published',
  cover: 'The cover of',
  copy: 'Copy link',
  copied: 'Link copied',
}

export const PLAYER = {
  /** The bar at the foot, to a reader. */
  bar: 'Playing',
  /** Each is followed by the piece's title. */
  play: 'Play',
  pause: 'Pause',
  seek: 'Seek in',
  /** Between the elapsed time and the whole, as a reader hears where the piece stands. */
  of: 'of',
  cannot: 'This piece cannot be played. It may have been taken down, or this browser cannot play it.',
}

/** A visit inside these pages that the server answered 404. */
export const GONE = `That piece is not on ${PLACE.name} any more. It may have been taken down.`
