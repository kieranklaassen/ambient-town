// An uncompressed zip: just enough container to carry a WAV, an MP3 or the
// two of one export through a save surface that only takes a short list of
// extensions.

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
