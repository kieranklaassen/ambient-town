// The keep buffer against a recorder and a clock of its own making: the
// capture is 0.5 wherever a test says something sounded and silent elsewhere,
// so what is kept can be checked to the frame.

import { describe, expect, it, vi } from 'vitest'

import {
  KEEP_CUT_OUT_FADE_SEC,
  KEEP_DECLICK_SEC,
  KEEP_FLOOR_DOUBLES_SEC,
  KEEP_FLOOR_GATE_MAX,
  KEEP_FLOOR_MARGIN,
  KEEP_RING_MAX_SEC,
  KEEP_SOFT_IN_SEC,
  KEEP_SOFT_OUT_SEC,
  KeepBuffer,
  type KeepGhost,
  type KeepTransport,
} from './keep-buffer'
import { KEEP_CROSS_SEC, KEEP_LEAD_SEC, KEEP_SECTION_GAP_SEC, KEEP_TAIL_SEC } from './keep-plan'
import { TAKE_CHUNK_FRAMES, type TakeChunk, type TakeRecorder } from './take-recorder'

const RATE = 48000
const LOOP = 8
const f = (sec: number) => Math.round(sec * RATE)
const LEAD = f(KEEP_LEAD_SEC)
const TAIL = f(KEEP_TAIL_SEC)
const CROSS = f(KEEP_CROSS_SEC)
/** What is drawn is as fine as the capture's chunks. */
const CHUNK_SEC = TAKE_CHUNK_FRAMES / RATE

interface RigOptions {
  state?: KeepTransport['state']
  positionSec?: number
  lengthSec?: number
  latencySec?: number
  /** The channel comes in from outside: silence on it is measured. */
  measured?: boolean
  /** How loud the channel is where nothing sounds: its hiss. */
  hiss?: number
}

function rig(options: RigOptions = {}) {
  const context = { currentTime: 0, sampleRate: RATE }
  const sounding: [number, number][] = []
  // The hiss from each moment on, the newest last.
  const hisses: [number, number][] = [[0, options.hiss ?? 0]]
  const hissAt = (frame: number) => {
    let level = 0
    for (const [from, value] of hisses) if (frame >= f(from)) level = value
    return level
  }
  const level = (frame: number) =>
    sounding.some(([from, to]) => frame >= f(from) && frame < f(to)) ? 0.5 : hissAt(frame)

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
    rate: 1,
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
    ...(options.measured ? { measured: () => true } : {}),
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
    /** The channel's hiss is this loud from `from` on. */
    hiss(from: number, value: number) {
      hisses.push([from, value])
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
    /** The clock is pinned again where the playhead already is: a change of speed, or of the loop. */
    repin(reason: 'rate' | 'loop', positionSec: number) {
      transport.anchor = { contextTime: context.currentTime, positionSec }
      for (const listener of [...moves]) listener({ reason })
    },
    /** The timeline runs `rate` times as fast from now, pinned where the playhead has got to. */
    speed(rate: number) {
      const anchor = transport.anchor!
      const positionSec = anchor.positionSec + (context.currentTime - anchor.contextTime) * transport.rate
      transport.rate = rate
      transport.anchor = { contextTime: context.currentTime, positionSec }
      for (const listener of [...moves]) listener({ reason: 'rate' })
    },
    goQuiet() {
      answers = false
    },
    onWait(hook: () => void) {
      onWait = hook
    },
    /** A loud chunk from `startFrame` reaches the buffer now, out of turn. */
    late(startFrame: number) {
      const loud = new Float32Array(TAKE_CHUNK_FRAMES).fill(0.5)
      for (const listener of [...listeners]) listener({ startFrame, channels: [loud, loud.slice()] })
    },
    ghosts: () => shown[shown.length - 1]?.ghosts ?? [],
    shown,
    heldChunks: () => chunks.length,
  }
}

