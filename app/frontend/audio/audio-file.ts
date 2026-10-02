// The kinds of audio file the app takes in, and how one of them gets through
// the browser's decoder.
//
// Chromium decodes WAV, MP3, FLAC, Ogg (Vorbis, Opus, FLAC) and WebM, and AAC
// where it ships that codec: Chrome and the desktop app do, a plain Chromium
// does not. It has no reader at all for AIFF or CAF, the two a Mac writes by
// itself, nor for a WAV in 64-bit float. All three are plain samples in
// another wrapping, so they are written out again as the WAV of the same
// samples (`forDecoder`) and the browser decodes that like any WAV: at the
// engine's rate, by the same code as every other file.
//
// A file that still does not decode is told apart by how it starts
// (`audioFileKind`), so the person is told why (`whyUnreadable`) and not only
// that it failed. Boundary rule (plan KTD-8 / R16): this module imports
// nothing from Inertia, pages, or server state.

/**
 * The kinds of audio file the app takes in: what a folder under Local lists,
 * and what a session file carries. Each extension with a media type it goes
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
  ['oga', 'audio/ogg'],
  ['opus', 'audio/opus'],
  ['aif', 'audio/aiff'],
  ['aiff', 'audio/aiff'],
  ['aifc', 'audio/aiff'],
  ['caf', 'audio/caf'],
  ['weba', 'audio/webm'],
]

/** A media type as it is compared: without its parameters or an `x-`, in lower case. */
function plainType(type: string): string {
  return type.split(';')[0].trim().toLowerCase().replace('/x-', '/')
}

/** A file name's extension when it is one of an audio file's, in lower case; null for any other name. */
export function audioExtension(name: string): string | null {
  const dot = name.lastIndexOf('.')
  if (dot < 0) return null
  const extension = name.slice(dot + 1).toLowerCase()
  return KINDS.some(([known]) => known === extension) ? extension : null
}

/** True for a file name that ends as an audio file's does. */
export function isAudioFileName(name: string): boolean {
  return audioExtension(name) !== null
}

/** The media type files with this extension usually go by; null for an extension that is no audio file's. */
export function audioTypeOf(extension: string): string | null {
  return KINDS.find(([known]) => known === extension)?.[1] ?? null
}

/** The extension files of this media type usually have (`audio/x-wav` and `audio/wav` are one kind); null for any other type. */
export function audioExtensionOf(type: string): string | null {
  const plain = plainType(type)
  return KINDS.find(([, known]) => known === plain)?.[0] ?? null
}

/** Why a sound has no audio, in words for the person: what a list row and a tool's answer say of it. */
export class UnreadableAudio extends Error {
  constructor(reason: string) {
    super(reason)
    this.name = 'UnreadableAudio'
  }
}

/** The wrapping a file's first bytes show it to have. */
export type AudioContainer =
  | 'wav'
  | 'aiff'
  | 'caf'
  | 'mp3'
  | 'mp4'
  | 'aac'
  | 'flac'
  | 'ogg'
  | 'webm'
  | 'midi'
  | 'wma'
  | 'empty'
  | 'unknown'

/** What a file is, as far as its own bytes say. */
export interface AudioFileKind {
  container: AudioContainer
  /**
   * How the samples are written, where the wrapping says: the format tag of
   * a WAV (`pcm`, `float`, `alaw`, `mulaw`, `adpcm`, or its number), the
   * compression of an AIFF-C, the format of a CAF, the sample entry of an
   * M4A (`mp4a`, `alac`). Null where it does not, or was not found.
   */
  codec: string | null
}

const text = (view: DataView, at: number, length = 4): string => {
  let out = ''
  for (let i = 0; i < length && at + i < view.byteLength; i += 1) out += String.fromCharCode(view.getUint8(at + i))
  return out
}

