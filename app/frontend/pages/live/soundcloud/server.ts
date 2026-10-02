// What the page asks of the Rails app about SoundCloud. Rails holds the
// SoundCloud sign-in and sends the track; the page asks who is connected,
// asks the model for a draft of the text, and hands over the rendered piece:
// a small form first, then the audio in slices, each at its byte offset, and
// after that it reads the upload until SoundCloud has answered.
//
// No token, authorization code or verifier is in any of these answers. The
// static build has no server and none of this.

import { ServerError } from '../saved-sessions'
import type { PieceFacts, TrackText } from './track-text'

export type Sharing = 'private' | 'public'

/** Where an upload is, as Rails reads it. */
export type UploadStatus = 'receiving' | 'queued' | 'sending' | 'done' | 'failed' | 'interrupted'

/** What became of the cover: none was sent, it is still to come, SoundCloud has it, or SoundCloud left it off. */
export type CoverOutcome = 'none' | 'pending' | 'attached' | 'skipped'

const UPLOAD_STATUSES: readonly UploadStatus[] = ['receiving', 'queued', 'sending', 'done', 'failed', 'interrupted']
const COVER_OUTCOMES: readonly CoverOutcome[] = ['none', 'pending', 'attached', 'skipped']

/** The SoundCloud account the app is connected to. */
export interface SoundcloudConnection {
  /** Null when SoundCloud did not say whose account it is at the time of connecting. */
  username: string | null
  permalinkUrl: string | null
  /** SoundCloud no longer takes the stored sign-in: connecting again mends it. */
  needsReconnect: boolean
}

/** An upload as Rails keeps it. */
export interface SoundcloudUpload {
  uid: string
  status: UploadStatus
  title: string
  description: string
  tags: string[]
  sharing: Sharing
  byteSize: number
  bytesReceived: number
  durationSec: number
  /** The track on SoundCloud, once it is `done`. */
  permalinkUrl: string | null
  cover: CoverOutcome
  /** Why it failed or was cut off, in a sentence. */
  error: string | null
  /** Rails still has the whole file, so it can be sent again without rendering. */
  canRetry: boolean
  username: string | null
}

/** What the server has of SoundCloud for this account. */
export interface SoundcloudStatus {
  /** The server has a SoundCloud client; without one `setup` says which settings to add. */
  configured: boolean
  setup: string | null
  /** The address to register with SoundCloud. */
  redirectUri: string
  /** The server has a model key, so it can draft the text. */
  draft: boolean
  connection: SoundcloudConnection | null
  /** The account's latest upload. */
  upload: SoundcloudUpload | null
}

/** What an upload is created with; the audio follows in slices. */
export interface NewUpload extends TrackText {
  /** Made by the page, so asking twice makes one upload. */
  uid: string
  sharing: Sharing
  byteSize: number
  contentType: string
  durationSec: number
  cover: Blob | null
}

/** A slice landed where the server was not expecting it; it says how many bytes it has. */
export class WrongOffset extends ServerError {
  constructor(
    message: string,
    readonly bytesReceived: number,
  ) {
    super(message, 409)
    this.name = 'WrongOffset'
  }
}

/** What the page asks of the Rails app about SoundCloud. */
export interface SoundcloudServer {
  status(): Promise<SoundcloudStatus>
  /** Forgets the account's SoundCloud sign-in; refused while an upload is running. */
  disconnect(): Promise<SoundcloudStatus>
  /** The model's title, description and tags for these facts; `text` is what the panel holds now. */
  draft(facts: PieceFacts, text: TrackText): Promise<TrackText>
  create(upload: NewUpload): Promise<SoundcloudUpload>
  /** Puts `bytes` at `offset` of the upload's audio. Throws `WrongOffset` when the server has another count. */
  sendSlice(uid: string, offset: number, bytes: Blob): Promise<SoundcloudUpload>
  read(uid: string): Promise<SoundcloudUpload>
  /** Sends a failed or cut-off upload again, from the file Rails kept, with this text and sharing. */
  retry(uid: string, text: TrackText, sharing: Sharing): Promise<SoundcloudUpload>
}

/** Where Connect posts its form, and where the status is read. */
export const CONNECTION_PATH = '/soundcloud/connection'
const DRAFT_PATH = '/soundcloud/draft'
const UPLOADS_PATH = '/soundcloud/uploads'

/** The token Rails wants on every request that changes something. */
export function csrfToken(): string {
  return document.querySelector<HTMLMetaElement>('meta[name="csrf-token"]')?.content ?? ''
}

function isRecord(value: unknown): value is Record<string, unknown> {
  return typeof value === 'object' && value !== null && !Array.isArray(value)
}

