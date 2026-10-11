// A session as one file on disk: what Save writes in the desktop app and Open
// reads back, there or on another machine.
//
// The file is a zip with the extension `.ambient`, so it is one thing to keep,
// copy and send, and still opens with any unzip program:
//
//   session.json        the score document, the recipes of the made sounds it
//                       uses, and what is known of each recorded take it uses
//   audio/<uid>.wav     the audio of each of those takes, as it was recorded
//                       (32-bit float, at the rate it was captured at)
//   audio/files/<uid>.<extension>
//                       the audio file of each Local or Library sound it uses,
//                       as it is: an MP3 stays an MP3 (session-audio-files.ts)
//
// That is what a session saved to the account holds (saved-sessions.ts), with
// the audio beside it instead of uploaded, and with the audio files, which a
// session in the account only names. What can be made again is not in the
// file: a factory sound is named and rendered where the file is opened, a
// generated or made sound is its recipe, and a plug-in is named with what it
// holds, not carried. So a file is small unless it has a recording or an
// audio file in it.

import { isRecord, type SavedSession, type SavedTake } from './saved-sessions'
import { soundFileEntry, type CarriedSoundFile, type SavedSoundFile } from './session-audio-files'
import { ZipError, unzip, zipFiles, type UnzipOptions, type ZipEntry } from './zip'

/** What a session file's name ends in, without the dot. */
export const SESSION_FILE_EXTENSION = 'ambient'
/** What kind of file it is, as a save dialog and a file browser name it. */
export const SESSION_FILE_KIND = 'Ambient Town session'
export const SESSION_FILE_TYPE = 'application/x-ambient-town-session'
export const SESSION_FILE_FORMAT = 'ambient-town-session'
export const SESSION_FILE_VERSION = 1

const MANIFEST = 'session.json'
const audioEntry = (uid: string): string => `audio/${uid}.wav`
// An audio file goes in a folder of its own (`soundFileEntry`), so one never lands on a take of the same uid.

/** What goes into a file: a saved session without the account's id and date for it. */
export interface SessionToFile {
  name: string
  score: unknown
  made: readonly unknown[]
  takes: readonly SavedTake[]
  /** The audio files of the Local and Library sounds it uses (see `readSoundFiles`); none when left out. */
  files?: readonly CarriedSoundFile[]
}

/** A file that was read: a saved session, with the audio of its takes at hand. */
export interface SessionFromFile extends Pick<SavedSession, 'name' | 'score' | 'made' | 'takes'> {
  /** When it was written, as ISO 8601; empty when the file does not say. */
  savedAt: string
  /** A take's audio as a WAV file, or null when the file does not carry it. */
  audio(uid: string): ArrayBuffer | null
  /** What the file says of each audio file it carries (`SavedSoundFile`), as it says it; empty in a file with none. */
  files: readonly unknown[]
  /** A carried audio file as it was put in, by its uid, or null when the file does not have it. */
  soundFile(uid: string): ArrayBuffer | null
}

/** Why a file could not be opened, in words for the person. */
export class SessionFileError extends Error {
  constructor(message: string) {
    super(message)
    this.name = 'SessionFileError'
  }
}

