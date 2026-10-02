// The audio files a session's strokes use, and how they travel in a session
// file (session-file.ts).
//
// A stroke can be painted with a sound that is a file somewhere: one from a
// folder on this computer (Local) or one uploaded to the Rails app (Library).
// The score only names such a sound, so where the folder or the account is
// not at hand its strokes would be silent. A session file carries the file
// itself beside the session, as it is: an MP3 stays an MP3.
//
//   session.json                    `files`: what is said of each, see `SavedSoundFile`
//   audio/files/<uid>.<extension>   the file's own bytes
//
// `uid` is a hash of the bytes, so the same audio is known again wherever it
// turns up. Where the session file is opened, each file it carries is decoded
// and kept as a take (take-store.ts): takes are the audio a browser keeps, so
// the sound still plays after a reload, and it is listed under Takes. Its
// strokes are moved to that take. Saved to a file again from there, the
// sound travels as the take it has become.
//
// Factory, generated and made sounds are not files: they are rendered again
// from what the session says of them, and are never carried.

import { decodeWav, planarFromAudioBuffer, readWavInfo, type PlanarAudio, type Score } from '@kieranklaassen/live-mix'

import { brushLaneId, brushTrackName, brushTrimId, sampleSourceId } from '@/audio/arrangement-score'
import { FACTORY_SAMPLE_ID_BASE } from '@/audio/factory-sounds'
import { nextTakeSampleId, takeUrl } from '@/audio/takes'

import { soundsOf } from './arrangement'
import type { MadeLibrary } from './made-library'
import { isAllowedSampleUrl } from './sample-drag'
import { isRecord, madeSoundsIn, type TakeShelf } from './saved-sessions'
import { crc32 } from './zip'

/**
 * True for a sound that is an audio file: a Local one (ids count down from
 * minus one) or a Library one (the server's ids, from one up to where the
 * factory sounds begin).
 */
export function isFileSampleId(sampleId: number): boolean {
  return Number.isSafeInteger(sampleId) && (sampleId < 0 || (sampleId >= 1 && sampleId < FACTORY_SAMPLE_ID_BASE))
}

/** What a session file says of an audio file it carries. */
export interface SavedSoundFile {
  /** The sample id the saved score names the sound by: the one it had in the browser that saved it. */
  sampleId: number
  /** A hash of the file's bytes: the same audio has the same uid wherever it is met. */
  uid: string
  name: string
  /** The entry of the session file that has the bytes. */
  file: string
  /** The file's media type, `audio/mpeg` for an MP3; empty when nothing said what it is. */
  type: string
}

/** An audio file on its way into a session file: what will be said of it, and its bytes as they are. */
export interface CarriedSoundFile extends Omit<SavedSoundFile, 'file'> {
  bytes: Uint8Array
}

/** Structural check for an audio file's entry read back from a session file. */
export function isSavedSoundFile(value: unknown): value is SavedSoundFile {
  return (
    isRecord(value) &&
    typeof value.sampleId === 'number' &&
    isFileSampleId(value.sampleId) &&
    typeof value.uid === 'string' &&
    value.uid !== '' &&
    typeof value.name === 'string' &&
    typeof value.file === 'string' &&
    value.file !== '' &&
    typeof value.type === 'string'
  )
}

// What kind of file it is ------------------------------------------------------------

/**
 * The kinds of audio file the app takes in (local-folder.ts, and what the
 * Rails app lets into the Library), each extension with a media type it goes
 * by. The first row of an extension has its usual type, and the first row of
 * a type its usual extension.
 */
const KINDS: readonly (readonly [extension: string, type: string])[] = [
  ['wav', 'audio/wav'],
  ['wave', 'audio/wav'],
  ['wav', 'audio/wave'],
  ['mp3', 'audio/mpeg'],
  ['mp3', 'audio/mp3'],
  ['m4a', 'audio/mp4'],
  ['m4a', 'audio/m4a'],
  ['aac', 'audio/aac'],
  ['flac', 'audio/flac'],
  ['ogg', 'audio/ogg'],
  ['aif', 'audio/aiff'],
  ['aiff', 'audio/aiff'],
]

/** A file name's extension when it is one of an audio file's, in lower case. */
function audioExtension(name: string): string | null {
  const extension = name.slice(name.lastIndexOf('.') + 1).toLowerCase()
  return name.includes('.') && KINDS.some(([known]) => known === extension) ? extension : null
}

/** A media type as it is compared: without its parameters, in lower case. */
function bareType(type: string): string {
  return type.split(';')[0].trim().toLowerCase()
}