const text = (value: unknown): string => (typeof value === 'string' ? value : '')
const textOrNull = (value: unknown): string | null => (typeof value === 'string' ? value : null)
const count = (value: unknown): number => (typeof value === 'number' && Number.isFinite(value) ? value : 0)
const words = (value: unknown): string[] =>
  Array.isArray(value) ? value.filter((entry): entry is string => typeof entry === 'string') : []

function uploadFrom(value: unknown): SoundcloudUpload {
  const status = isRecord(value) ? UPLOAD_STATUSES.find((known) => known === value.status) : undefined
  if (!isRecord(value) || typeof value.uid !== 'string' || status === undefined) {
    throw new ServerError('The server answered with something that is not an upload.', 200)
  }
  return {
    uid: value.uid,
    status,
    title: text(value.title),
    description: text(value.description),
    tags: words(value.tags),
    sharing: value.sharing === 'public' ? 'public' : 'private',
    byteSize: count(value.byte_size),
    bytesReceived: count(value.bytes_received),
    durationSec: count(value.duration),
    permalinkUrl: textOrNull(value.permalink_url),
    cover: COVER_OUTCOMES.find((known) => known === value.cover) ?? 'none',
    error: textOrNull(value.error),
    canRetry: value.can_retry === true,
    username: textOrNull(value.username),
  }
}

function connectionFrom(value: unknown): SoundcloudConnection | null {
  if (!isRecord(value)) return null
  return {
    username: textOrNull(value.username),
    permalinkUrl: textOrNull(value.permalink_url),
    needsReconnect: value.needs_reconnect === true,
  }
}

function statusFrom(value: unknown): SoundcloudStatus {
  if (!isRecord(value) || typeof value.configured !== 'boolean') {
    throw new ServerError('The server answered with something that is not the SoundCloud status.', 200)
  }
  return {
    configured: value.configured,
    setup: textOrNull(value.setup),
    redirectUri: text(value.redirect_uri),
    draft: value.draft === true,
    connection: connectionFrom(value.connection),
    upload: value.upload == null ? null : uploadFrom(value.upload),
  }
}

function textFrom(value: unknown): TrackText {
  if (!isRecord(value) || typeof value.title !== 'string' || typeof value.description !== 'string') {
    throw new ServerError('The server answered with something that is not a draft.', 200)
  }
  return { title: value.title, description: value.description, tags: words(value.tags) }
}

/** The Rails app, reached with `fetch`: nothing navigates, so what is playing carries on. */
export function railsSoundcloudServer(
  send: typeof fetch = (input, init) => fetch(input, init),
): SoundcloudServer {
  /**
   * The server's answer to a request, read as JSON; a refusal is thrown with
   * what it said. A form goes as it is, a slice of audio as raw bytes, and
   * anything else as JSON.
   */
  async function request(method: string, path: string, body?: unknown): Promise<unknown> {
    const form = body instanceof FormData
    const bytes = body instanceof Blob
    let response: Response
    try {
      response = await send(path, {
        method,
        credentials: 'same-origin',
        headers: {
          Accept: 'application/json',
          // A form names its own type, with the boundary between its parts.
          ...(form || body === undefined
            ? {}
            : { 'Content-Type': bytes ? 'application/octet-stream' : 'application/json' }),
          'X-CSRF-Token': csrfToken(),
        },
        ...(body === undefined ? {} : { body: form || bytes ? body : JSON.stringify(body) }),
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

  const uploadPath = (uid: string): string => `${UPLOADS_PATH}/${encodeURIComponent(uid)}`

  return {
    async status() {
      return statusFrom(await request('GET', CONNECTION_PATH))
    },
    async disconnect() {
      return statusFrom(await request('DELETE', CONNECTION_PATH))
    },
    async draft(facts, text) {
      return textFrom(await request('POST', DRAFT_PATH, { facts, text }))
    },
    async create(upload) {
      const form = new FormData()
      form.set('uid', upload.uid)
      form.set('title', upload.title)
      form.set('description', upload.description)
      for (const tag of upload.tags) form.append('tags[]', tag)
      form.set('sharing', upload.sharing)
      form.set('byte_size', String(upload.byteSize))
      form.set('content_type', upload.contentType)
      form.set('duration', String(upload.durationSec))
      if (upload.cover) form.set('cover', upload.cover, 'cover.jpg')
      return uploadFrom(await request('POST', UPLOADS_PATH, form))
    },
    async sendSlice(uid, offset, bytes) {
      return uploadFrom(await request('PUT', `${uploadPath(uid)}/audio?offset=${offset}`, bytes))
    },
    async read(uid) {
      return uploadFrom(await request('GET', uploadPath(uid)))
    },
    async retry(uid, { title, description, tags }, sharing) {
      return uploadFrom(await request('POST', `${uploadPath(uid)}/retry`, { title, description, tags, sharing }))
    },
  }
}
