import { PLACE } from '@/lib/place'

/** A published piece, as the server hands it to these pages. Nothing in it says whose account it is but the name. */
export interface PublicPiece {
  slug: string
  title: string
  /** The name of the account that published it, as it is now. Null when it has none. */
  by: string | null
  durationSec: number
  /** The day it was published, in words the server wrote, so the server's markup and the browser's agree. */
  publishedOn: string
  /** Up to 120 whole numbers from 0 to 100. May be empty. */
  wave: number[]
  tags: string[]
  /** Plain text with line breaks. May be empty. */
  description: string
  /** The piece's own page. */
  path: string
  audio: string
  cover: string | null
  coverSmall: string | null
}

/** A length of time as minutes and seconds: 361.2 is 6:01. */
export function clock(seconds: number): string {
  const whole = Math.max(0, Math.floor(seconds))
  return `${Math.floor(whole / 60)}:${String(whole % 60).padStart(2, '0')}`
}

/** Where a page of the list is. The first is the place's own address. */
export function pagePath(page: number): string {
  return page <= 1 ? PLACE.path : `${PLACE.path}/page/${page}`
}
