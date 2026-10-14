// The folders under Local, as the page has them.
//
// A folder is added, not opened: it joins the ones added before, and it is
// there again on the next visit wherever the page can keep it. The desktop
// app's shell keeps and watches each one (`desktop/local-folders.mjs`); a
// browser that hands out folder handles keeps the handle and asks the person
// to allow it again on a later visit (folder-store.ts); any other browser
// lists a folder until the page closes. First of them in the desktop app is
// the folder that is always there, the one voice memos are recorded into
// (watched-folder.ts).
//
// The list under Local is those folders as a tree: each folder a head, its
// folders under it as rows that fold, and the files under those.

import type { TagsById } from './file-tags'
import type { SampleItem } from './sample-library'
import { watchedUrl, type WatchedFile } from './watched-folder'

/** A file of a folder under Local: what the id rule knows of it (`watchedIds`), and where its audio is fetched from. */
export interface LocalFile extends WatchedFile {
  url: string
}

/** A folder the person added under Local. */
export interface AddedFolder {
  id: string
  name: string
  /** Where it is on the disk, where the page is told: the desktop app says, a browser never does. */
  path: string | null
  /** Its audio files, each under its name beneath the folder (`Drums/Kick.wav`) and saying this folder's name as its `folder`. */
  files: readonly LocalFile[]
  /** Why it cannot be read, in words for the person; null while it can. */
  error: string | null
  /** How many audio files it has beyond the ones listed. */
  more: number
  /** The browser has to be allowed to read it again: it asks only when the person presses. */
  asks: boolean
  /** It is being read now. */
  reading: boolean
  /** The page reads it itself and can read it again when asked: the shell watches its own, and what a file input was given is only its files. */
  again: boolean
}

/** How a folder gets added here: by the desktop app's shell, by the browser's folder picker, or through a file input. */
export type LocalFoldersWay = 'app' | 'directory-picker' | 'file-input'

/** A folder as the desktop app's shell lists it. */
export interface ShellFolder {
  id: string
  name: string
  path: string
  files: readonly WatchedFile[]
  error: string | null
  more: number
  /** Set until the shell has read the folder once: at launch it knows where a folder is before what is in it. */
  reading?: boolean
}

/** What the shell says of the folders added. `added` is the folder a press just added; `error` why it added none. */
export interface ShellFolders {
  folders: readonly ShellFolder[]
  added?: string
  error?: string
}

/** `ambientLiveDesktop.localFolders`, as the preload script exposes it. */
export interface DesktopLocalFolders {
  status: () => Promise<ShellFolders | null>
  /** Shows the system's folder panel; null when the person closes it. */
  add: () => Promise<ShellFolders | null>
  remove: (id: string) => Promise<ShellFolders | null>
  look: (id?: string) => Promise<ShellFolders | null>
  /** Hears of every change; returns the function that stops listening. */
  onChange: (listener: (status: ShellFolders) => void) => () => void
}

/** The shell's added folders, in the desktop app; null in a browser. */
export function findDesktopLocalFolders(): DesktopLocalFolders | null {
  const candidate = (globalThis as { ambientLiveDesktop?: { localFolders?: Partial<DesktopLocalFolders> } })
    .ambientLiveDesktop?.localFolders
  return candidate &&
    typeof candidate.status === 'function' &&
    typeof candidate.add === 'function' &&
    typeof candidate.remove === 'function' &&
    typeof candidate.look === 'function' &&
    typeof candidate.onChange === 'function'
    ? (candidate as DesktopLocalFolders)
    : null
}

/** A folder of the shell's as the page lists it: its files go by their names alone, say which folder they are in, and are fetched from the shell. */
export function shellFolder(folder: ShellFolder): AddedFolder {
  return {
    id: folder.id,
    name: folder.name,
    path: folder.path,
    files: folder.files.map((file) => ({ ...file, byName: true, folder: folder.name, url: watchedUrl(file) })),
    error: folder.error,
    more: folder.more,
    asks: false,
    reading: folder.reading === true,
    again: false,
  }
}

/** Names in the order a person reads them: `Pad 2` before `Pad 10`, capitals beside their small letters. */
const byName = new Intl.Collator(undefined, { numeric: true, sensitivity: 'base' })

