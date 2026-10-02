// The keep buffer against a recorder and a clock of its own making: the
// capture is 0.5 wherever a test says something sounded and silent elsewhere,
// so what is kept can be checked to the frame.

import { describe, expect, it } from 'vitest'

import {
  KEEP_CUT_IN_FADE_SEC,
  KEEP_CUT_OUT_FADE_SEC,
  KEEP_DECLICK_SEC,
  KEEP_RING_MAX_SEC,
  KeepBuffer,
  type KeepGhost,
  type KeepTransport,
} from './keep-buffer'
import { KEEP_LEAD_SEC, KEEP_TAIL_SEC } from './keep-plan'
import { TAKE_CHUNK_FRAMES, type TakeChunk, type TakeRecorder } from './take-recorder'

const RATE = 48000
const LOOP = 8
const f = (sec: number) => Math.round(sec * RATE)
const LEAD = f(KEEP_LEAD_SEC)
const TAIL = f(KEEP_TAIL_SEC)
/** What is drawn is as fine as the capture's chunks. */
const CHUNK_SEC = TAKE_CHUNK_FRAMES / RATE

interface RigOptions {
  state?: KeepTransport['state']
  positionSec?: number
  lengthSec?: number
  latencySec?: number
}

function rig(options: RigOptions = {}) {
  const context = { currentTime: 0, sampleRate: RATE }
  const sounding: [number, number][] = []
  const level = (frame: number) => (sounding.some(([from, to]) => frame >= f(from) && frame < f(to)) ? 0.5 : 0)

  // The capture worklet: full chunks as the clock moves, the rest on a flush.
  let chunks: TakeChunk[] = []
  let next = 0
  let answers = true
  const listeners = new Set<(chunk: TakeChunk) => void>()
  const post = (to: number) => {
    if (to <= next) return
    const left = Float32Array.from({ length: to - next }, (_, index) => level(next + index))
    const chunk = { startFrame: next, channels: [left, left.slice()] }
    next = to
    chunks.push(chunk)
    for (const listener of [...listeners]) listener(chunk)
  }
  const recorder = {
    start() {
      chunks = []
      next = f(context.currentTime)
    },
    flush() {
      if (!answers) return Promise.reject(new Error('The recorder stopped answering.'))
      post(f(context.currentTime))
      return Promise.resolve(next)
    },
    get endFrame() {
      const last = chunks[chunks.length - 1]
      return last ? last.startFrame + last.channels[0]!.length : 0
    },
    slice(from: number, to: number) {
      return [0, 1].map(() => Float32Array.from({ length: to - from }, (_, index) => {
        const frame = from + index
        const held = chunks.some((chunk) => frame >= chunk.startFrame && frame < chunk.startFrame + chunk.channels[0]!.length)
        return held ? level(frame) : 0
      }))
    },
    release(frame: number) {
      chunks = chunks.filter((chunk) => chunk.startFrame + chunk.channels[0]!.length > frame)
    },
    onChunk(listener: (chunk: TakeChunk) => void) {
      listeners.add(listener)
      return () => listeners.delete(listener)
    },
  }

  const moves = new Set<(change: { reason: string }) => void>()
  const transport = {
    state: options.state ?? 'playing',
    anchor: (options.state ?? 'playing') === 'playing' ? { contextTime: 0, positionSec: options.positionSec ?? 0 } : null,
    loop: { enabled: true, lengthSec: options.lengthSec ?? LOOP },
    stoodAt: options.positionSec ?? 0,
    position() {
      return { positionSec: this.stoodAt }
    },
    onChange(listener: (change: { reason: string }) => void) {
      moves.add(listener)
      return () => moves.delete(listener)
    },
  }

  /** Moves the audio clock on, the worklet posting its chunks as it goes. */
  const advance = (sec: number) => {
    const until = context.currentTime + sec
    while (next + TAKE_CHUNK_FRAMES <= f(until)) {
      context.currentTime = Math.max(context.currentTime, (next + TAKE_CHUNK_FRAMES) / RATE)
      post(next + TAKE_CHUNK_FRAMES)
    }
    context.currentTime = until
  }

  const shown: { ghosts: readonly KeepGhost[]; keeping: number | null }[] = []
  let onWait: (() => void) | null = null
  const buffer = new KeepBuffer({
    context: context as unknown as BaseAudioContext,
    transport: transport as unknown as KeepTransport,
    recorder: recorder as unknown as TakeRecorder,
    latencySec: () => options.latencySec ?? 0,
    onGhost: (ghosts, keeping) => shown.push({ ghosts, keeping }),
    // Waiting is the clock moving on.
    wait: async (ms) => {
      advance(ms / 1000)
      onWait?.()
    },
  })

  return {
    buffer,
    context,
    advance,
    /** Something sounds on the channel from `from` to `to`, in capture seconds. */
    sound(from: number, to: number) {
      sounding.push([from, to])
    },
    /** A key is held from `from` to `to`: the clock is moved to each as it is struck and let go. */
    play(id: number, pitch: number, from: number, to: number) {
      sounding.push([from, to])
      advance(from - context.currentTime)
      buffer.noteOn(id, pitch, 0.5)
      advance(to - context.currentTime)
      buffer.noteOff(id)
    },
    start(positionSec: number) {
      transport.state = 'playing'
      transport.anchor = { contextTime: context.currentTime, positionSec }
      for (const listener of [...moves]) listener({ reason: 'start' })
    },
    stop(positionSec: number) {
      transport.state = 'stopped'
      transport.anchor = null
      transport.stoodAt = positionSec
      for (const listener of [...moves]) listener({ reason: 'stop' })
    },
    seekStopped(positionSec: number) {
      transport.stoodAt = positionSec
      for (const listener of [...moves]) listener({ reason: 'seek' })
    },
    goQuiet() {
      answers = false
    },
    onWait(hook: () => void) {
      onWait = hook
    },
    ghosts: () => shown[shown.length - 1]?.ghosts ?? [],
    shown,
    heldChunks: () => chunks.length,
  }
}

