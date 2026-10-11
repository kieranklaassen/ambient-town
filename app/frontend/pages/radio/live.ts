// Types alone: nothing of the engine is in the radio's own script. It is asked for by its
// address, once a playable piece is to play (../public-pieces/stage-engine.ts).
import type { Stage } from '@/player/stage'

import { engineAt, type StageEngine } from '../public-pieces/stage-engine'
import type { Stand } from './mix'
import type { RadioPiece } from './piece'
import type { Opener, Readiness } from './radio'

/** A playable piece on its way to sounding on the radio, or there. */
export interface LivePiece {
  readonly piece: RadioPiece
  /**
   * Where its sound comes out: a level of its own in the mix's audio context, which a deck
   * leads into the deck's level. It stands at 1 but while the piece is paused (deck.ts).
   */
  readonly output: GainNode
  /** The piece, open on its stage (player/stage.ts). Rejects when it cannot be opened. */
  readonly stage: Promise<Stage>
  readonly state: Readiness
  /** Stops the piece and lets go of everything it holds, whether or not it is open yet. */
  close(): void
}

/** The radio's playable pieces, as the page's decks are handed them (deck.ts). */
export interface LivePieces extends Opener {
  /** The mix the pieces sound into, once the page has one. */
  on(stand: Stand | null): void
  /**
   * Hands a piece over to the deck that is to play it: the one that was being made ready,
   * or else one begun now. Nothing where no piece can be played live here.
   */
  claim(piece: RadioPiece): LivePiece | null
}

/**
 * What plays the radio's playable pieces: each is opened on a stage as its own page opens
 * it (player/stage.ts), by the same script, fetched from `engine` the first time one is
 * asked for. Two things are the radio's own. A piece does not get an audio context of its
 * own: it plays on the mix's, into a node the deck that plays it leads into its level, so
 * no press is asked for but the radio's first, and the piece is crossed and painted with
 * everything else. And a piece is opened ahead of its turn, on no deck: the radio says
 * which one comes up soonest (`want`), and a deck takes it when it is to sound (`claim`).
 *
 * A piece plays by itself here, as it does on its page while nobody touches it: by its
 * own follow rules where it has them, and otherwise through its scenes in their order.
 */
export function createLivePieces(engine: string, load: (url: string) => Promise<StageEngine> = engineAt): LivePieces {
  let stand: Stand | null = null
  /** The piece that is being made ready, and that no deck has taken. */
  let wanted: LivePiece | null = null

  function open(piece: RadioPiece): LivePiece | null {
    const context = stand?.context()
    const file = piece.file
    if (!context || !file) return null
    const output = context.createGain()
    let state: Readiness = 'opening'
    const stage = load(engine).then((script) => script.beginStage({ url: file, context: () => context, output }).opened)
    stage.then(
      () => (state = 'ready'),
      () => (state = 'gone'),
    )
    return {
      piece,
      output,
      stage,
      get state() {
        return state
      },
      close() {
        output.disconnect()
        // One that is still opening is closed once it is open: there is no way to call it back.
        void stage.then((opened) => opened.close()).catch(() => {})
      },
    }
  }

  const is = (live: LivePiece | null, piece: RadioPiece) => live !== null && live.piece.slug === piece.slug

  return {
    on(mix) {
      stand = mix
    },

    want(piece) {
      if (piece ? is(wanted, piece) : wanted === null) return
      wanted?.close()
      wanted = piece ? open(piece) : null
    },

    state(piece) {
      if (!stand?.context() || !piece.file) return 'gone'
      return is(wanted, piece) ? wanted!.state : 'opening'
    },

    claim(piece) {
      if (!is(wanted, piece)) return open(piece)
      const live = wanted
      wanted = null
      return live
    },
  }
}