/**
 * Two names beneath one folder in the order the tree shows them: at each
 * level the folders first, then the files, each by name.
 */
export function inTreeOrder(a: string, b: string): number {
  const one = a.split('/')
  const other = b.split('/')
  for (let depth = 0; ; depth += 1) {
    const oneIsFile = depth === one.length - 1
    const otherIsFile = depth === other.length - 1
    if (oneIsFile !== otherIsFile) return oneIsFile ? 1 : -1
    const order = byName.compare(one[depth], other[depth]) || (one[depth] < other[depth] ? -1 : one[depth] > other[depth] ? 1 : 0)
    if (order !== 0 || oneIsFile) return order
  }
}

/** A folder's files as Local sounds, in the order its tree shows them. */
export function folderSamples(files: readonly LocalFile[], ids: ReadonlyMap<string, number>): SampleItem[] {
  return files
    .filter((file) => ids.has(file.key))
    .sort((a, b) => inTreeOrder(a.name, b.name))
    .map((file) => ({ id: ids.get(file.key) as number, name: file.name, url: file.url }))
}

/**
 * The sounds of the folders listed now, in the folders' order. A folder taken
 * off the list takes its sounds with it at once, though what the page kept of
 * its files (`added`) is let go a moment later: nothing then lists a file
 * whose address the browser has already let go, and the pointer finds no row
 * of it to make ready.
 */
export function listedSounds(
  folders: readonly Pick<AddedFolder, 'id'>[],
  added: ReadonlyMap<string, readonly SampleItem[]>,
): SampleItem[] {
  return folders.flatMap((folder) => added.get(folder.id) ?? [])
}

/**
 * The names of the folders nothing is known of yet: one being read for the
 * first time, and one the browser asks about before it reads it. A sound a
 * piece has from such a folder waits for it (`watchedIds`). A folder that
 * has been listed is not one of them while it is read again or asks again,
 * nor is one that cannot be read: what is known of it stands.
 */
export function awaitedFolders(folders: readonly AddedFolder[]): string[] {
  return folders
    .filter((folder) => (folder.reading || folder.asks) && folder.files.length === 0 && folder.error === null)
    .map((folder) => folder.name)
}

/** Which folder each Local sound is a file of, by the sound's id: what a piece keeps of one when it is first painted with. */
export function foldersBySound(folders: readonly AddedFolder[], ids: ReadonlyMap<string, number>): Map<number, string> {
  const folderOf = new Map<number, string>()
  for (const folder of folders) {
    for (const file of folder.files) {
      const id = ids.get(file.key)
      if (id !== undefined && file.folder !== undefined) folderOf.set(id, file.folder)
    }
  }
  return folderOf
}

/** A folder under Local as the pane draws it: its head, and the sounds its tree is made of. */
export interface LocalFolderView {
  id: string
  /** `memos` is the one the desktop app always has, for voice memos; `added` one the person added. */
  kind: 'memos' | 'added'
  /** The folder's own name; null for the voice memos folder while none is picked. */
  name: string | null
  path: string | null
  /** Its sounds in the order they are listed: recordings the newest first, a folder's files as its tree has them. */
  samples: readonly SampleItem[]
  error: string | null
  more: number
  asks: boolean
  reading: boolean
  /** It can be read again by hand: a folder a browser's picker handed over, which the browser does not watch. */
  again: boolean
}

/** The id the voice memos folder has in the tree. */
export const MEMOS_FOLDER_ID = 'memos'
/** What the voice memos folder is called in the tree, whatever the folder picked for it is called. */
export const MEMOS_FOLDER_LABEL = 'Voice memos'

/** What a folder's head says it is. */
export function folderLabel(folder: Pick<LocalFolderView, 'kind' | 'name'>): string {
  return folder.kind === 'memos' ? MEMOS_FOLDER_LABEL : (folder.name ?? 'Folder')
}

