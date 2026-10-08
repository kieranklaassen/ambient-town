import type { PublicPiece } from '../public-pieces/piece'

/**
 * A published piece as the radio is handed it: what it takes to play one and to say what
 * plays. It is the Square's piece with its wave, its words and its date left out. The radio
 * is handed the pieces there is audio of alone (RadiosController), so each has a file to play.
 */
export type RadioPiece = Pick<PublicPiece, 'slug' | 'title' | 'by' | 'durationSec' | 'path' | 'cover' | 'coverSmall'> & { audio: string }
