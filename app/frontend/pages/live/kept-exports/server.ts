// What the page asks the account's server about the exports it keeps: the
// list with the limits and what is used, an export announced with what was
// measured of it, its file in slices, each at its byte offset, a kept file
// fetched back, and one deleted. The server keeps an export when it has
// counted its last byte, so nothing is read afterwards to find out how it
// went.
//
// A page of the site asks the Rails app with `fetch`; the desktop app asks
// the same server through its shell (`desktopSend` in session-account.ts).
// A kept file is fetched at its own address (`/exports/<uid>/audio`), which
// is the same in both: the desktop app's shell fetches that one with the
// sign-in (`desktop/main.mjs`). The static build has no server and none of
// this.

import { ServerError, csrfToken, isRecord } from '../saved-sessions'
import { WrongOffset, count, text, textOrNull } from '../soundcloud/server'

/** A megabyte, as the server counts what an account holds. */
export const MEGABYTE = 1_048_576
/** A file goes up in slices of 8 MB; one that fails is sent again at half the size, down to 1 MB. */
export const SLICE_BYTES = 8 * MEGABYTE
export const MIN_SLICE_BYTES = MEGABYTE

/** Where an export is, as the server has it: its file still coming in, or kept. */
type KeptStatus = 'receiving' | 'kept'

/** An export the account keeps, as any machine signed in to it reads it. */
export interface KeptExport {
  /** Made by the page that exported: the export's id for everything its account does. */
  uid: string
  /** The file's own name, as it was saved to the downloads. */
  name: string
  format: 'wav' | 'mp3'
  status: KeptStatus
  byteSize: number
  /** How many bytes of the file the server has. */
  bytesReceived: number
  durationSec: number
  /** Loudness of the whole file, LUFS, and its true peak, dB; null where the export measured none. */
  lufs: number | null
  peakDb: number | null
  /** The saved piece it is an export of; null for a piece that was never saved. */
  piece: string | null
  /** Where it was exported: "Mac app" or "Website". */
  madeOn: string | null
  /** When the server had all of it; null while it is coming in. */
  keptAt: string | null
  /** Where the file is fetched from. */
  url: string
}

/** How much an account may hold: so many files, so many bytes in all, and so many in one file. */
export interface KeptLimits {
  files: number
  bytes: number
  fileBytes: number
}

export interface KeptUsed {
  files: number
  bytes: number
}

/** What an account keeps, with what it may hold. */
export interface KeptList {
  /** The kept exports, newest first. */
  exports: KeptExport[]
  limits: KeptLimits
  used: KeptUsed
}

/** What an export is announced with; its file follows in slices. */
export interface NewKeptExport {
  /** Made by the page, so announcing twice makes one export. */
  uid: string
  name: string
  contentType: string
  byteSize: number
  durationSec: number
  lufs: number | null
  peakDb: number | null
  piece: string | null
  madeOn: string
}

/** The account has no room for the file. The refusal says what the account may hold and what it holds. */
export class NoRoom extends ServerError {
  constructor(
    message: string,
    readonly limits: KeptLimits,
    readonly used: KeptUsed,
  ) {
    super(message, 422)
    this.name = 'NoRoom'
  }
}

export interface KeptExportsServer {
  list(): Promise<KeptList>
  /** Makes the export its file is then sent to; one already announced is answered with how much of it the server has. Throws `NoRoom` when the account cannot hold it. */
  announce(file: NewKeptExport): Promise<KeptExport>
  /** Puts `bytes` at `offset` of the file. The answer to the last byte is the export as kept. Throws `WrongOffset` when the server has another count. */
  sendSlice(uid: string, offset: number, bytes: Blob): Promise<KeptExport>
  /** A kept file, whole, for saving on this machine. `heard` is told how much of it has arrived. */
  fetch(kept: Pick<KeptExport, 'url' | 'byteSize'>, heard?: (fraction: number) => void): Promise<Blob>
  /** Deletes a kept export for good, and answers the list as it then stands. */
  remove(uid: string): Promise<KeptList>
}

const EXPORTS_PATH = '/exports'

const STATUSES: readonly KeptStatus[] = ['receiving', 'kept']

const level = (value: unknown): number | null => (typeof value === 'number' && Number.isFinite(value) ? value : null)

