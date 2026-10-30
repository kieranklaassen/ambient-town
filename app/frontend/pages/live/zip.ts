// An uncompressed zip: just enough container to carry a WAV, an MP3 or the
// two of one export through a save surface that only takes a short list of
// extensions, and to hold a session with its recordings as one file
// (session-file.ts). Reading takes a zip as any program writes one: entries
// stored as they are, or deflated.

const CRC_TABLE = Uint32Array.from({ length: 256 }, (_, n) => {
  let c = n
  for (let k = 0; k < 8; k++) c = c & 1 ? 0xedb88320 ^ (c >>> 1) : c >>> 1
  return c >>> 0
})

export function crc32(bytes: Uint8Array): number {
  let crc = 0xffffffff
  for (let i = 0; i < bytes.length; i++) crc = CRC_TABLE[(crc ^ bytes[i]) & 0xff] ^ (crc >>> 8)
  return (crc ^ 0xffffffff) >>> 0
}

/** MS-DOS time and date words, which is what a zip entry is stamped with. */
function dosStamp(at: Date): [time: number, date: number] {
  const time = (at.getHours() << 11) | (at.getMinutes() << 5) | (at.getSeconds() >> 1)
  const date = ((at.getFullYear() - 1980) << 9) | ((at.getMonth() + 1) << 5) | at.getDate()
  return [time, date]
}

export interface ZipEntry {
  name: string
  bytes: Uint8Array
}

/** A zip holding each of `entries`, stored as they are, in the order given. */
export function zipFiles(entries: readonly ZipEntry[], at: Date = new Date()): Blob {
  const [time, date] = dosStamp(at)
  const parts: BlobPart[] = []
  const directory: BlobPart[] = []
  let offset = 0
  let directorySize = 0

  for (const { name, bytes } of entries) {
    const nameBytes = new TextEncoder().encode(name)

    // The 26 bytes both headers share, from "version needed" to "extra length".
    const shared = new DataView(new ArrayBuffer(26))
    shared.setUint16(0, 20, true)
    shared.setUint16(2, 0x0800, true) // UTF-8 name
    shared.setUint16(4, 0, true) // stored
    shared.setUint16(6, time, true)
    shared.setUint16(8, date, true)
    shared.setUint32(10, crc32(bytes), true)
    shared.setUint32(14, bytes.length, true)
    shared.setUint32(18, bytes.length, true)
    shared.setUint16(22, nameBytes.length, true)
    shared.setUint16(24, 0, true)

    const local = new DataView(new ArrayBuffer(4))
    local.setUint32(0, 0x04034b50, true)

    const central = new DataView(new ArrayBuffer(6))
    central.setUint32(0, 0x02014b50, true)
    central.setUint16(4, 20, true) // version made by

    // Comment length, disk, internal and external attributes, then where the entry's local header is.
    const centralTail = new DataView(new ArrayBuffer(14))
    centralTail.setUint32(10, offset, true)

    parts.push(local, shared, nameBytes, bytes as BlobPart)
    directory.push(central, shared, centralTail, nameBytes)
    offset += 4 + 26 + nameBytes.length + bytes.length
    directorySize += 6 + 26 + 14 + nameBytes.length
  }

  const end = new DataView(new ArrayBuffer(22))
  end.setUint32(0, 0x06054b50, true)
  end.setUint16(8, entries.length, true)
  end.setUint16(10, entries.length, true)
  end.setUint32(12, directorySize, true)
  end.setUint32(16, offset, true)

  return new Blob([...parts, ...directory, end], { type: 'application/zip' })
}

/** A zip holding `bytes` as the single stored entry `name`. */
export function zipOne(name: string, bytes: Uint8Array, at: Date = new Date()): Blob {
  return zipFiles([{ name, bytes }], at)
}

/** A zip that cannot be read: not one at all, cut short, or packed in a way this does not know. */
export class ZipError extends Error {
  constructor(message: string) {
    super(message)
    this.name = 'ZipError'
  }
}

const END_RECORD = 0x06054b50
const DIRECTORY_RECORD = 0x02014b50
const LOCAL_RECORD = 0x04034b50
/** The end record is 22 bytes and a comment of at most 65,535 may follow it. */
const END_SEARCH = 22 + 0xffff

