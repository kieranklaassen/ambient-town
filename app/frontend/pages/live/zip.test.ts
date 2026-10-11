import { describe, expect, it } from 'vitest'

import { ZipError, crc32, unzip, zipFiles, zipOne } from './zip'

const ascii = (text: string) => new TextEncoder().encode(text)

describe('crc32', () => {
  it('matches the standard check value', () => {
    expect(crc32(ascii('123456789'))).toBe(0xcbf43926)
  })
})

describe('zipOne', () => {
  it('stores one entry with its name, size and checksum in both headers', async () => {
    const body = ascii('RIFF....WAVE')
    const view = new DataView(await zipOne('take.wav', body, new Date(2026, 9, 1, 15, 10)).arrayBuffer())
    const central = 30 + 8 + body.length
    const end = central + 46 + 8

    expect(view.byteLength).toBe(end + 22)
    expect(view.getUint32(0, true)).toBe(0x04034b50)
    expect(view.getUint16(8, true)).toBe(0) // stored, not deflated
    expect(view.getUint32(14, true)).toBe(crc32(body))
    expect(view.getUint32(18, true)).toBe(body.length)
    expect(new TextDecoder().decode(new Uint8Array(view.buffer, 30, 8))).toBe('take.wav')
    expect(new Uint8Array(view.buffer, 38, body.length)).toEqual(body)

    expect(view.getUint32(central, true)).toBe(0x02014b50)
    expect(view.getUint32(central + 16, true)).toBe(crc32(body))
    expect(view.getUint32(central + 42, true)).toBe(0) // the local header sits at the start

    expect(view.getUint32(end, true)).toBe(0x06054b50)
    expect(view.getUint16(end + 10, true)).toBe(1)
    expect(view.getUint32(end + 16, true)).toBe(central)
  })
})

describe('zipFiles', () => {
  it('stores several entries one after the other, each found from the directory', async () => {
    const wav = ascii('RIFF....WAVE')
    const mp3 = ascii('ID3.mp3')
    const view = new DataView(
      await zipFiles(
        [
          { name: 'piece.wav', bytes: wav },
          { name: 'piece.mp3', bytes: mp3 },
        ],
        new Date(2026, 9, 2, 7, 12),
      ).arrayBuffer(),
    )
    const second = 30 + 9 + wav.length
    const central = second + 30 + 9 + mp3.length
    const end = central + 2 * (46 + 9)

    expect(view.byteLength).toBe(end + 22)
    expect(view.getUint32(second, true)).toBe(0x04034b50)
    expect(new TextDecoder().decode(new Uint8Array(view.buffer, second + 30, 9))).toBe('piece.mp3')
    expect(new Uint8Array(view.buffer, second + 39, mp3.length)).toEqual(mp3)

    // The directory: one record an entry, each pointing at its own local header.
    expect(view.getUint32(central, true)).toBe(0x02014b50)
    expect(view.getUint32(central + 42, true)).toBe(0)
    const record = central + 46 + 9
    expect(view.getUint32(record, true)).toBe(0x02014b50)
    expect(view.getUint32(record + 16, true)).toBe(crc32(mp3))
    expect(view.getUint32(record + 42, true)).toBe(second)

    expect(view.getUint32(end, true)).toBe(0x06054b50)
    expect(view.getUint16(end + 8, true)).toBe(2)
    expect(view.getUint16(end + 10, true)).toBe(2)
    expect(view.getUint32(end + 12, true)).toBe(end - central)
    expect(view.getUint32(end + 16, true)).toBe(central)
  })
})

describe('unzip', () => {
  const bytesOf = async (blob: Blob) => new Uint8Array(await blob.arrayBuffer())

  it('reads back what zipFiles wrote, by name and in order', async () => {
    const entries = [
      { name: 'session.json', bytes: ascii('{"version":1}') },
      { name: 'audio/take-ä.wav', bytes: ascii('RIFF....WAVE') },
      { name: 'empty', bytes: new Uint8Array() },
    ]
    const read = await unzip(await bytesOf(zipFiles(entries)))
    expect([...read.keys()]).toEqual(entries.map((entry) => entry.name))
    for (const { name, bytes } of entries) expect(read.get(name)).toEqual(bytes)
  })

  it('reads a zip that sits in the middle of a larger buffer', async () => {
    const zip = await bytesOf(zipOne('a.txt', ascii('hello')))
    const padded = new Uint8Array(zip.length + 10)
    padded.set(zip, 5)
    expect((await unzip(padded.subarray(5, 5 + zip.length))).get('a.txt')).toEqual(ascii('hello'))
  })

  /** A zip of `body` deflated, as another program writes one, saying it unpacks to `says` bytes. */
  async function deflated(body: Uint8Array, says: number = body.length): Promise<Uint8Array> {
    const packed = new Uint8Array(
      await new Response(new Blob([body as BlobPart]).stream().pipeThrough(new CompressionStream('deflate-raw'))).arrayBuffer(),
    )
    // The stored zip of the packed bytes, with its headers rewritten to say they are deflated.
    const zip = await bytesOf(zipOne('long.txt', packed))
    const view = new DataView(zip.buffer)
    const central = 30 + 8 + packed.length
    for (const header of [0, central + 2]) {
      view.setUint16(header + 8, 8, true)
      view.setUint32(header + 14, crc32(body), true)
      view.setUint32(header + 22, says, true)
    }
    return zip
  }

  it('reads a deflated entry, as another program writes one', async () => {
    const body = ascii('ambient '.repeat(200))
    expect((await unzip(await deflated(body))).get('long.txt')).toEqual(body)
  })

  it('refuses an entry that unpacks to more than it says, or to less', async () => {
    // A megabyte of nothing packs into a kilobyte: it is given up once it is past what it said.
    const nothing = new Uint8Array(1_048_576)
    await expect(unzip(await deflated(nothing, 1000))).rejects.toThrow(/not the length it says/)
    await expect(unzip(await deflated(nothing, nothing.length + 1))).rejects.toThrow(/not the length it says/)
  })

  it('refuses a file whose entries come to more than it is allowed, before unpacking the one that passes it', async () => {
    const nothing = new Uint8Array(1_048_576)
    const zip = await deflated(nothing)
    expect(zip.length).toBeLessThan(4096)
    expect((await unzip(zip, { most: nothing.length })).get('long.txt')).toEqual(nothing)
    await expect(unzip(zip, { most: nothing.length - 1 })).rejects.toThrow(/more than can be opened here/)
    // Stored entries count for what they are.
    const stored = await bytesOf(zipFiles([{ name: 'a', bytes: ascii('hello') }, { name: 'b', bytes: ascii('world') }]))
    expect((await unzip(stored, { most: 10 })).size).toBe(2)
    await expect(unzip(stored, { most: 9 })).rejects.toBeInstanceOf(ZipError)
  })

  it('refuses what is not a zip, and one that is cut short', async () => {
    await expect(unzip(ascii('RIFF....WAVE, and nothing like a zip at all'))).rejects.toBeInstanceOf(ZipError)
    const zip = await bytesOf(zipOne('a.txt', ascii('hello world')))
    const cut = new Uint8Array(zip.length - 8)
    cut.set(zip.subarray(8))
    await expect(unzip(cut)).rejects.toBeInstanceOf(ZipError)
  })
})
