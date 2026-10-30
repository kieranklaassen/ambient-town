// What the page asks of the Rails app about an account's published pieces:
// the list with the limits and what is used, a piece announced with a small
// form, its file in slices, each at its byte offset, and a piece taken
// down. The file is an MP3 for an audio piece and the piece's own file for a
// playable one; both go the same way. A playable piece may be announced
// with audio beside it, a recording of it as an MP3: that piece is two
// files, each sent to an address of its own. The server publishes a piece
// itself when it has counted the last byte of all it was announced with, so
// nothing is read afterwards to find out how it went.
//
// The numbers the page works with before it asks are here too. The server
// checks the same ones (`PublishedPiece` in Ruby), and refuses whatever the
// page let through. The static build has no server and none of this.

import { MP3_BITRATE_KBPS } from '@/audio/mp3'
import { ServerError, csrfToken, isRecord } from '../saved-sessions'
import { WrongOffset, count, text, textOrNull } from '../soundcloud/server'
import type { TrackText } from '../soundcloud/track-text'

/** A megabyte, as every size of a published piece is counted and shown. */
export const MEGABYTE = 1_048_576
/** The audio goes up in slices of 8 MB; one that fails is sent again at half the size, down to 1 MB. */
export const SLICE_BYTES = 8 * MEGABYTE
export const MIN_SLICE_BYTES = MEGABYTE
/** What a second of a published piece weighs: an MP3 as the export writes it. */
export const MP3_BYTES_PER_SEC = (MP3_BITRATE_KBPS * 1000) / 8
/** The cover in the list of pieces is the panel's cover drawn small: a JPEG this many pixels a side. */
export const SMALL_COVER_SIZE = 320

/**
 * The two kinds of published piece. An audio piece is a recording, an MP3
 * that sounds the same every time. A playable piece is the piece itself, as
 * the app saves one to a file, played live by the browser of whoever opens
 * its page. A playable piece may have audio beside it (`audioByteSize`): a
 * recording of it, to listen to on the same page.
 */
export type PieceKind = 'audio' | 'playable'

/**
 * Which of a piece's files a slice is of, by the address it is put at.
 * `audio` is a piece's audio: an audio piece's file, and the MP3 beside a
 * playable piece. It is also where a playable piece with no audio has its
 * own file put, since it was the one address when such a piece was first
 * sent. `piece` is the own file of a playable piece that has audio beside it.
 */
export type SliceOf = 'audio' | 'piece'

/** Where a piece is, as Rails has it: its audio still coming in, or public. */
type PieceStatus = 'receiving' | 'published'

const PIECE_STATUSES: readonly PieceStatus[] = ['receiving', 'published']

/** A published piece as its account reads it. */
export interface PublishedPiece {
  /** Made by the page: the piece's id for everything its account does. */
  uid: string
  kind: PieceKind
  status: PieceStatus
  title: string
  /** How long the audio is; of a playable piece with no audio, how long one pass of its loop is. */
  durationSec: number
  /** The size of the piece's own file: an audio piece's MP3, a playable piece's own file. */
  byteSize: number
  /** How many bytes of that file Rails has. */
  bytesReceived: number
  /** The size of the audio beside a playable piece; null for a piece that has none, as every audio piece does. */
  audioByteSize: number | null
  /** How many bytes of that audio Rails has. */
  audioBytesReceived: number
  /** When it was published; null while its audio is coming in. */
  publishedAt: string | null
  /** The same in words, as the server writes a date: `7 October 2026`. */
  publishedOn: string | null
  /** The piece's own page, for anyone. */
  address: string
}

/** How much an account may hold: so many pieces, so many bytes in all, and so many in one piece. */
export interface PublishLimits {
  pieces: number
  bytes: number
  pieceBytes: number
}

/** How much an account holds. */
export interface PublishUsed {
  pieces: number
  bytes: number
}

/** What an account has published, with what it may hold. */
export interface PublishedList {
  /** The published pieces, newest first. */
  pieces: PublishedPiece[]
  limits: PublishLimits
  used: PublishUsed
  /** The address of the place the pieces are listed at. */
  place: string
  /** The account's name as listeners see it; null means it cannot publish until it has one. */
  name: string | null
}

/** What a piece is announced with; the audio follows in slices. */
export interface NewPiece extends TrackText {
  /** Made by the page, so announcing twice makes one piece. */
  uid: string
  kind: PieceKind
  byteSize: number
  /** The size of the MP3 that goes beside a playable piece; null for a piece that is one file. */
  audioByteSize: number | null
  /** How long the piece's audio is; for a playable piece with none, how long one pass of its loop is. */
  durationSec: number
  /** The audio as a drawn wave (`audio/envelope.ts`); none for a playable piece with no audio, which has no one sound to draw. */
  wave: number[]
  /** The panel's cover, and the same scene small for the list; null where the browser could not draw them. */
  cover: Blob | null
  coverSmall: Blob | null
}

/** The account has no room for the piece. The refusal says what the account may hold and what it holds. */
export class NoRoom extends ServerError {
  constructor(
    message: string,
    readonly limits: PublishLimits,
    readonly used: PublishUsed,
  ) {
    super(message, 422)
    this.name = 'NoRoom'
  }
}

