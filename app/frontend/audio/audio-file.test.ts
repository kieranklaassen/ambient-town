import { describe, expect, it, vi } from 'vitest'

import { decodeWav, encodeWav, readWavInfo } from '@kieranklaassen/live-mix'

import {
  UnreadableAudio,
  audioExtension,
  audioExtensionOf,
  audioFileKind,
  audioTypeOf,
  decodeAudioFile,
  forDecoder,
  isAudioFileName,
  whyUnreadable,
} from './audio-file'

// Files built here byte by byte, the way each format's own description says ---------

const ascii = (word: string): number[] => [...word].map((letter) => letter.charCodeAt(0))
const u16be = (value: number): number[] => [(value >> 8) & 0xff, value & 0xff]
const u32be = (value: number): number[] => [(value >>> 24) & 0xff, (value >> 16) & 0xff, (value >> 8) & 0xff, value & 0xff]
const u16le = (value: number): number[] => [value & 0xff, (value >> 8) & 0xff]
const u32le = (value: number): number[] => [value & 0xff, (value >> 8) & 0xff, (value >> 16) & 0xff, (value >>> 24) & 0xff]
const bytesOf = (parts: number[]): ArrayBuffer => new Uint8Array(parts).buffer

/** A whole number written in `width` bytes, the big end first or last. */
function int(value: number, width: number, littleEndian: boolean): number[] {
  const out: number[] = []
  for (let i = 0; i < width; i += 1) out.push((value >> (8 * i)) & 0xff)
  return littleEndian ? out : out.reverse()
}

function float(value: number, width: 4 | 8, littleEndian: boolean): number[] {
  const view = new DataView(new ArrayBuffer(width))
  if (width === 4) view.setFloat32(0, value, littleEndian)
  else view.setFloat64(0, value, littleEndian)
  return [...new Uint8Array(view.buffer)]
}

/** A sample rate as an AIFF writes it: an 80-bit float. */
function extended(rate: number): number[] {
  let exponent = 16383 + 63
  let mantissa = BigInt(rate)
  while (mantissa < 1n << 63n) {
    mantissa <<= 1n
    exponent -= 1
  }
  return [...u16be(exponent), ...u32be(Number(mantissa >> 32n)), ...u32be(Number(mantissa & 0xffffffffn))]
}

const iffChunk = (id: string, body: number[]): number[] => [
  ...ascii(id),
  ...u32be(body.length),
  ...body,
  ...(body.length % 2 ? [0] : []),
]

interface AiffOptions {
  channels?: number
  sampleRate?: number
  bits?: number
  /** The compression an AIFF-C names; left out, the file is a plain AIFF. */
  compression?: string
  /** Bytes the samples' chunk says come before the samples. */
  offset?: number
}

function aiff(data: number[], { channels = 1, sampleRate = 44100, bits = 16, compression, offset = 0 }: AiffOptions = {}): ArrayBuffer {
  const frames = Math.floor(data.length / (channels * Math.ceil(bits / 8)))
  const comm = [...u16be(channels), ...u32be(frames), ...u16be(bits), ...extended(sampleRate)]
  // An AIFF-C adds what the samples are compressed as, and a name for it that is counted first.
  if (compression) comm.push(...ascii(compression), 0, 0)
  const ssnd = [...u32be(offset), ...u32be(0), ...new Array<number>(offset).fill(0xee), ...data]
  const body = [
    ...ascii(compression ? 'AIFC' : 'AIFF'),
    ...iffChunk('NAME', ascii('odd')),
    ...iffChunk('COMM', comm),
    ...iffChunk('SSND', ssnd),
  ]
  return bytesOf([...ascii('FORM'), ...u32be(body.length), ...body])
}

interface CafOptions {
  channels?: number
  sampleRate?: number
  bits?: number
  format?: string
  /** Bit 0: floats. Bit 1: the little end first. */
  flags?: number
  /** The samples' chunk says it runs to the end of the file. */
  openEnded?: boolean
}

