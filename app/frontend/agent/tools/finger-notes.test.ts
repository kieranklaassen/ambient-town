import { afterEach, describe, expect, it, vi } from 'vitest'

import type { LiveEngine } from '@/audio/live-engine'

import { runTool } from '../run'
import { createTestHost, type TestHost } from '../testing'

const engine = { fingers: true } as unknown as LiveEngine

async function call(host: TestHost, name: string, args: unknown = {}) {
  const outcome = await runTool(host, name, args, 'script')
  if (!outcome.ok) throw new Error(`${name} was refused: ${outcome.error}`)
  return outcome.result as Record<string, unknown>
}

afterEach(() => vi.useRealTimers())

describe('bend_note', () => {
  it('moves a note that is held, on the axes it is given', async () => {
    const host = createTestHost({ engine })
    await call(host, 'note_on', { notes: [60, 64] })
    expect(await call(host, 'bend_note', { note: 60, bend: 1.5, press: 0.4 })).toEqual({ note: 60, heard: true })
    expect(host.log).toEqual(['note on 60', 'note on 64', 'bend 60 1.5', 'press 60 0.4'])
  })

  it('moves the note the scale lock made of it', async () => {
    const host = createTestHost({ engine })
    host.setScaleOn(true)
    await call(host, 'note_on', { notes: [61] })
    await call(host, 'bend_note', { note: 61, bend: 1 })
    expect(host.log).toEqual(['note on 60', 'bend 60 1'])
  })

  it('is refused for a note that is not held, and with nothing to do', async () => {
    const host = createTestHost({ engine })
    const refused = await runTool(host, 'bend_note', { note: 60, bend: 1 }, 'script')
    expect(refused).toMatchObject({ ok: false, error: expect.stringContaining('note_on first') })
    await call(host, 'note_on', { notes: [60] })
    expect(await runTool(host, 'bend_note', { note: 60 }, 'script')).toMatchObject({ ok: false })
    await call(host, 'note_off')
    expect(await runTool(host, 'bend_note', { note: 60, bend: 1 }, 'script')).toMatchObject({ ok: false })
  })
})

describe('play_notes with fingers', () => {
  it('bends the note while it sounds, and lets it go at its end', async () => {
    vi.useFakeTimers()
    const host = createTestHost({ engine })
    await call(host, 'play_notes', { notes: [{ note: 60, durSec: 0.2, fingers: { bend: [[0, 0], [0.1, 2]] } }, { note: 60, durSec: 0.3 }] })
    await vi.advanceTimersByTimeAsync(100)
    const bends = host.log.filter((line) => line.startsWith('bend 60')).map((line) => Number(line.split(' ')[2]))
    expect(bends.length).toBeGreaterThan(5)
    expect(bends).toEqual([...bends].sort((a, b) => a - b))
    await vi.advanceTimersByTimeAsync(20)
    expect(host.log[host.log.length - 1]).toBe('bend 60 2')
    await vi.advanceTimersByTimeAsync(400)
    expect(host.log.filter((line) => line === 'note off 60')).toHaveLength(2)
    expect(vi.getTimerCount()).toBe(0)
  })

  it('is let go of by note_off in the middle of a bend', async () => {
    vi.useFakeTimers()
    const host = createTestHost({ engine })
    await call(host, 'play_notes', { notes: [{ note: 62, durSec: 4, fingers: { press: [[0, 0], [4, 1]] } }] })
    await vi.advanceTimersByTimeAsync(50)
    expect(await call(host, 'note_off')).toMatchObject({ released: 1 })
    expect(host.log[host.log.length - 1]).toBe('note off 62')
    expect(vi.getTimerCount()).toBe(0)
  })
})
