// Instruments as files: an `.sfz` or a `.dspreset` file with its samples
// beside it, read into a made instrument and written back out.
//
//   picked files ──→ the instrument file's text ──→ zones (the library's readers)
//                └─→ the samples it names, decoded ──→ one recording ──→ a made instrument
//
// The library reads and writes the two formats (`parseSfz`, `parseDspreset`,
// `writeSfz`, `writeDspreset`); this module finds the instrument file among
// what was picked, finds each sample it names, says in plain words what the
// file asks for that is not played, and lays the result out as
// `made-instruments.ts` keeps it. There is no reader for any other format.
//
// Decoding is handed in, so this runs the same in a test and on the page.
//
// Boundary rule (plan KTD-8 / R16): no Inertia, pages, or server state here.

import type { PlanarAudio } from '@kieranklaassen/live-mix'
import {
  compactZone,
  parseDspreset,
  parseSfz,
  planZoneLoad,
  writeDspreset,
  writeSfz,
  type ParsedInstrument,
  type UnsupportedFeature,
  type Zone,
  type ZoneMap,
  type ZonePlan,
  type ZoneSampleInfo,
} from '@kieranklaassen/live-mix/dsp'

import type { LaidInstrument } from './instrument-zones'
import { ZONE_CAPACITY, instrumentName, layInstrumentSheet, megabytes, type MadeInstrument, type SheetSound } from './made-instruments'

/** The file kinds an instrument is read from and written as. */
export type InstrumentFormat = 'sfz' | 'dspreset'
export const INSTRUMENT_FORMATS: readonly InstrumentFormat[] = ['sfz', 'dspreset']

/** A file the person picked: its path as far as the browser says (a folder pick gives the path inside the folder), and its bytes. */
export interface PickedFile {
  path: string
  bytes: () => Promise<ArrayBuffer>
}

/** A picked `File` as this module takes it. */
export function pickedFile(file: File): PickedFile {
  const inFolder = (file as File & { webkitRelativePath?: string }).webkitRelativePath
  return { path: inFolder && inFolder !== '' ? inFolder : file.name, bytes: () => file.arrayBuffer() }
}