/** What a WAV's format tag says its samples are. */
function wavCodec(tag: number): string {
  if (tag === 1) return 'pcm'
  if (tag === 3) return 'float'
  if (tag === 6) return 'alaw'
  if (tag === 7) return 'mulaw'
  if (tag === 2 || tag === 0x11) return 'adpcm'
  if (tag === 0x55) return 'mp3'
  return `0x${tag.toString(16)}`
}

interface Chunk {
  id: string
  /** Where the chunk's own bytes start, and how many of them the file has. */
  at: number
  size: number
}

/** The chunks of a RIFF or an IFF file from `start`: four letters, a length, the bytes, padded to an even length. */
function chunks(view: DataView, start: number, littleEndian: boolean): Chunk[] {
  const found: Chunk[] = []
  for (let at = start; at + 8 <= view.byteLength; ) {
    const size = view.getUint32(at + 4, littleEndian)
    const body = at + 8
    // A chunk that says it runs past the end of the file has what is there.
    found.push({ id: text(view, at), at: body, size: Math.min(size, view.byteLength - body) })
    at = body + size + (size % 2)
  }
  return found
}

interface WavFormat {
  tag: number
  channels: number
  sampleRate: number
  bits: number
  data: Chunk | null
}

function readWav(view: DataView): WavFormat | null {
  const parts = chunks(view, 12, true)
  const fmt = parts.find((chunk) => chunk.id === 'fmt ')
  if (!fmt || fmt.size < 16) return null
  let tag = view.getUint16(fmt.at, true)
  // An extensible WAV says what its samples are further in.
  if (tag === 0xfffe && fmt.size >= 26) tag = view.getUint16(fmt.at + 24, true)
  return {
    tag,
    channels: view.getUint16(fmt.at + 2, true),
    sampleRate: view.getUint32(fmt.at + 4, true),
    bits: view.getUint16(fmt.at + 14, true),
    data: parts.find((chunk) => chunk.id === 'data') ?? null,
  }
}

/** The first sample entry of an MP4 file's first track: `mp4a` for AAC, `alac` for Apple Lossless. */
function mp4Codec(view: DataView): string | null {
  let start = 0
  let end = view.byteLength
  for (const wanted of ['moov', 'trak', 'mdia', 'minf', 'stbl', 'stsd']) {
    let found = false
    for (let at = start; at + 8 <= end; ) {
      let size = view.getUint32(at)
      let head = 8
      if (size === 1 && at + 16 <= end) {
        size = Number(view.getBigUint64(at + 8))
        head = 16
      } else if (size === 0) {
        size = end - at
      }
      if (size < head) return null
      if (text(view, at + 4) === wanted) {
        start = at + head
        end = Math.min(end, at + size)
        found = true
        break
      }
      at += size
    }
    if (!found) return null
  }
  // Version and flags, how many entries, then the first: its length and its type.
  return start + 16 <= end ? text(view, start + 12) : null
}

/** MP3 or AAC, for a file that starts with a frame of one of them. */
function frameKind(view: DataView, at: number): 'mp3' | 'aac' | null {
  if (at + 2 > view.byteLength || view.getUint8(at) !== 0xff) return null
  const second = view.getUint8(at + 1)
  if ((second & 0xf6) === 0xf0) return 'aac'
  return (second & 0xe0) === 0xe0 && (second & 0x06) !== 0 ? 'mp3' : null
}

