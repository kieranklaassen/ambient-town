// Recorded takes as samples: each gets a sample id and a `take:` url, so the
// browser lists it, the field paints with it and saved work can name it like
// any other sample. Nothing is fetched for one: its audio is read from the
// take store (see take-store.ts). This module is data only, so anything may
// import it.

/**
 * Sample ids from this up to `TAKE_SAMPLE_ID_END` are takes: the base plus
 * the take's number, which counts up from one and is never used twice.
 * Server samples count up from one, local files count down from minus one,
 * factory sounds start at a thousand million and made sounds at two (ending
 * where takes begin, see made-sounds.ts), and the variants of a factory sound
 * that strokes play are far above all of them (factory-sounds.ts), so the six
 * never meet.
 */
export const TAKE_SAMPLE_ID_BASE = 3_000_000_000
/** One past the last id a take can have. */
export const TAKE_SAMPLE_ID_END = 4_000_000_000

/** A take's url: nothing is fetched, the audio is read from the take store. */
export const TAKE_URL_SCHEME = 'take:'

export function takeSampleId(number: number): number {
  return TAKE_SAMPLE_ID_BASE + number
}

/** A take's number, or null for any other sample. */
export function takeNumber(sampleId: number): number | null {
  const number = sampleId - TAKE_SAMPLE_ID_BASE
  return Number.isInteger(number) && number >= 1 && sampleId < TAKE_SAMPLE_ID_END ? number : null
}

export function isTakeSampleId(sampleId: number): boolean {
  return takeNumber(sampleId) !== null
}

export function takeUrl(sampleId: number): string {
  return `${TAKE_URL_SCHEME}${takeNumber(sampleId) ?? 0}`
}

export function isTakeUrl(url: string): boolean {
  return url.startsWith(TAKE_URL_SCHEME)
}

/** The sample id a `take:` url names, or null when it names none. */
export function takeSampleIdFromUrl(url: string): number | null {
  if (!isTakeUrl(url)) return null
  const text = url.slice(TAKE_URL_SCHEME.length)
  if (!/^[1-9]\d*$/.test(text)) return null
  const number = Number(text)
  return Number.isSafeInteger(number) ? takeSampleId(number) : null
}

export function takeName(sampleId: number): string {
  return `Take ${takeNumber(sampleId) ?? '?'}`
}

/** The id for the next take: one past every take id in use. */
export function nextTakeSampleId(inUse: Iterable<number>): number {
  let highest = 0
  for (const sampleId of inUse) highest = Math.max(highest, takeNumber(sampleId) ?? 0)
  return takeSampleId(highest + 1)
}