const WRONG_LENGTH = 'The file is damaged: an entry is not the length it says.'

/**
 * What `DecompressionStream` hands back for the raw deflate a zip entry
 * holds: `size` bytes, which is what the entry says it unpacks to. It is read
 * as it comes and given up the moment it is longer than that, so an entry
 * unpacks to no more than it said, however much is packed into it.
 */
async function inflate(bytes: Uint8Array, size: number): Promise<Uint8Array> {
  if (typeof DecompressionStream === 'undefined') {
    throw new ZipError('This file is compressed, and this browser cannot unpack it.')
  }
  let out: Uint8Array
  try {
    out = new Uint8Array(size)
  } catch {
    throw new ZipError(TOO_MUCH)
  }
  const reader = new Blob([bytes as BlobPart]).stream().pipeThrough(new DecompressionStream('deflate-raw')).getReader()
  let at = 0
  for (;;) {
    const { done, value } = await reader.read()
    if (done) break
    if (at + value.length > size) {
      void reader.cancel().catch(() => {})
      throw new ZipError(WRONG_LENGTH)
    }
    out.set(value, at)
    at += value.length
  }
  if (at !== size) throw new ZipError(WRONG_LENGTH)
  return out
}

const TOO_MUCH = 'It unpacks to more than can be opened here.'

export interface UnzipOptions {
  /**
   * The most its entries may come to in all, in bytes. A zip says how large
   * each entry is unpacked, and a small file can say a great deal: one from
   * anybody is given a limit, and is refused before an entry that would pass
   * it is unpacked.
   */
  most?: number
}

/**
 * The entries of a zip, by name, in the order its directory lists them.
 * Folders are left out. Throws a `ZipError` for anything that is not a whole
 * zip of stored or deflated entries.
 */
export async function unzip(bytes: Uint8Array, { most }: UnzipOptions = {}): Promise<Map<string, Uint8Array>> {
  const view = new DataView(bytes.buffer, bytes.byteOffset, bytes.byteLength)
  let end = -1
  for (let at = bytes.length - 22; at >= Math.max(0, bytes.length - END_SEARCH); at -= 1) {
    if (view.getUint32(at, true) === END_RECORD) {
      end = at
      break
    }
  }
  if (end < 0) throw new ZipError('This is not a file the app can read.')
  const count = view.getUint16(end + 10, true)
  let at = view.getUint32(end + 16, true)
  const text = new TextDecoder()
  const entries = new Map<string, Uint8Array>()
  let total = 0
  for (let n = 0; n < count; n += 1) {
    if (at + 46 > bytes.length || view.getUint32(at, true) !== DIRECTORY_RECORD) {
      throw new ZipError('The file is damaged: its list of contents cannot be read.')
    }
    const method = view.getUint16(at + 10, true)
    const packed = view.getUint32(at + 20, true)
    const size = view.getUint32(at + 24, true)
    const nameLength = view.getUint16(at + 28, true)
    const extraLength = view.getUint16(at + 30, true)
    const commentLength = view.getUint16(at + 32, true)
    const local = view.getUint32(at + 42, true)
    const name = text.decode(bytes.subarray(at + 46, at + 46 + nameLength))
    at += 46 + nameLength + extraLength + commentLength
    if (name.endsWith('/')) continue
    if (local + 30 > bytes.length || view.getUint32(local, true) !== LOCAL_RECORD) {
      throw new ZipError('The file is damaged: an entry is not where its list says.')
    }
    // The local header has a name and an extra field of its own lengths before the entry's bytes.
    const start = local + 30 + view.getUint16(local + 26, true) + view.getUint16(local + 28, true)
    if (start + packed > bytes.length) throw new ZipError('The file is cut short.')
    const body = bytes.subarray(start, start + packed)
    total += method === 0 ? packed : size
    if (most !== undefined && total > most) throw new ZipError(TOO_MUCH)
    if (method === 0) entries.set(name, body)
    else if (method === 8) entries.set(name, await inflate(body, size))
    else throw new ZipError('The file is packed in a way the app cannot read.')
  }
  return entries
}