function caf(data: number[], { channels = 1, sampleRate = 44100, bits = 16, format = 'lpcm', flags = 0, openEnded = false }: CafOptions = {}): ArrayBuffer {
  const width = Math.ceil(bits / 8)
  const size64 = (size: number): number[] => (size < 0 ? new Array<number>(8).fill(0xff) : [...u32be(0), ...u32be(size)])
  const desc = [
    ...float(sampleRate, 8, false),
    ...ascii(format),
    ...u32be(flags),
    ...u32be(width * channels),
    ...u32be(1),
    ...u32be(channels),
    ...u32be(bits),
  ]
  return bytesOf([
    ...ascii('caff'),
    ...u16be(1),
    ...u16be(0),
    ...ascii('desc'),
    ...size64(desc.length),
    ...desc,
    ...ascii('free'),
    ...size64(3),
    0,
    0,
    0,
    ...ascii('data'),
    ...size64(openEnded ? -1 : data.length + 4),
    ...u32be(0),
    ...data,
  ])
}

function wav(data: number[], { tag = 1, channels = 1, sampleRate = 44100, bits = 16 } = {}): ArrayBuffer {
  const width = bits / 8
  return bytesOf([
    ...ascii('RIFF'),
    ...u32le(36 + data.length),
    ...ascii('WAVE'),
    ...ascii('fmt '),
    ...u32le(16),
    ...u16le(tag),
    ...u16le(channels),
    ...u32le(sampleRate),
    ...u32le(sampleRate * channels * width),
    ...u16le(channels * width),
    ...u16le(bits),
    ...ascii('data'),
    ...u32le(data.length),
    ...data,
  ])
}

/** What a rewritten file's header says, and the bytes of its samples. */
function written(out: ArrayBuffer) {
  const view = new DataView(out)
  return {
    tag: view.getUint16(20, true),
    channels: view.getUint16(22, true),
    sampleRate: view.getUint32(24, true),
    bits: view.getUint16(34, true),
    data: [...new Uint8Array(out, 44)],
    said: view.getUint32(40, true),
  }
}

const close = (values: Float32Array | number[], to: number[], digits = 4) => {
  expect(values).toHaveLength(to.length)
  to.forEach((value, index) => expect(values[index]).toBeCloseTo(value, digits))
}

describe('the kinds of audio file', () => {
  it('knows a file by how its name ends, in either case', () => {
    for (const name of ['a.wav', 'a.WAVE', 'a.mp3', 'a.m4a', 'a.aac', 'a.flac', 'a.ogg', 'a.oga', 'a.opus', 'a.aif', 'a.AIFF', 'a.aifc', 'a.caf', 'a.weba']) {
      expect(isAudioFileName(name), name).toBe(true)
    }
    for (const name of ['notes.txt', 'wav', 'cover.jpg', 'clip.mp4', 'set.als', 'take.mid', '']) {
      expect(isAudioFileName(name), name).toBe(false)
    }
    expect(audioExtension('Pads/Air.Wav')).toBe('wav')
    expect(audioExtension('no extension')).toBeNull()
  })

  it('pairs an extension with the type it usually goes by, and a type with its usual extension', () => {
    expect(audioTypeOf('wav')).toBe('audio/wav')
    expect(audioTypeOf('mp3')).toBe('audio/mpeg')
    expect(audioTypeOf('aif')).toBe('audio/aiff')
    expect(audioTypeOf('caf')).toBe('audio/caf')
    expect(audioTypeOf('txt')).toBeNull()
    expect(audioExtensionOf('audio/x-wav')).toBe('wav')
    expect(audioExtensionOf('Audio/MPEG; charset=binary')).toBe('mp3')
    expect(audioExtensionOf('audio/x-aiff')).toBe('aif')
    expect(audioExtensionOf('audio/x-caf')).toBe('caf')
    expect(audioExtensionOf('audio/ogg')).toBe('ogg')
    expect(audioExtensionOf('text/plain')).toBeNull()
  })
})

