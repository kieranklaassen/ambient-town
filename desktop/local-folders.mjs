// The folders a person adds under Local: each is picked once, in the
// system's own folder panel, and from then on its audio files are among the
// page's Local sounds by themselves, on the next launch too, under the folder
// they came from. A folder is added, not opened: the ones added before stay,
// and one is let go only when the person takes it off the list.
//
// Each folder is watched as the folder of recordings is (`watched-folder.mjs`,
// which this is built from): the page is told what it is called and what is in
// it, each file under a key, and asks for a file's bytes by that key. Nothing
// here writes into a folder, moves a file or deletes one. Taking a folder off
// the list forgets it and touches nothing in it.
//
// Nothing here knows Electron: the folder panel is handed in, so the same
// class runs in a test with answers of the test's own.

import { randomBytes } from 'node:crypto'
import { mkdirSync, readFileSync, writeFileSync } from 'node:fs'
import { dirname, join, resolve } from 'node:path'

import { WatchedFolder } from './watched-folder.mjs'

/** Where the folders added are kept, in the app's own folder. */
export const LOCAL_FOLDERS_FILE = 'local-folders.json'
/** How many folders are kept: the panel is not shown for one more. */
export const MAX_FOLDERS = 32
/** How many files of one folder are listed: a folder of sample packs holds thousands. One with more says how many were left out. */
export const MAX_FOLDER_FILES = 10_000
/** How far under a folder a file is looked for: packs are kept folders deep. */
export const MAX_FOLDER_DEPTH = 12

const newId = () => randomBytes(6).toString('hex')
const isId = (id) => typeof id === 'string' && /^[0-9a-f]{12}$/.test(id)

export class LocalFolders {
  /** The folders, in the order they were added: each an id, the place, and what watches it. */
  #folders = []
  /** What the page was last told, as one string: it is told again only of something else. */
  #told = ''

  /**
   * @param {object} options
   * @param {string} options.dir  The app's own folder: which folders were added is kept there.
   * @param {() => string} options.home  Where the folder panel starts.
   * @param {{ pick(defaultPath: string): Promise<string | null> }} options.dialogs
   *   The system's folder panel: it answers with the folder picked, or null when the person closes it.
   * @param {(status: object) => void} [options.onChange]  What the page is told changed.
   * @param {object} [options.watching]  What each folder is watched with (`fs`, `watch`, `now`, the waits), for a test.
   */
  constructor({ dir, home, dialogs, onChange = () => {}, watching = {} }) {
    this.keptIn = join(dir, LOCAL_FOLDERS_FILE)
    this.home = home
    this.dialogs = dialogs
    this.onChange = onChange
    this.watching = watching
    for (const { id, folder } of this.#read()) this.#folders.push(this.#entry(id, folder))
  }

  #read() {
    try {
      const kept = JSON.parse(readFileSync(this.keptIn, 'utf8'))
      const seen = new Set()
      const folders = []
      for (const entry of Array.isArray(kept?.folders) ? kept.folders : []) {
        if (!isId(entry?.id) || typeof entry.folder !== 'string' || entry.folder === '') continue
        const folder = resolve(entry.folder)
        if (seen.has(entry.id) || seen.has(folder) || folders.length >= MAX_FOLDERS) continue
        seen.add(entry.id).add(folder)
        folders.push({ id: entry.id, folder })
      }
      return folders
    } catch {
      // Nothing kept yet, or a file that cannot be read: no folder was added.
      return []
    }
  }

  #keep() {
    try {
      mkdirSync(dirname(this.keptIn), { recursive: true })
      // Where somebody keeps their sounds: for them alone to read, as the sign-in beside it is.
      const folders = this.#folders.map(({ id, folder }) => ({ id, folder }))
      writeFileSync(this.keptIn, `${JSON.stringify({ folders }, null, 2)}\n`, { mode: 0o600 })
    } catch {
      // Not written down: the folders are listed until the app closes.
    }
  }

  /** One folder of the list: the place, and the watch that lists its files under keys no other folder hands out. */
  #entry(id, folder) {
    const entry = { id, folder, watcher: null, read: false }
    entry.watcher = new WatchedFolder({
      maxFiles: MAX_FOLDER_FILES,
      maxDepth: MAX_FOLDER_DEPTH,
      ...this.watching,
      home: this.home,
      // It is never picked again: another folder is another entry.
      dialogs: { pick: async () => null },
      kept: { read: () => ({ folder, names: {} }), write: () => {} },
      salt: `${id}/`,
      // A file of a folder of sounds goes by its own name: its tags may name the pack it came from.
      titles: false,
      holds: 'files',
      // Its first word is its first reading done: until then the folder is listed as being read, not as empty.
      onChange: () => {
        entry.read = true
        this.#tell()
      },
    })
    return entry
  }

  #tell() {
    const status = this.status()
    const told = JSON.stringify(status)
    if (told === this.#told) return
    this.#told = told
    this.onChange(status)
  }

  /** What the page may know: each folder with what it is called, where it is, its audio files, and what stands in the way. */
  status() {
    return {
      folders: this.#folders.map(({ id, watcher, read }) => {
        const { folder, files, error, more } = watcher.status()
        return { id, name: folder.name, path: folder.path, files, error, more, ...(read ? {} : { reading: true }) }
      }),
    }
  }

  /** The place of the file the page asks for by `key`; null for anything that is not listed now. */
  file(key) {
    for (const { watcher } of this.#folders) {
      const file = watcher.file(key)
      if (file) return file
    }
    return null
  }

  /** Begins watching the folders kept from an earlier launch. */
  start() {
    return Promise.all(this.#folders.map(({ watcher }) => watcher.start())).then(() => {})
  }

  /**
   * Shows the folder panel and adds what is picked to the list. Answers as
   * `status`, with the id of the folder under `added`; null when the person
   * closes the panel. A folder that is on the list already is read again and
   * named as the one added, and nothing is listed twice.
   */
  async add() {
    if (this.#folders.length >= MAX_FOLDERS) {
      return { ...this.status(), error: `${MAX_FOLDERS} folders are listed, which is as many as are kept. Take one off the list to add another.` }
    }
    const last = this.#folders.at(-1)
    // Beside the folder added last: a person's folders of sounds are often neighbours.
    const picked = await this.dialogs.pick(last ? dirname(last.folder) : this.home())
    if (!picked) return null
    const folder = resolve(picked)
    let entry = this.#folders.find((other) => other.folder === folder)
    if (!entry) {
      entry = this.#entry(newId(), folder)
      this.#folders.push(entry)
      this.#keep()
    }
    await entry.watcher.start()
    this.#tell()
    return { ...this.status(), added: entry.id }
  }

  /** Takes a folder off the list and stops watching it. Nothing in the folder is touched. */
  async remove(id) {
    const at = this.#folders.findIndex((entry) => entry.id === id)
    if (at >= 0) {
      const [entry] = this.#folders.splice(at, 1)
      entry.watcher.close()
      this.#keep()
      this.#tell()
    }
    return this.status()
  }

  /** Reads every folder again now, or the one named. */
  async look(id) {
    await Promise.all(this.#folders.filter((entry) => id === undefined || entry.id === id).map(({ watcher }) => watcher.look()))
    this.#tell()
    return this.status()
  }

  /** Done once no folder's files are still having their tags read: for a test, which must have them before going on. */
  tagged() {
    return Promise.all(this.#folders.map(({ watcher }) => watcher.tagged()))
  }

  /** The app is closing. */
  close() {
    for (const { watcher } of this.#folders) watcher.close()
  }
}
