/**
 * The order in which the row over the field puts what it holds behind More
 * (`pro/bar-row.tsx`), the first to go first: what goes soonest is what a key,
 * a menu or the bottom bar does as well. What has no number here never goes:
 * the tools, Delete, and the answer to an agent's proposals.
 *
 * What only one thing in hand has shares its number with what only another
 * has: the piece's vibe and a stroke's fades never stand in the row together.
 * The words that only help are no controls: they are let go, and are not found
 * behind More either.
 */
export const TOOL_RANKS = {
  hints: 1,
  zoom: 2,
  double: 3,
  clearAuto: 3,
  clean: 4,
  repeats: 4,
  chords: 5,
  seed: 5,
  reverse: 6,
  age: 6,
  follow: 7,
  fades: 8,
  vibe: 8,
  duplicate: 9,
  depth: 9,
  mute: 10,
  level: 11,
  length: 12,
  inHand: 12,
  size: 13,
  piece: 14,
} as const

/**
 * What the row shows by its width alone, in px, whatever is in hand: the
 * tools' names and their keys, which would move the tools under a hand if they
 * came and went with the rest, and the answer to an agent's proposals, which
 * hangs under a row that is narrower.
 */
export const TOOLS_SHOW_FROM = { answers: 400, names: 900, keys: 1500 } as const
