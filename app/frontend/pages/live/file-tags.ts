// The colour tags a Mac keeps on a file, as the page has them.
//
// A person gives a file a tag in the Mac's file window (right click, a
// colour). The desktop app's shell reads the tags of the files it lists under
// Local (`desktop/file-tags.mjs`) and hands them over with each file; the
// page shows them on the file's row and can narrow the list to one colour.
//
// Read only: nothing here, and nothing in the shell, gives a file a tag,
// changes one or takes one off. A browser is told nothing of a file's tags,
// so there are none on the website.

/** The seven colours a tag can have, in the order the Mac lists them. */
export const TAG_COLOURS = ['red', 'orange', 'yellow', 'green', 'blue', 'purple', 'gray'] as const
export type TagColour = (typeof TAG_COLOURS)[number]

/** What each colour is called on a chip and in a row's title. */
export const TAG_COLOUR_LABELS: Record<TagColour, string> = {
  red: 'Red',
  orange: 'Orange',
  yellow: 'Yellow',
  green: 'Green',
  blue: 'Blue',
  purple: 'Purple',
  gray: 'Gray',
}

/** One tag of a file: what the person called it, and its colour where it has one. */
export interface FileTag {
  name: string
  colour: TagColour | null
}

/** The tags of each local sound that has any, by the sound's id. */
export type TagsById = ReadonlyMap<number, readonly FileTag[]>

export const NO_TAGS: TagsById = new Map()

const isColour = (value: unknown): value is TagColour => (TAG_COLOURS as readonly unknown[]).includes(value)

/** How many tags of one file the page takes: the shell hands over no more. */
const MAX_TAGS = 12

/** What the shell says a file's tags are, as far as it is tags: anything else in it is left out. */
export function fileTags(said: unknown): FileTag[] {
  if (!Array.isArray(said)) return []
  const tags: FileTag[] = []
  for (const entry of said) {
    const name = (entry as { name?: unknown } | null)?.name
    if (typeof name !== 'string' || name.trim() === '') continue
    const colour = (entry as { colour?: unknown }).colour
    tags.push({ name: name.trim().slice(0, 80), colour: isColour(colour) ? colour : null })
    if (tags.length >= MAX_TAGS) break
  }
  return tags
}

/** The colours among a file's tags, each once, in the order the tags were given. */
export function tagColours(tags: readonly FileTag[] | undefined): TagColour[] {
  const colours: TagColour[] = []
  for (const tag of tags ?? []) if (tag.colour && !colours.includes(tag.colour)) colours.push(tag.colour)
  return colours
}

/** How many dots a row shows: a file with more colours than that shows the ones given last. */
export const DOTS_SHOWN = 3

/** A dot of a row: a colour, or `none` for the one hollow dot of a file whose tags have no colour. */
export type TagDot = TagColour | 'none'

/** The dots a row shows for a file's tags: none for a file with no tags. */
export function tagDots(tags: readonly FileTag[] | undefined): TagDot[] {
  if (!tags || tags.length === 0) return []
  const colours = tagColours(tags)
  return colours.length === 0 ? ['none'] : colours.slice(-DOTS_SHOWN)
}

/** A file's tags in words, for a row's title: `Red, Keepers`. */
export function tagsLine(tags: readonly FileTag[] | undefined): string {
  return (tags ?? []).map((tag) => tag.name).join(', ')
}

/** How many tags the info view names of one file, and how much of a long name. */
const NAMED_IN_INFO = 4
const NAME_IN_INFO = 24

/** A file's tags in words where room is short, as the info view has it: the first few, a long name cut, and how many more. */
export function tagsInShort(tags: readonly FileTag[] | undefined): string {
  const all = tags ?? []
  const named = all.slice(0, NAMED_IN_INFO).map((tag) => (tag.name.length > NAME_IN_INFO ? `${tag.name.slice(0, NAME_IN_INFO - 1).trimEnd()}…` : tag.name))
  const more = all.length - named.length
  return more > 0 ? `${named.join(', ')} and ${more} more` : named.join(', ')
}

/** True when one of the tags has the colour. */
export function hasColour(tags: readonly FileTag[] | undefined, colour: TagColour): boolean {
  return (tags ?? []).some((tag) => tag.colour === colour)
}

/**
 * True when one of the tags answers to `word`: its colour, or its name,
 * whatever the case. `red` finds a red tag the person called Keepers, and
 * `keepers` finds it too.
 */
export function hasTag(tags: readonly FileTag[] | undefined, word: string): boolean {
  const wanted = word.trim().toLowerCase()
  if (wanted === '') return false
  return (tags ?? []).some((tag) => tag.colour === wanted || tag.name.toLowerCase() === wanted)
}

/** The colours any of the sounds has, in the Mac's order, each with how many of `ids` have it. */
export function coloursAmong(tags: TagsById, ids: Iterable<number>): { colour: TagColour; count: number }[] {
  const counts = new Map<TagColour, number>()
  for (const id of ids) for (const colour of tagColours(tags.get(id))) counts.set(colour, (counts.get(colour) ?? 0) + 1)
  return TAG_COLOURS.filter((colour) => counts.has(colour)).map((colour) => ({ colour, count: counts.get(colour) as number }))
}

/** The tags of the listed files by sound id: `ids` gives each file's key its sound. Files with no tags are left out. */
export function tagsBySound(files: Iterable<{ key: string; tags?: unknown }>, ids: ReadonlyMap<string, number>): Map<number, FileTag[]> {
  const byId = new Map<number, FileTag[]>()
  for (const file of files) {
    const id = ids.get(file.key)
    if (id === undefined || file.tags === undefined) continue
    const tags = fileTags(file.tags)
    if (tags.length > 0) byId.set(id, tags)
  }
  return byId
}

/** True when two maps give the same sounds the same tags. */
export function sameTags(a: TagsById, b: TagsById): boolean {
  if (a.size !== b.size) return false
  for (const [id, tags] of a) {
    const other = b.get(id)
    if (!other || other.length !== tags.length) return false
    for (let at = 0; at < tags.length; at += 1) if (tags[at].name !== other[at].name || tags[at].colour !== other[at].colour) return false
  }
  return true
}