/** What a file is, read from how it starts. Its name is not asked: a file called `.wav` may be anything. */
export function audioFileKind(bytes: ArrayBuffer): AudioFileKind {
  if (bytes.byteLength === 0) return { container: 'empty', codec: null }
  const view = new DataView(bytes)
  const head = text(view, 0)
  const kind = text(view, 8)
  if ((head === 'RIFF' || head === 'RF64' || head === 'BW64') && kind === 'WAVE') {
    const format = readWav(view)
    return { container: 'wav', codec: format ? wavCodec(format.tag) : null }
  }
  if (head === 'FORM' && (kind === 'AIFF' || kind === 'AIFC')) {
    const comm = chunks(view, 12, false).find((chunk) => chunk.id === 'COMM')
    const codec = kind === 'AIFC' && comm && comm.size >= 22 ? text(view, comm.at + 18) : 'NONE'
    return { container: 'aiff', codec }
  }
  if (head === 'caff') {
    // The description comes first: after the eight bytes of the file's header, a chunk's twelve.
    return { container: 'caf', codec: text(view, 8) === 'desc' && view.byteLength >= 32 ? text(view, 28) : null }
  }
  if (head === 'fLaC') return { container: 'flac', codec: null }
  if (head === 'OggS') return { container: 'ogg', codec: null }
  if (head === 'MThd') return { container: 'midi', codec: null }
  if (view.byteLength >= 4 && view.getUint32(0) === 0x1a45dfa3) return { container: 'webm', codec: null }
  if (view.byteLength >= 4 && view.getUint32(0) === 0x3026b275) return { container: 'wma', codec: null }
  if (text(view, 4) === 'ftyp') return { container: 'mp4', codec: mp4Codec(view) }
  if (head.startsWith('ID3') && view.byteLength >= 10) {
    // A tag in front: four bytes of seven bits each say how long it is, and the audio follows.
    const size =
      ((view.getUint8(6) & 0x7f) << 21) |
      ((view.getUint8(7) & 0x7f) << 14) |
      ((view.getUint8(8) & 0x7f) << 7) |
      (view.getUint8(9) & 0x7f)
    return { container: frameKind(view, 10 + size) ?? 'mp3', codec: null }
  }
  const frame = frameKind(view, 0)
  return { container: frame ?? 'unknown', codec: null }
}

// Plain samples in another wrapping --------------------------------------------------

/** Samples as a file holds them, one after another, channel beside channel. */
interface Samples {
  sampleRate: number
  channels: number
  coding: 'int' | 'float' | 'alaw' | 'mulaw'
  /** Bytes of one sample of one channel. */
  width: number
  littleEndian: boolean
  /** Eight-bit samples that count up from nothing, as a WAV's do; an AIFF's and a CAF's count from the middle. */
  unsigned: boolean
  data: Uint8Array
}

const WAV_HEADER = 44

/** The WAV file of these samples, of a kind the browser's decoder reads: whole numbers of 8 to 32 bits, 32-bit float, A-law or µ-law. */
function writeWav(samples: Samples): ArrayBuffer {
  const { sampleRate, channels, coding, littleEndian, data } = samples
  // A 64-bit float is written as a 32-bit one: the engine works in 32 bits anyway.
  const width = coding === 'float' && samples.width === 8 ? 4 : samples.width
  const frames = Math.floor(data.length / (samples.width * channels))
  const count = frames * channels
  const out = new ArrayBuffer(WAV_HEADER + count * width)
  const view = new DataView(out)
  const tag = coding === 'float' ? 3 : coding === 'alaw' ? 6 : coding === 'mulaw' ? 7 : 1
  const ascii = (at: number, word: string) => {
    for (let i = 0; i < word.length; i += 1) view.setUint8(at + i, word.charCodeAt(i))
  }
  ascii(0, 'RIFF')
  view.setUint32(4, out.byteLength - 8, true)
  ascii(8, 'WAVE')
  ascii(12, 'fmt ')
  view.setUint32(16, 16, true)
  view.setUint16(20, tag, true)
  view.setUint16(22, channels, true)
  view.setUint32(24, sampleRate, true)
  view.setUint32(28, sampleRate * channels * width, true)
  view.setUint16(32, channels * width, true)
  view.setUint16(34, width * 8, true)
  ascii(36, 'data')
  view.setUint32(40, count * width, true)

  const body = new Uint8Array(out, WAV_HEADER)
  if (coding === 'float' && samples.width === 8) {
    const from = new DataView(data.buffer, data.byteOffset, data.byteLength)
    for (let i = 0; i < count; i += 1) view.setFloat32(WAV_HEADER + i * 4, from.getFloat64(i * 8, littleEndian), true)
  } else if (width === 1) {
    // A WAV's eight bits count up from nothing.
    if (coding === 'int' && !samples.unsigned) for (let i = 0; i < count; i += 1) body[i] = data[i] ^ 0x80
    else body.set(data.subarray(0, count))
  } else if (littleEndian) {
    body.set(data.subarray(0, count * width))
  } else {
    // The same bytes the other way round, sample by sample.
    const last = width - 1
    for (let at = 0; at < count * width; at += width) {
      for (let i = 0; i < width; i += 1) body[at + i] = data[at + last - i]
    }
  }
  return out
}

