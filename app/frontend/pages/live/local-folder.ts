import { isAudioFileName } from '@/audio/audio-file'

import type { SampleItem } from './sample-library'

export { isAudioFileName }

export type LocalFolderMode = 'directory-picker' | 'file-input'
/** Chromium aborts a picker that never appeared in well under this; a real cancel takes longer. */
export const DIRECTORY_PICKER_INSTANT_ABORT_MS = 250

export function directoryPickerAbortReason(elapsedMs: number): 'unavailable' | 'cancelled' {
  return elapsedMs < DIRECTORY_PICKER_INSTANT_ABORT_MS ? 'unavailable' : 'cancelled'
}

function isTopLevelWindow(): boolean {
  try {
    return window.top === window.self
  } catch {
    return false
  }
}

export function canUseDirectoryPicker(): boolean {
  if (typeof window === 'undefined' || typeof window.showDirectoryPicker !== 'function') return false
  if (!isTopLevelWindow()) return false
  if (typeof navigator !== 'undefined' && (navigator.webdriver || /HeadlessChrome/i.test(navigator.userAgent))) return false
  return true
}

export function localFolderMode(): LocalFolderMode {
  return canUseDirectoryPicker() ? 'directory-picker' : 'file-input'
}

/** True for a name the system hides: a Mac leaves `._Kick.wav` beside `Kick.wav` on a drive that is not its own, and it is not audio. */
function isHiddenName(name: string): boolean {
  return name.slice(name.lastIndexOf('/') + 1).startsWith('.')
}

/**
 * True for a file a folder lists: one whose name ends as an audio file's
 * does (audio-file.ts has the kinds), or that the browser says is audio. A
 * MIDI file is called audio too and holds none.
 */
export function isAudioFile(file: File): boolean {
  if (isHiddenName(file.name)) return false
  if (isAudioFileName(file.name)) return true
  return file.type.startsWith('audio/') && !file.type.includes('midi')
}

/**
 * A local sound the arrangement already uses: a listed file of the same name
 * takes its id, and its strokes with it. `folder` is the name of the folder
 * added under Local that the piece says its file is in, where it says.
 */
export interface KnownLocalSound extends Pick<SampleItem, 'id' | 'name'> {
  folder?: string | null
}

/** A file of a folder added under Local, by the id it has and the names it answers to. */
export interface LocalFileName extends KnownLocalSound {
  /** The names it went by before: the bare name a file input once gave a file that is listed beneath its folder now. */
  former?: readonly string[]
}

/**
 * True when the file listed under a Local sound's number is that sound.
 *
 * A file of the watched folder is: it has a sound's number by that folder's
 * own rule, which knows the names a recording went by before it was given a
 * title (`watchedIds`), so its name by now need not be the sound's. A file
 * of a folder added under Local is when it has the sound's name: such a
 * folder is listed whatever piece is open, so its files have numbers the
 * piece may have given to others, and a number alone says nothing of which
 * file it is.
 */
export function isLocalFileOf(
  sound: KnownLocalSound,
  opened: readonly LocalFileName[],
  watched: readonly Pick<SampleItem, 'id'>[] = [],
): boolean {
  if (watched.some((file) => file.id === sound.id)) return true
  return opened.some((file) => file.id === sound.id && (file.name === sound.name || (file.former?.includes(sound.name) ?? false)))
}

/** The audio files of a folder and of the folders in it, each named by its path beneath the folder: `Drums/Kick.wav`. */
export async function collectAudioFilesFromDirectory(
  handle: FileSystemDirectoryHandle,
  prefix = '',
  files: File[] = [],
): Promise<File[]> {
  for await (const entry of handle.values()) {
    const path = prefix ? `${prefix}/${entry.name}` : entry.name
    if (isHiddenName(entry.name)) continue
    if (entry.kind === 'file') {
      if (!isAudioFileName(entry.name)) continue
      const file = await entry.getFile()
      files.push(new File([file], path, { type: file.type, lastModified: file.lastModified }))
      continue
    }
    if (entry.kind === 'directory') {
      await collectAudioFilesFromDirectory(entry, path, files)
    }
  }
  return files
}