const normal = (path: string) => path.replace(/\\/g, '/').replace(/^\.\//, '').toLowerCase()
const folderOf = (path: string) => normal(path).split('/').slice(0, -1).join('/')

export function instrumentFormatOf(path: string): InstrumentFormat | null {
  const lower = path.toLowerCase()
  return lower.endsWith('.sfz') ? 'sfz' : lower.endsWith('.dspreset') ? 'dspreset' : null
}

/** The instrument file among what was picked: the first by path, and how many there were. */
export function findInstrumentFile(files: readonly PickedFile[]): { file: PickedFile; format: InstrumentFormat; others: number } | null {
  const found = files.filter((file) => instrumentFormatOf(file.path) !== null).sort((a, b) => (normal(a.path) < normal(b.path) ? -1 : 1))
  const file = found[0]
  return file ? { file, format: instrumentFormatOf(file.path)!, others: found.length - 1 } : null
}

/** Folds `a/b/../c` to `a/c`. */
function settle(path: string): string {
  const out: string[] = []
  for (const part of normal(path).split('/')) {
    if (part === '' || part === '.') continue
    if (part === '..') out.pop()
    else out.push(part)
  }
  return out.join('/')
}

/**
 * The picked file a sample path names: the path from the instrument file's
 * folder if a file is there, else the longest tail of the path that one
 * picked file ends with, else a file of the same name. A pick of loose files
 * has no folders, so the name is all there is to go by.
 */
export function findSampleFile(sample: string, from: string, files: readonly PickedFile[]): PickedFile | null {
  const wanted = settle(sample)
  const beside = settle(`${folderOf(from)}/${sample}`)
  const exact = files.find((file) => settle(file.path) === beside)
  if (exact) return exact
  const parts = wanted.split('/')
  for (let from = 0; from < parts.length; from += 1) {
    const tail = parts.slice(from).join('/')
    const ending = files.filter((file) => settle(file.path) === tail || settle(file.path).endsWith(`/${tail}`))
    if (ending.length > 0) return ending[0]!
  }
  return null
}

/** The sample rate a WAV or FLAC file says it has; null for other files, or when it does not say. */
export function fileSampleRate(bytes: ArrayBuffer): number | null {
  const view = new DataView(bytes)
  const tag = (at: number) => (at + 4 <= view.byteLength ? String.fromCharCode(view.getUint8(at), view.getUint8(at + 1), view.getUint8(at + 2), view.getUint8(at + 3)) : '')
  if (tag(0) === 'RIFF' && tag(8) === 'WAVE') {
    let at = 12
    while (at + 8 <= view.byteLength) {
      const size = view.getUint32(at + 4, true)
      if (tag(at) === 'fmt ' && at + 16 <= view.byteLength) return view.getUint32(at + 12, true) || null
      at += 8 + size + (size % 2)
    }
    return null
  }
  // FLAC: the stream info block follows the marker; its rate is 20 bits, ten bytes into the block's body.
  if (tag(0) === 'fLaC' && view.byteLength >= 22) return ((view.getUint8(18) << 12) | (view.getUint8(19) << 4) | (view.getUint8(20) >> 4)) || null
  return null
}

/** An instrument file as it was read, before anything is made of it. */
export interface ReadInstrumentFile {
  name: string
  format: InstrumentFormat
  /** The zones, each naming a sound by the path the file wrote; frames are in the frames of `samples`. */
  map: ZoneMap
  /** The sounds that were found and decoded, by the path the file wrote. */
  samples: Record<string, PlanarAudio>
  hints: ParsedInstrument['hints']
  /** What the file asks for that is not played here. */
  unsupported: UnsupportedFeature[]
  /** What the reader had to say, each a sentence. */
  warnings: string[]
  /** Samples the file names that were not among the picked files, or could not be decoded, with why. */
  missing: { sample: string; why: string }[]
  /** Other instrument files that were picked and not opened. */
  others: number
}

const FRAME_FIELDS = ['start', 'end'] as const

/** A zone's frame counts moved from the file's own rate to the rate it was decoded at. */
function atRate(zone: Zone, ratio: number): Zone {
  if (ratio === 1) return zone
  const next: Zone = { ...zone }
  for (const field of FRAME_FIELDS) if (next[field] !== undefined) next[field] = Math.round(next[field]! * ratio)
  if (next.loop) {
    next.loop = { ...next.loop }
    for (const field of ['start', 'end', 'crossfade'] as const) if (next.loop[field] !== undefined) next.loop[field] = Math.round(next.loop[field]! * ratio)
  }
  return next
}

const hasFrames = (zone: Zone) => zone.start !== undefined || zone.end !== undefined || zone.loop?.start !== undefined || zone.loop?.end !== undefined || zone.loop?.crossfade !== undefined

/**
 * Reads the instrument file among `files` and decodes the samples it names.
 * Null when no `.sfz` or `.dspreset` file was picked. Never throws for a
 * file that makes no sense: it then has no zones, and the warnings say why.
 */
export async function readInstrumentFile(files: readonly PickedFile[], decode: (bytes: ArrayBuffer) => Promise<PlanarAudio>): Promise<ReadInstrumentFile | null> {
  const found = findInstrumentFile(files)
  if (!found) return null
  const decoder = new TextDecoder()
  const text = decoder.decode(await found.file.bytes())
  const name = instrumentName((found.file.path.replace(/\\/g, '/').split('/').pop() ?? '').replace(/\.(sfz|dspreset)$/i, '')) || 'Instrument'
  let parsed: ParsedInstrument
  if (found.format === 'sfz') {
    // What an #include may name: every other SFZ text that was picked.
    const includes = new Map<string, string>()
    for (const file of files) {
      if (file !== found.file && /\.sfz$/i.test(file.path)) includes.set(settle(file.path), decoder.decode(await file.bytes()))
    }
    const include = (path: string) => {
      const beside = settle(`${folderOf(found.file.path)}/${path}`)
      for (const [at, body] of includes) if (at === beside || at === settle(path) || at.endsWith(`/${settle(path)}`)) return body
      return undefined
    }
    parsed = parseSfz(text, { name, include })
  } else {
    parsed = parseDspreset(text, { name })
  }
  const samples: Record<string, PlanarAudio> = {}
  const ratios = new Map<string, number | null>()
  const missing: { sample: string; why: string }[] = []
  for (const sample of [...new Set(parsed.map.zones.map((zone) => zone.sample))]) {
    const file = findSampleFile(sample, found.file.path, files)
    if (!file) {
      missing.push({ sample, why: 'it was not among the files that were picked' })
      continue
    }
    try {
      const bytes = await file.bytes()
      const rate = fileSampleRate(bytes)
      const audio = await decode(bytes)
      samples[sample] = audio
      ratios.set(sample, rate === null ? null : audio.sampleRate / rate)
    } catch (failure) {
      missing.push({ sample, why: failure instanceof Error ? failure.message : 'it could not be decoded' })
    }
  }
  const warnings = [...parsed.warnings]
  const unsure = new Set<string>()
  const zones = parsed.map.zones.map((zone) => {
    const ratio = ratios.get(zone.sample)
    if (ratio === null && hasFrames(zone)) unsure.add(zone.sample)
    return atRate(zone, ratio ?? 1)
  })
  if (unsure.size > 0) warnings.push(`${unsure.size} ${unsure.size === 1 ? 'sample has' : 'samples have'} start, end or loop points and a sample rate that could not be read from the file, so those points may be a little off.`)
  return { name: parsed.map.name ?? name, format: found.format, map: { name: parsed.map.name ?? name, zones }, samples, hints: parsed.hints, unsupported: parsed.unsupported, warnings, missing, others: found.others }
}

const sizes = (samples: Readonly<Record<string, PlanarAudio>>): Record<string, ZoneSampleInfo> => {
  const out: Record<string, ZoneSampleInfo> = {}
  for (const [name, audio] of Object.entries(samples)) out[name] = { frames: audio.channels[0]?.length ?? 0, channels: Math.min(2, audio.channels.length), sampleRate: audio.sampleRate }
  return out
}

/** Whether a read instrument fits the Zone Sampler whole, and what loading less of it would leave out. */
export function planInstrumentFile(read: Pick<ReadInstrumentFile, 'map' | 'samples'>, thin = false): ZonePlan {
  return planZoneLoad(read.map, sizes(read.samples), ZONE_CAPACITY, { overBudget: thin ? 'thin' : 'refuse' })
}

/**
 * A read instrument laid out to be made: the sounds its plan uses as one
 * recording (folded to mono where the plan says so, all at one rate) and
 * its zones. Null when the plan does not go ahead or nothing is left.
 */
export function layInstrumentFile(read: Pick<ReadInstrumentFile, 'samples'>, plan: ZonePlan): LaidInstrument | null {
  if (!plan.ok || plan.zones.length === 0) return null
  const used = plan.samples.filter((name) => read.samples[name])
  const first = read.samples[used[0] ?? '']
  if (!first) return null
  const sheet: SheetSound[] = used.map((name) => {
    const audio = read.samples[name]!
    const [left, right] = audio.channels
    if (!right || !left) return { name, channels: left ? [left] : [] }
    if (!plan.mono) return { name, channels: [left, right] }
    const folded = new Float32Array(left.length)
    for (let index = 0; index < left.length; index += 1) folded[index] = (left[index]! + right[index]!) * 0.5
    return { name, channels: [folded] }
  })
  const laid = layInstrumentSheet(sheet, first.sampleRate)
  return { audio: laid.audio, sounds: laid.sounds, zones: plan.zones.map(compactZone) }
}

const THINNED: Record<string, string> = {
  mono: 'stereo folded to mono',
  'round-robin': 'one take of each round robin kept',
  velocity: 'one velocity layer kept',
  keys: 'every other sampled key left out',
}

const few = (names: readonly string[], most = 4) => (names.length <= most ? names.join(', ') : `${names.slice(0, most).join(', ')} and ${names.length - most} more`)

/** What a read instrument file has to say, in plain sentences: what is not played, what is missing, what did not fit. */
export function instrumentFileReport(read: ReadInstrumentFile, plan: ZonePlan): string[] {
  const lines: string[] = []
  if (read.map.zones.length === 0) lines.push(`“${read.name}” has no zones that could be read, so there is nothing to play.`)
  if (read.unsupported.length > 0) {
    lines.push(`The file asks for things that are not played here: ${few(read.unsupported.map((one) => `${one.name} (${one.count} ${one.count === 1 ? 'place' : 'places'})`), 8)}. The rest of it plays.`)
  }
  for (const warning of read.warnings) lines.push(warning)
  if (read.missing.length > 0) {
    const absent = read.missing.filter((one) => one.why.startsWith('it was not among'))
    const unread = read.missing.filter((one) => !absent.includes(one))
    if (absent.length > 0) lines.push(`${absent.length} ${absent.length === 1 ? 'sample the file names was' : 'samples the file names were'} not among the files that were picked: ${few(absent.map((one) => one.sample))}. ${absent.length === 1 ? 'Its zones are' : 'Their zones are'} left out; pick the file together with its samples, or its whole folder.`)
    if (unread.length > 0) lines.push(`${unread.length} ${unread.length === 1 ? 'sample' : 'samples'} could not be decoded: ${few(unread.map((one) => one.sample))}. ${unread.length === 1 ? 'Its zones are' : 'Their zones are'} left out.`)
  }
  if (read.others > 0) lines.push(`${read.others} more instrument ${read.others === 1 ? 'file was' : 'files were'} picked: the first by name was opened.`)
  if (!plan.ok) {
    lines.push(
      plan.bytes > plan.budgetBytes
        ? `It needs ${megabytes(plan.bytes)} of sample memory and the Zone Sampler has ${megabytes(plan.budgetBytes)}, so it was not loaded. Load less loads it thinned until it fits: stereo folded to mono, then one take of each round robin, then one velocity layer, then every other sampled key.`
        : `It was not loaded: ${plan.reason}.`,
    )
  } else if (plan.thinned.length > 0) {
    lines.push(`To fit ${megabytes(plan.budgetBytes)} it was loaded with ${plan.thinned.map((step) => THINNED[step.step] ?? step.step).join(', ')}. The keys left out play the nearest one that is kept.`)
  }
  return lines
}

/** A name a file can have on any system: what is not a letter, a digit, a space or one of `-_.` goes. */
export function safeFileName(name: string): string {
  return name.replace(/♯/g, 's').replace(/♭/g, 'b').replace(/[^A-Za-z0-9 _.-]+/g, '_').replace(/^[ .]+|[ .]+$/g, '') || 'sound'
}

/** A file of an exported instrument. */
export interface InstrumentFileEntry {
  name: string
  bytes: Uint8Array
}

/** An instrument written out: its files, and what the format could not hold. */
export interface WrittenInstrumentFiles {
  /** The instrument file first, then its samples under `samples/`. */
  files: InstrumentFileEntry[]
  warnings: string[]
}

/**
 * Writes a made instrument as a file of another tool's kind with its samples
 * beside it: `<name>.sfz` or `<name>.dspreset`, and each sound as a WAV file
 * under `samples/`. `encode` makes the WAV bytes of a sound.
 */
export function writeInstrumentFiles(
  instrument: Pick<MadeInstrument, 'name' | 'sounds' | 'zones' | 'attackSec' | 'releaseSec'>,
  take: PlanarAudio,
  format: InstrumentFormat,
  encode: (audio: PlanarAudio) => ArrayBuffer,
): WrittenInstrumentFiles {
  const [left, right] = take.channels
  const paths = new Map<string, string>()
  const files: InstrumentFileEntry[] = []
  const taken = new Set<string>()
  const warnings: string[] = []
  for (const sound of instrument.sounds) {
    const end = sound.start + sound.frames
    if (!left || end > left.length) {
      warnings.push(`The sound “${sound.name}” is not whole in the instrument's recording, so it was left out.`)
      continue
    }
    const stem = safeFileName((sound.name.replace(/\\/g, '/').split('/').pop() ?? '').replace(/\.[a-z0-9]{2,5}$/i, ''))
    let path = `samples/${stem}.wav`
    for (let count = 2; taken.has(path.toLowerCase()); count += 1) path = `samples/${stem} ${count}.wav`
    taken.add(path.toLowerCase())
    paths.set(sound.name, path)
    const channels = [left.subarray(sound.start, end)]
    if (sound.channels === 2 && right) channels.push(right.subarray(sound.start, end))
    files.push({ name: path, bytes: new Uint8Array(encode({ sampleRate: take.sampleRate, channels })) })
  }
  const map: ZoneMap = { name: instrument.name, zones: instrument.zones.filter((zone) => paths.has(zone.sample)).map((zone) => ({ ...zone, sample: paths.get(zone.sample)! })) }
  const options = { sampleRate: () => take.sampleRate }
  const written = format === 'sfz' ? writeSfz(map, options) : writeDspreset(map, options)
  warnings.push(...written.warnings)
  if (instrument.attackSec !== undefined || instrument.releaseSec !== undefined) warnings.push('The attack and release this instrument was opened with are not written: they are the Zone Sampler\'s knobs here.')
  return { files: [{ name: `${safeFileName(instrument.name)}.${format}`, bytes: new TextEncoder().encode(written.text) }, ...files], warnings }
}
