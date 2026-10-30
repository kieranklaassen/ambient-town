import { describe, expect, it } from 'vitest'

import { WALK_MAX_BYTES, WALK_MAX_PARTS, WALK_OPEN_MAX, WALK_PART_BYTES, WALK_PART_LIFE_MS, WalkInbox, fromBase64, toBase64, walkClock, walkParts } from './walk-catch'

function bytesOf(length: number, seed = 7): Uint8Array {
  const out = new Uint8Array(length)
  let value = seed
  for (let index = 0; index < length; index += 1) {
    value = (value * 16807) % 2147483647
    out[index] = value & 255
  }
  return out
}

describe('base64', () => {
  it('carries bytes of every length there and back', () => {
    for (const length of [0, 1, 2, 3, 4, 5, 255, 1000]) {
      const bytes = bytesOf(length, length + 1)
      const text = toBase64(bytes)
      expect(text).toBe(Buffer.from(bytes).toString('base64'))
      expect([...fromBase64(text)!]).toEqual([...bytes])
    }
  })

  it('answers null for text that is not base64', () => {
    for (const text of ['abc', 'ab!d', 'a=bc', '====', 'abéd']) expect(fromBase64(text)).toBeNull()
  })
})

describe('a catch in parts', () => {
  it('cuts a file into parts no larger than a part may be, each far under what the line carries', () => {
    const file = bytesOf(WALK_PART_BYTES * 2 + 5)
    const parts = walkParts(file, { catchId: 'a1', mime: 'audio/webm', autoPlace: true })
    expect(parts.map((part) => [part.part, part.parts])).toEqual([[1, 3], [2, 3], [3, 3]])
    expect(Math.max(...parts.map((part) => JSON.stringify(part).length))).toBeLessThan(130_000)
    expect(walkParts(new Uint8Array(0), { catchId: 'a1' })).toHaveLength(1)
    expect(WALK_MAX_PARTS).toBe(Math.ceil(WALK_MAX_BYTES / WALK_PART_BYTES))
  })

  it('is put together whole, whatever order the parts come in', () => {
    const file = bytesOf(WALK_PART_BYTES * 2 + 5)
    const parts = walkParts(file, { catchId: 'a1', mime: 'audio/webm;codecs=opus', name: '  By the   river ', autoPlace: true })
    const inbox = new WalkInbox()
    expect(inbox.take(parts[2]!, 0)).toEqual({ state: 'waiting', have: 1, of: 3 })
    expect(inbox.take(parts[0]!, 10)).toEqual({ state: 'waiting', have: 2, of: 3 })
    // A part sent twice counts once.
    expect(inbox.take(parts[0]!, 20)).toEqual({ state: 'waiting', have: 2, of: 3 })
    const whole = inbox.take(parts[1]!, 30)
    expect(whole).toMatchObject({ state: 'whole', mime: 'audio/webm;codecs=opus', name: 'By the river', autoPlace: true })
    expect(whole.state === 'whole' && [...whole.bytes]).toEqual([...file])
    expect(inbox.waiting).toBe(0)
  })

  it('keeps two phones\' catches apart', () => {
    const inbox = new WalkInbox()
    const one = walkParts(bytesOf(WALK_PART_BYTES + 1, 3), { catchId: 'one' })
    const two = walkParts(bytesOf(WALK_PART_BYTES + 1, 5), { catchId: 'two' })
    inbox.take(one[0]!, 0)
    inbox.take(two[0]!, 0)
    const first = inbox.take(one[1]!, 0)
    const second = inbox.take(two[1]!, 0)
    expect(first.state === 'whole' && [...first.bytes]).toEqual([...bytesOf(WALK_PART_BYTES + 1, 3)])
    expect(second.state === 'whole' && [...second.bytes]).toEqual([...bytesOf(WALK_PART_BYTES + 1, 5)])
    expect(second).toMatchObject({ name: null, autoPlace: false, mime: '' })
  })

  it('refuses what is no part of a catch, in a sentence, and lets that catch go', () => {
    const inbox = new WalkInbox()
    const [part] = walkParts(bytesOf(10), { catchId: 'a1' })
    const refused = (change: object) => {
      const taken = inbox.take({ ...part!, ...change }, 0)
      return taken.state === 'refused' ? taken.reason : `taken: ${taken.state}`
    }
    expect(refused({ catchId: 'no spaces' })).toBe('A catch is named by letters, digits, - and _, 64 at most.')
    expect(refused({ parts: WALK_MAX_PARTS + 1 })).toBe(`A catch comes in 1 to ${WALK_MAX_PARTS} parts.`)
    expect(refused({ part: 2 })).toBe('Part 2 is not one of 1.')
    expect(refused({ data: 'not base64!' })).toMatch(/was not readable/)
    expect(refused({ data: '' })).toMatch(/was not readable/)
    expect(refused({ data: toBase64(bytesOf(WALK_PART_BYTES + 1)) })).toBe(`A part carries at most ${WALK_PART_BYTES} bytes.`)
    expect(inbox.waiting).toBe(0)
    inbox.take({ ...part!, parts: 3 }, 0)
    expect(refused({ parts: 2, part: 2 })).toMatch(/do not agree on how many/)
    expect(inbox.waiting).toBe(0)
  })

  it('takes no more than the size a catch may be', () => {
    const inbox = new WalkInbox()
    const full = toBase64(bytesOf(WALK_PART_BYTES))
    let last = inbox.take({ catchId: 'big', part: 1, parts: WALK_MAX_PARTS, data: full }, 0)
    for (let part = 2; part <= WALK_MAX_PARTS && last.state === 'waiting'; part += 1) last = inbox.take({ catchId: 'big', part, parts: WALK_MAX_PARTS, data: full }, 0)
    expect(last).toEqual({ state: 'refused', reason: 'A catch is at most 3.0 MB, and this one is larger. It was let go.' })
    expect(inbox.waiting).toBe(0)
  })

  it('lets parts go whose rest never came, and puts only so many together at once', () => {
    const inbox = new WalkInbox()
    const data = toBase64(bytesOf(10))
    for (let each = 0; each < WALK_OPEN_MAX; each += 1) inbox.take({ catchId: `c${each}`, part: 1, parts: 2, data }, each)
    expect(inbox.take({ catchId: 'one-more', part: 1, parts: 2, data }, 10)).toMatchObject({ state: 'refused', reason: expect.stringMatching(/still putting 4 other catches together/) })
    expect(inbox.take({ catchId: 'later', part: 1, parts: 2, data }, WALK_PART_LIFE_MS + 100)).toEqual({ state: 'waiting', have: 1, of: 2 })
    expect(inbox.waiting).toBe(1)
  })
})

describe('the clock', () => {
  it('reads minutes and seconds', () => {
    expect([0, 7.9, 30, 75].map(walkClock)).toEqual(['0:00', '0:07', '0:30', '1:15'])
  })
})
