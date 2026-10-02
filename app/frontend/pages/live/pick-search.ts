// Searching a picker: the effect picker, the instrument and preset picker and
// the browser's lists all match the same way, so a word finds the same things
// wherever it is typed.

/** The words of a query, lower case; an empty query has none and matches everything. */
export function queryWords(query: string): string[] {
  return query.toLowerCase().split(/\s+/).filter(Boolean)
}

/** A stretch of a name a query word was found in: [start, end), for drawing it in the accent. */
export type MatchRange = readonly [start: number, end: number]

/** Where the query's words are found in a text, in order and without overlaps. */
export function matchRanges(text: string, query: string): MatchRange[] {
  const lower = text.toLowerCase()
  const found: [number, number][] = []
  for (const word of queryWords(query)) {
    const at = lower.indexOf(word)
    if (at >= 0) found.push([at, at + word.length])
  }
  found.sort((a, b) => a[0] - b[0])
  const merged: [number, number][] = []
  for (const range of found) {
    const last = merged[merged.length - 1]
    if (last && range[0] <= last[1]) last[1] = Math.max(last[1], range[1])
    else merged.push([...range])
  }
  return merged
}

/** What a row can be found by: its name first, then whatever else describes it. */
export interface Searchable {
  name: string
  /** Kind, maker, the instrument a preset belongs to, control names: found, but ranked under a name. */
  more?: readonly string[]
}

/**
 * How well a row answers a query, or null when it does not: 0 when every word
 * is in the name and the name starts with the first, 1 when every word is in
 * the name, 2 when some word is only in the rest. An empty query scores 0.
 */
export function searchScore(row: Searchable, query: string): 0 | 1 | 2 | null {
  const words = queryWords(query)
  if (words.length === 0) return 0
  const name = row.name.toLowerCase()
  const more = (row.more ?? []).join(' \u0000 ').toLowerCase()
  let inName = true
  for (const word of words) {
    if (name.includes(word)) continue
    if (!more.includes(word)) return null
    inName = false
  }
  if (!inName) return 2
  return name.startsWith(words[0]) ? 0 : 1
}

/** The rows a query finds, best first; rows that score alike keep their order. */
export function searchRows<T extends Searchable>(rows: readonly T[], query: string): T[] {
  return rows
    .map((row, index) => ({ row, index, score: searchScore(row, query) }))
    .filter((entry): entry is { row: T; index: number; score: 0 | 1 | 2 } => entry.score !== null)
    .sort((a, b) => a.score - b.score || a.index - b.index)
    .map((entry) => entry.row)
}