describe('what a file is, from how it starts', () => {
  it('tells the wrappings apart whatever the file is called', () => {
    expect(audioFileKind(new ArrayBuffer(0))).toEqual({ container: 'empty', codec: null })
    expect(audioFileKind(wav([0, 0]))).toEqual({ container: 'wav', codec: 'pcm' })
    expect(audioFileKind(wav([0, 0, 0, 0], { tag: 3, bits: 32 }))).toEqual({ container: 'wav', codec: 'float' })
    expect(audioFileKind(wav([0], { tag: 2, bits: 8 }))).toEqual({ container: 'wav', codec: 'adpcm' })
    expect(audioFileKind(aiff([0, 0]))).toEqual({ container: 'aiff', codec: 'NONE' })
    expect(audioFileKind(aiff([0, 0], { compression: 'sowt' }))).toEqual({ container: 'aiff', codec: 'sowt' })
    expect(audioFileKind(caf([0, 0]))).toEqual({ container: 'caf', codec: 'lpcm' })
    expect(audioFileKind(caf([0], { format: 'aac ' }))).toEqual({ container: 'caf', codec: 'aac ' })
    expect(audioFileKind(bytesOf([...ascii('fLaC'), 0, 0]))).toEqual({ container: 'flac', codec: null })
    expect(audioFileKind(bytesOf([...ascii('OggS'), 0, 0]))).toEqual({ container: 'ogg', codec: null })
    expect(audioFileKind(bytesOf([...ascii('MThd'), 0, 0]))).toEqual({ container: 'midi', codec: null })
    expect(audioFileKind(bytesOf([0x1a, 0x45, 0xdf, 0xa3, 0]))).toEqual({ container: 'webm', codec: null })
    expect(audioFileKind(bytesOf([0x30, 0x26, 0xb2, 0x75, 0]))).toEqual({ container: 'wma', codec: null })
    expect(audioFileKind(bytesOf(ascii('this is not audio at all')))).toEqual({ container: 'unknown', codec: null })
  })

  it('knows an MP3 from an AAC by its first frame, behind a tag too', () => {
    expect(audioFileKind(bytesOf([0xff, 0xfb, 0x90, 0x00])).container).toBe('mp3')
    expect(audioFileKind(bytesOf([0xff, 0xf1, 0x50, 0x80])).container).toBe('aac')
    // A tag of three bytes, then the audio.
    const tag = [...ascii('ID3'), 4, 0, 0, 0, 0, 0, 3, 1, 2, 3]
    expect(audioFileKind(bytesOf([...tag, 0xff, 0xfb, 0x90, 0x00])).container).toBe('mp3')
    expect(audioFileKind(bytesOf([...tag, 0xff, 0xf9, 0x50, 0x80])).container).toBe('aac')
    // A tag and nothing readable after it is still most likely an MP3.
    expect(audioFileKind(bytesOf(tag)).container).toBe('mp3')
  })

  it('reads what an M4A holds from its first track', () => {
    const box = (type: string, body: number[]): number[] => [...u32be(body.length + 8), ...ascii(type), ...body]
    const m4a = (entry: string): ArrayBuffer => {
      const stsd = box('stsd', [...u32be(0), ...u32be(1), ...u32be(36), ...ascii(entry), ...new Array<number>(28).fill(0)])
      const moov = box('moov', [
        ...box('mvhd', new Array<number>(20).fill(0)),
        ...box('trak', [...box('tkhd', [0, 0, 0, 0]), ...box('mdia', box('minf', box('stbl', stsd)))]),
      ])
      return bytesOf([...box('ftyp', ascii('M4A \0\0\0\0')), ...box('mdat', [1, 2, 3, 4]), ...moov])
    }
    expect(audioFileKind(m4a('mp4a'))).toEqual({ container: 'mp4', codec: 'mp4a' })
    expect(audioFileKind(m4a('alac'))).toEqual({ container: 'mp4', codec: 'alac' })
    // Cut off before the part that says: still an M4A.
    expect(audioFileKind(m4a('mp4a').slice(0, 40))).toEqual({ container: 'mp4', codec: null })
  })
})

