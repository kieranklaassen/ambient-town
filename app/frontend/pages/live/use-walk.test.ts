// @vitest-environment jsdom

import { act, renderHook } from '@testing-library/react'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

import type { PlanarAudio } from '@kieranklaassen/live-mix'

import { memoryStorage } from '@/agent/testing'
import type { ToolOutcome } from '@/agent/tool'
import type { LiveEngine } from '@/audio/live-engine'
import { takeSampleId } from '@/audio/takes'
import { WALK_MAX_BYTES, WALK_MAX_SEC, WALK_PART_BYTES, WalkInbox, walkParts, type WalkPart } from '@/audio/walk-catch'
import type { KeepHow, KeepOutcome } from './use-keep'
import {
  WALK_AGENT_MIC,
  WALK_AUTO_PLACE_KEY,
  WALK_BUSY,
  WALK_EMPTY,
  WALK_MAIN_NO_AUDIO,
  WALK_MIC_REFUSED,
  WALK_NOT_RECORDING,
  WALK_NOT_REMOTE,
  WALK_NO_MIC,
  useWalk,
  useWalkInbox,
  type WalkMedia,
  type WalkOutcome,
} from './use-walk'

function fileOf(length: number): Uint8Array {
  const out = new Uint8Array(length)
  for (let index = 0; index < length; index += 1) out[index] = (index * 31 + 7) & 255
  return out
}

/** A phone whose recorder hands over `file` when it is stopped. */
function phone(file: Uint8Array = fileOf(1000)) {
  const state = { opened: 0, open: false, cancelled: 0, refuse: null as string | null }
  const media: WalkMedia = {
    record: async () => {
      if (state.refuse) throw new Error(state.refuse)
      state.opened += 1
      state.open = true
      return {
        mime: 'audio/webm;codecs=opus',
        stop: async () => {
          state.open = false
          return file
        },
        cancel: () => {
          state.open = false
          state.cancelled += 1
        },
      }
    },
  }
  return { media, state }
}

/** A main station that puts the parts together and answers as `take_catch` does. */
function mainStation() {
  const inbox = new WalkInbox()
  const calls: WalkPart[] = []
  const whole: { bytes: Uint8Array; autoPlace: boolean }[] = []
  let fail: string | null = null
  const call = vi.fn(async (tool: string, args: unknown): Promise<ToolOutcome> => {
    expect(tool).toBe('take_catch')
    calls.push(args as WalkPart)
    if (fail) return { ok: false, error: fail }
    const taken = inbox.take(args as WalkPart, 0)
    if (taken.state === 'refused') return { ok: false, error: taken.reason }
    if (taken.state === 'waiting') return { ok: true, result: { partsIn: taken.have, parts: taken.of } }
    whole.push({ bytes: taken.bytes, autoPlace: taken.autoPlace })
    return { ok: true, result: { kept: { soundId: takeSampleId(whole.length), name: `Walk ${whole.length}`, durationSec: 4.2, placed: taken.autoPlace } } }
  })
  return { call, calls, whole, refuse: (reason: string | null) => void (fail = reason) }
}

