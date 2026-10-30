// Session files on this machine: what the page's Save, Save As and Open come
// to in the desktop app. A session is one `.ambient` file the person picks a
// place for (the page packs and reads it, `app/frontend/pages/live/session-file.ts`);
// this writes the bytes there, reads them back, and remembers the places.
//
// The page never names a place by itself. A path is one the person picked in
// a dialog, or one the system handed the app when they opened a file with it;
// those are kept in a short list in the app's own folder, so the next Save
// goes over the same file with no dialog, on the next launch too, and the
// File menu can list what was open lately. Any other path is refused.
//
// Nothing here knows Electron: the dialogs are handed in, so the same class
// runs in a test with answers of the test's own.

import { existsSync, mkdirSync, readFileSync } from 'node:fs'
import { readFile } from 'node:fs/promises'
import { basename, dirname, join, resolve } from 'node:path'

import { keepJsonSync, writeWhole } from './whole-file.mjs'

/** What a session file's name ends in, without the dot. */
export const SESSION_EXTENSION = 'ambient'
/** What kind of file it is, as the dialogs name it. */
export const SESSION_KIND = 'Ambient Town session'
/** The list of places, in the app's own folder. */
export const RECENT_LIST = 'recent-sessions.json'
/** How many places the list keeps. */
export const RECENT_LENGTH = 12

const SUFFIX = `.${SESSION_EXTENSION}`
const isSessionPath = (path) => typeof path === 'string' && path.toLowerCase().endsWith(SUFFIX)

/** `Rain study`: what the session in `/…/Rain study.ambient` is called. */
export function sessionNameOf(path) {
  const base = basename(path)
  return (isSessionPath(base) ? base.slice(0, -SUFFIX.length) : base).trim() || 'Untitled'
}

