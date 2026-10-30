// The colour tags a Mac keeps on a file, read for the folders under Local.
//
// A person tags a file in the Mac's file window (right click, a colour), and the Mac
// keeps the tags on the file itself, in an extended attribute: a binary
// property list holding one string for each tag, the tag's name and, after a
// line feed, the number of its colour (`Red\n6`). A tag with no colour has
// the number 0 or none.
//
// Read only. Nothing here writes an attribute, and the app has no way to
// give, change or take off a tag: that stays the file window's.
//
// Node reads no extended attributes, so the Mac's own `xattr` does, which is
// on every Mac. It is asked for one file at a time, since its answer for
// several files at once puts the files' names among the bytes, and a name can
// hold anything; one shell runs it over a batch of files, so a folder of a
// thousand files is ten child processes of the app's and not a thousand.
//
// On anything but a Mac there are no such tags, and nothing is run.

import { execFile } from 'node:child_process'

/** The attribute the Mac keeps a file's tags in. */
export const TAGS_ATTRIBUTE = 'com.apple.metadata:_kMDItemUserTags'

/** The Mac's colours by their number in a tag; 0 is a tag with no colour. */
export const TAG_COLOURS = [null, 'gray', 'green', 'purple', 'blue', 'yellow', 'red', 'orange']

/** How many tags of one file are read: the file window shows three dots and a person gives a file a handful. */
export const MAX_TAGS = 12
/** How long a tag's name may be when it is handed to the page. */
const MAX_TAG_NAME = 80
/** How many files one shell is asked about. */
const BATCH_FILES = 100
/** How many bytes of paths one shell is handed: well under what a Mac lets a command line be. */
const BATCH_BYTES = 96 * 1024
/** How long one batch may take before it is given up. */
const BATCH_TIMEOUT_MS = 30_000

// The property list ----------------------------------------------------------------

/** A whole number of `size` bytes at `at`, or -1 when it is not within the bytes or too large to count with. */
function numberAt(bytes, at, size) {
  if (size < 1 || size > 8 || at < 0 || at + size > bytes.length) return -1
  let value = 0
  for (let i = 0; i < size; i += 1) value = value * 256 + bytes[at + i]
  return Number.isSafeInteger(value) ? value : -1
}

/**
 * How many things an object holds, and where they start: the count is in the
 * marker's low half, or, when that is 15, in a whole number that follows it.
 */
function countAt(bytes, at) {
  const low = bytes[at] & 0x0f
  if (low !== 0x0f) return { count: low, from: at + 1 }
  const marker = bytes[at + 1]
  if (marker === undefined || marker >> 4 !== 0x1) return null
  const size = 1 << (marker & 0x0f)
  const count = numberAt(bytes, at + 2, size)
  return count < 0 ? null : { count, from: at + 2 + size }
}

/**
 * The strings in a binary property list that is a list of strings, which is
 * what the Mac writes for a file's tags. Null for anything else: bytes
 * that are no property list, one cut short, or one that holds other things.
 *
 * @param {Uint8Array} bytes
 * @returns {string[] | null}
 */
export function plistStrings(bytes) {
  const data = Buffer.isBuffer(bytes) ? bytes : Buffer.from(bytes ?? [])
  // Eight bytes say what it is, 32 at the end say where things are.
  if (data.length < 40 || data.latin1Slice(0, 6) !== 'bplist') return null
  const trailer = data.length - 32
  const offsetSize = data[trailer + 6]
  const refSize = data[trailer + 7]
  const objects = numberAt(data, trailer + 8, 8)
  const top = numberAt(data, trailer + 16, 8)
  const table = numberAt(data, trailer + 24, 8)
  if (objects < 1 || top < 0 || top >= objects || table < 8) return null
  if (table + objects * offsetSize > trailer) return null

  const objectAt = (index) => {
    if (index < 0 || index >= objects) return -1
    const at = numberAt(data, table + index * offsetSize, offsetSize)
    return at >= 8 && at < table ? at : -1
  }

  const list = objectAt(top)
  if (list < 0 || data[list] >> 4 !== 0xa) return null
  const refs = countAt(data, list)
  if (!refs || refs.from + refs.count * refSize > table) return null

  const strings = []
  for (let i = 0; i < refs.count; i += 1) {
    const at = objectAt(numberAt(data, refs.from + i * refSize, refSize))
    if (at < 0) return null
    const kind = data[at] >> 4
    const length = countAt(data, at)
    if (!length) return null
    // 5 is a string in ASCII, 6 one in UTF-16 with the high byte first, 7 one in UTF-8.
    if (kind === 0x5 || kind === 0x7) {
      if (length.from + length.count > table) return null
      strings.push(data.toString(kind === 0x5 ? 'latin1' : 'utf8', length.from, length.from + length.count))
    } else if (kind === 0x6) {
      const end = length.from + length.count * 2
      if (end > table) return null
      // Node reads UTF-16 with the low byte first, so the pairs are turned round.
      strings.push(Buffer.from(data.subarray(length.from, end)).swap16().toString('utf16le'))
    } else {
      return null
    }
  }
  return strings
}