describe('a file the browser has no reader for, as the WAV of its samples', () => {
  it('leaves a file the browser reads as it is', () => {
    for (const bytes of [wav(int(1000, 2, true)), bytesOf([0xff, 0xfb, 0x90, 0x00]), bytesOf(ascii('whatever this is')), encodeWav({ sampleRate: 48000, channels: [new Float32Array(8)] })]) {
      expect(forDecoder(bytes)).toBe(bytes)
    }
  })

  it('turns the bytes of a 16-bit AIFF round, channel beside channel', () => {
    // Two frames in stereo: left 0.5 and -0.25, right -1 and 0.
    const data = [16384, -32768, -8192, 0].flatMap((value) => int(value, 2, false))
    const out = forDecoder(aiff(data, { channels: 2, sampleRate: 48000 }))
    expect(readWavInfo(out)).toMatchObject({ sampleRate: 48000, channelCount: 2, bitDepth: 16, format: 'pcm' })
    const audio = decodeWav(out)
    close(audio.channels[0], [0.5, -0.25])
    close(audio.channels[1], [-1, 0])
  })

  it('reads 24-bit AIFF, and 32-bit', () => {
    const three = decodeWav(forDecoder(aiff([4194304, -2097152, 1].flatMap((value) => int(value, 3, false)), { bits: 24 })))
    close(three.channels[0], [0.5, -0.25, 1 / 8388608], 6)

    const four = written(forDecoder(aiff([1073741824, -536870912].flatMap((value) => int(value, 4, false)), { bits: 32 })))
    expect(four).toMatchObject({ tag: 1, bits: 32, channels: 1, sampleRate: 44100, said: 8 })
    expect(four.data).toEqual([1073741824, -536870912].flatMap((value) => int(value, 4, true)))
  })

  it('writes eight bits as a WAV counts them, up from nothing', () => {
    // An AIFF's eight bits count from the middle: 0 is silence, -128 the bottom.
    const out = written(forDecoder(aiff([0, 64, -128 & 0xff, 127], { bits: 8 })))
    expect(out).toMatchObject({ tag: 1, bits: 8 })
    expect(out.data).toEqual([128, 192, 0, 255])
    // One that already counts up from nothing is left as it counts.
    expect(written(forDecoder(aiff([128, 192, 0, 255], { bits: 8, compression: 'raw ' }))).data).toEqual([128, 192, 0, 255])
  })

  it('keeps samples of an odd size in the bytes they fill, and skips what the chunk says comes first', () => {
    // Twelve bits sit at the top of two bytes.
    const out = decodeWav(forDecoder(aiff([0x4000, 0xc000].flatMap((value) => u16be(value)), { bits: 12, offset: 6 })))
    close(out.channels[0], [0.5, -0.5])
  })

  it('reads an AIFF-C whose samples are plain: little end first, floats, A-law and µ-law', () => {
    const sowt = decodeWav(forDecoder(aiff([16384, -16384].flatMap((value) => int(value, 2, true)), { compression: 'sowt' })))
    close(sowt.channels[0], [0.5, -0.5])

    const fl32 = decodeWav(forDecoder(aiff([0.25, -0.75].flatMap((value) => float(value, 4, false)), { bits: 32, compression: 'fl32' })))
    close(fl32.channels[0], [0.25, -0.75], 6)

    // 64-bit floats come out as 32-bit ones.
    const fl64 = forDecoder(aiff([0.125, -0.875, 1].flatMap((value) => float(value, 8, false)), { bits: 64, compression: 'FL64' }))
    expect(readWavInfo(fl64)).toMatchObject({ bitDepth: 32, format: 'float' })
    close(decodeWav(fl64).channels[0], [0.125, -0.875, 1], 6)

    // Compressed two to one: a byte for each sample, handed on as it is under a WAV's own name for it.
    expect(written(forDecoder(aiff([0xd5, 0x55, 0x2a], { bits: 16, compression: 'alaw' })))).toMatchObject({ tag: 6, bits: 8, data: [0xd5, 0x55, 0x2a] })
    expect(written(forDecoder(aiff([0xff, 0x7f, 0x00], { bits: 16, compression: 'ulaw' })))).toMatchObject({ tag: 7, bits: 8, data: [0xff, 0x7f, 0x00] })
  })

  it('reads a CAF either way round, in whole numbers and in floats', () => {
    const big = decodeWav(forDecoder(caf([16384, -8192].flatMap((value) => int(value, 2, false)), { sampleRate: 96000 })))
    expect(big.sampleRate).toBe(96000)
    close(big.channels[0], [0.5, -0.25])

    const little = decodeWav(forDecoder(caf([4194304, -4194304, 0, 2097152].flatMap((value) => int(value, 3, true)), { bits: 24, flags: 2, channels: 2 })))
    close(little.channels[0], [0.5, 0], 6)
    close(little.channels[1], [-0.5, 0.25], 6)

    const floats = decodeWav(forDecoder(caf([0.5, -1].flatMap((value) => float(value, 4, true)), { bits: 32, flags: 3 })))
    close(floats.channels[0], [0.5, -1], 6)

    // A CAF's eight bits count from the middle, as an AIFF's do.
    expect(written(forDecoder(caf([0, 127, -128 & 0xff], { bits: 8 }))).data).toEqual([128, 255, 0])
  })

  it('reads a CAF whose samples run to the end of the file', () => {
    const out = decodeWav(forDecoder(caf([8192, -8192, 4096].flatMap((value) => int(value, 2, false)), { openEnded: true })))
    close(out.channels[0], [0.25, -0.25, 0.125])
  })

  it('writes a WAV in 64-bit float as one in 32-bit, and leaves a 32-bit one alone', () => {
    const wide = wav([0.5, -0.25].flatMap((value) => float(value, 8, true)), { tag: 3, bits: 64 })
    const out = forDecoder(wide)
    expect(out).not.toBe(wide)
    expect(readWavInfo(out)).toMatchObject({ bitDepth: 32, format: 'float' })
    close(decodeWav(out).channels[0], [0.5, -0.25], 6)

    const narrow = wav([0.5, -0.25].flatMap((value) => float(value, 4, true)), { tag: 3, bits: 32 })
    expect(forDecoder(narrow)).toBe(narrow)
  })

  it('drops the frame a file was cut off in the middle of', () => {
    const data = [16384, -16384, 8192].flatMap((value) => int(value, 2, false))
    // Stereo, and a byte short of two whole frames.
    const out = decodeWav(forDecoder(aiff(data.slice(0, 5), { channels: 2 })))
    close(out.channels[0], [0.5])
    close(out.channels[1], [-0.5])
  })

  it('refuses, with the reason, what is known not to decode before it is tried', () => {
    const refusal = (bytes: ArrayBuffer): string => {
      try {
        forDecoder(bytes)
      } catch (error) {
        expect(error).toBeInstanceOf(UnreadableAudio)
        return (error as Error).message
      }
      return 'decoded'
    }
    expect(refusal(new ArrayBuffer(0))).toBe('The file is empty.')
    expect(refusal(aiff([1, 2, 3, 4], { compression: 'ima4' }))).toBe('An AIFF-C file compressed as IMA 4:1 cannot be decoded here. Plain AIFF can.')
    expect(refusal(caf([1, 2], { format: 'aac ' }))).toBe('A CAF file with AAC inside cannot be decoded here. One with plain samples can.')
    expect(refusal(caf([1, 2], { format: 'alac' }))).toContain('Apple Lossless')
    // An AIFF with its samples missing.
    expect(refusal(aiff([]).slice(0, 40))).toBe('This AIFF file is damaged or cut short.')
    expect(refusal(caf([1, 2]).slice(0, 30))).toBe('This CAF file is damaged or cut short.')
  })
})