/** Keeps everything the buffer holds, which the test expects to be one section. */
async function only(buffer: KeepBuffer) {
  const kept = await buffer.keepAll()
  expect(kept.length).toBeLessThanOrEqual(1)
  return kept[0] ?? null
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

  it('keeps what a finger did on a note with it, on the field and in what is kept', async () => {
    const { buffer, advance, sound, ghosts } = rig()
    advance(1)
    sound(1, 3)
    buffer.noteOn(7, 60, 0.5)
    advance(1)
    buffer.noteFinger(7, 'bend', 0)
    advance(0.5)
    buffer.noteFinger(7, 'bend', 2)
    // No finger lies on this one, and none moves a note that has ended.
    buffer.noteFinger(8, 'bend', 1)
    advance(0.5)
    buffer.noteOff(7)
    buffer.noteFinger(7, 'bend', 5)
    advance(1)
    const bent = { bend: [[1, 0], [1.495, 0], [1.5, 2]] }
    expect(ghosts()[0]!.notes[0]!.fingers).toEqual(bent)
    const kept = await only(buffer)
    expect(kept!.notes).toEqual([expect.objectContaining({ pitch: 60, fingers: bent })])
    // One that was only struck says nothing of a finger.
    buffer.noteOn(9, 62, 0.5)
    expect(JSON.stringify(ghosts())).not.toContain('press')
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
    const kept = await only(buffer)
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
    expect(await buffer.keepAll()).toEqual([])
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
    const newest = await buffer.keep(second!.section)
    expect(newest!.layers[0]!.startSec).toBeCloseTo(5 - KEEP_LEAD_SEC, 9)
    expect(ghosts()).toEqual([])
  })

  it('keeps everything that is drawn at once, a section at a time, oldest first', async () => {
    const { buffer, advance, play, ghosts } = rig()
    play(1, 60, 1, 2)
    play(2, 64, 5, 6)
    advance(1)
    const kept = await buffer.keepAll()
    expect(kept.map((phrase) => phrase.layers[0]!.startSec)).toEqual([
      expect.closeTo(1 - KEEP_LEAD_SEC, 9),
      expect.closeTo(5 - KEEP_LEAD_SEC, 9),
    ])
    expect(kept.map((phrase) => phrase.notes.map((note) => note.pitch))).toEqual([[60], [64]])
    expect(ghosts()).toEqual([])
    expect(await buffer.keepAll()).toEqual([])
  })

  it('tells sections by the notes where the sound never goes silent, and fades them across', async () => {
    const { buffer, advance, sound, ghosts } = rig({ lengthSec: 16 })
    // A pad that rings from second 1 to second 9; struck at 1, and again at 5 after the hands had left the keys.
    sound(1, 9)
    advance(1)
    buffer.noteOn(1, 60)
    advance(1)
    buffer.noteOff(1)
    advance(5 - 2)
    expect(ghosts()).toHaveLength(1)
    buffer.noteOn(2, 67)
    advance(1)
    buffer.noteOff(2)
    advance(5)
    expect(ghosts()).toHaveLength(2)
    expect(ghosts().map((ghost) => ghost.notes.map((note) => note.pitch))).toEqual([[60], [67]])

    const [first, second] = await buffer.keepAll()
    // The first runs up to the note the second begins with; the second starts a crossfade ahead of it.
    expect(first!.audio.channels[0]!.length).toBe(f(5) - (f(1) - LEAD))
    expect(first!.layers[0]).toMatchObject({ fadeInSec: 0, fadeOutSec: KEEP_CROSS_SEC })
    expect(second!.layers[0]!.startSec).toBeCloseTo(5 - KEEP_CROSS_SEC, 9)
    expect(second!.layers[0]).toMatchObject({ fadeInSec: KEEP_CROSS_SEC, fadeOutSec: 0 })
    expect(second!.notes[0]!.startSec).toBeCloseTo(KEEP_CROSS_SEC, 9)
    // Where they overlap both hold the same sound, so faded across they add up to it.
    const overlap = first!.audio.channels[0]!.subarray(first!.audio.channels[0]!.length - CROSS, first!.audio.channels[0]!.length - f(0.01))
    expect(overlap.every((value) => value === 0.5)).toBe(true)
  })

  it('does not start a new section for a note struck soon after the last, or under a held one', () => {
    const { buffer, advance, sound, ghosts } = rig({ lengthSec: 16 })
    sound(1, 9)
    advance(1)
    buffer.noteOn(1, 60)
    advance(1)
    buffer.noteOff(1)
    advance(KEEP_SECTION_GAP_SEC - 0.5)
    buffer.noteOn(2, 62)
    advance(4)
    // The second key is still down, three seconds on.
    buffer.noteOn(3, 64)
    advance(1)
    expect(ghosts()).toHaveLength(1)
    expect(ghosts()[0]!.notes).toHaveLength(3)
  })

  it('keeps one section pressed in the middle and leaves its neighbours whole', async () => {
    const { buffer, advance, sound, ghosts } = rig({ lengthSec: 16 })
    sound(1, 12)
    // Struck at seconds 1, 5 and 9, each held a second: three seconds with no key down between them.
    for (const id of [1, 2, 3]) {
      advance(id === 1 ? 1 : 3)
      buffer.noteOn(id, 60 + id)
      advance(1)
      buffer.noteOff(id)
    }
    advance(4)
    expect(ghosts()).toHaveLength(3)
    const middle = await buffer.keep(ghosts()[1]!.section)
    expect(middle!.layers[0]!.startSec).toBeCloseTo(5 - KEEP_CROSS_SEC, 9)
    expect(middle!.audio.channels[0]!.length).toBe(f(9) - (f(5) - CROSS))
    const left = ghosts()
    expect(left).toHaveLength(2)
    expect(left[0]!.startSec + left[0]!.durationSec).toBeCloseTo(5, 6)
    expect(left[1]!.startSec).toBeCloseTo(9 - KEEP_CROSS_SEC, 6)
  })

  it('calls a section the same while the window cuts into it, and never another section what it was called', () => {
    const { advance, play, sound, shown, context } = rig({ lengthSec: 12 })
    const step = (until: number) => {
      while (context.currentTime < until - 1e-9) advance(0.125)
    }
    // Sound that comes and goes, with pauses too short to be one: what is first in the window jumps on.
    sound(2, 2.5)
    sound(3.5, 4)
    play(1, 60, 1, 5)
    step(7.5)
    play(2, 64, 7.5, 9)
    // The sound rings on into the next, which a note tells from it.
    sound(9, 12)
    step(12)
    play(3, 67, 12, 13)
    step(16.5)
    play(4, 72, 16.5, 17)
    step(32)
    // What each section is called from when it is first drawn until it is gone, told apart by its notes.
    const called = new Map<number, string[]>()
    const whose = new Map<string, number>()
    for (const { ghosts } of shown) {
      for (const { section, lasting, notes } of ghosts) {
        // Its one note may have rolled out of the window while its sound rings: then it says nothing here.
        const pitch = notes[0]?.pitch
        if (pitch === undefined || notes.length > 1) continue
        const name = lasting ?? String(section)
        const names = called.get(pitch) ?? []
        if (names[names.length - 1] !== name) called.set(pitch, [...names, name])
        if (name === 'playing') continue
        expect(whose.get(name) ?? pitch, name).toBe(pitch)
        whose.set(name, pitch)
      }
    }
    expect([...called.keys()]).toEqual([60, 64, 67, 72])
    // By its start, and from when the window comes near by its end: each is made anew once.
    for (const [pitch, names] of called) expect(names.length, `${pitch}: ${names.join(', ')}`).toBeLessThanOrEqual(2)
  })

  it('has one name for a section as long as the window that is still played', () => {
    const { advance, sound, shown } = rig({ lengthSec: 4 })
    sound(0, 30)
    for (let step = 0; step < 80; step += 1) advance(0.125)
    const late = shown.slice(Math.ceil(shown.length / 2)).map(({ ghosts }) => ghosts[0]!)
    expect(new Set(late.map(({ section }) => section)).size).toBeGreaterThan(10)
    expect(new Set(late.map(({ lasting }) => lasting))).toEqual(new Set(['playing']))
  })

  it('draws nothing of a window that begins after the last sound, and what sounds next', () => {
    const { advance, sound, ghosts, buffer } = rig()
    sound(1, 2)
    sound(14, 15)
    advance(3)
    expect(ghosts()).toHaveLength(1)
    advance(9)
    expect(ghosts()).toEqual([])
    advance(3.5)
    expect(ghosts()).toHaveLength(1)
    buffer.clear()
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
    const kept = await only(buffer)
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
    const kept = await only(buffer)
    const frames = kept!.audio.channels[0]!.length
    expect(cutAt).toBeGreaterThan(0)
    expect(frames).toBe(cutAt - (f(3) - LEAD))
    // Cut in the middle of a sound: faded so it does not click, and its stroke
    // fades across into what is played from there.
    expect(kept!.audio.channels[0]![frames - 1]).toBe(0)
    expect(kept!.audio.channels[0]![frames - 1 - f(KEEP_DECLICK_SEC)]).toBe(0.5)
    expect(kept!.layers[0]!.fadeOutSec).toBe(KEEP_CROSS_SEC)

    advance(7 - context.currentTime + 1)
    // What rang on is a section of its own, from a crossfade ahead of the cut.
    const [after] = ghosts()
    expect(ghosts()).toHaveLength(1)
    expect(after!.startSec).toBeCloseTo(cutAt / RATE - KEEP_CROSS_SEC, 6)
    const rest = await only(buffer)
    expect(rest!.layers[0]).toMatchObject({ fadeInSec: KEEP_CROSS_SEC, fadeOutSec: 0 })
    expect(rest!.audio.channels[0]![0]).toBe(0)
  })

  it('does not wait for a ring for ever', async () => {
    const { buffer, context, advance, sound } = rig({ lengthSec: 32 })
    sound(3, 60)
    advance(4)
    const kept = await only(buffer)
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
    const kept = await only(buffer)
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
    const kept = await only(buffer)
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
    const kept = await only(buffer)
    expect(kept!.layers).toHaveLength(1)
    expect(kept!.layers[0]!.startSec).toBeCloseTo(1 + 2 - KEEP_LEAD_SEC, 9)
    expect(soundsAt(kept!.audio.channels[0]!)).toEqual([LEAD, LEAD + f(2)])
  })

  it('plays on through a change of speed or of the loop: neither starts afresh', async () => {
    for (const reason of ['rate', 'loop'] as const) {
      const { buffer, advance, sound, repin, ghosts } = rig()
      sound(1, 2)
      sound(5, 6)
      advance(3)
      repin(reason, 3)
      advance(4)
      // The playhead was not moved: what was played before the re-pin is still held.
      expect(ghosts().map((ghost) => ghost.newest)).toEqual([false, true])
      const kept = await buffer.keepAll()
      expect(kept.map((phrase) => phrase.layers[0]!.startSec)).toEqual([
        expect.closeTo(1 - KEEP_LEAD_SEC, 9),
        expect.closeTo(5 - KEEP_LEAD_SEC, 9),
      ])
    }
  })

  it('lays what is played after the tape ran fast where the playhead has got to', async () => {
    const { buffer, advance, sound, speed, ghosts } = rig({ lengthSec: 32 })
    sound(1, 2)
    sound(5, 6)
    advance(3)
    // Twice as fast for a second: the playhead is a second further on than the audio clock.
    speed(2)
    advance(1)
    speed(1)
    advance(3)
    // What is drawn is as fine as the capture's chunks.
    const drawn = ghosts().map((ghost) => ghost.startSec)
    expect(drawn).toHaveLength(2)
    expect(Math.abs(drawn[0]! - (1 - KEEP_LEAD_SEC))).toBeLessThan(CHUNK_SEC)
    expect(Math.abs(drawn[1]! - (6 - KEEP_LEAD_SEC))).toBeLessThan(CHUNK_SEC)
    const kept = await buffer.keepAll()
    expect(kept.map((phrase) => phrase.layers[0]!.startSec)).toEqual([
      expect.closeTo(1 - KEEP_LEAD_SEC, 9),
      expect.closeTo(6 - KEEP_LEAD_SEC, 9),
    ])
  })

  it('lays a section played while the tape ran fast where it began, as long as it sounded', async () => {
    const { buffer, advance, sound, speed } = rig({ lengthSec: 32 })
    sound(3.5, 4.5)
    advance(3)
    speed(2)
    advance(1)
    speed(1)
    advance(3)
    const kept = await only(buffer)
    // Half a second into the fast stretch the playhead stood at 4, less the lead at that speed.
    expect(kept!.layers).toHaveLength(1)
    expect(kept!.layers[0]!.startSec).toBeCloseTo(4 - 2 * KEEP_LEAD_SEC, 9)
    expect(soundsAt(kept!.audio.channels[0]!)).toEqual([LEAD, LEAD + f(1)])
  })

  it('places what is played from a start at another speed', async () => {
    const { buffer, advance, sound, speed, stop, start } = rig({ lengthSec: 32 })
    speed(0.5)
    stop(0)
    advance(1)
    start(10)
    sound(3, 4)
    advance(5)
    const kept = await only(buffer)
    // Two seconds after the start, at half speed: one second on from 10.
    expect(kept!.layers[0]!.startSec).toBeCloseTo(11 - 0.5 * KEEP_LEAD_SEC, 9)
  })

  it('forgets the pins that have rolled out of the pass', () => {
    const { buffer, advance, sound, speed, ghosts } = rig()
    for (let step = 0; step < 40; step += 1) {
      advance(0.5)
      speed(step % 2 === 0 ? 1.06 : 1)
    }
    sound(20.5, 21)
    advance(2)
    expect(ghosts()).toHaveLength(1)
    const held = (buffer as unknown as { segments: { pins?: unknown[] }[] }).segments
    // One pass is 8 s: 16 changes of speed, and the one in force where the pass begins.
    expect(held[held.length - 1]!.pins!.length).toBeLessThanOrEqual(18)
  })

  it('does not cut a waiting Keep where the clock is only pinned again', async () => {
    const { buffer, context, advance, sound, repin, onWait } = rig()
    sound(3, 5)
    advance(4)
    // A hand on the tape pins it again and again while the ring is waited out.
    onWait(() => {
      if (context.currentTime >= 4.4) repin('rate', context.currentTime)
    })
    const kept = await only(buffer)
    expect(soundsAt(kept!.audio.channels[0]!)).toEqual([LEAD, LEAD + f(2)])
    expect(kept!.layers[0]).toMatchObject({ fadeInSec: 0, fadeOutSec: 0 })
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
    const kept = await only(buffer)
    expect(movedAt).toBeGreaterThan(0)
    expect(kept!.audio.channels[0]!.length).toBe(movedAt - (f(3) - LEAD))
    expect(kept!.layers[0]!.fadeOutSec).toBeGreaterThan(0)
  })

  it('moves an input a round trip earlier', async () => {
    const latencySec = 0.05
    const { buffer, advance, sound } = rig({ latencySec })
    sound(2, 3)
    advance(5)
    const kept = await only(buffer)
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
    expect(await buffer.keepAll()).toEqual([])
  })

  it('answers a Keep at once when it was pointed at another channel that very moment', async () => {
    const { buffer, context, advance, play } = rig({ latencySec: 0.02 })
    play(1, 60, 1, 2)
    advance(58)
    buffer.reset()
    // Nothing of the new channel is in hand, and the capture has nothing to send with its answer.
    const pressedAt = context.currentTime
    expect(await buffer.keepAll()).toEqual([])
    // What is waited for is what is on its way in, not all the time the audio has run.
    expect(context.currentTime - pressedAt).toBeLessThan(0.1)
    expect(buffer.busy).toBe(false)
  })

  it('hears nothing of the last channel that was still on its way in', async () => {
    const { buffer, context, advance, sound, ghosts, late } = rig()
    advance(2)
    buffer.reset()
    // A chunk of the old channel, captured before the buffer was pointed elsewhere, arrives after.
    late(f(context.currentTime) - TAKE_CHUNK_FRAMES)
    advance(1)
    expect(ghosts()).toEqual([])
    sound(4, 5)
    advance(3)
    expect(ghosts()).toHaveLength(1)
    expect((await only(buffer))!.layers[0]!.startSec).toBeCloseTo(4 - KEEP_LEAD_SEC, 9)
  })

  it('lets go of everything when it is cleared: what is drawn, and a Keep that waits', async () => {
    const { buffer, context, advance, sound, onWait, ghosts } = rig()
    sound(1, 2)
    sound(5, 9)
    advance(6)
    expect(ghosts()).toHaveLength(2)
    let cleared = false
    onWait(() => {
      if (cleared || context.currentTime < 6.5) return
      cleared = true
      buffer.clear()
    })
    // The older section had been cut by then: it is let go with the one that was waited for.
    expect(await buffer.keepAll()).toEqual([])
    expect(cleared).toBe(true)
    expect(buffer.busy).toBe(false)
    expect(ghosts()).toEqual([])
  })

  it('hears nothing of what still rings once it is cleared, until that has died away', async () => {
    const { buffer, advance, sound, ghosts } = rig()
    sound(1, 4)
    advance(2)
    buffer.clear()
    advance(1.5)
    expect(ghosts()).toEqual([])
    advance(1)
    expect(ghosts()).toEqual([])
    sound(6, 7)
    advance(3)
    expect(ghosts()).toHaveLength(1)
    const kept = await only(buffer)
    expect(soundsAt(kept!.audio.channels[0]!)).toEqual([LEAD, LEAD + f(1)])
    expect(kept!.layers[0]!.startSec).toBeCloseTo(6 - KEEP_LEAD_SEC, 9)
  })

  it('hears a note that is struck over what still rings once it is cleared', () => {
    const { buffer, advance, sound, play, ghosts } = rig()
    sound(1, 8)
    advance(2)
    buffer.clear()
    advance(1)
    expect(ghosts()).toEqual([])
    play(1, 60, 3, 3.5)
    advance(0.5)
    const [played] = ghosts()
    expect(ghosts()).toHaveLength(1)
    expect(played!.notes).toHaveLength(1)
    // From the chunk the note was struck in, not from where the ring began.
    expect(played!.startSec).toBeGreaterThan(3 - 2 * CHUNK_SEC)
    expect(played!.startSec).toBeLessThanOrEqual(3)
  })

  it('does not stay deaf to a channel that never goes quiet once it is cleared', () => {
    const { buffer, advance, sound, ghosts } = rig({ lengthSec: 32 })
    sound(1, 60)
    advance(2)
    buffer.clear()
    advance(KEEP_RING_MAX_SEC - 0.5)
    expect(ghosts()).toEqual([])
    advance(1.5)
    expect(ghosts()).toHaveLength(1)
  })

  it('refuses a second Keep while one waits', async () => {
    const { buffer, advance, sound } = rig()
    sound(3, 5)
    advance(4)
    const first = buffer.keepAll()
    expect(buffer.busy).toBe(true)
    expect(await buffer.keepAll()).toEqual([])
    expect(await buffer.keep(0)).toBeNull()
    expect(await first).toHaveLength(1)
  })

  it('keeps what is in hand when the audio thread has stopped answering', async () => {
    const { buffer, advance, sound, goQuiet } = rig()
    sound(1, 2)
    advance(3)
    goQuiet()
    const kept = await only(buffer)
    expect(kept).not.toBeNull()
    expect(kept!.layers[0]!.startSec).toBeCloseTo(1 - KEEP_LEAD_SEC, 9)
  })

  it('takes a microphone\'s own hiss for silence: what is played over it is a section, the hiss is not', async () => {
    // −50 dB of hiss, ten times what a channel made in the graph may carry and still be silent.
    const { buffer, advance, sound, ghosts } = rig({ measured: true, hiss: 0.003 })
    advance(3)
    expect(ghosts()).toEqual([])
    sound(3, 4)
    advance(3)
    const [ghost] = ghosts()
    expect(ghosts()).toHaveLength(1)
    expect(ghost!.startSec).toBeLessThanOrEqual(3)
    expect(ghost!.startSec).toBeGreaterThan(3 - KEEP_LEAD_SEC - CHUNK_SEC)
    expect(ghost!.startSec + ghost!.durationSec).toBeLessThan(4 + KEEP_TAIL_SEC + CHUNK_SEC)
    const kept = await only(buffer)
    const [left] = kept!.audio.channels
    // It begins and ends in the hiss, so both ends are faded, whatever came before and after.
    expect(left![0]).toBe(0)
    expect(Math.abs(left![left!.length - 1]!)).toBe(0)
    expect(Math.abs(left![f(KEEP_SOFT_IN_SEC)]!)).toBeCloseTo(0.003, 6)
    expect(Math.abs(left![left!.length - 1 - f(KEEP_SOFT_OUT_SEC)]!)).toBeCloseTo(0.003, 6)
    // Its first sound is found to the frame over the hiss.
    expect(left![LEAD]).toBe(0.5)
    expect(left![LEAD - 1]).toBeCloseTo(0.003, 6)
  })

  it('still hears that hiss as sound on a channel made in the graph', () => {
    const { advance, ghosts } = rig({ hiss: 0.003 })
    advance(3)
    expect(ghosts()).toHaveLength(1)
  })

  it('reads nothing into a measured channel that sends nothing at all', () => {
    const { advance, sound, ghosts } = rig({ measured: true })
    // Nothing plugged in, then a quiet sound: with no hiss measured, silence is where it always was.
    advance(2)
    sound(2, 3)
    advance(2)
    expect(ghosts()).toHaveLength(1)
  })

  it('never calls sound silence because the quietest moment was loud', () => {
    // The input comes on in the middle of a loud passage that only falls to −26 dB between notes.
    const { advance, sound, ghosts } = rig({ measured: true, hiss: 0.05 })
    expect(0.05 * KEEP_FLOOR_MARGIN).toBeGreaterThan(KEEP_FLOOR_GATE_MAX)
    sound(1, 2)
    advance(3)
    // Above −40 dB is sound, whatever the quietest moment was: the whole stretch is one section.
    const [ghost] = ghosts()
    expect(ghosts()).toHaveLength(1)
    expect(ghost!.durationSec).toBeGreaterThan(2.5)
  })

  it('follows hiss that has risen, after a while', () => {
    const { advance, hiss, ghosts } = rig({ measured: true, hiss: 0.001, lengthSec: 32 })
    advance(2)
    expect(ghosts()).toEqual([])
    // The gain is turned up: four times the hiss, which at first is heard as sound.
    hiss(2, 0.004)
    advance(1)
    expect(ghosts()).toHaveLength(1)
    // What it takes for the quietest of late to rise that far, and the silence that ends a section.
    advance(KEEP_FLOOR_DOUBLES_SEC * 2 + KEEP_SECTION_GAP_SEC + 1)
    const [risen] = ghosts()
    expect(ghosts()).toHaveLength(1)
    expect(risen!.newest).toBe(true)
    const ended = risen!.startSec + risen!.durationSec
    advance(2)
    // It has ended: the hiss is silence again, and the section grows no more.
    expect(ghosts()[0]!.startSec + ghosts()[0]!.durationSec).toBeCloseTo(ended, 6)
  })

  it('hears nothing while it is held, holds nothing, and starts afresh when let go', async () => {
    const { buffer, advance, sound, ghosts, heldChunks } = rig({ lengthSec: 32 })
    sound(1, 2)
    advance(3)
    expect(ghosts()).toHaveLength(1)
    // A take is being recorded from the channel.
    buffer.hold(true)
    expect(ghosts()).toEqual([])
    sound(4, 6)
    advance(4)
    expect(ghosts()).toEqual([])
    expect(await buffer.keepAll()).toEqual([])
    // What it is not listening to does not pile up.
    expect(heldChunks()).toBeLessThan(3)
    // The take is done. What was recorded is not offered, nor what was played before it.
    buffer.hold(false)
    advance(1)
    expect(ghosts()).toEqual([])
    sound(9, 10)
    advance(3)
    const [fresh] = ghosts()
    expect(ghosts()).toHaveLength(1)
    expect(fresh!.startSec).toBeGreaterThan(8.9)
  })

  it('hears what is played the moment it is let go, with no wait for a ring', () => {
    const { buffer, advance, sound, ghosts } = rig({ lengthSec: 32 })
    // A take is recorded, and the playing runs on past the end of it without a pause.
    buffer.hold(true)
    sound(1, 12)
    advance(4)
    expect(ghosts()).toEqual([])
    // Nothing of the take was held here, so what comes in is new playing.
    buffer.hold(false)
    advance(2)
    const [fresh] = ghosts()
    expect(ghosts()).toHaveLength(1)
    expect(fresh!.startSec).toBeGreaterThan(3.9)
    expect(fresh!.durationSec).toBeGreaterThan(1)
  })

  it('lets go of what it holds when the loop that plays is another: none of it can be laid where it sounded any more', async () => {
    const { buffer, advance, sound, ghosts } = rig()
    sound(1, 2)
    advance(3)
    expect(ghosts()).toHaveLength(1)
    // A loop brace came, went or moved: the transport counts from another place on the piece from here on.
    buffer.anotherLoop()
    expect(ghosts()).toEqual([])
    expect(await buffer.keepAll()).toEqual([])
    // It hears afresh: what is played from here on is laid where it sounds on the loop that now plays.
    sound(5, 6)
    advance(4)
    expect(ghosts()).toHaveLength(1)
    const kept = await only(buffer)
    expect(soundsAt(kept!.audio.channels[0]!)).toEqual([LEAD, LEAD + f(1)])
    expect(kept!.layers[0]!.startSec).toBeCloseTo(5 - KEEP_LEAD_SEC, 9)
  })

  it('lets go of a Keep that waits when the loop becomes another, and of what still rings', async () => {
    const { buffer, context, advance, sound, onWait, ghosts } = rig()
    sound(1, 2)
    sound(5, 9)
    advance(6)
    expect(ghosts()).toHaveLength(2)
    let moved = false
    onWait(() => {
      if (moved || context.currentTime < 6.5) return
      moved = true
      buffer.anotherLoop()
    })
    // The Keep was waiting for the second section to die away: it lands nothing on a loop it was not played against.
    expect(await buffer.keepAll()).toEqual([])
    expect(moved).toBe(true)
    expect(buffer.busy).toBe(false)
    expect(ghosts()).toEqual([])
    // What still rings of it is not offered as new playing either.
    advance(1.5)
    expect(ghosts()).toEqual([])
  })

  it('leaves a held buffer as it is when the loop becomes another: it hears nothing either way', () => {
    const { buffer, advance, sound, ghosts, shown } = rig({ lengthSec: 32 })
    // A take is being recorded from the channel.
    buffer.hold(true)
    const cleared = vi.spyOn(buffer, 'clear')
    const said = shown.length
    sound(1, 12)
    advance(4)
    buffer.anotherLoop()
    expect(cleared).not.toHaveBeenCalled()
    expect(shown.length).toBe(said)
    advance(1)
    expect(ghosts()).toEqual([])
    // Let go, it hears what is played at once, as after any take: nothing was cleared for it to wait out.
    buffer.hold(false)
    advance(2)
    const [fresh] = ghosts()
    expect(ghosts()).toHaveLength(1)
    expect(fresh!.startSec).toBeGreaterThan(4.9)
    expect(fresh!.durationSec).toBeGreaterThan(1)
    // And from then on a change of the loop clears it like any other.
    buffer.anotherLoop()
    expect(cleared).toHaveBeenCalledTimes(1)
    expect(ghosts()).toEqual([])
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