/**
 * The media type a carried file is written down with: what it was served as,
 * and when that says nothing of the kind of file, what its name says.
 */
export function soundFileType(name: string, served: string): string {
  const type = bareType(served)
  if (type !== '' && type !== 'application/octet-stream') return type
  const extension = audioExtension(name)
  return KINDS.find(([known]) => known === extension)?.[1] ?? type
}

/**
 * What a carried file's entry in the session file ends in: its name's own
 * extension, else the one its media type goes by (a Library sound's name has
 * none), else `bin`.
 */
export function soundFileExtension(sound: Pick<SavedSoundFile, 'name' | 'type'>): string {
  // `audio/x-wav` and `audio/wav` are the same kind.
  const type = bareType(sound.type).replace('/x-', '/')
  return audioExtension(sound.name) ?? KINDS.find(([, known]) => known === type)?.[0] ?? 'bin'
}

/** How much of the hash is the uid: 32 hex digits, half of a SHA-256. */
const UID_LENGTH = 32

/** The uid of an audio file: a hash of its bytes, in hex. */
export async function soundFileUid(bytes: Uint8Array): Promise<string> {
  const subtle = typeof crypto === 'undefined' ? undefined : crypto.subtle
  if (!subtle) {
    // A page that is not a secure context is handed no hash: a checksum with the length tells files apart there.
    return `crc-${crc32(bytes).toString(16).padStart(8, '0')}-${bytes.length.toString(16)}`
  }
  const digest = new Uint8Array(await subtle.digest('SHA-256', bytes as BufferSource))
  return Array.from(digest, (byte) => byte.toString(16).padStart(2, '0'))
    .join('')
    .slice(0, UID_LENGTH)
}

// Reading and decoding a file ---------------------------------------------------------

/** What saving and opening need of the page to carry audio files (use-saved-sessions.ts). */
export interface SoundFileHost {
  /**
   * A sound as the browser lists it now, with where its audio is: a Local
   * sound has an address only while its folder is open. Null for one that is
   * not listed.
   */
  listed(sampleId: number): { name: string; url: string } | null
  /** The file at an address, as it is: its bytes, and the media type it was served as. */
  fetch(url: string): Promise<{ bytes: ArrayBuffer; type: string }>
  /** The audio in a file. Throws for a file that is not audio this browser can read. */
  decode(bytes: ArrayBuffer): Promise<PlanarAudio>
}

/** The file at `url`, fetched as it is. Throws when it cannot be had. */
export async function fetchSoundFile(url: string): Promise<{ bytes: ArrayBuffer; type: string }> {
  const response = await fetch(url)
  if (!response.ok) throw new Error(`Sound fetch failed (${response.status})`)
  return { bytes: await response.arrayBuffer(), type: response.headers.get('Content-Type') ?? '' }
}

/**
 * A WAV file of a kind `decodeWav` reads rightly (16 or 24-bit whole numbers,
 * 32-bit float), sample for sample at its own rate; null for anything else.
 */
function plainWav(bytes: ArrayBuffer): PlanarAudio | null {
  try {
    const { format, bitDepth } = readWavInfo(bytes)
    const plain = format === 'float' ? bitDepth === 32 : bitDepth === 16 || bitDepth === 24
    return plain ? decodeWav(bytes) : null
  } catch {
    // Not a WAV, or one cut short.
    return null
  }
}

/**
 * The audio in a file. A plain WAV is read as it is; anything else (an MP3,
 * a FLAC, a WAV of another kind) is decoded by the browser, on `context`
 * when the page has one (the engine's, which is how every other sample is
 * decoded) and otherwise on one made for it. The browser's decoder gives the
 * audio at its context's rate. Throws for a file it cannot read.
 */
export async function decodeSoundFile(bytes: ArrayBuffer, context?: BaseAudioContext | null): Promise<PlanarAudio> {
  const wav = plainWav(bytes)
  if (wav) return wav
  const decoder = context ?? (typeof OfflineAudioContext === 'undefined' ? null : new OfflineAudioContext(1, 1, 48_000))
  if (!decoder) throw new Error('This browser cannot decode audio files.')
  // The decoder takes the bytes for its own: it is handed a copy.
  return planarFromAudioBuffer(await decoder.decodeAudioData(bytes.slice(0)))
}

/** What a browser does by itself: nothing is listed, a file is fetched, and decoded with no engine to decode on. */
export const browserSoundFiles: SoundFileHost = {
  listed: () => null,
  fetch: fetchSoundFile,
  decode: (bytes) => decodeSoundFile(bytes),
}

// Into a session file ----------------------------------------------------------------

