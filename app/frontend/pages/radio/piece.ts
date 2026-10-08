import type { PublicPiece } from '../public-pieces/piece'

/**
 * A published piece as the radio is handed it: what it takes to play one and to say what
 * plays. It is the Square's piece with its wave, its words and its date left out.
 */
export type RadioPiece = Pick<PublicPiece, 'slug' | 'title' | 'by' | 'durationSec' | 'path' | 'audio' | 'cover' | 'coverSmall'>
