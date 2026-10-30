// A file the app keeps is whole, or it is the one from before. It is written
// under another name beside its place, flushed to the disk, and moved over
// the file that was there. A crash, a full disk or a pulled plug in the middle
// leaves the old file and never half of the new one. Every file a module of
// desktop/ writes while the app runs goes through here
// (test/shell-holds.test.mjs fails one that does not). The bridge, which runs
// in the app and also by itself, writes its one file its own way
// (bridge/state.mjs): beside itself and moved over, with no flush.
//
// Nothing here knows Electron.

import { randomBytes } from 'node:crypto'
import { closeSync, fsyncSync, openSync, readFileSync, renameSync, rmSync, writeFileSync } from 'node:fs'
import { open, rename, rm } from 'node:fs/promises'
import { dirname } from 'node:path'

/** Only its owner reads it: what a kept file is written as unless it says otherwise. */
const OWNER_ONLY = 0o600

/**
 * What a disk that cannot be asked to flush answers (some network and
 * virtual ones). The write stands as it did before there was a flush; any
 * other answer, a full disk or one that fails, is the write's own failure.
 */
const CANNOT_FLUSH = new Set(['EINVAL', 'ENOTSUP', 'ENOSYS'])

/** The name a file is written under before it is put in place: beside it, and this write's alone. */
function besideOf(path) {
  return `${path}.${process.pid}.${randomBytes(4).toString('hex')}.tmp`
}

/**
 * Writes `data` as the whole of the file at `path`, and comes back when it
 * is there. The folder is the caller's to have made. Throws what the system
 * said when it cannot be written, with the file from before still whole and
 * nothing left beside it.
 *
 * @param {string} path
 * @param {string | Uint8Array} data
 * @param {{ mode?: number, beside?: string }} [options]  `beside` is the name it is written under first;
 *   a file a write that never ended left under that name is written over.
 */
export function writeWholeSync(path, data, { mode = OWNER_ONLY, beside = besideOf(path) } = {}) {
  try {
    const file = openSync(beside, 'w', mode)
    try {
      writeFileSync(file, data)
      try {
        fsyncSync(file)
      } catch (error) {
        if (!CANNOT_FLUSH.has(error?.code)) throw error
      }
    } finally {
      closeSync(file)
    }
    renameSync(beside, path)
  } catch (error) {
    try {
      rmSync(beside, { force: true })
    } catch {
      // Nowhere to have left half a file either.
    }
    throw error
  }
  flushFolderSync(dirname(path))
}

/** `writeWholeSync` for a file large enough that the app should not stand still while it is written. */
export async function writeWhole(path, data, { mode = OWNER_ONLY, beside = besideOf(path) } = {}) {
  try {
    const file = await open(beside, 'w', mode)
    try {
      await file.writeFile(data)
      try {
        await file.sync()
      } catch (error) {
        if (!CANNOT_FLUSH.has(error?.code)) throw error
      }
    } finally {
      await file.close()
    }
    await rename(beside, path)
  } catch (error) {
    await rm(beside, { force: true }).catch(() => {})
    throw error
  }
  flushFolderSync(dirname(path))
}

// The move is in the folder's own record, which is flushed apart from the
// file. Not every system lets a folder be opened for that, so a refusal is
// passed over: the file itself is already whole.
function flushFolderSync(folder) {
  let handle = null
  try {
    handle = openSync(folder, 'r')
    fsyncSync(handle)
  } catch {
    // Refused: nothing more to do.
  } finally {
    if (handle !== null) closeSync(handle)
  }
}

/**
 * A kept JSON file that is there and cannot be read as JSON is the person's
 * data all the same: one they wrote by hand with a slip in it, or one a
 * fault left behind. Before the app writes over it, it is moved aside as
 * `<file>.unread-<time>`, never removed. Answers the name it was moved to, or
 * null when nothing was moved: no file, an empty one, or one that reads.
 */
export function setAsideUnread(path, now = Date.now) {
  let text
  try {
    text = readFileSync(path, 'utf8')
  } catch {
    return null
  }
  if (text.trim() === '') return null
  try {
    JSON.parse(text)
    return null
  } catch {
    // Not JSON: moved aside below.
  }
  const aside = `${path}.unread-${now()}`
  try {
    renameSync(path, aside)
    return aside
  } catch {
    return null
  }
}

/**
 * Keeps `value` as the JSON file at `path`, whole, for its owner alone, with
 * a file that could not be read moved aside first. Throws when it cannot be
 * written.
 */
export function keepJsonSync(path, value, { space = 2, mode = OWNER_ONLY } = {}) {
  setAsideUnread(path)
  writeWholeSync(path, `${JSON.stringify(value, null, space)}\n`, { mode })
}
