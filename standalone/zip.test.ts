import { describe, expect, it } from 'vitest'

import { crc32, zipOne } from './zip'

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