/** What the page asks of the Rails app about published pieces. */
export interface PublishServer {
  list(): Promise<PublishedList>
  /** Makes the piece that the audio is then sent to. Throws `NoRoom` when the account cannot hold it. */
  announce(piece: NewPiece): Promise<PublishedPiece>
  /**
   * Puts `bytes` at `offset` of one of the piece's files: its audio, unless
   * `of` says the piece's own file beside that audio. The answer to the byte
   * that leaves nothing to come is the piece as published. Throws
   * `WrongOffset` when the server has another count of that file.
   */
  sendSlice(uid: string, offset: number, bytes: Blob, of?: SliceOf): Promise<PublishedPiece>
  /** Removes a published piece, and answers the list as it then stands. */
  takeDown(uid: string): Promise<PublishedList>
}

const PUBLISHED_PATH = '/published'

function pieceFrom(value: unknown): PublishedPiece {
  const status = isRecord(value) ? PIECE_STATUSES.find((known) => known === value.status) : undefined
  if (!isRecord(value) || typeof value.uid !== 'string' || status === undefined) {
    throw new ServerError('The server answered with something that is not a published piece.', 200)
  }
  return {
    uid: value.uid,
    // A server from before there were two kinds says none: every piece it has is audio.
    kind: value.kind === 'playable' ? 'playable' : 'audio',
    status,
    title: text(value.title),
    durationSec: count(value.duration),
    byteSize: count(value.byte_size),
    bytesReceived: count(value.bytes_received),
    // A server from before a playable piece could have audio beside it says nothing of it: no piece it has does.
    audioByteSize: typeof value.audio_byte_size === 'number' ? count(value.audio_byte_size) : null,
    audioBytesReceived: count(value.audio_bytes_received),
    publishedAt: textOrNull(value.published_at),
    publishedOn: textOrNull(value.published_on),
    address: text(value.address),
  }
}

function limitsFrom(value: Record<string, unknown>): PublishLimits {
  return { pieces: count(value.pieces), bytes: count(value.bytes), pieceBytes: count(value.piece_bytes) }
}

function usedFrom(value: Record<string, unknown>): PublishUsed {
  return { pieces: count(value.pieces), bytes: count(value.bytes) }
}

function listFrom(value: unknown): PublishedList {
  if (!isRecord(value) || !Array.isArray(value.pieces) || !isRecord(value.limits) || !isRecord(value.used)) {
    throw new ServerError('The server answered with something that is not the list of published pieces.', 200)
  }
  return {
    pieces: value.pieces.map(pieceFrom),
    limits: limitsFrom(value.limits),
    used: usedFrom(value.used),
    place: text(value.place),
    name: textOrNull(value.name),
  }
}

/** The Rails app, reached with `fetch`: nothing navigates, so what is playing carries on. */
export function railsPublishServer(send: typeof fetch = (input, init) => fetch(input, init)): PublishServer {
  /**
   * The server's answer to a request, read as JSON; a refusal is thrown with
   * what it said. A form goes as it is and a slice of audio as raw bytes.
   */
  async function request(method: string, path: string, body?: FormData | Blob): Promise<unknown> {
    let response: Response
    try {
      response = await send(path, {
        method,
        credentials: 'same-origin',
        headers: {
          Accept: 'application/json',
          // A form names its own type, with the boundary between its parts.
          ...(body instanceof Blob ? { 'Content-Type': 'application/octet-stream' } : {}),
          'X-CSRF-Token': csrfToken(),
        },
        ...(body === undefined ? {} : { body }),
      })
    } catch {
      throw new ServerError('The server could not be reached.', 0)
    }
    const answer = await read(response)
    if (response.ok) return answer
    const said = isRecord(answer) && typeof answer.error === 'string' ? answer.error : null
    const message = said ?? `The server answered ${response.status}.`
    if (response.status === 409 && isRecord(answer) && typeof answer.bytes_received === 'number') {
      throw new WrongOffset(message, answer.bytes_received)
    }
    // Only a refusal for want of room says what the account may hold.
    if (response.status === 422 && isRecord(answer) && isRecord(answer.limits) && isRecord(answer.used)) {
      throw new NoRoom(message, limitsFrom(answer.limits), usedFrom(answer.used))
    }
    throw new ServerError(message, response.status)
  }

  async function read(response: Response): Promise<unknown> {
    try {
      return (await response.json()) as unknown
    } catch {
      // No body, or not JSON: the status says what happened.
      return null
    }
  }

  const piecePath = (uid: string): string => `${PUBLISHED_PATH}/${encodeURIComponent(uid)}`

  return {
    async list() {
      return listFrom(await request('GET', PUBLISHED_PATH))
    },
    async announce(piece) {
      const form = new FormData()
      form.set('uid', piece.uid)
      form.set('kind', piece.kind)
      form.set('title', piece.title)
      form.set('description', piece.description)
      for (const tag of piece.tags) form.append('tags[]', tag)
      form.set('byte_size', String(piece.byteSize))
      if (piece.audioByteSize !== null) form.set('audio_byte_size', String(piece.audioByteSize))
      form.set('duration', String(piece.durationSec))
      for (const height of piece.wave) form.append('wave[]', String(height))
      if (piece.cover) form.set('cover', piece.cover, 'cover.jpg')
      if (piece.coverSmall) form.set('cover_small', piece.coverSmall, 'cover-small.jpg')
      return pieceFrom(await request('POST', PUBLISHED_PATH, form))
    },
    async sendSlice(uid, offset, bytes, of = 'audio') {
      return pieceFrom(await request('PUT', `${piecePath(uid)}/${of}?offset=${offset}`, bytes))
    },
    async takeDown(uid) {
      return listFrom(await request('DELETE', piecePath(uid)))
    },
  }
}
