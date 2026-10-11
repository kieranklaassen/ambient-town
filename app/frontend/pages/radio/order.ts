import type { RadioPiece } from './piece'

export type Order = ReturnType<typeof createOrder>

/**
 * The order the radio plays its pieces in. A round is every piece once, drawn by lot, and
 * when a round is out another is drawn: nothing is heard twice until everything has been
 * heard, and a round does not begin with the piece the one before it ended on.
 *
 * The list changes while the radio plays. A piece published since joins what is left of
 * the round at a place drawn by lot, so it is heard this round, and one taken down leaves it.
 */
export function createOrder(pieces: RadioPiece[], random: () => number = Math.random) {
  let all = pieces
  /** What is left of the round, in the order it will be played. */
  let round: RadioPiece[] = []
  /** The piece that was taken last. */
  let last: string | null = null

  /** A whole number from 0 up to and not including `below`. */
  const drawn = (below: number) => Math.min(Math.floor(random() * below), below - 1)

  function draw() {
    round = [...all]
    for (let at = round.length - 1; at > 0; at -= 1) {
      const other = drawn(at + 1)
      ;[round[at], round[other]] = [round[other], round[at]]
    }
    // With more than one piece the round's first is put after its second where it would repeat.
    if (round.length > 1 && round[0].slug === last) [round[0], round[1]] = [round[1], round[0]]
  }

  return {
    /** The piece that plays next, left where it is. Nothing when no piece is published. */
    peek(): RadioPiece | null {
      if (round.length === 0) draw()
      return round[0] ?? null
    },

    /** Takes the piece that plays next. */
    take(): RadioPiece | null {
      if (round.length === 0) draw()
      const piece = round.shift() ?? null
      if (piece) last = piece.slug
      return piece
    },

    /** The list as the server has it now. A piece that stays is known by its address, and takes its new words. */
    update(pieces: RadioPiece[]) {
      const now = new Map(pieces.map((piece) => [piece.slug, piece]))
      const before = new Set(all.map((piece) => piece.slug))
      round = round.flatMap((piece) => now.get(piece.slug) ?? [])
      // Only into a round that is under way: one that is out is drawn whole, the new pieces with it.
      if (round.length > 0) {
        for (const piece of pieces) if (!before.has(piece.slug)) round.splice(drawn(round.length + 1), 0, piece)
      }
      all = pieces
    },

    /**
     * Takes pieces out of what is left of the round. The radio has them waiting to sound
     * already (radio.ts), and a piece is not in a round a second time.
     */
    omit(pieces: RadioPiece[]) {
      if (pieces.length > 0) round = round.filter((piece) => !pieces.some((one) => one.slug === piece.slug))
    },

    /** How many pieces there are to play. */
    size: (): number => all.length,
  }
}