/** The samples as they were read, when they are of a kind `writeWav` writes; null for anything else. */
const plainSamples = (samples: Omit<Samples, 'unsigned'> & { unsigned?: boolean }): Samples | null => {
  const { sampleRate, channels, coding, width } = samples
  const widths = coding === 'int' ? [1, 2, 3, 4] : coding === 'float' ? [4, 8] : [1]
  if (!(sampleRate >= 1) || channels < 1 || !widths.includes(width)) return null
  return { unsigned: false, ...samples }
}

/** An 80-bit float, as an AIFF writes its sample rate. */
function extended(view: DataView, at: number): number {
  const exponent = view.getUint16(at) & 0x7fff
  const mantissa = view.getUint32(at + 2) * 2 ** 32 + view.getUint32(at + 6)
  return mantissa === 0 ? 0 : mantissa * 2 ** (exponent - 16383 - 63)
}

/** How an AIFF-C says its samples are written, where they are plain samples. */
const AIFF_CODINGS: Record<string, Pick<Samples, 'coding' | 'littleEndian'> & { width?: number; unsigned?: boolean }> = {
  NONE: { coding: 'int', littleEndian: false },
  twos: { coding: 'int', littleEndian: false },
  sowt: { coding: 'int', littleEndian: true },
  in24: { coding: 'int', littleEndian: false, width: 3 },
  in32: { coding: 'int', littleEndian: false, width: 4 },
  '42ni': { coding: 'int', littleEndian: true, width: 3 },
  '23ni': { coding: 'int', littleEndian: true, width: 4 },
  'raw ': { coding: 'int', littleEndian: false, width: 1, unsigned: true },
  fl32: { coding: 'float', littleEndian: false, width: 4 },
  FL32: { coding: 'float', littleEndian: false, width: 4 },
  fl64: { coding: 'float', littleEndian: false, width: 8 },
  FL64: { coding: 'float', littleEndian: false, width: 8 },
  alaw: { coding: 'alaw', littleEndian: false, width: 1 },
  ALAW: { coding: 'alaw', littleEndian: false, width: 1 },
  ulaw: { coding: 'mulaw', littleEndian: false, width: 1 },
  ULAW: { coding: 'mulaw', littleEndian: false, width: 1 },
}

/** The samples of an AIFF or AIFF-C file; null when it is cut short or its samples are compressed. */
function aiffSamples(view: DataView, codec: string): Samples | null {
  const parts = chunks(view, 12, false)
  const comm = parts.find((chunk) => chunk.id === 'COMM')
  const ssnd = parts.find((chunk) => chunk.id === 'SSND')
  const how = AIFF_CODINGS[codec]
  if (!comm || comm.size < 18 || !ssnd || ssnd.size < 8 || !how) return null
  // The samples start after an offset the chunk names, almost always nought.
  const skip = 8 + view.getUint32(ssnd.at)
  if (skip > ssnd.size) return null
  return plainSamples({
    sampleRate: Math.round(extended(view, comm.at + 8)),
    channels: view.getInt16(comm.at),
    coding: how.coding,
    width: how.width ?? Math.ceil(view.getInt16(comm.at + 6) / 8),
    littleEndian: how.littleEndian,
    unsigned: how.unsigned,
    data: new Uint8Array(view.buffer, view.byteOffset + ssnd.at + skip, ssnd.size - skip),
  })
}

