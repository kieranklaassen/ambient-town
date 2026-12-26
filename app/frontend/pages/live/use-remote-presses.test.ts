// @vitest-environment jsdom

import { act, cleanup, renderHook } from '@testing-library/react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import type { CallOutcome } from '@/station/commands'
import type { Station } from '@/station/station'

import type { Arrangement } from './arrangement'
import { useRemotePresses } from './use-remote-presses'

vi.mock('@/audio/instrument-processor?worker&url', () => ({ default: '/instrument-processor.js' }))
vi.mock('@/audio/engine.wasm?url', () => ({ default: '/engine.wasm' }))

afterEach(cleanup)

/** A remote whose main station answers when the test says so. */
function remote(follows = true) {
  const sent: { call: string; answer: (ok: boolean) => Promise<void> }[] = []
  const call = (tool: string, args: unknown) =>
    new Promise<CallOutcome>((resolve) => {
      const answer = async (ok: boolean) => act(async () => resolve(ok ? { ok, result: {} } : { ok, error: 'no' }))
      sent.push({ call: `${tool} ${JSON.stringify(args)}`, answer })
    })
  const station = {
    snapshot: {
      role: 'remote',
      line: 'on',
      main: { name: 'Studio', self: false, packs: [], library: false },
      remote: { status: { audio: { get: () => ({ status: 'live', error: null }) } }, commands: { call } },
    },
  } as unknown as Station
  const say = vi.fn()
  const { result } = renderHook(() =>
    useRemotePresses({ follows: { get: () => follows, subscribe: () => () => {} }, say, arrangement: {} as Arrangement }),
  )
  act(() => result.current.seen(station, null))
  return { presses: result.current, sent, say, calls: () => sent.map(({ call }) => call) }
}

describe('a finger on a key of the main station', () => {
  it('sends how it lies one at a time, the newest with all there is to say', async () => {
    const { presses, sent, calls } = remote()
    presses.noteOn(60, null)
    presses.noteFinger(60, 'bend', 0.1)
    presses.noteFinger(60, 'bend', 0.4)
    presses.noteFinger(60, 'press', 0.3)
    presses.noteFinger(60, 'bend', 1)
    expect(calls()).toEqual(['note_on {"notes":[60]}', 'bend_note {"note":60,"bend":0.1}'])
    await sent[1]!.answer(true)
    expect(calls().slice(2)).toEqual(['bend_note {"note":60,"bend":1,"press":0.3}'])
  })

  it('sends nothing more once the key is up, and says nothing of a move that was refused', async () => {
    const { presses, sent, calls, say } = remote()
    presses.noteOn(60, null)
    presses.noteFinger(60, 'bend', 0.1)
    presses.noteFinger(60, 'bend', 0.2)
    presses.noteOff(60)
    await sent[1]!.answer(false)
    presses.noteFinger(60, 'bend', 0.3)
    expect(calls().slice(2)).toEqual(['note_off {"notes":[60]}'])
    expect(say).not.toHaveBeenCalled()
  })

  it('is nothing of the main station’s for a key that did not go there', () => {
    const { presses, calls } = remote(false)
    expect(presses.noteOn(60, null)).toBe(false)
    presses.noteFinger(60, 'bend', 1)
    expect(calls()).toEqual([])
  })
})