/** `Rain study.ambient`: the file a session of this name is first offered as, with nothing in it a file system refuses. */
export function sessionFileName(name) {
  const stem = String(name ?? '')
    .replace(/[\\/:*?"<>|\u0000-\u001f]/g, ' ')
    .replace(/\s+/g, ' ')
    .replace(/^[ .]+|[ .]+$/g, '')
  return `${stem || 'Untitled'}${SUFFIX}`
}

/** Why a file could not be written or read, in words for the person. */
function reason(error) {
  switch (error?.code) {
    case 'EACCES':
    case 'EPERM':
      return 'the system does not allow it there'
    case 'ENOSPC':
      return 'the disk is full'
    case 'ENOENT':
      return 'it is no longer there'
    case 'EROFS':
      return 'that disk cannot be written to'
    case 'EISDIR':
      return 'a folder has that name'
    default:
      return error instanceof Error ? error.message : String(error)
  }
}

export class SessionFiles {
  /** The saves that are being written, each until it has ended. */
  #writing = new Set()

  /**
   * @param {object} options
   * @param {string} options.dir  The app's own folder: the list of places is kept there.
   * @param {() => string} options.documents  Where a first Save starts: the person's documents.
   * @param {{ save(defaultPath: string): Promise<string | null>, open(defaultPath: string): Promise<string | null> }} options.dialogs
   *   The system's dialogs: each answers with the path picked, or null when the person cancels.
   * @param {(recent: { path: string, name: string }[]) => void} [options.onChange]  The list changed.
   */
  constructor({ dir, documents, dialogs, onChange }) {
    this.listFile = join(dir, RECENT_LIST)
    this.documents = documents
    this.dialogs = dialogs
    this.onChange = onChange ?? (() => {})
    /** Every place the person has picked, latest first. */
    this.places = this.#read()
    /** How many saves have been written: each is written under a name of its own before it is put in place. */
    this.writes = 0
  }

  #read() {
    try {
      const kept = JSON.parse(readFileSync(this.listFile, 'utf8'))
      return Array.isArray(kept) ? kept.filter(isSessionPath).slice(0, RECENT_LENGTH) : []
    } catch {
      // No list yet, or one that cannot be read: nothing was open lately.
      return []
    }
  }

  /** Puts a place at the head of the list and writes the list down. */
  #remember(path) {
    this.places = [path, ...this.places.filter((place) => place !== path)].slice(0, RECENT_LENGTH)
    try {
      mkdirSync(dirname(this.listFile), { recursive: true })
      // Where somebody keeps their sessions: for them alone to read, as the sign-in beside it is.
      keepJsonSync(this.listFile, this.places)
    } catch {
      // Not written down: the place holds until the app closes.
    }
    this.onChange(this.recent())
  }

  /** The files saved or opened lately that are still there, latest first. */
  recent() {
    return this.places.filter((path) => existsSync(path)).map((path) => ({ path, name: sessionNameOf(path) }))
  }

  /**
   * A file the system handed the app (opened from the file browser, dropped
   * on its icon): the person picked it there. False for anything that is not
   * a session file.
   */
  allow(path) {
    if (!isSessionPath(path)) return false
    const place = resolve(path)
    if (!this.places.includes(place)) this.#remember(place)
    return true
  }

  /** Where a dialog starts: beside the file used last, else in the person's documents. */
  #start() {
    const last = this.places.find((place) => existsSync(dirname(place)))
    return last ? dirname(last) : this.documents()
  }

  /** How many saves are being written right now. */
  get writing() {
    return this.#writing.size
  }

  /** Ends when every save that is being written has ended, whichever way: the app waits for it before it goes. */
  async written() {
    await Promise.allSettled([...this.#writing])
  }

  /**
   * Writes a session file: over the file at `path` when that is one of the
   * person's places, else where they pick in the Save dialog, which starts on
   * `name`. Answers with the file's path and the session's name (the file's),
   * `{ error }` saying why it could not be written, or null when they cancel.
   */
  async save({ path, name, bytes } = {}) {
    if (!(bytes instanceof Uint8Array)) return { error: 'There was nothing to write.' }
    let place = typeof path === 'string' && this.places.includes(path) ? path : null
    if (place === null) {
      // Save As starts beside the session's own file, under its own name.
      const picked = await this.dialogs.save(join(this.#start(), sessionFileName(name)))
      if (!picked) return null
      place = resolve(isSessionPath(picked) ? picked : `${picked}${SUFFIX}`)
    }
    // Whole or not at all: written beside the file first, then put in its place. The name it is
    // written under is short, since the file's own may be as long as a disk takes, and this
    // save's alone, so two saves of one file that are out together do not write into each other.
    this.writes += 1
    const beside = join(dirname(place), `.${basename(place).slice(0, 40)}.${process.pid}-${this.writes}.saving`)
    // Flushed before it takes the file's place: a session holds recordings nothing can make again.
    const writing = writeWhole(place, bytes, { beside, mode: 0o666 })
    this.#writing.add(writing)
    try {
      await writing
    } catch (error) {
      return { error: `“${basename(place)}” could not be written: ${reason(error)}.` }
    } finally {
      this.#writing.delete(writing)
    }
    this.#remember(place)
    return { path: place, name: sessionNameOf(place) }
  }

  /**
   * Reads a session file: the one at `path` when that is one of the person's
   * places, else the one they pick in the Open dialog. Answers with its path,
   * the session's name and its bytes, `{ error }`, or null when they cancel.
   */
  async open(path) {
    // A place is kept resolved, and a path handed over is not always (a relative
    // one from the command line, say): it is the same place either way.
    const asked = typeof path === 'string' ? resolve(path) : null
    let place
    if (path === undefined || path === null) {
      const picked = await this.dialogs.open(this.#start())
      if (!picked) return null
      place = resolve(picked)
    } else if (asked !== null && this.places.includes(asked)) {
      place = asked
    } else {
      return { error: 'The app opens a file you pick, or one you had open before. Use Open to pick this one.' }
    }
    let bytes
    try {
      bytes = await readFile(place)
    } catch (error) {
      return { error: `“${basename(place)}” could not be read: ${reason(error)}.` }
    }
    this.#remember(place)
    return { path: place, name: sessionNameOf(place), bytes: new Uint8Array(bytes.buffer, bytes.byteOffset, bytes.byteLength) }
  }
}

/**
 * The session file among a launch's arguments, when the app was started with
 * one (Windows and Linux hand it over so), as the place it is. A name typed
 * in a terminal is counted from `from`, the folder that launch was made in:
 * a second launch tells the first of it from a folder of its own.
 */
export function sessionFileAmong(args, from = process.cwd()) {
  for (const arg of args) {
    if (!isSessionPath(arg)) continue
    const place = resolve(from, arg)
    if (existsSync(place)) return place
  }
  return null
}