/** The samples of a CAF file; null when it is cut short or its samples are compressed. */
function cafSamples(view: DataView): Samples | null {
  let description: number | null = null
  // The file's header is eight bytes; each chunk is four letters, a 64-bit length and its bytes.
  for (let at = 8; at + 12 <= view.byteLength; ) {
    const id = text(view, at)
    const said = view.getBigInt64(at + 4)
    const body = at + 12
    // The samples' chunk may say it runs to the end of the file, and is then the last one.
    const size = said < 0n ? view.byteLength - body : Math.min(Number(said), view.byteLength - body)
    if (id === 'desc' && size >= 32) description = body
    if (id === 'data') {
      if (description === null || size < 4) return null
      const format = text(view, description + 8)
      const flags = view.getUint32(description + 12)
      const channels = view.getUint32(description + 24)
      const bits = view.getUint32(description + 28)
      const plain = format === 'lpcm'
      if (!plain && format !== 'alaw' && format !== 'ulaw') return null
      return plainSamples({
        sampleRate: Math.round(view.getFloat64(description)),
        channels,
        coding: !plain ? (format === 'alaw' ? 'alaw' : 'mulaw') : flags & 1 ? 'float' : 'int',
        width: plain ? Math.ceil(bits / 8) : 1,
        littleEndian: (flags & 2) !== 0,
        // Four bytes of the chunk count edits; the samples follow.
        data: new Uint8Array(view.buffer, view.byteOffset + body + 4, size - 4),
      })
    }
    at = body + size
  }
  return null
}

/** The samples of a WAV in 64-bit float, which the browser's decoder does not read; null for any other WAV. */
function wideWavSamples(view: DataView): Samples | null {
  const format = readWav(view)
  if (!format || format.tag !== 3 || format.bits !== 64 || !format.data) return null
  return plainSamples({
    sampleRate: format.sampleRate,
    channels: format.channels,
    coding: 'float',
    width: 8,
    littleEndian: true,
    data: new Uint8Array(view.buffer, view.byteOffset + format.data.at, format.data.size),
  })
}

/**
 * What the browser's decoder is handed for a file: the file as it is, or for
 * one it has no reader for (an AIFF, a CAF, a WAV in 64-bit float) the WAV of
 * the same samples. Throws `UnreadableAudio` for a file that is known before
 * it is tried not to decode: an empty one, or an AIFF or a CAF whose samples
 * are compressed.
 */
export function forDecoder(bytes: ArrayBuffer, kind: AudioFileKind = audioFileKind(bytes)): ArrayBuffer {
  const view = new DataView(bytes)
  if (kind.container === 'wav') {
    const wide = kind.codec === 'float' ? wideWavSamples(view) : null
    return wide ? writeWav(wide) : bytes
  }
  if (kind.container !== 'aiff' && kind.container !== 'caf' && kind.container !== 'empty') return bytes
  const samples =
    kind.container === 'aiff' ? aiffSamples(view, kind.codec ?? 'NONE') : kind.container === 'caf' ? cafSamples(view) : null
  if (!samples) throw new UnreadableAudio(whyUnreadable(kind))
  return writeWav(samples)
}

// Why not ----------------------------------------------------------------------------

/** What a compression is called, for the ones a Mac's files are likely to have. */
const CODEC_NAMES: Record<string, string> = {
  'aac ': 'AAC',
  aach: 'AAC',
  aacp: 'AAC',
  alac: 'Apple Lossless',
  ima4: 'IMA 4:1',
  MAC3: 'MACE 3:1',
  MAC6: 'MACE 6:1',
  'GSM ': 'GSM',
  '.mp3': 'MP3',
  opus: 'Opus',
  flac: 'FLAC',
}

const codecName = (codec: string | null): string => (codec ? (CODEC_NAMES[codec] ?? `"${codec.trim()}"`) : 'something compressed')