// The tags -------------------------------------------------------------------------

/**
 * The tags the Mac's strings stand for, in the order they were given: each with
 * its name and its colour, null for a tag that has none. A name is one line
 * and not endless; a tag said twice is one tag.
 *
 * @param {readonly string[]} strings
 * @returns {{ name: string, colour: string | null }[]}
 */
export function tagsOf(strings) {
  const tags = []
  const seen = new Set()
  for (const entry of strings ?? []) {
    if (typeof entry !== 'string') continue
    const cut = entry.indexOf('\n')
    const name = (cut < 0 ? entry : entry.slice(0, cut))
      // eslint-disable-next-line no-control-regex
      .replace(/[\u0000-\u001f\u007f]/g, ' ')
      .trim()
      .slice(0, MAX_TAG_NAME)
    if (!name) continue
    const number = cut < 0 ? 0 : Number.parseInt(entry.slice(cut + 1), 10)
    const colour = TAG_COLOURS[number] ?? null
    const key = `${name}\n${colour ?? ''}`
    if (seen.has(key)) continue
    seen.add(key)
    tags.push({ name, colour })
    if (tags.length >= MAX_TAGS) break
  }
  return tags
}

/** The tags in what `xattr -px` prints for one file: bytes in hex, spaced and over several lines. Nothing printed is no tags. */
export function tagsInHex(printed) {
  const hex = String(printed ?? '').replace(/\s+/g, '')
  if (!hex || hex.length % 2 !== 0 || /[^0-9a-f]/i.test(hex)) return []
  return tagsOf(plistStrings(Buffer.from(hex, 'hex')) ?? [])
}

// Asking the Mac -------------------------------------------------------------------

/** What stands before each file's answer in a batch: no hex is spelled with it. */
const MARK = '|'
/** What is printed for a file that is not there: no hex is spelled with it either. */
const GONE = '!'

/**
 * For each of its arguments: the mark, then the attribute in hex. `$0` is
 * `xattr` itself, and with none there the shell fails, so that no `xattr` is
 * not taken for no tags. A file with no tags makes `xattr` complain and
 * print nothing, which is the answer wanted; a file that is not there (a
 * drive taken out while its files were asked about) is said to be gone, so
 * that it is not taken for a file with no tags. The last word keeps a
 * complaint from being the shell's own failure.
 */
const SCRIPT = `[ -x "$0" ] || exit 3; for file do printf '${MARK}'; if [ -e "$file" ]; then "$0" -px ${TAGS_ATTRIBUTE} "$file" 2>/dev/null; else printf '${GONE}'; fi; done; true`

/** The paths in batches a shell can be handed. */
function batchesOf(paths) {
  const batches = []
  let batch = []
  let bytes = 0
  for (const path of paths) {
    const size = Buffer.byteLength(path) + 1
    if (batch.length > 0 && (batch.length >= BATCH_FILES || bytes + size > BATCH_BYTES)) {
      batches.push(batch)
      batch = []
      bytes = 0
    }
    batch.push(path)
    bytes += size
  }
  if (batch.length > 0) batches.push(batch)
  return batches
}

/**
 * The tags of each of `paths`, in their order: a list for every path, empty
 * for a file with no tags and a file the Mac will not let be read.
 *
 * Null instead of a list for a file that is not there, and for every file of
 * a batch when the Mac could not be asked at all (no `xattr` where it is
 * looked for, a shell that would not start, a batch that took too long): the
 * caller then knows nothing of those files, which is not the same as knowing
 * they have no tags.
 *
 * @param {readonly string[]} paths  Whole paths.
 * @param {object} [options]
 * @param {string} [options.xattr]  Where `xattr` is.
 * @param {string} [options.shell]  The shell that runs it over a batch.
 * @param {typeof execFile} [options.run]  For a test to stand in for.
 * @returns {Promise<({ name: string, colour: string | null }[] | null)[]>}
 */
export async function fileTagsOf(paths, { xattr = '/usr/bin/xattr', shell = '/bin/sh', run = execFile } = {}) {
  const answers = []
  for (const batch of batchesOf(paths)) {
    const printed = await new Promise((done) => {
      try {
        run(
          shell,
          ['-c', SCRIPT, xattr, ...batch],
          { timeout: BATCH_TIMEOUT_MS, maxBuffer: 16 * 1024 * 1024, windowsHide: true },
          (error, stdout) => done(error ? null : String(stdout ?? '')),
        )
      } catch {
        done(null)
      }
    })
    // One piece before the first mark, which is empty, and one for each file after it.
    const pieces = printed === null ? null : printed.split(MARK).slice(1)
    if (!pieces || pieces.length !== batch.length) {
      for (let i = 0; i < batch.length; i += 1) answers.push(null)
      continue
    }
    for (const piece of pieces) answers.push(piece.trim() === GONE ? null : tagsInHex(piece))
  }
  return answers
}

/** True where files carry such tags: on a Mac. */
export function readsFileTags(platform = process.platform) {
  return platform === 'darwin'
}
