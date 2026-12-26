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
// A session saved to the account carries them the same way: the account is
// given each file once, as it is, under the same uid (`keepSoundFiles`), the
// saved session says the same of it, and where the session is opened the
// files are fetched and kept as takes as those of a session file are.
//
// Factory, generated and made sounds are not files: they are rendered again
// from what the session says of them, and are never carried.

import {
  PERFORM_META_KEY,
  decodeWav,
  deskDeviceId,
  planarFromAudioBuffer,
  readWavInfo,
  type PlanarAudio,
  type Score,
} from '@kieranklaassen/live-mix'

import {
  brushLaneId,
  brushTrackName,
  brushTrimId,
  channelGroupName,
  sampleSourceId,
} from '@/audio/arrangement-score'
import { audioExtension, audioExtensionOf, audioTypeOf, decodeAudioFile } from '@/audio/audio-file'
import { FACTORY_SAMPLE_ID_BASE } from '@/audio/factory-sounds'
import { nextTakeSampleId, takeUrl } from '@/audio/takes'

import { soundsOf } from './arrangement'
import type { MadeLibrary } from './made-library'
import { isAllowedSampleUrl } from './sample-drag'
import {
  cueSoundIds,
  cuesIn,
  isRecord,
  madeSoundsIn,
  savedCueSound,
  type SessionServer,
  type TakeShelf,
} from './saved-sessions'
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
  return (extension && audioTypeOf(extension)) ?? type
}

/**
 * What a carried file's entry in the session file ends in: its name's own
 * extension, else the one its media type goes by (a Library sound's name has
 * none), else `bin`.
 */
export function soundFileExtension(sound: Pick<SavedSoundFile, 'name' | 'type'>): string {
  return audioExtension(sound.name) ?? audioExtensionOf(sound.type) ?? 'bin'
}

