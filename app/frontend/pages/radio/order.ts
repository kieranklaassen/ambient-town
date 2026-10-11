import type { RadioPiece } from './piece'

export type Order = ReturnType<typeof createOrder>

/**
 * The order the radio plays its pieces in. A round is every piece once, drawn by lot, and
 * when a round is out another is drawn: nothing is heard twice until everything has been
 * heard, and a round does not begin with the piece the one before it ended on.
 *
 * What comes up can be looked at as far ahead as is asked, without anything being taken: a
 * round that is looked into is drawn then, and stays as it was drawn.
 *
 * The list changes while the radio plays. A piece published since joins what is left of
 * the round at a place drawn by lot, so it is heard this round, and one taken down leaves it.
 */
export function createOrder(pieces: RadioPiece[], random: () => number = Math.random) {
  let all = pieces
  /** The rounds that are drawn, in the order they will be played: what is left of the one under way, and any looked into past it. */
  let rounds: RadioPiece[][] = []
  /** The piece that was taken last. */
  let last: string | null = null

  /** A whole number from 0 up to and not including `below`. */
  const drawn = (below: number) => Math.min(Math.floor(random() * below), below - 1)

  function draw() {
    const round = [...all]
    for (let at = round.length - 1; at > 0; at -= 1) {
      const other = drawn(at + 1)
      ;[round[at], round[other]] = [round[other], round[at]]
    }
    // With more than one piece the round's first is put after its second where it would repeat.
    const ahead = rounds[rounds.length - 1]
    const before = ahead ? ahead[ahead.length - 1].slug : last
    if (round.length > 1 && round[0].slug === before) [round[0], round[1]] = [round[1], round[0]]
    return round
  }

  /** The piece that plays so many places on, left where it is: 0 is the next. Nothing when no piece is published. */
  function at(place: number): RadioPiece | null {
    if (all.length === 0) return null
    let left = place
    for (let round = 0; ; round += 1) {
      if (round === rounds.length) rounds.push(draw())
      if (left < rounds[round].length) return rounds[round][left]
      left -= rounds[round].length
    }
  }

  return {
    /** The piece that plays next, left where it is. Nothing when no piece is published. */
    peek: (): RadioPiece | null => at(0),

    at,

    /** Takes the piece that plays next. */
    take(): RadioPiece | null {
      const piece = at(0)
      if (!piece) return null
      rounds[0].shift()
      if (rounds[0].length === 0) rounds.shift()
      last = piece.slug
      return piece
    },

    /**
     * Puts the piece at the head of a round one place on in it, behind the one after it. Says
     * whether it could: only where nothing of the round has been taken yet, and the piece is
     * not the only one.
     */
    later(): boolean {
      if (!at(0)) return false
      const round = rounds[0]
      if (round.length < 2 || round.length < all.length) return false
      ;[round[0], round[1]] = [round[1], round[0]]
      return true
    },

    /** The list as the server has it now. A piece that stays is known by its address, and takes its new words. */
    update(pieces: RadioPiece[]) {
      const now = new Map(pieces.map((piece) => [piece.slug, piece]))
      const before = new Set(all.map((piece) => piece.slug))
      // Only into a round that is drawn: one that is out is drawn whole, the new pieces with it.
      rounds = rounds.map((round) => round.flatMap((piece) => now.get(piece.slug) ?? [])).filter((round) => round.length > 0)
      for (const round of rounds) {
        for (const piece of pieces) if (!before.has(piece.slug)) round.splice(drawn(round.length + 1), 0, piece)
      }
      all = pieces
    },

    /** How many pieces there are to play. */
    size: (): number => all.length,

    /** The piece is on the list as the server has it now. */
    has: (piece: RadioPiece): boolean => all.some((one) => one.slug === piece.slug),
  }
}
