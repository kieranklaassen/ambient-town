// The folder the desktop app watches, as the page has it.
//
// The person picks a folder once, in Settings, in the system's own folder
// panel; the app's shell remembers it, keeps reading it and tells the page
// what audio files are in it (`desktop/watched-folder.mjs`). Here they become
// Local sounds beside those of the folders added there (local-folders.ts),
// under the folder that is always first, Voice memos: listed by themselves,
// on the next launch too, and a recording made while the app is open is
// listed a moment after it is finished. Made for the folder the Mac's Voice
// Memos records into; it is any folder.
//
// The page never learns more of a file than its name: it fetches the audio
// from the shell by a key, and the shell reads the file where it is.

import { isAudioFileName } from '@/audio/audio-file'
import { WATCHED_ROUTE } from '@/audio/local-file-url'

import type { KnownLocalSound } from './local-folder'
import type { SampleItem } from './sample-library'

/** A file of the watched folder, as the shell lists it. */
export interface WatchedFile {
  /** What its audio is fetched by; it says nothing of where the file is. */
  key: string
  /** What it goes by: its title where the file carries one, else its name under the folder. */
  name: string
  /** The names it went by before, the latest first: a piece may know it by one of them. */
  former: readonly string[]
  size: number
  /** When it was last written, in milliseconds. */
  modified: number
  /**
   * Set for a file that goes by its file name alone, as one of a folder added
   * under Local does (local-folders.ts): it is a sound of the piece only under
   * a name of its own. A recording may be given a title any day, so it is one
   * whatever it is called.
   */
  byName?: boolean
  /**
   * The name of the folder added under Local that it is in: what a piece
   * keeps of a sound painted with it, beside its name. None for a recording
   * of the watched folder.
   */
  folder?: string
  /**
   * The colour tags the Mac keeps on the file, where the shell reads them
   * (file-tags.ts): left out anywhere but in the desktop app on a Mac, and
   * empty until they have been read.
   */
  tags?: readonly { name: string; colour: string | null }[]
}

/** What the shell says of the watched folder. */
export interface WatchedFolderStatus {
  /** Null while no folder is watched. */
  folder: { name: string; path: string } | null
  files: readonly WatchedFile[]
  /** Why the folder cannot be read, in words for the person; null while it can. */
  error: string | null
  /** How many audio files it has beyond the ones listed. */
  more: number
}

/** `ambientLiveDesktop.watchedFolder`, as the preload script exposes it. */
export interface DesktopWatchedFolder {
  status: () => Promise<WatchedFolderStatus | null>
  /** Shows the system's folder panel; null when the person closes it. */
  choose: () => Promise<WatchedFolderStatus | null>
  forget: () => Promise<WatchedFolderStatus | null>
  look: () => Promise<WatchedFolderStatus | null>
  /** Hears of every change; returns the function that stops listening. */
  onChange: (listener: (status: WatchedFolderStatus) => void) => () => void
}

/** The shell's watched folder, in the desktop app; null in a browser. */
export function findDesktopWatchedFolder(): DesktopWatchedFolder | null {
  const candidate = (globalThis as { ambientLiveDesktop?: { watchedFolder?: Partial<DesktopWatchedFolder> } })
    .ambientLiveDesktop?.watchedFolder
  return candidate &&
    typeof candidate.status === 'function' &&
    typeof candidate.choose === 'function' &&
    typeof candidate.forget === 'function' &&
    typeof candidate.look === 'function' &&
    typeof candidate.onChange === 'function'
    ? (candidate as DesktopWatchedFolder)
    : null
}

/**
 * Where a watched file's audio is fetched from. When and how large the file
 * is are part of it, so a file written again is another address, and is read
 * again.
 */
export function watchedUrl(file: Pick<WatchedFile, 'key' | 'modified' | 'size'>): string {
  return `${WATCHED_ROUTE}${file.key}?v=${file.modified}-${file.size}`
}

/**
 * A watched file this large or larger is read when it is reached for, not
 * for being on screen: a recording of some minutes is hundreds of megabytes
 * once decoded, and a folder of them would be read whole behind the list.
 */
export const LONG_RECORDING_BYTES = 2 * 1024 * 1024

