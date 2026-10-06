// Walk: a sound caught on a phone that is a remote, carried to the main
// station as a file in parts.
//
//   the phone                           the main station
//   microphone ─→ one small file ─→ parts of text ─→ put together ─→ decoded ─→ a take
//                 (as the browser         (each a call of
//                  records it)             `take_catch`)
//
// The stations' line carries text, a message of up to 4 MB, and keeps
// nothing. So the file goes as base64 in parts far smaller than that, each
// the call of a tool like any press on a remote, and the main station puts
// them together. No server stores the sound and no stream is opened.
//
// Data only, so both sides and their tests import it.

/** The longest catch, in seconds: the recorder stops by itself there. */
export const WALK_MAX_SEC = 30
/** The largest file a catch may be, in bytes. */
export const WALK_MAX_BYTES = 3 * 1024 * 1024
/** How much of the file one part carries, in bytes: 90 KB, 120,000 characters of base64. */
export const WALK_PART_BYTES = 90_000
/** The most parts a catch can come in. */
export const WALK_MAX_PARTS = Math.ceil(WALK_MAX_BYTES / WALK_PART_BYTES)
/** How long the main station keeps the parts of a catch whose rest has not come, in milliseconds. */
export const WALK_PART_LIFE_MS = 60_000
/** The most catches the main station puts together at once. */
export const WALK_OPEN_MAX = 4
/** What a catch's id looks like. */
export const WALK_ID = /^[A-Za-z0-9_-]{1,64}$/
/** The longest name a catch may bring. */
export const WALK_NAME_MAX = 40

const CHARS = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/'
const VALUES = new Int16Array(128).fill(-1)
for (let index = 0; index < CHARS.length; index += 1) VALUES[CHARS.charCodeAt(index)] = index

/** Bytes as base64 text. */
export function toBase64(bytes: Uint8Array): string {
  let out = ''
  for (let at = 0; at < bytes.length; at += 3) {
    const a = bytes[at]!
    const b = bytes[at + 1]
    const c = bytes[at + 2]
    out += CHARS[a >> 2]! + CHARS[((a & 3) << 4) | ((b ?? 0) >> 4)]!
    out += b === undefined ? '==' : CHARS[((b & 15) << 2) | ((c ?? 0) >> 6)]! + (c === undefined ? '=' : CHARS[c & 63]!)
  }
  return out
}

/** The bytes base64 text stands for; null for text that is not base64. */
export function fromBase64(text: string): Uint8Array | null {
  if (text.length % 4 !== 0) return null
  const padding = text.endsWith('==') ? 2 : text.endsWith('=') ? 1 : 0
  const out = new Uint8Array((text.length / 4) * 3 - padding)
  let at = 0
  for (let index = 0; index < text.length; index += 4) {
    let word = 0
    for (let each = 0; each < 4; each += 1) {
      const code = text.charCodeAt(index + each)
      const padded = index + each >= text.length - padding
      const value = padded ? 0 : code < 128 ? VALUES[code]! : -1
      if (value < 0 || (padded && code !== 61)) return null
      word = (word << 6) | value
    }
    if (at < out.length) out[at++] = (word >> 16) & 255
    if (at < out.length) out[at++] = (word >> 8) & 255
    if (at < out.length) out[at++] = word & 255
  }
  return out
}

/** One part of a catch, as `take_catch` is called with it. */
export interface WalkPart {
  /** Names the catch its parts belong to. */
  catchId: string
  /** Which part this is, from 1, and how many there are. */
  part: number
  parts: number
  /** This part of the file, as base64. */
  data: string
  /** The kind of file the phone recorded, as its recorder said: `audio/webm;codecs=opus`, `audio/mp4`. */
  mime?: string
  /** What the take is to be called. */
  name?: string
  /** Lay it as a stroke at the playhead as well. */
  autoPlace?: boolean
}