/** The folders under Local and what the pane does with them. */
export interface LocalFoldersPane {
  /** The folder that is always there first, where there is one, then the ones added. */
  folders: readonly LocalFolderView[]
  way: LocalFoldersWay
  /** A folder added here is listed again on the next visit. */
  kept: boolean
  /** A folder is being added. */
  busy: boolean
  /** Why the last press added nothing, when it did not. */
  note: string | null
  /** Adds a folder. Answers `input` where the pane's own file input is the way to pick one. */
  add: () => Promise<'input' | void>
  /** What the file input was handed. */
  addFiles: (files: readonly File[]) => void
  /** Takes a folder off the list. Nothing in it is touched. */
  remove: (id: string) => void
  /** Asks the browser to let the page read a folder again. */
  allow: (id: string) => void
  /** Reads a folder again now. */
  look: (id: string) => void
  /** Shows the system's panel to pick the voice memos folder; left out where there is none to pick. */
  chooseMemos?: () => void
  /** The colour tags the Mac keeps on the files listed, by sound: left out where there are none to read. */
  tags?: TagsById
}

/** A row of a folder's tree, as it stands on screen. */
export type TreeRow =
  | { kind: 'folder'; key: string; depth: number; label: string; count: number; open: boolean }
  | { kind: 'file'; key: string; depth: number; label: string; sample: SampleItem }

/** One folder of the tree: its head, and the rows that show under it. */
export interface TreeSection {
  folder: LocalFolderView
  open: boolean
  /** How many sounds it holds, folded or not. */
  count: number
  rows: TreeRow[]
}

/** The key a folder inside a folder folds by. */
const innerKey = (folderId: string, path: string) => `${folderId}/${path}`

/**
 * The folders as a tree, as far as it is unfolded. A folder's head is open
 * until it is pressed, and a folder inside one is shut until it is: `turned`
 * holds the keys pressed an odd number of times. Recordings are not sorted
 * into folders: they are listed the newest first, each under its whole name.
 */
export function localTree(folders: readonly LocalFolderView[], turned: ReadonlySet<string>): TreeSection[] {
  return folders.map((folder) => {
    const open = !turned.has(folder.id)
    const rows: TreeRow[] = []
    if (open && folder.kind === 'memos') {
      for (const sample of folder.samples) rows.push({ kind: 'file', key: String(sample.id), depth: 0, label: sample.name, sample })
    } else if (open) {
      // The samples come in tree order, so the folders a path opens are met in the order they are listed.
      const counts = new Map<string, number>()
      for (const sample of folder.samples) {
        const parts = sample.name.split('/')
        for (let depth = 1; depth < parts.length; depth += 1) {
          const path = parts.slice(0, depth).join('/')
          counts.set(path, (counts.get(path) ?? 0) + 1)
        }
      }
      const shown = new Set<string>()
      for (const sample of folder.samples) {
        const parts = sample.name.split('/')
        let within = true
        for (let depth = 1; depth < parts.length && within; depth += 1) {
          const path = parts.slice(0, depth).join('/')
          const isOpen = turned.has(innerKey(folder.id, path))
          if (!shown.has(path)) {
            shown.add(path)
            rows.push({ kind: 'folder', key: innerKey(folder.id, path), depth: depth - 1, label: parts[depth - 1], count: counts.get(path) ?? 0, open: isOpen })
          }
          within = isOpen
        }
        if (within) rows.push({ kind: 'file', key: String(sample.id), depth: parts.length - 1, label: parts[parts.length - 1], sample })
      }
    }
    return { folder, open, count: folder.samples.length, rows }
  })
}

/** What a folder's head says under it, when there is something to say; `alarm` is a line in red. */
export function folderLine(folder: LocalFolderView): { text: string; alarm: boolean } | null {
  if (folder.error) return { text: folder.error, alarm: true }
  if (folder.kind === 'memos' && folder.name === null) {
    return folder.reading
      ? { text: 'Asking the app…', alarm: false }
      : { text: 'Choose the folder your voice memos are recorded into: its recordings are then listed here by themselves.', alarm: false }
  }
  if (folder.asks) return { text: 'The browser asks before it reads this folder again. Press Allow.', alarm: false }
  if (folder.reading && folder.samples.length === 0) return { text: 'Reading…', alarm: false }
  if (folder.samples.length === 0) return { text: folder.kind === 'memos' ? 'No recordings in it yet.' : 'No audio files in it.', alarm: false }
  if (folder.more > 0) return { text: `It holds ${folder.more} more than are listed.`, alarm: false }
  return null
}

