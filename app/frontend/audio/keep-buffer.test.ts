// The keep buffer against a recorder and a clock of its own making: the
// capture is 0.5 wherever a test says something sounded and silent elsewhere,
// so what is kept can be checked to the frame.

import { describe, expect, it } from 'vitest'

import {
  KEEP_CUT_OUT_FADE_SEC,
  KEEP_DECLICK_SEC,
  KEEP_RING_MAX_SEC,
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
    /** The clock is pinned again where the playhead already is: a change of speed, or of the loop. */
    repin(reason: 'rate' | 'loop', positionSec: number) {
      transport.anchor = { contextTime: context.currentTime, positionSec }
      for (const listener of [...moves]) listener({ reason })
    },
    /**
     * The field's tempo changed: the buffer is told, then the timeline is
     * stretched under the transport, as `LiveEngine.retime` has it.
     */
    stretch(ratio: number) {
      buffer.retime(ratio)
      const anchor = transport.anchor
      transport.loop = { ...transport.loop, lengthSec: transport.loop.lengthSec * ratio }
      transport.stoodAt *= ratio
      if (anchor) {
        const positionSec = anchor.positionSec + (context.currentTime - anchor.contextTime) * transport.rate
        transport.anchor = { contextTime: context.currentTime, positionSec: positionSec * ratio }
      }
      for (const listener of [...moves]) listener({ reason: 'loop' })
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

  it('keeps what it holds on its beat when the field’s tempo changes', async () => {
    const { buffer, advance, sound, stretch, ghosts } = rig({ lengthSec: 32 })
    sound(1, 2)
    advance(3)
    const drawnAt = ghosts()[0]!.startSec
    // Half the tempo: every time on the timeline is twice what it was, so what
    // was played is drawn and laid where its beat is now.
    stretch(2)
    advance(2)
    expect(ghosts()).toHaveLength(1)
    expect(ghosts()[0]!.startSec).toBeCloseTo(drawnAt * 2, 9)
    const kept = await only(buffer)
    expect(kept!.layers[0]!.startSec).toBeCloseTo(2 * (1 - KEEP_LEAD_SEC), 9)
    // The sound itself is not stretched: it plays at its own speed.
    expect(soundsAt(kept!.audio.channels[0]!)).toEqual([LEAD, LEAD + f(1)])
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

  it('stops listening when it is disposed', () => {
    const { buffer, advance, play, shown } = rig()
    buffer.dispose()
    const before = shown.length
    play(1, 60, 1, 2)
    advance(2)
    expect(shown.length).toBe(before)
  })
})