/** A file as the parts that carry it. */
export function walkParts(bytes: Uint8Array, about: Pick<WalkPart, 'catchId' | 'mime' | 'name' | 'autoPlace'>): WalkPart[] {
  const parts = Math.max(1, Math.ceil(bytes.length / WALK_PART_BYTES))
  return Array.from({ length: parts }, (_, index) => ({
    ...about,
    part: index + 1,
    parts,
    data: toBase64(bytes.subarray(index * WALK_PART_BYTES, (index + 1) * WALK_PART_BYTES)),
  }))
}

/** What taking a part came to. */
export type WalkTaken =
  | { state: 'waiting'; have: number; of: number }
  | { state: 'whole'; bytes: Uint8Array; mime: string; name: string | null; autoPlace: boolean }
  | { state: 'refused'; reason: string }

interface Open {
  parts: (Uint8Array | null)[]
  bytes: number
  at: number
}

const megabytes = (bytes: number) => `${(bytes / (1024 * 1024)).toFixed(1)} MB`

/**
 * The main station's side: takes the parts of catches as they come, in any
 * order, and hands a catch over whole when its last part is in. Parts whose
 * rest never comes are let go after a minute.
 */
export class WalkInbox {
  private readonly open = new Map<string, Open>()

  take(part: WalkPart, now: number): WalkTaken {
    const refuse = (reason: string): WalkTaken => {
      this.open.delete(part.catchId)
      return { state: 'refused', reason }
    }
    for (const [id, held] of this.open) if (now - held.at > WALK_PART_LIFE_MS) this.open.delete(id)
    if (!WALK_ID.test(part.catchId)) return { state: 'refused', reason: 'A catch is named by letters, digits, - and _, 64 at most.' }
    if (!Number.isInteger(part.parts) || part.parts < 1 || part.parts > WALK_MAX_PARTS) return refuse(`A catch comes in 1 to ${WALK_MAX_PARTS} parts.`)
    if (!Number.isInteger(part.part) || part.part < 1 || part.part > part.parts) return refuse(`Part ${part.part} is not one of ${part.parts}.`)
    const bytes = fromBase64(part.data)
    if (!bytes || bytes.length === 0) return refuse('A part of the catch was not readable, so the catch was let go. Catch it again.')
    if (bytes.length > WALK_PART_BYTES) return refuse(`A part carries at most ${WALK_PART_BYTES} bytes.`)
    let held = this.open.get(part.catchId)
    if (!held) {
      if (this.open.size >= WALK_OPEN_MAX) return { state: 'refused', reason: `The main station is still putting ${WALK_OPEN_MAX} other catches together. Try again in a moment.` }
      held = { parts: Array.from({ length: part.parts }, () => null), bytes: 0, at: now }
      this.open.set(part.catchId, held)
    }
    if (held.parts.length !== part.parts) return refuse('The parts of this catch do not agree on how many there are, so it was let go. Catch it again.')
    if (!held.parts[part.part - 1]) held.bytes += bytes.length
    held.parts[part.part - 1] = bytes
    held.at = now
    if (held.bytes > WALK_MAX_BYTES) return refuse(`A catch is at most ${megabytes(WALK_MAX_BYTES)}, and this one is larger. It was let go.`)
    const have = held.parts.filter(Boolean).length
    if (have < part.parts) return { state: 'waiting', have, of: part.parts }
    this.open.delete(part.catchId)
    const whole = new Uint8Array(held.bytes)
    let at = 0
    for (const each of held.parts) {
      whole.set(each!, at)
      at += each!.length
    }
    const name = typeof part.name === 'string' ? part.name.replace(/\s+/g, ' ').trim().slice(0, WALK_NAME_MAX) : ''
    return { state: 'whole', bytes: whole, mime: typeof part.mime === 'string' ? part.mime : '', name: name === '' ? null : name, autoPlace: part.autoPlace === true }
  }

  /** How many catches are being put together. */
  get waiting(): number {
    return this.open.size
  }
}

/** A catch's length as the phone shows it: `0:07`. */
export function walkClock(seconds: number): string {
  const whole = Math.max(0, Math.floor(seconds))
  return `${Math.floor(whole / 60)}:${String(whole % 60).padStart(2, '0')}`
}