describe('why a file did not decode', () => {
  it('says what the file holds that cannot be read here', () => {
    expect(whyUnreadable({ container: 'mp4', codec: 'alac' })).toBe('Apple Lossless (ALAC) cannot be decoded here. AAC in an M4A file can, and so can FLAC.')
    expect(whyUnreadable({ container: 'wav', codec: 'adpcm' })).toBe('A WAV file compressed as ADPCM cannot be decoded here. Plain WAV can.')
    expect(whyUnreadable({ container: 'wav', codec: '0x55' })).toContain('compressed in a way')
    expect(whyUnreadable({ container: 'midi', codec: null })).toBe('A MIDI file holds notes, not sound.')
    expect(whyUnreadable({ container: 'wma', codec: null })).toContain('Windows Media')
    expect(whyUnreadable({ container: 'unknown', codec: null })).toBe('This is not an audio file the app knows, whatever its name says.')
    expect(whyUnreadable({ container: 'ogg', codec: null })).toContain('Vorbis, Opus or FLAC')
  })

  it('calls a file of a kind that does decode damaged', () => {
    expect(whyUnreadable({ container: 'mp3', codec: null })).toBe('This MP3 file is damaged or cut short.')
    expect(whyUnreadable({ container: 'flac', codec: null })).toBe('This FLAC file is damaged or cut short.')
    expect(whyUnreadable({ container: 'wav', codec: 'pcm' })).toBe('This WAV file is damaged or cut short.')
  })

  it('blames the browser for AAC only where the browser has no AAC', () => {
    const noAac = 'This browser cannot decode AAC. Chrome and the desktop app can.'
    expect(whyUnreadable({ container: 'mp4', codec: 'mp4a' }, { aac: false })).toBe(noAac)
    expect(whyUnreadable({ container: 'aac', codec: null }, { aac: false })).toBe(noAac)
    expect(whyUnreadable({ container: 'mp4', codec: 'mp4a' }, { aac: true })).toBe('This M4A file is damaged or cut short.')
    expect(whyUnreadable({ container: 'aac', codec: null })).toBe('This AAC file is damaged or cut short.')
  })
})