/**
 * The sample id of each watched file, by its key. A file keeps the id it has
 * (`held`), so what is painted with it and what is read of it stay its own
 * while the folder changes around it. A file new to the list takes the id of
 * the piece's sound of its name, or of a name it went by before, so strokes
 * painted with it on an earlier launch sound again; so does a file whose own
 * id the piece does not use, when a piece that knows it is opened. Any other
 * gets an id below every one in use. `taken` are sounds listed by some other
 * rule, which keep theirs.
 *
 * A file that goes by its name alone (`byName`) keeps a piece's id only while
 * the piece knows that sound by a name of the file's. Its folder is listed on
 * every visit, whatever piece is open, so the id it was given under one piece
 * may be another sound's in the piece opened next: it then takes an id of its
 * own, and that sound waits for the file it names. A recording, which may be
 * given a title any day, keeps such an id whatever it is called, unless
 * another file listed is that sound by its name: the sound is then that
 * file's, and the recording takes an id of its own.
 *
 * A piece that says which folder a sound's file is in (`folder`, kept when
 * the sound is first painted with) has that sound be the file of its name in
 * a folder of that name, where one is listed: two folders may each hold a
 * `Kick.wav`, and the name alone does not say which was painted with.
 * `waiting` are the names of the folders on the list that nothing is known of
 * yet (at launch the folders are known before what is in them, and a browser
 * may have to be allowed first): a sound waits for such a folder of its own,
 * and is not given to a file of its name in a folder read sooner. Once its
 * folder is read and holds no file of its name, cannot be read, or no folder
 * of that name is on the list (the file was moved, the folder is gone, taken
 * off the list or called something else by now), the sound is any file of
 * its name, as a sound is that the piece knows no folder of; it is its own
 * folder's file again when that is back.
 *
 * A name the piece has more than one sound under goes to as many files. A
 * file takes a sound of its own folder first; of the others the one first
 * given an id, the one nearest zero, goes to the file listed first, since
 * ids are given in the order files are listed. A file whose name is a
 * sound's comes before a file that only went by that name once.
 *
 * The answer also keeps the id of each file `held` has that is not listed
 * now (one deleted, or written again and left out while it settles), unless
 * a listed file is that sound by now: handed back as `held`, the id is the
 * file's again when it is back and no other file's meanwhile.
 */
export function watchedIds(
  files: readonly WatchedFile[],
  held: ReadonlyMap<string, number>,
  taken: readonly Pick<SampleItem, 'id'>[],
  known: readonly KnownLocalSound[],
  waiting: readonly string[] = [],
): Map<string, number> {
  const used = new Set(taken.map((sample) => sample.id))
  const pieceIds = new Set(known.map((sound) => sound.id))
  /** The folders not read yet, by name. */
  const unread = new Set(waiting)
  /** What is listed of each folder: the folder's name and a name a file of it has or had. No name holds the mark between them. */
  const inFolder = (folder: string, name: string) => `${folder}\u0000${name}`
  const heldByFolder = new Set<string>()
  for (const file of files) {
    if (file.folder === undefined) continue
    for (const name of [file.name, ...file.former]) heldByFolder.add(inFolder(file.folder, name))
  }
  /** The piece's sounds of each name, the one first given an id first: local ids go down from -1. */
  const byName = new Map<string, KnownLocalSound[]>()
  for (const sound of [...known].sort((a, b) => b.id - a.id)) byName.set(sound.name, [...(byName.get(sound.name) ?? []), sound])
  const goesBy = (file: WatchedFile, name: string) => file.name === name || file.former.includes(name)
  /**
   * True when the sound may be this file as far as folders go: the piece
   * names no folder for it, or the file's own; or its folder is neither
   * waiting to be read nor has a file of the sound's name listed.
   */
  const mayBe = (file: WatchedFile, sound: KnownLocalSound) =>
    sound.folder == null ||
    sound.folder === file.folder ||
    !(unread.has(sound.folder) || heldByFolder.has(inFolder(sound.folder, sound.name)))
  /** True when the piece knows the sound of this id by a name the file has or had, and not as a file of another folder that has it or may. */
  const answers = (file: WatchedFile, id: number) =>
    known.some((sound) => sound.id === id && goesBy(file, sound.name) && mayBe(file, sound))
  /** True when a file listed beside this one has or had the name the piece knows the sound of this id by. */
  const isAnothers = (file: WatchedFile, id: number) =>
    known.some((sound) => sound.id === id && files.some((other) => other !== file && goesBy(other, sound.name)))
  /**
   * The id a file has had, unless that id is a sound of the piece that is
   * not this file's (under a name that is not the file's, or of another
   * folder that has its file or may) and the file goes by its name alone,
   * or another file listed goes by that name.
   */
  const ownId = (file: WatchedFile) => {
    const own = held.get(file.key)
    if (own === undefined || !pieceIds.has(own) || answers(file, own)) return own
    return file.byName || isAnothers(file, own) ? undefined : own
  }

  const ids = new Map<string, number>()
  const give = (file: WatchedFile, id: number) => {
    ids.set(file.key, id)
    used.add(id)
  }
  // First the files that already are a sound of the piece: each stays it, whatever else answers to its name by now.
  for (const file of files) {
    const own = ownId(file)
    if (own !== undefined && pieceIds.has(own) && !used.has(own)) give(file, own)
  }
  // Then the piece's sounds by name: to the file that has a sound's name, and after those to one that went by it.
  // Of the sounds a file may be, one the piece says is of its folder comes first.
  const pieces = (file: WatchedFile, names: readonly string[]) => {
    const free = names.flatMap((name) => byName.get(name) ?? []).filter((sound) => !used.has(sound.id) && mayBe(file, sound))
    return (free.find((sound) => sound.folder != null && sound.folder === file.folder) ?? free[0])?.id
  }
  for (const names of [(file: WatchedFile) => [file.name], (file: WatchedFile) => file.former]) {
    for (const file of files) {
      if (ids.has(file.key)) continue
      const id = pieces(file, names(file))
      if (id !== undefined) give(file, id)
    }
  }
  // Any other keeps the id it has, which is no sound of the piece, or is new.
  const fresh: WatchedFile[] = []
  for (const file of files) {
    if (ids.has(file.key)) continue
    const own = ownId(file)
    if (own === undefined || used.has(own)) fresh.push(file)
    else give(file, own)
  }
  // Below every id in use, the ones this folder's files have had included: an id is never another file's later.
  let next = -1
  for (const id of [...used, ...pieceIds, ...held.values()]) if (id <= next) next = id - 1
  for (const file of fresh) {
    give(file, next)
    next -= 1
  }
  for (const [key, id] of held) if (!ids.has(key) && !used.has(id)) ids.set(key, id)
  return ids
}

