import { PLACE } from '@/lib/place'

/** A published piece, as the server hands it to these pages. Nothing in it says whose account it is but the name. */
export interface PublicPiece {
  slug: string
  /**
   * What was published: `audio`, a file that plays as it was rendered, or `playable`, the
   * piece itself, which the browser plays live on the piece's own page (stage.tsx). A
   * playable piece may have been published with audio beside it, a recording of it: it then
   * has `audio` as well as `file`, and is played wherever an audio piece is.
   */
  kind: PieceKind
  title: string
  /** The name of the account that published it, as it is now. Null when it has none. */
  by: string | null
  /** How long its audio is; of a playable piece with none, how long one pass of its loop is. */
  durationSec: number
  /** The day it was published, in words the server wrote, so the server's markup and the browser's agree. */
  publishedOn: string
  /** The audio as a drawn wave: up to 120 whole numbers from 0 to 100. May be empty, and is for a piece with no audio. */
  wave: number[]
  tags: string[]
  /** Plain text with line breaks. May be empty. */
  description: string
  /** The piece's own page. */
  path: string
  /** Where the piece's audio is: an audio piece's file, or the recording beside a playable piece. Null for a playable piece with none. */
  audio: string | null
  /** Where a playable piece's file is; null for an audio piece. */
  file: string | null
  cover: string | null
  coverSmall: string | null
}

export type PieceKind = 'audio' | 'playable'

/** A length of time as minutes and seconds: 361.2 is 6:01. */
export function clock(seconds: number): string {
  const whole = Math.max(0, Math.floor(seconds))
  return `${Math.floor(whole / 60)}:${String(whole % 60).padStart(2, '0')}`
}

/** Where a page of the list is. The first is the place's own address. */
export function pagePath(page: number): string {
  return page <= 1 ? PLACE.path : `${PLACE.path}/page/${page}`
}
