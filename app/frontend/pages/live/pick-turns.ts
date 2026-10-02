/**
 * Whose turn it is to say what is loading. Every pick of an instrument, from
 * the picker, a preset of the browser or an agent, takes a turn, and the
 * engine lets the last one land. So only the latest turn may clear the
 * loading state or report what went wrong: an earlier pick that ends late
 * leaves them to the one that took over.
 */
export type PickTurns = {
  /** Takes the turn, and answers from then on whether it is still the latest. */
  take(): () => boolean
}

export function createPickTurns(): PickTurns {
  let latest = 0
  return {
    take() {
      const turn = ++latest
      return () => turn === latest
    },
  }
}