/** Where a session file has a carried file's bytes; a session in the account says the same of it. */
export const soundFileEntry = (sound: Pick<SavedSoundFile, 'uid' | 'name' | 'type'>): string =>
  `audio/files/${sound.uid}.${soundFileExtension(sound)}`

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
 * a FLAC, an AIFF, a WAV of another kind) is decoded as every sample is
 * (audio-file.ts), on `context` when the page has one (the engine's) and
 * otherwise on one made for it. The browser's decoder gives the audio at its
 * context's rate. Throws for a file it cannot read, saying why.
 */
export async function decodeSoundFile(bytes: ArrayBuffer, context?: BaseAudioContext | null): Promise<PlanarAudio> {
  const wav = plainWav(bytes)
  if (wav) return wav
  const decoder = context ?? (typeof OfflineAudioContext === 'undefined' ? null : new OfflineAudioContext(1, 1, 48_000))
  if (!decoder) throw new Error('This browser cannot decode audio files.')
  // The decoder takes the bytes for its own: it is handed a copy.
  return planarFromAudioBuffer(await decodeAudioFile(decoder, bytes, { keep: true }))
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
  /**
   * What the score calls it, and for a sound it has none for, what the cue that plays it is called; null
   * where neither says (a made sound is made from it). A later save knows the sound again by this
   * (`savedBefore`), so it is read from the score alone and never from what is listed today.
   */
  name: string | null
  /** Where the score says its audio was first fetched from; empty for a Local sound. */
  url: string
}

/**
 * The Local and Library sounds a score needs the audio files of: the ones a
 * stroke uses, the ones a cue plays, and the ones its made sounds are made
 * from.
 */
export function soundFilesIn(score: Score, made: MadeLibrary): SoundToCarry[] {
  const sounds = soundsOf(score)
  const wanted = new Set<number>()
  for (const sound of sounds) if (sound.strokes > 0 && isFileSampleId(sound.sampleId)) wanted.add(sound.sampleId)
  // A cue's sound need not be on the field: the score then has no name for it, and the cue has.
  const cueNames = new Map<number, string>()
  for (const cue of cuesIn(score)) {
    const sampleId = savedCueSound(cue)
    if (sampleId === null || !isFileSampleId(sampleId)) continue
    wanted.add(sampleId)
    if (!cueNames.has(sampleId) && isRecord(cue) && typeof cue.name === 'string' && cue.name !== '') {
      cueNames.set(sampleId, cue.name)
    }
  }
  for (const recipe of madeSoundsIn(score, made)) {
    if (recipe.source !== null && isFileSampleId(recipe.source)) wanted.add(recipe.source)
  }
  return [...wanted].map((sampleId) => {
    const sound = sounds.find((entry) => entry.sampleId === sampleId)
    return { sampleId, name: sound?.name ?? cueNames.get(sampleId) ?? null, url: sound?.url ?? '' }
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
    // A cue may be called anything: where its name says nothing of the kind of file, the name it is listed under may.
    const said = soundFileType(name, fetched.type)
    const type = said === '' || said === 'application/octet-stream' ? soundFileType(listed?.name ?? name, fetched.type) : said
    files.push({ sampleId: sound.sampleId, uid: await soundFileUid(bytes), name, type, bytes })
  }
  return files
}

/** The sounds none of `files` is the file of: the ones that could not be read. */
export function soundsWithoutFile(
  sounds: readonly SoundToCarry[],
  files: readonly Pick<SavedSoundFile, 'sampleId'>[],
): SoundToCarry[] {
  return sounds.filter((sound) => !files.some((file) => file.sampleId === sound.sampleId))
}

/**
 * What an earlier save of the session says of sounds that cannot be read
 * now: `before` is that save's `files`. A sound is known again by its number
 * and its name together, since another machine's save may have given the
 * number to a sound of its own. One with no name to go by (a sound a made
 * sound is made from, on no stroke and behind no cue) is known by its number
 * alone: the first save wrote it down under the name it was listed by, which
 * a later one cannot read, and losing its file is worse than the odd chance
 * of another machine's.
 */
export function savedBefore(missing: readonly SoundToCarry[], before: readonly unknown[]): SavedSoundFile[] {
  return missing.flatMap((sound) => {
    const entry = before.find(
      (saved): saved is SavedSoundFile =>
        isSavedSoundFile(saved) &&
        saved.sampleId === sound.sampleId &&
        (sound.name === null || saved.name === sound.name),
    )
    return entry ? [entry] : []
  })
}

/**
 * The files an earlier copy of the session carries for sounds that cannot be
 * read now, with their bytes: a Local sound after a restart, before its
 * folder is opened again, is silent here and still has its audio in the file
 * the session was last saved to. Saving over that file keeps it.
 */
export function carriedBefore(
  missing: readonly SoundToCarry[],
  before: { files: readonly unknown[]; soundFile(uid: string): ArrayBuffer | null },
): CarriedSoundFile[] {
  return savedBefore(missing, before.files).flatMap(({ file: _file, ...said }) => {
    const bytes = before.soundFile(said.uid)
    return bytes && bytes.byteLength > 0 ? [{ ...said, bytes: new Uint8Array(bytes) }] : []
  })
}

// Into the account --------------------------------------------------------------------

/**
 * Sees to it that the account has the audio files of these sounds, uploading
 * the ones it lacks as they are, and answers what the saved session says of
 * each: the same as a session file does. `read` is what could be read of
 * them here (`readSoundFiles`). A sound that could not be read keeps the file
 * the account was given for it before, when `before` (the `files` of the
 * account's copy, asked for only then) still names one. Null from a server
 * that keeps no audio files: the session is saved without them.
 */
export async function keepSoundFiles(
  server: Pick<SessionServer, 'soundFiles' | 'uploadSoundFile'>,
  sounds: readonly SoundToCarry[],
  read: readonly CarriedSoundFile[],
  before: () => Promise<readonly unknown[]> = async () => [],
): Promise<SavedSoundFile[] | null> {
  if (sounds.length === 0) return []
  const listed = await server.soundFiles()
  if (listed === null) return null
  const inAccount = new Set(listed)
  const files: SavedSoundFile[] = []
  for (const { bytes, ...said } of read) {
    if (!inAccount.has(said.uid)) {
      const type = said.type || 'application/octet-stream'
      await server.uploadSoundFile(said.uid, new Blob([bytes as Uint8Array<ArrayBuffer>], { type }))
      inAccount.add(said.uid)
    }
    files.push({ ...said, file: soundFileEntry(said) })
  }
  const missing = soundsWithoutFile(sounds, read)
  // Only a file the account has can be kept: with none there, its copy is not asked for.
  if (missing.length > 0 && inAccount.size > 0) {
    let earlier: readonly unknown[] = []
    try {
      earlier = await before()
    } catch {
      // The account's copy cannot be read right now: those sounds go without a file.
    }
    for (const entry of savedBefore(missing, earlier)) if (inAccount.has(entry.uid)) files.push(entry)
  }
  return files
}

/**
 * The audio files a session opened from the account needs, fetched as they
 * are: what `adoptSoundFiles` asks a session file for. One that cannot be
 * fetched is left out, and its sound is told of as one that could not be
 * read.
 */
export async function fetchSoundFiles(
  server: Pick<SessionServer, 'soundFile'>,
  files: readonly unknown[],
): Promise<(uid: string) => ArrayBuffer | null> {
  const fetched = new Map<string, ArrayBuffer>()
  for (const entry of files) {
    if (!isSavedSoundFile(entry) || fetched.has(entry.uid)) continue
    try {
      fetched.set(entry.uid, await server.soundFile(entry.uid))
    } catch {
      // Not in the account any more, or the account cannot be reached for it.
    }
  }
  return (uid) => fetched.get(uid) ?? null
}

// Out of a session file ---------------------------------------------------------------

/** A sound a session carries the file of whose audio could not be had where it was opened. */
export interface UnreadSound {
  name: string
  /** Why, as a sentence for the person. */
  why: string
  /** The file that was to be its audio. */
  uid: string
}

/** A carried sound that could not be read here, as the person is told of it: which, and why. */
export type SilentSound = Pick<UnreadSound, 'name' | 'why'>

/**
 * The carried sounds that could not be read, in one line: which, and why. It
 * is what an agent is told. A person reads the same in the panel the top bar
 * opens, a sound to a line, since the bar itself has room for a few words.
 */
export function unreadSoundsNote(unread: readonly SilentSound[]): string | null {
  if (unread.length === 0) return null
  const why = (sound: Pick<UnreadSound, 'why'>) => sound.why.replace(/\.$/, '')
  if (unread.length === 1) return `“${unread[0].name}” is silent here: ${why(unread[0])}.`
  const told = unread.slice(0, 3).map((sound) => `“${sound.name}”: ${why(sound)}`)
  const more = unread.length - told.length
  return `${unread.length} sounds are silent here. ${told.join('. ')}.${more > 0 ? ` And ${more} more.` : ''}`
}

/**
 * The few words the top bar has room for. What matters comes first, so a
 * long name that is cut off takes none of it away.
 */
export function silentSoundsLabel(silent: readonly SilentSound[]): string | null {
  if (silent.length === 0) return null
  return silent.length === 1 ? `Silent here: “${silent[0].name}”` : `Silent here: ${silent.length} sounds`
}

function idsNamedBy(saved: { score: unknown; made: readonly unknown[] }): number[] {
  const ids: number[] = []
  const sources = isRecord(saved.score) && Array.isArray(saved.score.sources) ? saved.score.sources : []
  for (const source of sources) {
    if (isRecord(source) && typeof source.id === 'string') ids.push(Number(source.id))
  }
  // The sounds its cues play, which need not be among the sources.
  if (isRecord(saved.score)) ids.push(...cueSoundIds(saved.score as { meta?: Record<string, unknown> }))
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
    // The bus of a merged channel is named after the sound whose channel it is (`channel-merge.ts`).
    names.set(channelGroupName(from), channelGroupName(to))
    // The strip a desk has on either goes by the name of the channel it is on (`audio/desks.ts`).
    names.set(deskDeviceId(brushTrackName(from)), deskDeviceId(brushTrackName(to)))
    names.set(deskDeviceId(channelGroupName(from)), deskDeviceId(channelGroupName(to)))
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
  // A cue names its sound by the number alone, under `sample`: the same sound, now a take.
  const asCue = (cue: unknown): unknown => {
    const take = isRecord(cue) && typeof cue.sample === 'string' ? sources.get(cue.sample) : undefined
    return isRecord(cue) && take !== undefined ? { ...cue, sample: sampleSourceId(take) } : cue
  }
  const out = renamed(score) as Record<string, unknown>
  const set = isRecord(out.meta) ? out.meta[PERFORM_META_KEY] : undefined
  const meta =
    isRecord(out.meta) && isRecord(set) && Array.isArray(set.cues)
      ? { ...out.meta, [PERFORM_META_KEY]: { ...set, cues: set.cues.map(asCue) } }
      : out.meta
  return {
    ...out,
    ...(meta === undefined ? {} : { meta }),
    sources: Array.isArray(out.sources) ? out.sources.map(asTake) : out.sources,
  }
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
): Promise<{ score: unknown; made: readonly unknown[]; moved: Map<number, number>; unread: UnreadSound[] }> {
  const named = idsNamedBy(file)
  // The takes of this session as they are numbered here: no two of its sounds share one.
  const claimed = new Set(moved.values())
  const decoded = new Map<string, PlanarAudio | null>()
  // Why a file gave no audio, by uid, for the person to be told.
  const why = new Map<string, string>()
  const audioOf = async (uid: string): Promise<PlanarAudio | null> => {
    if (!decoded.has(uid)) {
      const bytes = file.soundFile(uid)
      let audio: PlanarAudio | null = null
      if (!bytes) why.set(uid, 'Its audio is not with the session')
      try {
        audio = bytes ? await decode(bytes) : null
      } catch (error) {
        // Not audio this browser can read.
        why.set(uid, error instanceof Error && error.message ? error.message : 'It is not audio this app can read')
      }
      const sounds = audio !== null && audio.channels.length > 0 && audio.channels[0].length > 0
      if (bytes && audio && !sounds) why.set(uid, 'There is no sound in it')
      decoded.set(uid, sounds ? audio : null)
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
  const unread: UnreadSound[] = []
  const told = new Set<number>()
  for (const entry of file.files) {
    // Only a sound the session names, and once: a file it has no use for is not kept.
    if (!isSavedSoundFile(entry) || !named.includes(entry.sampleId) || here.has(entry.sampleId)) continue
    const take = await takeOf(entry)
    if (take !== null) here.set(entry.sampleId, take)
    else if (!told.has(entry.sampleId)) {
      told.add(entry.sampleId)
      unread.push({ name: entry.name, why: why.get(entry.uid) ?? 'It is not audio this app can read', uid: entry.uid })
    }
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
  if (takes.size === 0) return { score: file.score, made: file.made, moved: all, unread }
  return {
    unread,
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