describe('Catch on a remote', () => {
  beforeEach(() => void vi.useFakeTimers())
  afterEach(() => void vi.useRealTimers())

  function rig({ file, remote = true, storage = memoryStorage() }: { file?: Uint8Array; remote?: boolean; storage?: ReturnType<typeof memoryStorage> } = {}) {
    const main = mainStation()
    const { media, state } = phone(file)
    const hook = renderHook(({ on }: { on: boolean }) => useWalk({ call: on ? main.call : null, mainName: 'Mac app', storage, media }), { initialProps: { on: remote } })
    const press = async () => {
      let outcome!: WalkOutcome
      await act(async () => void (outcome = await hook.result.current.press()))
      return outcome
    }
    return { ...hook, main, state, storage, press }
  }

  it('records at a press and sends the file at the next: the main station has it whole', async () => {
    const file = fileOf(WALK_PART_BYTES * 2 + 123)
    const { result, press, main, state } = rig({ file })
    expect(result.current).toMatchObject({ remote: true, phase: 'idle', autoPlace: false, allowed: false, note: null })
    expect(await press()).toEqual({ ok: true, kept: null })
    expect(result.current).toMatchObject({ phase: 'recording', allowed: true, clock: '0:00' })
    expect(state.open).toBe(true)
    await act(async () => void (await vi.advanceTimersByTimeAsync(7300)))
    expect(result.current.clock).toBe('0:07')
    const outcome = await press()
    expect(outcome).toEqual({ ok: true, kept: { soundId: takeSampleId(1), name: 'Walk 1', durationSec: 4.2, placed: false } })
    // The microphone is closed, and the file crossed in three parts, in order.
    expect(state.open).toBe(false)
    expect(main.calls.map((part) => [part.part, part.parts])).toEqual([[1, 3], [2, 3], [3, 3]])
    expect(new Set(main.calls.map((part) => part.catchId)).size).toBe(1)
    expect(main.calls[0]).toMatchObject({ mime: 'audio/webm;codecs=opus', autoPlace: false })
    expect([...main.whole[0]!.bytes]).toEqual([...file])
    expect(result.current).toMatchObject({ phase: 'idle', sent: null, last: { name: 'Walk 1' } })
    expect(result.current.note).toEqual({ text: 'Mac app has it: Walk 1, 4.2 s, under Takes.', error: false })
  })

  it('asks for a stroke at the playhead with Auto place on, and remembers the switch', async () => {
    const storage = memoryStorage()
    const { result, press, main } = rig({ storage })
    act(() => result.current.setAutoPlace(true))
    expect(storage.getItem(WALK_AUTO_PLACE_KEY)).toBe('on')
    await press()
    const outcome = await press()
    expect(main.calls[0]!.autoPlace).toBe(true)
    expect(outcome).toMatchObject({ ok: true, kept: { placed: true } })
    expect(result.current.note!.text).toBe('Mac app has it: Walk 1, 4.2 s, laid at the playhead.')
    expect(rig({ storage }).result.current.autoPlace).toBe(true)
  })

  it(`ends and sends by itself at ${WALK_MAX_SEC} seconds`, async () => {
    const { result, press, main } = rig()
    await press()
    await act(async () => void (await vi.advanceTimersByTimeAsync(WALK_MAX_SEC * 1000 + 50)))
    expect(result.current.phase).toBe('idle')
    expect(main.whole).toHaveLength(1)
    expect(result.current.last).toMatchObject({ name: 'Walk 1' })
  })

  it('gives every catch an id of its own', async () => {
    const { press, main } = rig()
    await press()
    await press()
    await press()
    await press()
    expect(main.whole).toHaveLength(2)
    expect(new Set(main.calls.map((part) => part.catchId)).size).toBe(2)
  })

  it('says why in a sentence when the microphone is not let through, or there is none', async () => {
    const { result, press, state } = rig()
    state.refuse = WALK_MIC_REFUSED
    expect(await press()).toEqual({ ok: false, reason: WALK_MIC_REFUSED })
    expect(result.current).toMatchObject({ phase: 'idle', allowed: false, note: { text: WALK_MIC_REFUSED, error: true } })
    const none = renderHook(() => useWalk({ call: mainStation().call, mainName: null, storage: null, media: null }))
    let outcome!: WalkOutcome
    await act(async () => void (outcome = await none.result.current.press()))
    expect(outcome).toEqual({ ok: false, reason: WALK_NO_MIC })
  })

  it('sends nothing that is empty or larger than a catch may be', async () => {
    const empty = rig({ file: new Uint8Array(0) })
    await empty.press()
    expect(await empty.press()).toEqual({ ok: false, reason: WALK_EMPTY })
    const large = rig({ file: new Uint8Array(WALK_MAX_BYTES + 1) })
    await large.press()
    const outcome = await large.press()
    expect(outcome.ok === false && outcome.reason).toBe('The catch is 3.0 MB and one is at most 3.0 MB, so it was not sent. Catch something shorter.')
    expect(empty.main.call).not.toHaveBeenCalled()
    expect(large.main.call).not.toHaveBeenCalled()
  })

  it('says what the main station said when it does not take the catch, and stops sending', async () => {
    const { result, press, main } = rig({ file: fileOf(WALK_PART_BYTES * 2) })
    main.refuse('Audio has not started on the main station.')
    await press()
    expect(await press()).toEqual({ ok: false, reason: 'The catch did not reach Mac app: Audio has not started on the main station.' })
    expect(main.call).toHaveBeenCalledTimes(1)
    expect(result.current).toMatchObject({ phase: 'idle', last: null })
  })

  it('does not open the microphone for an agent until the person has pressed Catch once', async () => {
    const { result, press, state } = rig()
    let outcome!: WalkOutcome
    await act(async () => void (outcome = await result.current.start('agent')))
    expect(outcome).toEqual({ ok: false, reason: WALK_AGENT_MIC })
    expect(state.opened).toBe(0)
    await press()
    await press()
    await act(async () => void (outcome = await result.current.start('agent')))
    expect(outcome).toEqual({ ok: true, kept: null })
    expect(result.current.phase).toBe('recording')
    await act(async () => void (outcome = await result.current.stop()))
    expect(outcome).toMatchObject({ ok: true, kept: { name: 'Walk 2' } })
  })

  it('is a remote\'s alone: a station that plays is told so, and one that starts playing throws its catch away', async () => {
    const plays = rig({ remote: false })
    expect(plays.result.current.remote).toBe(false)
    expect(await plays.press()).toEqual({ ok: false, reason: WALK_NOT_REMOTE })
    let outcome!: WalkOutcome
    await act(async () => void (outcome = await plays.result.current.stop()))
    expect(outcome).toEqual({ ok: false, reason: WALK_NOT_RECORDING })

    const { result, press, state, rerender, main } = rig()
    await press()
    rerender({ on: false })
    expect(state).toMatchObject({ open: false, cancelled: 1 })
    expect(result.current.phase).toBe('idle')
    expect(main.call).not.toHaveBeenCalled()
  })

  it('takes no second catch while one is on its way', async () => {
    const { result, press, main } = rig()
    let release!: () => void
    main.call.mockImplementationOnce(() => new Promise<ToolOutcome>((resolve) => (release = () => resolve({ ok: true, result: { kept: { soundId: 1, name: 'Walk 1', durationSec: 1, placed: false } } }))))
    await press()
    let sending!: Promise<WalkOutcome>
    await act(async () => {
      sending = result.current.stop()
      await Promise.resolve()
    })
    expect(result.current.phase).toBe('sending')
    let outcome!: WalkOutcome
    await act(async () => void (outcome = await result.current.start('person')))
    expect(outcome).toEqual({ ok: false, reason: WALK_BUSY })
    await act(async () => {
      release()
      await sending
    })
    expect(result.current.phase).toBe('idle')
  })

  it('closes the microphone when the page goes', async () => {
    const { press, state, unmount } = rig()
    await press()
    unmount()
    expect(state).toMatchObject({ open: false, cancelled: 1 })
  })
})