/** What the info view says of a folder's head, after the sentence on folding. */
export function folderInfo(folder: LocalFolderView, way: LocalFoldersWay, kept: boolean): string {
  if (folder.kind === 'memos') {
    if (folder.name === null) return 'The folder that is always here, for voice memos. Choose picks the folder they are recorded into; its recordings are then listed by themselves each time the app opens.'
    return `The folder that is always here, for voice memos: the app watches ${folder.name} and lists its recordings the newest first. Settings, Files changes the folder or stops watching it.`
  }
  const stays =
    way === 'app'
      ? 'The app keeps it listed and watches it for new files.'
      : kept && folder.again
        ? 'This browser keeps it listed, and may ask you to allow it again on a later visit.'
        : 'It is listed until the page closes.'
  return `A folder added from this computer, read where it is and never uploaded. ${stays} The × takes it off the list; no file is deleted.`
}

/** What Add folder says in the info view, by how a folder is added here. */
export function addFolderInfo(way: LocalFoldersWay, kept: boolean): string {
  const again = 'Strokes painted earlier with a file of the same name sound again.'
  if (way === 'app') return `Shows the system’s folder panel. The folder you pick is added under the ones listed, with the audio files in it and in its folders. The app keeps it listed and watches it. ${again}`
  if (way === 'file-input') return `Adds the folder or the files you choose on this computer, under what is listed. They are listed until the page closes: this browser hands the page no folder to keep. ${again}`
  return `Adds a folder you choose under the ones listed, with the audio files in it and in its folders. ${kept ? 'This browser keeps it listed, and may ask you to allow it again on a later visit.' : 'It is listed until the page closes: this browser is not keeping folders.'} ${again}`
}

/** What the Local tab adds to what it lists, in the info view. */
export function localTabInfo(way: LocalFoldersWay, kept: boolean, memos: boolean): string {
  const first = memos ? 'The voice memos folder is always first, and the folders you add are under it.' : 'Add folder adds one under the ones listed.'
  return `${first} ${way === 'app' ? 'The app keeps them listed and watches them.' : kept ? 'This browser keeps them listed.' : 'They are listed until the page closes.'}`
}

/** True when two lists of folders hold the same sounds at the same addresses, in the same order. */
export function sameFolderSamples(a: ReadonlyMap<string, readonly SampleItem[]>, b: ReadonlyMap<string, readonly SampleItem[]>): boolean {
  if (a.size !== b.size) return false
  for (const [id, samples] of a) {
    const other = b.get(id)
    if (!other || other.length !== samples.length) return false
    for (let at = 0; at < samples.length; at += 1) {
      const one = samples[at]
      const two = other[at]
      if (one.id !== two.id || one.name !== two.name || one.url !== two.url) return false
    }
  }
  // The same folders in the same order: a folder added is drawn under the ones before it.
  const order = [...b.keys()]
  return [...a.keys()].every((id, at) => id === order[at])
}

/** Where the folds of the Local tree are kept in the browser. */
export const LOCAL_FOLDS_STORAGE_KEY = 'ambient-live.local-folds'
/** How many folds are kept: a tree a person has walked all of does not fill the storage. */
const FOLDS_KEPT = 400

/** The folders turned on the last visit: heads that were folded, and folders inside them that were opened. */
export function storedFolds(): ReadonlySet<string> {
  try {
    const stored: unknown = JSON.parse(localStorage.getItem(LOCAL_FOLDS_STORAGE_KEY) ?? '[]')
    if (Array.isArray(stored)) return new Set(stored.filter((key): key is string => typeof key === 'string').slice(0, FOLDS_KEPT))
  } catch {
    // Storage blocked, or what is kept is not a list: the tree starts as it is drawn.
  }
  return new Set()
}

export function keepFolds(turned: ReadonlySet<string>): void {
  try {
    if (turned.size === 0) localStorage.removeItem(LOCAL_FOLDS_STORAGE_KEY)
    else localStorage.setItem(LOCAL_FOLDS_STORAGE_KEY, JSON.stringify([...turned].slice(-FOLDS_KEPT)))
  } catch {
    // Storage blocked: the folds last as long as the page.
  }
}