describe('decoding a file', () => {
  const decoded = {} as AudioBuffer

  it('hands the browser the file as it is, or the WAV of an AIFF', async () => {
    const decodeAudioData = vi.fn(async (_bytes: ArrayBuffer) => decoded)
    const mp3 = bytesOf([0xff, 0xfb, 0x90, 0x00])
    expect(await decodeAudioFile({ decodeAudioData }, mp3)).toBe(decoded)
    expect(decodeAudioData.mock.calls[0][0]).toBe(mp3)

    await decodeAudioFile({ decodeAudioData }, aiff(int(16384, 2, false)))
    const given = decodeAudioData.mock.calls[1][0]
    expect(readWavInfo(given)).toMatchObject({ bitDepth: 16, channelCount: 1 })
    close(decodeWav(given).channels[0], [0.5])
  })

  it('hands over a copy when the caller keeps the bytes', async () => {
    const decodeAudioData = vi.fn(async (_bytes: ArrayBuffer) => decoded)
    const mp3 = bytesOf([0xff, 0xfb, 0x90, 0x00])
    await decodeAudioFile({ decodeAudioData }, mp3, { keep: true })
    expect(decodeAudioData.mock.calls[0][0]).not.toBe(mp3)
    expect([...new Uint8Array(decodeAudioData.mock.calls[0][0])]).toEqual([0xff, 0xfb, 0x90, 0x00])
  })

  it('says why when the browser cannot decode it', async () => {
    const decodeAudioData = vi.fn(async (bytes: ArrayBuffer): Promise<AudioBuffer> => {
      // As a browser does: the bytes are taken, and then it fails.
      structuredClone(bytes, { transfer: [bytes] })
      throw new DOMException('Unable to decode audio data', 'EncodingError')
    })
    const failure = (bytes: ArrayBuffer) => decodeAudioFile({ decodeAudioData }, bytes).catch((error: unknown) => error)
    const notAudio = await failure(bytesOf(ascii('this is not audio at all')))
    expect(notAudio).toBeInstanceOf(UnreadableAudio)
    expect((notAudio as Error).message).toBe('This is not an audio file the app knows, whatever its name says.')
    expect(((await failure(wav([1, 2, 3], { tag: 0x11, bits: 4 }))) as Error).message).toBe(
      'A WAV file compressed as ADPCM cannot be decoded here. Plain WAV can.',
    )
    expect(((await failure(bytesOf([0xff, 0xfb, 0x90, 0x00]))) as Error).message).toBe('This MP3 file is damaged or cut short.')
  })

  it('never asks the browser about a file known not to decode', async () => {
    const decodeAudioData = vi.fn(async (_bytes: ArrayBuffer) => decoded)
    await expect(decodeAudioFile({ decodeAudioData }, new ArrayBuffer(0))).rejects.toThrow('The file is empty.')
    await expect(decodeAudioFile({ decodeAudioData }, aiff([1, 2], { compression: 'MAC3' }))).rejects.toThrow('MACE 3:1')
    expect(decodeAudioData).not.toHaveBeenCalled()
  })
})