/** `Rain study.ambient`: the name a session's file gets, with nothing in it a file system refuses. */
export function sessionFileName(name: string): string {
  const stem = name
    .replace(/[\\/:*?"<>|\u0000-\u001f]/g, ' ')
    .replace(/\s+/g, ' ')
    .replace(/^[ .]+|[ .]+$/g, '')
  return `${stem || 'Untitled'}.${SESSION_FILE_EXTENSION}`
}

/** `Rain study`: what a session opened from `Rain study.ambient` is called, or from the zip a host wrapped that in. */
export function sessionNameOfFile(fileName: string): string {
  let stem = fileName.split(/[\\/]/).pop() ?? fileName
  for (const suffix of ['.zip', `.${SESSION_FILE_EXTENSION}`]) {
    if (stem.toLowerCase().endsWith(suffix)) stem = stem.slice(0, -suffix.length)
  }
  return stem.trim() || 'Untitled'
}

/**
 * The bytes of a session file. `audio` has the WAV of each take by its uid
 * (see `takesForFile`); a take with none there is written without audio, and
 * its strokes are silent wherever the file is opened. The session's audio
 * files go in byte for byte, and `files` in the session says which sound each
 * is; a session with none is written without the list, as it was before a
 * file carried them.
 */
export async function packSessionFile(
  session: SessionToFile,
  audio: ReadonlyMap<string, Blob>,
  at: Date = new Date(),
): Promise<Uint8Array> {
  const entries: ZipEntry[] = []
  const takes = []
  for (const take of session.takes) {
    const wav = audio.get(take.uid)
    if (!wav) {
      takes.push(take)
      continue
    }
    const file = audioEntry(take.uid)
    takes.push({ ...take, file })
    entries.push({ name: file, bytes: new Uint8Array(await wav.arrayBuffer()) })
  }
  const files: SavedSoundFile[] = []
  for (const { bytes, ...sound } of session.files ?? []) {
    const file = soundFileEntry(sound)
    files.push({ ...sound, file })
    // Two sounds with the same audio are two in the list and one in the file.
    if (!entries.some((entry) => entry.name === file)) entries.push({ name: file, bytes })
  }
  const manifest = {
    format: SESSION_FILE_FORMAT,
    version: SESSION_FILE_VERSION,
    name: session.name,
    savedAt: at.toISOString(),
    score: session.score,
    made: session.made,
    takes,
    ...(files.length > 0 ? { files } : {}),
  }
  // The manifest goes first, so a look at the head of the file says what it is.
  const zip = zipFiles(
    [{ name: MANIFEST, bytes: new TextEncoder().encode(JSON.stringify(manifest)) }, ...entries],
    at,
  )
  return new Uint8Array(await zip.arrayBuffer())
}

const NOT_A_SESSION = 'This file is not an Ambient Town session.'
/** True for the hidden file a Mac puts beside a real one in a zip it makes (`__MACOSX/._Rain.ambient`): it holds no session. */
const isHiddenEntry = (name: string): boolean => name.slice(name.lastIndexOf('/') + 1).startsWith('._')

/**
 * Reads a session file. Throws a `SessionFileError` saying what is wrong with
 * one that cannot be opened.
 *
 * A page shown inside another page may not hand over a `.ambient` file as it
 * is: its host takes a short list of kinds, so the file arrives inside a zip
 * (`standalone/hosted-downloads.ts`). A zip that holds one session file and
 * no session of its own is read as that file, so what was saved there opens
 * again as it came, and so does a session someone zipped to send.
 */
export async function readSessionFile(bytes: Uint8Array, options: UnzipOptions = {}): Promise<SessionFromFile> {
  return read(bytes, true, options)
}

async function read(bytes: Uint8Array, mayBeWrapped: boolean, options: UnzipOptions): Promise<SessionFromFile> {
  let entries: Map<string, Uint8Array>
  try {
    entries = await unzip(bytes, options)
  } catch (error) {
    throw new SessionFileError(error instanceof ZipError ? `${NOT_A_SESSION} ${error.message}` : NOT_A_SESSION)
  }
  const text = entries.get(MANIFEST)
  if (!text) {
    const inside = [...entries].filter(
      ([name]) => name.toLowerCase().endsWith(`.${SESSION_FILE_EXTENSION}`) && !isHiddenEntry(name),
    )
    if (mayBeWrapped && inside.length === 1) {
      // The wrap and what it holds share one limit: the session is unpacked from what the wrap left of it.
      const unpacked = [...entries.values()].reduce((sum, entry) => sum + entry.length, 0)
      const most = options.most === undefined ? undefined : options.most - unpacked
      return read(inside[0][1], false, most === undefined ? {} : { most })
    }
    throw new SessionFileError(
      inside.length > 1
        ? 'This zip holds more than one session. Unzip it and open the one you want.'
        : NOT_A_SESSION,
    )
  }
  let manifest: unknown
  try {
    manifest = JSON.parse(new TextDecoder().decode(text))
  } catch {
    throw new SessionFileError('This session file is damaged: what it says of the session cannot be read.')
  }
  if (!isRecord(manifest) || manifest.format !== SESSION_FILE_FORMAT) throw new SessionFileError(NOT_A_SESSION)
  if (typeof manifest.version !== 'number' || manifest.version > SESSION_FILE_VERSION) {
    throw new SessionFileError('This session was saved by a newer version of the app. Update the app to open it.')
  }
  const list = (value: unknown): unknown[] => (Array.isArray(value) ? value : [])
  const takes = list(manifest.takes)
  // Where each take's audio is in the file: where the file says, when that is there.
  const files = new Map<string, string>()
  for (const take of takes) {
    if (isRecord(take) && typeof take.uid === 'string' && typeof take.file === 'string') {
      files.set(take.uid, take.file)
    }
  }
  // A file from before audio files were carried has no list of them.
  const carried = list(manifest.files)
  const soundFiles = new Map<string, string>()
  for (const sound of carried) {
    if (isRecord(sound) && typeof sound.uid === 'string' && typeof sound.file === 'string') {
      soundFiles.set(sound.uid, sound.file)
    }
  }
  return {
    name: typeof manifest.name === 'string' ? manifest.name : '',
    savedAt: typeof manifest.savedAt === 'string' ? manifest.savedAt : '',
    score: manifest.score,
    made: list(manifest.made),
    takes,
    audio(uid) {
      const entry = entries.get(files.get(uid) ?? audioEntry(uid))
      if (!entry) return null
      // A copy of its own: the entry is a window on the whole file's bytes.
      return entry.slice().buffer
    },
    files: carried,
    soundFile(uid) {
      const name = soundFiles.get(uid)
      const entry = name === undefined ? undefined : entries.get(name)
      return entry ? entry.slice().buffer : null
    },
  }
}
