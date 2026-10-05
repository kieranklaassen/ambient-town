/**
 * The pieces a visitor can hear. Each was made in the instrument and rendered by its own
 * engine to one file, and the instrument was photographed with that piece on its field in
 * each of the nine themes: what is seen is what is heard.
 *
 * A file starts where the loop's second pass starts, so it carries what rang on from the
 * first, and runs `overlap` seconds past the loop's end, into the third pass. Played again
 * from its start as it reaches the loop's end, and faded across that overlap, it goes round
 * without a seam (sound.ts).
 */

import type { Scheme } from './copy'
import { WIDE_SIZES, type Picture } from './pictures'
import made from './pieces/pieces.json'

const sounds = import.meta.glob<string>('./pieces/*.mp3', { eager: true, import: 'default' })
const shots = import.meta.glob<string>('./pieces/*.avif', { eager: true, import: 'default' })

export interface Piece {
  /** Its number, from 1, as the page says it. */
  n: number
  /** Where its sound is. */
  sound: string
  key: string
  vibe: string
  strokes: number
}

export const PIECES: Piece[] = made.pieces.map((piece) => {
  const sound = sounds[`./pieces/${piece.file}`]
  if (!sound) throw new Error(`piece ${piece.n} has no sound`)
  return { n: piece.n, sound, key: piece.key, vibe: piece.vibe, strokes: piece.strokes }
})

/** How long a pass of every piece is, and how far a file runs past it, in seconds. */
export const LOOP = { seconds: made.seconds, overlap: made.overlap }

/**
 * Where time runs in a picture, in parts of its width and height: the loop starts at `left`
 * and ends at `right`, and the ruler and the field between them reach from `top` to `bottom`.
 */
export const FIELD: { left: number; right: number; top: number; bottom: number } = made.field

/** The piece a number stands for. Any whole number does: the server draws one without counting them. */
export function pieceAt(index: number): Piece {
  return PIECES[((Math.trunc(index) % PIECES.length) + PIECES.length) % PIECES.length]
}

const two = (n: number) => String(n).padStart(2, '0')

/** The instrument with a piece on its field, in one theme. */
export function shot(piece: Piece, scheme: Scheme): Picture {
  const src = shots[`./pieces/piece-${two(piece.n)}-${scheme}.avif`]
  if (!src) throw new Error(`piece ${piece.n} has no picture in ${scheme}`)
  return {
    src,
    sizes: WIDE_SIZES,
    width: made.picture.width,
    height: made.picture.height,
    alt: `Ambient Town with a piece on the field: ${piece.strokes} strokes of sound drawn as waveforms on a loop of ${made.seconds} seconds, the list of sounds beside it and the mixer under it.`,
  }
}

/** What is said of a piece under its picture. */
export function pieceLine(piece: Piece): string {
  return [`No. ${two(piece.n)} of ${PIECES.length}`, piece.key, piece.vibe, `${piece.strokes} strokes`, `${made.seconds} s`].join(' · ')
}
