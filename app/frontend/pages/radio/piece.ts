import type { PublicPiece } from '../public-pieces/piece'

/**
 * A published piece as the radio is handed it: what it takes to play one and to say what
 * plays. It is the Square's piece with its wave, its words and its date left out. Each has
 * one thing to play (RadiosController): `audio`, a file, or `file`, the piece itself, where
 * a playable piece was published with no audio beside it. The radio plays that one live.
 * The server hands the two kinds over in two lists, and the page plays them as one.
 */
export type RadioPiece = Pick<PublicPiece, 'slug' | 'title' | 'by' | 'durationSec' | 'path' | 'audio' | 'cover' | 'coverSmall'> & {
  file?: string | null
}

/** Whether the radio plays the piece live, in the listener's browser: there is no audio of it to play. */
export function playedLive(piece: RadioPiece): boolean {
  return piece.audio === null
}