describe('the main station taking a catch', () => {
  const RATE = 48000
  const sound = (seconds: number): PlanarAudio => ({ sampleRate: RATE, channels: [new Float32Array(Math.round(seconds * RATE)).fill(0.25)] })

  function rig({ decode = async () => sound(4), engine = true }: { decode?: (bytes: ArrayBuffer) => Promise<PlanarAudio>; engine?: boolean } = {}) {
    const kept: { audio: PlanarAudio; label?: string; lay?: boolean; layers: { startSec: number; durationSec: number; offsetSec: number }[] }[] = []
    let refuse: string | null = null
    const keep = {
      keep: vi.fn(async (_a: unknown, _b: unknown, how?: KeepHow): Promise<KeepOutcome> => {
        if (refuse) return { kept: false, reason: refuse }
        const [phrase] = await how!.bring!()
        kept.push(phrase!)
        return { kept: true, takes: [{ soundId: takeSampleId(kept.length), name: `${phrase!.label} ${kept.length}`, durationSec: phrase!.durationSec, strokes: phrase!.lay === false ? [] : ([{}] as never), notes: 0 }] }
      }),
    }
    const engineRef = { current: engine ? ({} as unknown as LiveEngine) : null }
    const hook = renderHook(() => useWalkInbox({ engineRef, keep, decode: engine ? decode : undefined, place: () => ({ positionSec: 30, loopSec: 32 }) }))
    return { ...hook, kept, keep, refuse: (reason: string) => void (refuse = reason) }
  }

  it('waits for every part, then decodes the file and keeps it as a take with no stroke', async () => {
    const { result, kept } = rig()
    const parts = walkParts(fileOf(WALK_PART_BYTES + 10), { catchId: 'a1', mime: 'audio/webm' })
    expect(await result.current.take(parts[0]!)).toEqual({ state: 'waiting', have: 1, of: 2 })
    expect(await result.current.take(parts[1]!)).toEqual({ state: 'kept', kept: { soundId: takeSampleId(1), name: 'Walk 1', durationSec: 4, placed: false } })
    expect(kept[0]).toMatchObject({ label: 'Walk', lay: false, layers: [] })
  })

  it('lays it at the playhead with Auto place, round the end of the loop where it runs past it', async () => {
    const { result, kept } = rig()
    const [part] = walkParts(fileOf(100), { catchId: 'a2', autoPlace: true, name: 'River' })
    expect(await result.current.take(part!)).toMatchObject({ state: 'kept', kept: { name: 'River 1', placed: true } })
    expect(kept[0]!.lay).toBeUndefined()
    expect(kept[0]!.layers).toEqual([
      { startSec: 30, durationSec: 2, offsetSec: 0, fadeInSec: 0, fadeOutSec: 0 },
      { startSec: 0, durationSec: 2, offsetSec: 2, fadeInSec: 0, fadeOutSec: 0 },
    ])
  })

  it(`cuts a file that is longer than ${WALK_MAX_SEC} seconds`, async () => {
    const { result, kept } = rig({ decode: async () => sound(45) })
    const [part] = walkParts(fileOf(100), { catchId: 'a3' })
    expect(await result.current.take(part!)).toMatchObject({ state: 'kept', kept: { durationSec: WALK_MAX_SEC } })
    expect(kept[0]!.audio.channels[0]!.length).toBe(WALK_MAX_SEC * RATE)
  })

  it('refuses in a sentence what it cannot decode, what holds no sound, and what Keep does not take', async () => {
    const [part] = walkParts(fileOf(100), { catchId: 'a4', mime: 'audio/mp4;codecs=mp4a' })
    const unread = rig({ decode: async () => Promise.reject(new Error('This browser does not read that kind of file.')) })
    expect(await unread.result.current.take(part!)).toEqual({ state: 'refused', reason: 'The main station could not decode the file the phone recorded (audio/mp4): This browser does not read that kind of file.' })
    const silent = rig({ decode: async () => sound(0) })
    expect(await silent.result.current.take(part!)).toEqual({ state: 'refused', reason: 'The catch held no sound.' })
    const busy = rig()
    busy.refuse('Keep is at work.')
    expect(await busy.result.current.take(part!)).toEqual({ state: 'refused', reason: 'Keep is at work.' })
    const off = rig({ engine: false })
    expect(await off.result.current.take(part!)).toEqual({ state: 'refused', reason: WALK_MAIN_NO_AUDIO })
    expect(off.keep.keep).not.toHaveBeenCalled()
  })

  it('passes on what a part is refused with', async () => {
    const { result } = rig()
    expect(await result.current.take({ catchId: 'a5', part: 1, parts: 1, data: '!!!!' })).toMatchObject({ state: 'refused', reason: expect.stringMatching(/was not readable/) })
  })
})