function exportFrom(value: unknown): KeptExport {
  const status = isRecord(value) ? STATUSES.find((known) => known === value.status) : undefined
  if (!isRecord(value) || typeof value.uid !== 'string' || typeof value.name !== 'string' || status === undefined) {
    throw new ServerError('The server answered with something that is not a kept export.', 200)
  }
  return {
    uid: value.uid,
    name: value.name,
    format: value.format === 'mp3' ? 'mp3' : 'wav',
    status,
    byteSize: count(value.byte_size),
    bytesReceived: count(value.bytes_received),
    durationSec: count(value.duration),
    lufs: level(value.lufs),
    peakDb: level(value.peak),
    piece: textOrNull(value.piece),
    madeOn: textOrNull(value.made_on),
    keptAt: textOrNull(value.kept_at),
    url: text(value.url) || `${EXPORTS_PATH}/${encodeURIComponent(value.uid)}/audio`,
  }
}

function limitsFrom(value: Record<string, unknown>): KeptLimits {
  return { files: count(value.files), bytes: count(value.bytes), fileBytes: count(value.file_bytes) }
}

function usedFrom(value: Record<string, unknown>): KeptUsed {
  return { files: count(value.files), bytes: count(value.bytes) }
}

function listFrom(value: unknown): KeptList {
  if (!isRecord(value) || !Array.isArray(value.exports) || !isRecord(value.limits) || !isRecord(value.used)) {
    throw new ServerError('The server answered with something that is not the list of kept exports.', 200)
  }
  return { exports: value.exports.map(exportFrom), limits: limitsFrom(value.limits), used: usedFrom(value.used) }
}

async function saidBy(response: Response): Promise<unknown> {
  try {
    return (await response.json()) as unknown
  } catch {
    // No body, or not JSON: the status says what happened.
    return null
  }
}

/**
 * The account's kept exports on the Rails app. `send` asks the server about
 * them: `fetch`, or the desktop app's way to the same server. `fetchFile`
 * fetches a kept file at its address, which is the page's own `fetch` in
 * both.
 */
export function railsKeptExportsServer(
  send: typeof fetch = (input, init) => fetch(input, init),
  fetchFile: typeof fetch = (input, init) => fetch(input, init),
): KeptExportsServer {
  async function request(method: string, path: string, body?: string | Blob): Promise<unknown> {
    let response: Response
    try {
      response = await send(path, {
        method,
        credentials: 'same-origin',
        headers: {
          Accept: 'application/json',
          ...(body === undefined ? {} : { 'Content-Type': typeof body === 'string' ? 'application/json' : 'application/octet-stream' }),
          'X-CSRF-Token': csrfToken(),
        },
        ...(body === undefined ? {} : { body }),
      })
    } catch {
      throw new ServerError('The server could not be reached.', 0)
    }
    const answer = await saidBy(response)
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

  const exportPath = (uid: string): string => `${EXPORTS_PATH}/${encodeURIComponent(uid)}`

  return {
    async list() {
      return listFrom(await request('GET', EXPORTS_PATH))
    },
    async announce(file) {
      return exportFrom(
        await request(
          'POST',
          EXPORTS_PATH,
          JSON.stringify({
            uid: file.uid,
            name: file.name,
            content_type: file.contentType,
            byte_size: file.byteSize,
            duration: file.durationSec,
            lufs: file.lufs,
            peak: file.peakDb,
            piece: file.piece,
            made_on: file.madeOn,
          }),
        ),
      )
    },
    async sendSlice(uid, offset, bytes) {
      return exportFrom(await request('PUT', `${exportPath(uid)}/audio?offset=${offset}`, bytes))
    },
    async fetch(kept, heard) {
      let response: Response
      try {
        response = await fetchFile(kept.url, { credentials: 'same-origin' })
      } catch {
        throw new ServerError('The server could not be reached.', 0)
      }
      if (!response.ok) {
        const answer = await saidBy(response)
        const said = isRecord(answer) && typeof answer.error === 'string' ? answer.error : null
        throw new ServerError(said ?? `The server answered ${response.status}.`, response.status)
      }
      const type = response.headers.get('content-type') ?? 'application/octet-stream'
      const reader = response.body?.getReader()
      // No body to read a piece at a time: the whole of it, and nothing said meanwhile.
      if (!reader) return new Blob([await response.arrayBuffer()], { type })
      const pieces: Uint8Array<ArrayBuffer>[] = []
      let arrived = 0
      try {
        for (let next = await reader.read(); !next.done; next = await reader.read()) {
          pieces.push(next.value as Uint8Array<ArrayBuffer>)
          arrived += next.value.byteLength
          if (kept.byteSize > 0) heard?.(Math.min(1, arrived / kept.byteSize))
        }
      } catch {
        throw new ServerError('The file stopped arriving. Try again.', 0)
      }
      if (kept.byteSize > 0 && arrived !== kept.byteSize) throw new ServerError('The file stopped arriving. Try again.', 0)
      return new Blob(pieces, { type })
    },
    async remove(uid) {
      return listFrom(await request('DELETE', exportPath(uid)))
    },
  }
}