/** A sound whose audio file a session file is to carry, as the score has it. */
export interface SoundToCarry {
  sampleId: number
  /** What the score calls it; null for one it has no sound for (a made sound is made from it). */
  name: string | null
  /** Where the score says its audio was first fetched from; empty for a Local sound. */
  url: string
}

/**
 * The Local and Library sounds a score needs the audio files of: the ones a
 * stroke uses, and the ones its made sounds are made from.
 */
export function soundFilesIn(score: Score, made: MadeLibrary): SoundToCarry[] {
  const sounds = soundsOf(score)
  const wanted = new Set<number>()
  for (const sound of sounds) if (sound.strokes > 0 && isFileSampleId(sound.sampleId)) wanted.add(sound.sampleId)
  for (const recipe of madeSoundsIn(score, made)) {
    if (recipe.source !== null && isFileSampleId(recipe.source)) wanted.add(recipe.source)
  }
  return [...wanted].map((sampleId) => {
    const sound = sounds.find((entry) => entry.sampleId === sampleId)
    return { sampleId, name: sound?.name ?? null, url: sound?.url ?? '' }
  })
}

/**
 * The audio files of these sounds, each read as it is for a session file to
 * carry. A sound whose file cannot be read is left out, and the save goes on:
 * a Local sound after a reload, when its folder has not been opened again, or
 * a Library sound the server no longer hands over. Its strokes are silent
 * wherever the file is opened, as they are here.
 */
export async function readSoundFiles(
  sounds: readonly SoundToCarry[],
  host: Pick<SoundFileHost, 'listed' | 'fetch'>,
): Promise<CarriedSoundFile[]> {
  const files: CarriedSoundFile[] = []
  for (const sound of sounds) {
    const listed = host.listed(sound.sampleId)
    // Where it is today, else where it was first fetched from; only from where the app may load a sound.
    const url = listed?.url || sound.url
    if (!url || !isAllowedSampleUrl(url)) continue
    let fetched: { bytes: ArrayBuffer; type: string }
    try {
      fetched = await host.fetch(url)
    } catch {
      continue
    }
    if (fetched.bytes.byteLength === 0) continue
    const bytes = new Uint8Array(fetched.bytes)
    const name = sound.name ?? listed?.name ?? `Sample ${sound.sampleId}`
    files.push({
      sampleId: sound.sampleId,
      uid: await soundFileUid(bytes),
      name,
      type: soundFileType(name, fetched.type),
      bytes,
    })
  }
  return files
}

// Out of a session file ---------------------------------------------------------------

/** The sample ids a saved session names: its sources, and what its made sounds are and are made from. */
function idsNamedBy(saved: { score: unknown; made: readonly unknown[] }): number[] {
  const ids: number[] = []
  const sources = isRecord(saved.score) && Array.isArray(saved.score.sources) ? saved.score.sources : []
  for (const source of sources) {
    if (isRecord(source) && typeof source.id === 'string') ids.push(Number(source.id))
  }
  for (const recipe of saved.made) {
    if (!isRecord(recipe)) continue
    if (typeof recipe.sampleId === 'number') ids.push(recipe.sampleId)
    if (typeof recipe.source === 'number') ids.push(recipe.source)
  }
  return ids
}

/**
 * The saved score with some of its Local and Library sounds written as takes:
 * each under the take's sample id, with the take's url, and no longer marked
 * as a file of the local folder.
 *
 * A sound's number by itself is its source's id and what its clips name, and
 * only those are renumbered: a small number is too easily something else (a
 * marker called "7"). With `brush-` before it, it is in the names of its
 * track, the trim on that track and the level lane, wherever they are
 * referred to.
 */
function soundsAsTakes(score: unknown, takes: ReadonlyMap<number, number>): unknown {
  if (!isRecord(score)) return score
  const sources = new Map<string, number>()
  const names = new Map<string, string>()
  for (const [from, to] of takes) {
    sources.set(sampleSourceId(from), to)
    names.set(brushTrackName(from), brushTrackName(to))
    names.set(brushTrimId(from), brushTrimId(to))
    names.set(brushLaneId(from), brushLaneId(to))
  }
  const renamed = (value: unknown, key?: string): unknown => {
    if (typeof value === 'string') {
      const take = key === 'sourceId' ? sources.get(value) : undefined
      return take === undefined ? (names.get(value) ?? value) : sampleSourceId(take)
    }
    if (Array.isArray(value)) return value.map((inner) => renamed(inner))
    if (!isRecord(value)) return value
    return Object.fromEntries(
      Object.entries(value).map(([name, inner]) => [names.get(name) ?? name, renamed(inner, name)]),
    )
  }
  const asTake = (source: unknown): unknown => {
    const take = isRecord(source) && typeof source.id === 'string' ? sources.get(source.id) : undefined
    if (!isRecord(source) || take === undefined) return source
    const { local: _local, ...meta } = isRecord(source.meta) ? source.meta : {}
    return { ...source, id: sampleSourceId(take), url: takeUrl(take), meta }
  }
  const out = renamed(score) as Record<string, unknown>
  return { ...out, sources: Array.isArray(out.sources) ? out.sources.map(asTake) : out.sources }
}