/** The watched files as Local sounds, the newest first: the recording just made is the first row. */
export function watchedSamples(files: readonly WatchedFile[], ids: ReadonlyMap<string, number>): SampleItem[] {
  return files
    .filter((file) => isAudioFileName(file.name) && ids.has(file.key))
    .sort((a, b) => b.modified - a.modified || (a.name < b.name ? -1 : a.name > b.name ? 1 : 0))
    .map((file) => ({ id: ids.get(file.key) as number, name: file.name, url: watchedUrl(file) }))
}

/** True when two lists name the same sounds at the same addresses, in the same order. */
export function sameSamples(a: readonly SampleItem[], b: readonly SampleItem[]): boolean {
  return a.length === b.length && a.every((sample, index) => sample.id === b[index].id && sample.name === b[index].name && sample.url === b[index].url)
}

/** `3 audio files`, as a line counts them. */
function counted(count: number): string {
  return count === 1 ? '1 audio file' : `${count} audio files`
}

/** Where the watched folder stands, in a line: under its rows in Settings, and under the Local tab's own row. */
export function watchedFolderLine(status: WatchedFolderStatus | null): string {
  if (!status) return 'Asking the app…'
  if (!status.folder) return 'No folder is watched.'
  if (status.error) return status.error
  const { files, more, folder } = status
  if (files.length === 0) return `Watching ${folder.name} · no audio files yet`
  return `Watching ${folder.name} · ${counted(files.length)}${more > 0 ? `, ${more} more not listed` : ''}`
}

/** The same at more length, for the info view. */
export function watchedFolderInfo(status: WatchedFolderStatus | null): string {
  if (!status) return 'The app is being asked which folder it watches.'
  if (!status.folder) {
    return 'No folder is watched. Choose folder picks one, such as the folder the Mac’s Voice Memos records into: its audio files are then listed under Local by themselves, each time the app opens, and a new recording a moment after it is finished.'
  }
  if (status.error) return `${status.error} The app keeps trying, so nothing has to be picked again.`
  return `The app watches ${status.folder.name}: its audio files are listed under Local, the newest first, under their titles where they carry one. They are read where they are, never changed, and sent nowhere unless you paint with one and save the session.${status.more > 0 ? ` It holds ${status.more} more than are listed.` : ''}`
}
