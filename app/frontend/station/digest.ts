// The piece as two stations compare it and as one sends it to another.
//
// The main station's plug-ins keep what they hold besides their knobs to
// themselves: it can run to megabytes, and a remote hosts no plug-in. So the
// piece goes on the line without it, as the browser's own save leaves it out
// when it does not fit (`arrangement-storage.ts`), and the digest is taken of
// the same form on both sides.
//
// The digest is of a text written here, not of the document's own serialized
// form. That form is the same on every station only as far as the library's
// orderings are, and one of them is not: clips that start together are sorted
// by the language of the device, which puts `B` before or after `a` as the
// language has it. Here every order is by the code units of the text, the
// same wherever it runs.

import { normaliseScore, type Clip, type Score } from '@kieranklaassen/live-mix'

/** By the code units of the two texts, whatever the language of the device. */
function byCodeUnit(a: string, b: string): number {
  return a < b ? -1 : a > b ? 1 : 0
}

/** Clips by where they start, and those that start together by id. */
function inOrder(clips: readonly Clip[]): Clip[] {
  return [...clips].sort((a, b) => a.startSec - b.startSec || byCodeUnit(a.id, b.id))
}

/** A device as a score declares it: the one thing with a `deviceId`. */
function isDevice(value: Record<string, unknown>): boolean {
  return typeof value.deviceId === 'string'
}

/** The value without what its hosted plug-ins hold besides their knobs. */
function withoutPluginStates(value: unknown): unknown {
  if (Array.isArray(value)) return value.map(withoutPluginStates)
  if (typeof value !== 'object' || value === null) return value
  const device = isDevice(value as Record<string, unknown>)
  return Object.fromEntries(
    Object.entries(value)
      .filter(([key]) => !(device && key === 'state'))
      .map(([key, inner]) => [key, withoutPluginStates(inner)]),
  )
}

/**
 * The piece as it goes to a remote: every field in the document's own order
 * and nothing a plug-in holds. A remote opens it with `parseScore`.
 */
export function pieceForLine(score: Score): unknown {
  return withoutPluginStates(normaliseScore(score))
}

/** JSON with every object's keys in code-unit order, and no plug-in's state. */
function write(value: unknown): string {
  if (Array.isArray(value)) return `[${value.map(write).join(',')}]`
  if (typeof value !== 'object' || value === null) return JSON.stringify(value) ?? 'null'
  const record = value as Record<string, unknown>
  const device = isDevice(record)
  const parts: string[] = []
  for (const key of Object.keys(record).sort(byCodeUnit)) {
    if (record[key] === undefined || (device && key === 'state')) continue
    parts.push(`${JSON.stringify(key)}:${write(record[key])}`)
  }
  return `{${parts.join(',')}}`
}

/**
 * The text the digest is of: the same for the same piece on every station,
 * whatever order its objects were put together in and whatever the language
 * of the device.
 */
function canonicalPiece(score: Score): string {
  const normal = normaliseScore(score)
  return write({
    ...normal,
    tracks: normal.tracks.map((track) => (track.kind === 'audio' ? { ...track, clips: inOrder(track.clips) } : track)),
    elementTracks: normal.elementTracks.map((track) => ({ ...track, clips: inOrder(track.clips) })),
  })
}

/**
 * A 53-bit hash of a text, as a number a script can hold exactly: two 32-bit
 * halves stirred together, the low 21 bits of one above all of the other.
 */
function hash53(text: string): number {
  let high = 0xdeadbeef
  let low = 0x41c6ce57
  for (let index = 0; index < text.length; index += 1) {
    const unit = text.charCodeAt(index)
    high = Math.imul(high ^ unit, 2654435761)
    low = Math.imul(low ^ unit, 1597334677)
  }
  high = Math.imul(high ^ (high >>> 16), 2246822507) ^ Math.imul(low ^ (low >>> 13), 3266489909)
  low = Math.imul(low ^ (low >>> 16), 2246822507) ^ Math.imul(high ^ (high >>> 13), 3266489909)
  return 4294967296 * (2097151 & low) + (high >>> 0)
}

/**
 * What two stations compare to know they hold the same piece: short enough to
 * ride on every answer to a beat. Two pieces that differ give the same one
 * once in some thousand million million times.
 */
export function pieceDigest(score: Score): string {
  return hash53(canonicalPiece(score)).toString(36)
}