/** The first and one past the last frame of `audio` that is not silent. */
function soundsAt(audio: Float32Array): [number, number] {
  let first = -1
  let last = -1
  audio.forEach((value, index) => {
    if (value === 0) return
    if (first < 0) first = index
    last = index
  })
  return [first, last + 1]
}

describe('KeepBuffer', () => {
  it('shows what is played as it is played: the sound and the notes, where the playhead was', () => {
    const { advance, play, ghosts } = rig()
    play(1, 60, 1, 2)
    advance(1)
    const [ghost] = ghosts()
    expect(ghosts()).toHaveLength(1)
    // Found as finely as the chunks are: at most one early.
    expect(ghost!.startSec).toBeLessThanOrEqual(1)
    expect(ghost!.startSec).toBeGreaterThan(1 - KEEP_LEAD_SEC - CHUNK_SEC)
    expect(ghost!.startSec + ghost!.durationSec).toBeGreaterThanOrEqual(2 + KEEP_TAIL_SEC)
    expect(ghost!.newest).toBe(true)
    expect(ghost!.peaks.max.some((value) => value === 0.5)).toBe(true)
    expect(ghost!.notes).toHaveLength(1)
    expect(ghost!.notes[0]!.pitch).toBe(60)
    expect(ghost!.startSec + ghost!.notes[0]!.startSec).toBeCloseTo(1, 6)
    expect(ghost!.notes[0]!.durationSec).toBeCloseTo(1, 6)
  })

  it('shows a note while its key is still down, up to now', () => {
    const { buffer, advance, sound, ghosts } = rig()
    sound(1, 3)
    advance(1)
    buffer.noteOn(1, 67)
    advance(1.5)
    const [ghost] = ghosts()
    const [note] = ghost!.notes
    expect(ghost!.startSec + note!.startSec + note!.durationSec).toBeGreaterThan(2.4)
    expect(ghost!.startSec + note!.startSec).toBeCloseTo(1, 6)
  })

  it('keeps the newest section to the frame, with its notes, and takes it off the field', async () => {
    const { buffer, advance, play, ghosts } = rig()
    play(1, 60, 1, 2)
    advance(2)
    const kept = await buffer.keep()
    expect(kept).not.toBeNull()
    const [left] = kept!.audio.channels
    // From a lead ahead of its first sound, to the frame, to a tail after
    // its last, which is found as finely as the chunks are.
    expect(soundsAt(left!)).toEqual([LEAD, LEAD + f(1)])
    expect(left!.length).toBeGreaterThanOrEqual(LEAD + f(1) + TAIL)
    expect(left!.length).toBeLessThan(LEAD + f(1) + TAIL + TAKE_CHUNK_FRAMES)
    expect(kept!.durationSec).toBe(left!.length / RATE)
    expect(kept!.layers).toEqual([
      { startSec: expect.closeTo(1 - KEEP_LEAD_SEC, 9), durationSec: kept!.durationSec, offsetSec: 0, fadeInSec: 0, fadeOutSec: 0 },
    ])
    expect(kept!.notes).toEqual([
      { pitch: 60, gain: 0.5, startSec: expect.closeTo(KEEP_LEAD_SEC, 9), durationSec: expect.closeTo(1, 9) },
    ])
    // It is on the field now, not in the buffer.
    expect(ghosts()).toEqual([])
    expect(await buffer.keep()).toBeNull()
    expect(buffer.busy).toBe(false)
  })

  it('shows every section of the pass and keeps the one that is pressed', async () => {
    const { buffer, advance, play, ghosts } = rig()
    play(1, 60, 1, 2)
    play(2, 64, 5, 6)
    advance(1)
    expect(ghosts().map((ghost) => ghost.newest)).toEqual([false, true])
    const [first, second] = ghosts()
    expect(first!.notes.map((note) => note.pitch)).toEqual([60])
    expect(second!.notes.map((note) => note.pitch)).toEqual([64])

    const kept = await buffer.keep(first!.section)
    expect(kept!.layers[0]!.startSec).toBeCloseTo(1 - KEEP_LEAD_SEC, 9)
    expect(kept!.notes.map((note) => note.pitch)).toEqual([60])
    // The other is still there to be kept.
    expect(ghosts()).toHaveLength(1)
    expect(ghosts()[0]!.section).toBe(second!.section)
    const newest = await buffer.keep()
    expect(newest!.layers[0]!.startSec).toBeCloseTo(5 - KEEP_LEAD_SEC, 9)
    expect(ghosts()).toEqual([])
  })

  it('answers null for a section that has rolled out of the buffer', async () => {
    const { buffer, advance, play, ghosts } = rig()
    play(1, 60, 1, 2)
    advance(1)
    const section = ghosts()[0]!.section
    advance(LOOP)
    expect(ghosts()).toEqual([])
    expect(await buffer.keep(section)).toBeNull()
  })

  it('waits for a sound that still rings, and keeps it whole', async () => {
    const { buffer, advance, sound, shown } = rig()
    sound(3, 5)
    advance(4)
    const kept = await buffer.keep()
    const [left] = kept!.audio.channels
    expect(soundsAt(left!)).toEqual([LEAD, LEAD + f(2)])
    expect(kept!.layers[0]).toMatchObject({ fadeInSec: 0, fadeOutSec: 0 })
    // While it waited the field was told which section it had hold of.
    expect(shown.some((entry) => entry.keeping !== null)).toBe(true)
    expect(shown[shown.length - 1]!.keeping).toBeNull()
  })

  it('ends a ringing section at the next note: that is the next section', async () => {
    const { buffer, context, advance, sound, onWait, ghosts } = rig()
    sound(3, 7)
    advance(4)
    let cutAt = -1
    onWait(() => {
      if (cutAt >= 0 || context.currentTime < 4.5) return
      cutAt = f(context.currentTime)
      buffer.noteOn(9, 72)
    })
    const kept = await buffer.keep()
    const frames = kept!.audio.channels[0]!.length
    expect(cutAt).toBeGreaterThan(0)
    expect(frames).toBe(cutAt - (f(3) - LEAD))
    // Cut in the middle of a sound: faded so it does not click, and its stroke fades out.
    expect(kept!.audio.channels[0]![frames - 1]).toBe(0)
    expect(kept!.audio.channels[0]![frames - 1 - f(KEEP_DECLICK_SEC)]).toBe(0.5)
    expect(kept!.layers[0]!.fadeOutSec).toBeCloseTo(Math.min(KEEP_CUT_OUT_FADE_SEC, kept!.durationSec / 4), 9)

    advance(7 - context.currentTime + 1)
    // What rang on is a section of its own, from the cut.
    const [after] = ghosts()
    expect(ghosts()).toHaveLength(1)
    expect(after!.startSec).toBeCloseTo(cutAt / RATE, 6)
    const rest = await buffer.keep()
    expect(rest!.layers[0]).toMatchObject({ fadeInSec: KEEP_CUT_IN_FADE_SEC, fadeOutSec: 0 })
    expect(rest!.audio.channels[0]![0]).toBe(0)
  })

  it('does not wait for a ring for ever', async () => {
    const { buffer, context, advance, sound } = rig({ lengthSec: 32 })
    sound(3, 60)
    advance(4)
    const kept = await buffer.keep()
    expect(context.currentTime).toBeGreaterThanOrEqual(4 + KEEP_RING_MAX_SEC)
    expect(context.currentTime).toBeLessThan(4 + KEEP_RING_MAX_SEC + 0.5)
    expect(kept!.durationSec).toBeCloseTo(1 + KEEP_LEAD_SEC + KEEP_RING_MAX_SEC, 6)
    expect(kept!.layers[0]!.fadeOutSec).toBe(KEEP_CUT_OUT_FADE_SEC)
  })

  it('lays a section that runs past the end of the loop as two strokes of one take', async () => {
    const { buffer, advance, sound, ghosts } = rig()
    sound(7, 9)
    advance(10)
    expect(ghosts().map((ghost) => ghost.section)).toEqual([ghosts()[0]!.section, ghosts()[0]!.section])
    const kept = await buffer.keep()
    expect(kept!.layers).toHaveLength(2)
    const [head, tail] = kept!.layers
    expect(head!.startSec).toBeCloseTo(7 - KEEP_LEAD_SEC, 9)
    expect(head!.startSec + head!.durationSec).toBeCloseTo(LOOP, 9)
    expect(tail).toMatchObject({ startSec: 0, offsetSec: expect.closeTo(1 + KEEP_LEAD_SEC, 9) })
    expect(tail!.durationSec).toBeGreaterThanOrEqual(1 + KEEP_TAIL_SEC)
    expect(tail!.durationSec).toBeLessThan(1 + KEEP_TAIL_SEC + CHUNK_SEC)
  })

  it('lays what is played with the loop stopped at the playhead, from its first sound', async () => {
    const { buffer, advance, sound, seekStopped, ghosts } = rig({ state: 'stopped', positionSec: 3 })
    sound(2, 3)
    advance(4)
    expect(ghosts()).toHaveLength(1)
    seekStopped(5)
    const kept = await buffer.keep()
    // Where the playhead stands now: it was moved after the playing.
    expect(kept!.layers[0]!.startSec).toBeCloseTo(5, 9)
    expect(soundsAt(kept!.audio.channels[0]!)).toEqual([LEAD, LEAD + f(1)])
  })

  it('starts afresh when the transport starts, and keeps a stop out of it', async () => {
    const { buffer, advance, sound, start, stop, ghosts } = rig({ state: 'stopped', positionSec: 0 })
    sound(1, 2)
    advance(3)
    start(1)
    advance(1)
    // Played before the start: it is still what the buffer holds until something follows.
    expect(ghosts()).toHaveLength(1)
    sound(5, 7)
    advance(1.5)
    stop(3.5)
    advance(4)
    // The note rang on past the stop: one section, placed by the running clock.
    const kept = await buffer.keep()
    expect(kept!.layers).toHaveLength(1)
    expect(kept!.layers[0]!.startSec).toBeCloseTo(1 + 2 - KEEP_LEAD_SEC, 9)
    expect(soundsAt(kept!.audio.channels[0]!)).toEqual([LEAD, LEAD + f(2)])
  })

  it('cuts a waiting Keep where the playhead is moved', async () => {
    const { buffer, context, advance, sound, start, onWait } = rig()
    sound(3, 30)
    advance(4)
    let movedAt = -1
    onWait(() => {
      if (movedAt >= 0 || context.currentTime < 4.4) return
      movedAt = f(context.currentTime)
      start(0)
    })
    const kept = await buffer.keep()
    expect(movedAt).toBeGreaterThan(0)
    expect(kept!.audio.channels[0]!.length).toBe(movedAt - (f(3) - LEAD))
    expect(kept!.layers[0]!.fadeOutSec).toBeGreaterThan(0)
  })

  it('moves an input a round trip earlier', async () => {
    const latencySec = 0.05
    const { buffer, advance, sound } = rig({ latencySec })
    sound(2, 3)
    advance(5)
    const kept = await buffer.keep()
    expect(kept!.layers[0]!.startSec).toBeCloseTo(2 - KEEP_LEAD_SEC - latencySec, 9)
  })

  it('holds one pass of the loop and lets go of what rolls out of it', () => {
    const { buffer, advance, sound, ghosts, heldChunks } = rig()
    expect(buffer.windowSec).toBe(LOOP)
    sound(1, 2)
    advance(4)
    expect(ghosts()).toHaveLength(1)
    advance(LOOP * 3)
    expect(ghosts()).toEqual([])
    expect(heldChunks()).toBeLessThanOrEqual(Math.ceil((LOOP * RATE) / TAKE_CHUNK_FRAMES) + 1)
  })

  it('forgets what it held when it is pointed at another channel', async () => {
    const { buffer, advance, play, ghosts } = rig()
    play(1, 60, 1, 2)
    advance(1)
    buffer.reset()
    expect(ghosts()).toEqual([])
    advance(1)
    expect(await buffer.keep()).toBeNull()
  })

  it('refuses a second Keep while one waits', async () => {
    const { buffer, advance, sound } = rig()
    sound(3, 5)
    advance(4)
    const first = buffer.keep()
    expect(buffer.busy).toBe(true)
    expect(await buffer.keep()).toBeNull()
    expect(await first).not.toBeNull()
  })

  it('keeps what is in hand when the audio thread has stopped answering', async () => {
    const { buffer, advance, sound, goQuiet } = rig()
    sound(1, 2)
    advance(3)
    goQuiet()
    const kept = await buffer.keep()
    expect(kept).not.toBeNull()
    expect(kept!.layers[0]!.startSec).toBeCloseTo(1 - KEEP_LEAD_SEC, 9)
  })

  it('stops listening when it is disposed', () => {
    const { buffer, advance, play, shown } = rig()
    buffer.dispose()
    const before = shown.length
    play(1, 60, 1, 2)
    advance(2)
    expect(shown.length).toBe(before)
  })
})
