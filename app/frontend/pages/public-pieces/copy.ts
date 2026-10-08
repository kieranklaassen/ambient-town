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

/** A playable piece: the piece itself, played live in the page (stage.tsx). */
export const STAGE = {
  /** What a playable piece is called where an audio piece shows its length. */
  kind: 'Playable',
  /** In the list, where an audio piece has its wave. */
  row: 'Played live, by itself or by you',
  /** Over the audio that was published beside a playable piece, on its page. */
  recording: 'Or listen to it, as its maker recorded it',
  /** The list's way to a playable piece's page, followed by the piece's title. */
  open: 'Open and play',
  /** The stage, to a reader; followed by the piece's title. Play, in it, is the button's name. */
  label: 'Playable piece:',
  /** Over the field before the piece is opened. */
  lead: 'This piece is played live in your browser. It goes on by itself, and every control here plays it.',
  /** Where the page's script does not run. */
  unscripted: 'This piece is played live in the page, which needs its script.',
  play: 'Play',
  stop: 'Stop',
  opening: 'Opening the piece',
  /** While its sounds are made ready: how many are, of how many. */
  sounds: (ready: number, of: number) => `Making its sounds ready: ${ready} of ${of}`,
  ready: 'Ready',
  byItself: 'By itself',
  byItselfTitle: 'The piece goes from scene to scene and moves its dials by itself. Touch a control to take it, and press here to hand it back.',
  reset: 'Reset',
  resetTitle: 'Every sound in, every dial at rest, no scene: the piece as it was composed.',
  scenes: 'Scenes',
  dials: 'Dials',
  soundsIn: 'Sounds',
  cues: 'Cues',
  /** A scene that waits for its bar: its name, then this. */
  next: 'is next',
  asComposed: 'As composed',
  inYourHands: 'In your hands',
  /** Said of a sound the Energy dial holds down. */
  held: 'Held down by Energy',
  /** Before the names of the sounds that have no audio here. */
  silent: 'Not heard here:',
  cannot: 'This piece cannot be played here.',
  /** The script that plays a piece did not arrive. The next press asks for it again. */
  noScript: 'What plays the piece could not be fetched. Press Play to try again.',
  field: 'The field. A press on a stroke takes its sound out, and another brings it back.',
}

/** A visit inside these pages that the server answered 404. */
export const GONE = `That piece is not on ${PLACE.name} any more. It may have been taken down.`
