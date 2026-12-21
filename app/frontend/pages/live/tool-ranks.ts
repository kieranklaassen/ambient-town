/**
 * The order in which the row over the field puts what it holds behind More
 * (`pro/bar-row.tsx`), the first to go first: what goes soonest is what a key,
 * a menu or the bottom bar does as well. What has no number here never goes:
 * the tools, the name of what is in hand with its size and its level, Delete,
 * the piece's length, vibe and depth, and the answer to an agent's proposals.
 *
 * Two of them are no controls and are not found behind More either. The
 * tools' keys and a few words that only help are let go first, and the tools'
 * names last, once all the rest is away: each keeps its glyph.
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
  duplicate: 8,
  mute: 9,
  fades: 10,
  names: 11,
} as const