const CONTAINER_NAMES: Partial<Record<AudioContainer, string>> = {
  wav: 'WAV',
  aiff: 'AIFF',
  caf: 'CAF',
  mp3: 'MP3',
  mp4: 'M4A',
  aac: 'AAC',
  flac: 'FLAC',
  ogg: 'Ogg',
  webm: 'WebM',
}

/** What tells the reason apart where the file alone does not: whether this browser has an AAC decoder at all. */
export interface DecoderAbilities {
  aac: boolean
}

/** Whether this browser decodes AAC: Chrome and the desktop app do, a Chromium built without it does not. */
export function decoderAbilities(): DecoderAbilities {
  try {
    const probe = typeof document === 'undefined' ? null : document.createElement('audio')
    return { aac: !probe || probe.canPlayType('audio/mp4; codecs="mp4a.40.2"') !== '' }
  } catch {
    return { aac: true }
  }
}

/**
 * Why a file of this kind did not decode, in a sentence or two for the
 * person: what it holds that cannot be read here, and what can be.
 */
export function whyUnreadable(kind: AudioFileKind, can: DecoderAbilities = { aac: true }): string {
  const { container, codec } = kind
  const damaged = `This ${CONTAINER_NAMES[container] ?? 'audio'} file is damaged or cut short.`
  const noAac = 'This browser cannot decode AAC. Chrome and the desktop app can.'
  switch (container) {
    case 'empty':
      return 'The file is empty.'
    case 'midi':
      return 'A MIDI file holds notes, not sound.'
    case 'wma':
      return 'Windows Media Audio cannot be decoded here.'
    case 'aiff':
      return codec && !(codec in AIFF_CODINGS)
        ? `An AIFF-C file compressed as ${codecName(codec)} cannot be decoded here. Plain AIFF can.`
        : damaged
    case 'caf':
      return codec && codec !== 'lpcm' && codec !== 'alaw' && codec !== 'ulaw'
        ? `A CAF file with ${codecName(codec)} inside cannot be decoded here. One with plain samples can.`
        : damaged
    case 'mp4':
      if (codec === 'alac') return 'Apple Lossless (ALAC) cannot be decoded here. AAC in an M4A file can, and so can FLAC.'
      if (codec === 'mp4a') return can.aac ? damaged : noAac
      return codec ? `An M4A file with ${codecName(codec)} inside cannot be decoded here. One with AAC can.` : damaged
    case 'aac':
      return can.aac ? damaged : noAac
    case 'wav':
      if (codec === 'adpcm') return 'A WAV file compressed as ADPCM cannot be decoded here. Plain WAV can.'
      return codec && !['pcm', 'float', 'alaw', 'mulaw'].includes(codec)
        ? 'This WAV file is compressed in a way that cannot be decoded here. Plain WAV can.'
        : damaged
    case 'ogg':
      return 'This Ogg file is damaged, or holds something other than Vorbis, Opus or FLAC.'
    case 'unknown':
      return 'This is not an audio file the app knows, whatever its name says.'
    default:
      return damaged
  }
}

/**
 * The audio in a file, decoded by the browser on `context`, at that context's
 * rate. An AIFF, a CAF or a WAV in 64-bit float goes through as the WAV of
 * the same samples (`forDecoder`). Rejects with `UnreadableAudio`, which says
 * why, for a file that cannot be decoded.
 *
 * The decoder takes the bytes it is handed for its own; with `keep` it is
 * handed a copy, and `bytes` can be read afterwards.
 */
export async function decodeAudioFile(
  context: Pick<BaseAudioContext, 'decodeAudioData'>,
  bytes: ArrayBuffer,
  { keep = false }: { keep?: boolean } = {},
): Promise<AudioBuffer> {
  // Read before the decoder has the bytes: they are gone from here once it does.
  const kind = audioFileKind(bytes)
  const given = forDecoder(bytes, kind)
  try {
    return await context.decodeAudioData(keep && given === bytes ? bytes.slice(0) : given)
  } catch {
    throw new UnreadableAudio(whyUnreadable(kind, decoderAbilities()))
  }
}