/**
 * Brings the audio files a session file carries into this browser, each as a
 * take, and answers with the session as it is to be opened (`unpackSession`):
 * its score and recipes with those sounds written as takes, and `moved`, from
 * `fetchTakes`, with where each of them is here beside the session's own.
 *
 * A file whose audio is already a take here (the session file was opened
 * here before) is not kept twice: the take is found by the uid. One that
 * cannot be decoded is left as it was saved, a Local or a Library sound, and
 * so is one the session file names without carrying: their strokes are
 * silent unless this browser has that very sound, and opening goes on.
 */
export async function adoptSoundFiles(
  file: {
    score: unknown
    made: readonly unknown[]
    files: readonly unknown[]
    soundFile(uid: string): ArrayBuffer | null
  },
  shelf: TakeShelf,
  decode: SoundFileHost['decode'],
  moved: ReadonlyMap<number, number> = new Map(),
  now: number = Date.now(),
): Promise<{ score: unknown; made: readonly unknown[]; moved: Map<number, number> }> {
  const named = idsNamedBy(file)
  // The takes of this session as they are numbered here: no two of its sounds share one.
  const claimed = new Set(moved.values())
  const decoded = new Map<string, PlanarAudio | null>()
  const audioOf = async (uid: string): Promise<PlanarAudio | null> => {
    if (!decoded.has(uid)) {
      const bytes = file.soundFile(uid)
      let audio: PlanarAudio | null = null
      try {
        audio = bytes ? await decode(bytes) : null
      } catch {
        // Not audio this browser can read.
      }
      decoded.set(uid, audio && audio.channels.length > 0 && audio.channels[0].length > 0 ? audio : null)
    }
    return decoded.get(uid) ?? null
  }
  /** The take here for a carried file, kept now if it was not; null when its audio cannot be had. */
  const takeOf = async (entry: SavedSoundFile): Promise<number | null> => {
    // Two sounds of one session with the same audio stay two sounds: the second is kept as a take
    // of its own, under the uid with a count after it, which finds it again the next time.
    for (let copy = 1; ; copy += 1) {
      const uid = copy === 1 ? entry.uid : `${entry.uid}-${copy}`
      let take = await shelf.withUid(uid)
      if (take === null) {
        const audio = await audioOf(entry.uid)
        if (!audio) return null
        const { sampleRate, channels } = audio
        take = await shelf.adopt(
          {
            uid,
            name: entry.name,
            durationSec: channels[0].length / sampleRate,
            channelCount: channels.length,
            sampleRate,
            createdAt: now,
          },
          audio,
        )
      }
      if (!claimed.has(take)) {
        claimed.add(take)
        return take
      }
    }
  }

  // Where each carried sound is here: the sample id the saved score names it by, to its take.
  const here = new Map<number, number>()
  for (const entry of file.files) {
    // Only a sound the session names, and once: a file it has no use for is not kept.
    if (!isSavedSoundFile(entry) || !named.includes(entry.sampleId) || here.has(entry.sampleId)) continue
    const take = await takeOf(entry)
    if (take !== null) here.set(entry.sampleId, take)
  }

  // In the saved score each of them becomes a take, under a take number the session has free, and
  // `moved` says where that take is here: from there it is brought in as a recorded take is.
  const all = new Map(moved)
  const takes = new Map<number, number>()
  for (const [sampleId, take] of here) {
    const saved = nextTakeSampleId([...moved.keys(), ...named, ...takes.values()])
    takes.set(sampleId, saved)
    all.set(saved, take)
  }
  if (takes.size === 0) return { score: file.score, made: file.made, moved: all }
  return {
    score: soundsAsTakes(file.score, takes),
    // A made sound that was made from one of them is made from the take.
    made: file.made.map((recipe) =>
      isRecord(recipe) && typeof recipe.source === 'number' && takes.has(recipe.source)
        ? { ...recipe, source: takes.get(recipe.source) }
        : recipe,
    ),
    moved: all,
  }
}
