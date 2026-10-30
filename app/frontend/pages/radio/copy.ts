import { PLACE } from '@/lib/place'

/**
 * The words of the radio. A piece's own words, its title and its maker's name, come from the
 * server and are shown as they are.
 */

/** Before the first press: what the radio is, and the press that starts it. */
export const DIAL = {
  lead: `Every piece on ${PLACE.name}, one into the next. It does not end.`,
  tune: 'Tune in',
  /** Followed by how many: "12 pieces". */
  piece: 'piece',
  pieces: 'pieces',
  empty: 'Nothing has been published yet, so the radio has nothing to play.',
  /** Ends with the link home. */
  where: 'A piece is exported and then published from the Export panel in',
  cannot: 'The radio could not play any of its pieces. They may have been taken down, or the server cannot be reached.',
  again: 'Try again',
}

/** The strip at the foot: what plays, and the two presses there are. */
export const ON_AIR = {
  /** The strip, to a reader. */
  region: 'On the air',
  play: 'Play the radio',
  pause: 'Pause the radio',
  skip: 'Skip to the next piece',
  by: 'by',
  /** After the maker's name, of a playable piece the radio plays live, in the listener's browser. */
  live: 'played live',
  next: 'Next',
  cover: 'The cover of',
  /** Between the elapsed time and the whole, as a reader hears where the piece stands. */
  of: 'of',
}

/** On the field, over the line where the next piece comes in. */
export const COMING = 'Next'
