// Keeps what was just played. A channel runs into a capture that only ever
// holds the last pass of the loop, with nothing armed, and what it holds is
// shown as it is played: each section of the playing, its sound and its
// notes, where it would land on the timeline. A section that is liked is
// kept: `keep()` cuts it out and says where it belongs, so it can be laid on
// the field as a stroke.
//
//   channel ──→ rolling capture (one loop long) ──→ sections ──→ keep() ──→
//     notes ──→   │                                  (drawn       its audio,
//                 └→ how loud each stretch got,       as ghosts)  its notes,
//                    what the transport was doing                 one layer per
//                                                                 pass it crosses
//
// What counts as a section is decided in `keep-plan.ts`. This class owns the
// capture and the timing: it trims the capture as it rolls, follows the
// transport, remembers the notes that were struck and from them where the
// playing paused, and when the newest section is kept while its sound still
// rings it waits for the ring to die away (or for the next note, or for a
// limit) before it cuts.
//
// Boundary rule (plan KTD-8 / R16): no Inertia, pages, or server state here.

import type { FingerAxis, NoteFingers, PlanarAudio, WaveformPeaks } from '@kieranklaassen/live-mix'

import { FingerLines, cutFingers } from './finger-notes'
import {
  KEEP_CROSS_SEC,
  KEEP_SECTION_GAP_SEC,
  KEEP_SILENCE_PEAK,
  captureFrame,
  phraseLayers,
  planSections,
  type FrameRange,
  type KeepPhrase,
  type KeepSegment,
  type LevelBlock,
} from './keep-plan'
import type { TakeChunk, TakeRecorder } from './take-recorder'
import type { TakeClock, TakeLayer } from './take-session'

/** How far back the buffer reaches when the timeline has no end to measure a pass by. */
export const KEEP_DEFAULT_WINDOW_SEC = 32
/** The longest pass the buffer holds, whatever the loop is set to. */
export const KEEP_MAX_WINDOW_SEC = 120
/** How long Keep waits for a sound that is still ringing to die away. */
export const KEEP_RING_MAX_SEC = 8
/** A section cut in the middle of a sound is faded over this at the cut, so it does not click. */
export const KEEP_DECLICK_SEC = 0.005
/**
 * The fade a stroke is given where its section begins in the middle of a
 * sound, and where it ends because the next section begins: as long as two
 * sections overlap, so that kept together they add up to what was played.
 */
export const KEEP_CUT_IN_FADE_SEC = KEEP_CROSS_SEC
/** The fade a stroke is given where its section ends in the middle of a sound with nothing after it. */
export const KEEP_CUT_OUT_FADE_SEC = 0.5
/** A fade takes no more of a stroke than this share of its length. */
export const KEEP_FADE_SHARE = 0.25
/** How often, in captured time, what the buffer holds is drawn again. */
export const KEEP_GHOST_EVERY_SEC = 0.12
/**
 * How far a section's start may sit from where it is said to be and still be
 * that section: what is drawn finds a start as fine as the capture's chunks,
 * what is cut finds it to the frame.
 */
export const KEEP_SAME_START_SEC = 0.25
/** The most notes the buffer remembers: a held chord loop strikes a few a second. */
export const KEEP_MAX_NOTES = 4096
/**
 * A channel that comes in from outside (a microphone, an interface) is never
 * silent: its own hiss and the room are always there. On such a channel what
 * counts as silence is measured: this far above the quietest it has been.
 */
export const KEEP_FLOOR_MARGIN = 10 ** (10 / 20)
/** The measured silence is never put above this (−40 dB), however loud the quietest stretch was. */
export const KEEP_FLOOR_GATE_MAX = 0.01
/** How long the quietest a channel has been takes to double when nothing as quiet comes again: its hiss may have risen. */
export const KEEP_FLOOR_DOUBLES_SEC = 5
/** Below this a block is no signal at all (nothing is plugged in), and says nothing about the hiss. */
export const KEEP_NO_SIGNAL_PEAK = 1e-7
/** A section of a measured channel begins and ends in its hiss: it is faded over these, in and out. */
export const KEEP_SOFT_IN_SEC = 0.01
export const KEEP_SOFT_OUT_SEC = 0.03

/** The parts of the library's transport this reads. */
export interface KeepTransport {
  readonly state: 'stopped' | 'playing' | 'paused'
  readonly anchor: Readonly<{ contextTime: number; positionSec: number }> | null
  readonly loop: Readonly<{ enabled: boolean; lengthSec: number }>
  /** Timeline seconds per second of the audio clock; 1 when left out. */
  readonly rate?: number
  position(): { positionSec: number }
  onChange(listener: (change: { reason: string }) => void): () => void
}

/** A note as it was played: when it starts within what it is listed under, and for how long. */
export interface KeptNote {
  /** MIDI note number; fractions for a pitch between the keys. */
  pitch: number
  startSec: number
  durationSec: number
  /** 0..1. */
  gain: number
  /** What the finger on it did, timed from its start (docs/fingers.md); left out for one that was only struck. */
  fingers?: NoteFingers
}

/** One stroke's worth of a kept section. */
export interface KeptLayer {
  /** Where on the timeline it starts. */
  startSec: number
  durationSec: number
  /** How far into the section's audio it begins. */
  offsetSec: number
  /** Fades for its stroke where the section was cut in the middle of a sound; 0 where it was not. */
  fadeInSec: number
  fadeOutSec: number
}

/** A section cut out of the buffer: its audio in one piece, its notes, and where each pass of it goes. */
export interface KeptPhrase {
  audio: PlanarAudio
  durationSec: number
  layers: KeptLayer[]
  /** The notes struck in it, from the section's start; empty for a channel that is not played with notes. */
  notes: KeptNote[]
}

/** A stretch of what the buffer holds, as the field draws it: a section, or the part of one in one pass. */
export interface KeepGhost {
  /** Names the section it is part of: hand it to `keep` to keep that one. */
  section: number
  /**
   * What to call the section the window is about to cut into, or cuts into: its start moves on with the window,
   * and `section` with it, while this stays. No other section is ever called the same while it is there.
   */
  lasting?: string
  startSec: number
  durationSec: number
  peaks: WaveformPeaks
  /** The notes sounding in it, from the ghost's start. */
  notes: KeptNote[]
  /** The newest section: the one that may still be sounding. */
  newest: boolean
}

export interface KeepBufferOptions {
  context: BaseAudioContext
  transport: KeepTransport
  recorder: TakeRecorder
  /** The round trip the capture is moved earlier by: 0 for sound made in the graph. */
  latencySec?: () => number
  /**
   * How long a pause in the playing starts a new section; Infinity for a
   * channel whose whole pass is one thing (a fold of the strokes, the mix).
   */
  sectionGapSec?: () => number
  /**
   * True for a channel that comes in from outside and has hiss of its own:
   * what counts as silence on it is measured (`KEEP_FLOOR_MARGIN` above the
   * quietest it has been) instead of being −60 dB.
   */
  measured?: () => boolean
  /**
   * Called as what the buffer holds changes: one ghost per stroke a section
   * would lay, none when the buffer is silent. `keeping` names the section a
   * Keep is waiting on while its ring dies away, null otherwise.
   */
  onGhost?: (ghosts: readonly KeepGhost[], keeping: number | null) => void
  /** Test seam: wait for the audio a round trip behind, or for the ring. */
  wait?: (ms: number) => Promise<void>
}

interface HeardBlock extends LevelBlock {
  min: number
  max: number
}

interface HeardNote {
  id: number
  pitch: number
  gain: number
  fromFrame: number
  /** One past its last frame; null while the key is down. */
  toFrame: number | null
  /** Made with the first move of a finger on it. */
  lines?: FingerLines
}

interface Keeping {
  windowFrom: number
  pressFrame: number
  /** A frame of the section being kept. */
  section: number
  /** A note was struck, or the playhead moved: the section ends here. */
  cutFrame: number
  /** What ended it: after a note the playing goes on, after a move of the playhead nothing follows. */
  cutBy: 'note' | 'move' | null
  /** Called with each chunk that arrives. */
  heard: (() => void) | null
  /** The buffer was cleared while it waited: nothing of it is kept. */
  dropped: boolean
}

export class KeepBuffer {
  private readonly options: KeepBufferOptions
  private readonly sampleRate: number
  private blocks: HeardBlock[] = []
  private segments: KeepSegment[] = []
  private notes: HeardNote[] = []
  // Where the last note that has rolled out of the buffer ended: the pause before the first one in it is measured from there.
  private heldUntil = -Infinity
  // What has been kept already: it is on the field now, not in the buffer.
  private taken: FrameRange[] = []
  private keeping: Keeping | null = null
  private ghostAt = -Infinity
  private ghostShown = false
  // Chunks that begin before this were on their way when the buffer was pointed at another channel.
  private heardFrom = 0
  // What was let go still rings: nothing is heard until it has died away, a note is struck, or this frame.
  private ringsOutBy: number | null = null
  // The quietest a measured channel has been of late; Infinity until it has sent anything.
  private floor = Infinity
  /** One past the last frame that sounded: a window that begins after it holds nothing, and need not be looked through. */
  private soundedUntil = -Infinity
  // Nothing is heard while the channel is held: it is being recorded as a take.
  private held = false
  private readonly unsubscribe: (() => void)[]

  constructor(options: KeepBufferOptions) {
    this.options = options
    this.sampleRate = options.context.sampleRate
    this.segments = [this.segmentNow()]
    this.unsubscribe = [
      options.recorder.onChunk((chunk) => this.heard(chunk)),
      options.transport.onChange((change) => this.moved(change.reason)),
    ]
    options.recorder.start()
  }

  /** True while a Keep is waiting for the ring to die away. */
  get busy(): boolean {
    return this.keeping !== null
  }

  /** How far back the buffer reaches: one pass of the loop. */
  get windowSec(): number {
    const { lengthSec } = this.options.transport.loop
    const pass = Number.isFinite(lengthSec) && lengthSec > 0 ? lengthSec : KEEP_DEFAULT_WINDOW_SEC
    return Math.min(KEEP_MAX_WINDOW_SEC, pass)
  }

  /** The buffer listens to another channel now: what it held is not that channel's. */
  reset(): void {
    this.blocks = []
    this.notes = []
    this.heldUntil = -Infinity
    this.taken = []
    this.segments = [this.segmentNow()]
    this.ghostAt = -Infinity
    this.heardFrom = Math.round(this.options.context.currentTime * this.sampleRate)
    this.ringsOutBy = null
    this.floor = Infinity
    this.soundedUntil = -Infinity
    this.options.recorder.start()
    this.showGhost(true)
  }

  /**
   * Holds the buffer, or lets it listen again. Held, it hears nothing and
   * holds nothing: the channel is being recorded as a take, and what a take
   * keeps is not offered a second time. Let go, it starts afresh and hears
   * from that moment: nothing of the take is in hand, so what is played next
   * is new playing and not a ring to be waited out.
   */
  hold(on: boolean): void {
    if (on === this.held) return
    this.held = on
    if (on) this.clear()
    else this.reset()
  }

  /**
   * The loop the transport runs on is another stretch of the piece from here
   * on (a loop brace come, gone or moved, `loop-brace.ts`): the transport
   * counts from another place, and what was played before was played against
   * the loop that was. Nothing of it can be laid where it sounded any more,
   * so the buffer lets go of it and hears afresh. A buffer that is held hears
   * nothing either way.
   */
  anotherLoop(): void {
    if (!this.held) this.clear()
  }

  /**
   * Lets go of everything, for good: what the buffer holds, a Keep that is
   * waiting, and what still rings of what was played. The session it was
   * played in has been replaced, and none of it belongs to the next one.
   */
  clear(): void {
    const keeping = this.keeping
    if (keeping) {
      keeping.dropped = true
      keeping.heard?.()
    }
    this.reset()
    this.ringsOutBy = this.heardFrom + Math.round(KEEP_RING_MAX_SEC * this.sampleRate)
  }

  /**
   * A note was struck on the channel. It is remembered with the sound, and a
   * Keep that is waiting for the ring to die away ends its section here:
   * what is played from now on is the next one.
   */
  noteOn(id: number, pitch: number, gain = 1): void {
    const frame = this.frameNow()
    // A key struck again before it was let go: the first press ends here.
    this.noteOff(id)
    this.notes.push({ id, pitch, gain, fromFrame: frame, toFrame: null })
    // Playing again: from here it is heard, over whatever still rings.
    this.ringsOutBy = null
    if (this.notes.length > KEEP_MAX_NOTES) this.notes.splice(0, this.notes.length - KEEP_MAX_NOTES)
    const keeping = this.keeping
    if (!keeping) return
    const at = Math.max(keeping.pressFrame, frame)
    if (at < keeping.cutFrame) {
      keeping.cutFrame = at
      keeping.cutBy = 'note'
    }
    keeping.heard?.()
  }

  /** A finger bent, pressed or slid a note that sounds: it is remembered with it. */
  noteFinger(id: number, axis: FingerAxis, value: number): void {
    for (let index = this.notes.length - 1; index >= 0; index -= 1) {
      const note = this.notes[index]!
      if (note.id !== id) continue
      if (note.toFrame !== null) return
      note.lines ??= new FingerLines()
      note.lines.add(axis, value, (this.frameNow() - note.fromFrame) / this.sampleRate)
      return
    }
  }

  /** The key of a note came up. */
  noteOff(id: number): void {
    const frame = this.frameNow()
    for (let index = this.notes.length - 1; index >= 0; index -= 1) {
      const note = this.notes[index]!
      if (note.id !== id) continue
      if (note.toFrame === null) note.toFrame = Math.max(note.fromFrame + 1, frame)
      return
    }
  }

  /**
   * Cuts one section out of the buffer: the one `section` names (a ghost's).
   * Resolves null when it is no longer there, or while another Keep waits.
   */
  async keep(section: number): Promise<KeptPhrase | null> {
    const [kept] = await this.cut(section)
    return kept ?? null
  }

  /**
   * Cuts everything the buffer holds out of it, a section at a time, oldest
   * first: what is drawn is what is kept. The newest section's sound is
   * waited for while it still rings, until it has died away, a note is
   * struck, or the wait or the pass runs out. Resolves empty when there is
   * nothing to keep, or while another Keep waits.
   */
  keepAll(): Promise<KeptPhrase[]> {
    return this.cut(null)
  }

  private async cut(section: number | null): Promise<KeptPhrase[]> {
    // Held, there is nothing in hand, and nothing on its way to wait for.
    if (this.keeping || this.held) return []
    const { recorder } = this.options
    const pressFrame = this.frameNow()
    const keeping: Keeping = {
      windowFrom: this.windowFrom(pressFrame),
      pressFrame,
      section: section ?? -1,
      cutFrame: Infinity,
      cutBy: null,
      heard: null,
      dropped: false,
    }
    this.keeping = keeping
    const kept: KeptPhrase[] = []
    try {
      await this.arrived(pressFrame)
      if (keeping.dropped) return []
      const reach = () => Math.min(recorder.endFrame, keeping.cutFrame)
      const pick = (to: number) => this.pick(this.plan(keeping.windowFrom, to, true), keeping.section)
      if (section === null) {
        // The older sections have ended: they are cut as they stand.
        const held = this.plan(keeping.windowFrom, Math.min(pressFrame, reach()), true)
        for (const older of held.slice(0, -1)) {
          const cutOut = this.take(older, older.cutOut)
          if (cutOut) kept.push(cutOut)
        }
      }
      let phrase = pick(Math.min(pressFrame, reach()))
      if (!phrase) return kept
      // From here the section is named by a frame of its own, whichever it was.
      keeping.section = phrase.fromFrame
      let cut = phrase.cutOut
      if (phrase.ringing) {
        // No section is longer than a pass, and no ring is waited for for ever.
        const limit = Math.min(
          phrase.fromFrame + Math.round(this.windowSec * this.sampleRate),
          pressFrame + Math.round(KEEP_RING_MAX_SEC * this.sampleRate),
        )
        const deadline = Date.now() + KEEP_RING_MAX_SEC * 1000 + 1000
        for (;;) {
          const to = Math.min(reach(), limit)
          const next = pick(Math.max(to, pressFrame))
          if (!next) break
          phrase = next
          cut = phrase.cutOut || phrase.ringing
          this.showGhost(true)
          if (!phrase.ringing || to >= limit || to >= keeping.cutFrame) break
          // A context that has stopped running sends nothing more.
          if (Date.now() >= deadline) break
          await this.nextChunk(keeping)
          if (keeping.dropped) return []
        }
        // Ended by the next note: the playing goes on from there, so it fades across into it.
        if (cut && keeping.cutBy === 'note' && phrase.toFrame >= keeping.cutFrame) {
          phrase = { ...phrase, crossOut: true }
          cut = false
        }
      }
      const last = this.take(phrase, cut)
      if (last) kept.push(last)
      return kept
    } finally {
      keeping.heard = null
      if (this.keeping === keeping) this.keeping = null
      this.trim()
      this.showGhost(true)
    }
  }

  /** Cuts a section out and marks it kept: it is on the field from here, not in the buffer. */
  private take(phrase: KeepPhrase, cut: boolean): KeptPhrase | null {
    const kept = this.excise(phrase, cut)
    if (!kept) return null
    // Ahead of a section that begins on its own first sound is silence:
    // taking that much more leaves no sliver of its first chunk behind. The
    // fade two sections share is neither's to take: whichever is kept, the
    // other still runs through it.
    const slack = Math.round(KEEP_SAME_START_SEC * this.sampleRate)
    const cross = Math.round(KEEP_CROSS_SEC * this.sampleRate)
    const from = phrase.crossIn ? phrase.fromFrame + cross : phrase.fromFrame - slack
    const to = phrase.crossOut ? phrase.toFrame - cross : phrase.toFrame
    this.taken.push({ from, to: Math.max(from + 1, to) })
    // Once both sides of a fade are kept there is nothing between them to show.
    const merged: FrameRange[] = []
    for (const range of this.taken.sort((a, b) => a.from - b.from)) {
      const before = merged[merged.length - 1]
      if (before && range.from - before.to <= cross + 1) before.to = Math.max(before.to, range.to)
      else merged.push({ ...range })
    }
    this.taken = merged
    return kept
  }

  dispose(): void {
    for (const unsubscribe of this.unsubscribe) unsubscribe()
    const keeping = this.keeping
    this.keeping = null
    keeping?.heard?.()
    this.blocks = []
    this.soundedUntil = -Infinity
    this.segments = []
    this.notes = []
    this.taken = []
  }

  /** How long a pause has to be for what follows it to be another section. */
  private pauseFrames(): number {
    return (this.options.sectionGapSec?.() ?? KEEP_SECTION_GAP_SEC) * this.sampleRate
  }

  /**
   * Where the playing began anew: each note struck when no key had been down
   * for as long as a pause is. Empty for a channel that is not played with
   * notes, whose sections are told by silence alone.
   */
  private breaks(): number[] {
    const gap = this.pauseFrames()
    if (!Number.isFinite(gap)) return []
    const breaks: number[] = []
    let heldUntil = this.heldUntil
    for (const note of this.notes) {
      if (note.fromFrame - heldUntil >= gap) breaks.push(note.fromFrame)
      heldUntil = Math.max(heldUntil, note.toFrame ?? Infinity)
    }
    return breaks
  }

  // Following the channel and the transport ----------------------------------------

  private get endFrame(): number {
    const last = this.blocks[this.blocks.length - 1]
    return last ? last.startFrame + last.frames : 0
  }

  private latency(): number {
    return Math.max(0, this.options.latencySec?.() ?? 0)
  }

  /** The capture frame that holds what is played right now. */
  private frameNow(): number {
    return captureFrame(this.options.context.currentTime, this.sampleRate, this.latency())
  }

  private windowFrom(endFrame: number): number {
    return endFrame - Math.round(this.windowSec * this.sampleRate)
  }

  private heard(chunk: TakeChunk): void {
    const frames = chunk.channels[0]?.length ?? 0
    if (frames === 0 || chunk.startFrame < this.heardFrom) return
    let min = 0
    let max = 0
    for (const channel of chunk.channels) {
      for (let index = 0; index < frames; index += 1) {
        const value = channel[index]!
        if (value < min) min = value
        else if (value > max) max = value
      }
    }
    if (this.held) {
      this.options.recorder.release(chunk.startFrame + frames)
      return
    }
    const peak = this.level(Math.max(max, -min), frames)
    if (this.ringsOutBy !== null) {
      if (peak >= KEEP_SILENCE_PEAK && chunk.startFrame < this.ringsOutBy) {
        this.heardFrom = chunk.startFrame + frames
        return
      }
      this.ringsOutBy = null
    }
    this.blocks.push({ startFrame: chunk.startFrame, frames, peak, min, max })
    if (peak >= KEEP_SILENCE_PEAK) this.soundedUntil = chunk.startFrame + frames
    this.trim()
    this.keeping?.heard?.()
    this.showGhost(false)
  }

  /**
   * How loud a block counts as: its peak, or nothing at all when a measured
   * channel was no louder there than its own hiss. The hiss is taken to be
   * the quietest the channel has been, which a quieter block lowers at once
   * and which otherwise creeps up, in case the hiss itself has risen.
   */
  private level(peak: number, frames: number): number {
    if (!this.options.measured?.()) return peak
    if (peak <= KEEP_NO_SIGNAL_PEAK) return 0
    const rise = 2 ** (frames / this.sampleRate / KEEP_FLOOR_DOUBLES_SEC)
    this.floor = Math.min(peak, this.floor * rise)
    return peak >= this.silencePeak() ? peak : 0
  }

  /** The level a sample has to reach to be sound and not silence. */
  private silencePeak(): number {
    if (!this.options.measured?.() || !Number.isFinite(this.floor)) return KEEP_SILENCE_PEAK
    return Math.min(KEEP_FLOOR_GATE_MAX, Math.max(KEEP_SILENCE_PEAK, this.floor * KEEP_FLOOR_MARGIN))
  }

  /** Lets go of what has rolled out of the window; a Keep in hand holds its window still. */
  private trim(): void {
    const horizon = this.keeping?.windowFrom ?? this.windowFrom(this.endFrame)
    let drop = 0
    while (drop < this.blocks.length && this.blocks[drop]!.startFrame + this.blocks[drop]!.frames <= horizon) {
      drop += 1
    }
    if (drop > 0) this.blocks.splice(0, drop)
    this.options.recorder.release(horizon)
    // The stretch the window begins in stays; the ones before it have rolled out.
    while (this.segments.length > 1 && this.segments[1]!.fromFrame <= horizon) this.segments.shift()
    // So have the pins nothing in the window was played under.
    for (const segment of this.segments) {
      const pins = segment.pins
      if (!pins || pins.length < 2 || pins[1]!.fromFrame > horizon) continue
      let drop = 0
      while (drop + 1 < pins.length && pins[drop + 1]!.fromFrame <= horizon) drop += 1
      segment.pins = pins.slice(drop)
    }
    if (this.notes.some((note) => note.toFrame !== null && note.toFrame <= horizon)) {
      for (const note of this.notes) {
        if (note.toFrame !== null && note.toFrame <= horizon) this.heldUntil = Math.max(this.heldUntil, note.toFrame)
      }
      this.notes = this.notes.filter((note) => note.toFrame === null || note.toFrame > horizon)
    }
    if (this.taken.some((range) => range.to <= horizon)) {
      this.taken = this.taken.filter((range) => range.to > horizon)
    }
  }

  private segmentNow(): KeepSegment {
    const { transport, context } = this.options
    const loop = { enabled: transport.loop.enabled, lengthSec: transport.loop.lengthSec }
    const anchor = transport.anchor
    if (transport.state === 'playing' && anchor) {
      const clock: TakeClock = { contextTime: anchor.contextTime, positionSec: anchor.positionSec, loop }
      const from = Math.max(context.currentTime, anchor.contextTime)
      const fromFrame = captureFrame(from, this.sampleRate, this.latency())
      const rate = this.rate()
      // At the clock's own speed the pin is the clock: nothing more to remember.
      if (rate === 1) return { fromFrame, running: true, clock }
      return { fromFrame, running: true, clock, pins: [{ fromFrame, ...clock, rate }] }
    }
    return {
      fromFrame: this.frameNow(),
      running: false,
      clock: { contextTime: 0, positionSec: transport.position().positionSec, loop },
    }
  }

  /** How fast the timeline runs against the audio clock right now. */
  private rate(): number {
    const rate = this.options.transport.rate ?? 1
    return Number.isFinite(rate) && rate > 0 ? rate : 1
  }

  private moved(reason: string): void {
    const next = this.segmentNow()
    const last = this.segments[this.segments.length - 1]
    const pinnedAnew = reason === 'rate' || reason === 'loop'
    if (last && last.running && next.running && pinnedAnew) {
      // A change of speed or of the loop pins the transport again where the
      // playhead already is: it starts nothing and moves nothing, so the
      // stretch runs on, under the loop it has now. The pin is remembered:
      // from here the playhead is somewhere the first pin does not say.
      const pins = last.pins ? [...last.pins] : [{ fromFrame: last.fromFrame, ...last.clock, rate: 1 }]
      const pin = { fromFrame: next.fromFrame, ...next.clock, rate: this.rate() }
      // Pinned twice on one frame: the later one is the one that held.
      if (pins.length > 1 && pins[pins.length - 1]!.fromFrame >= pin.fromFrame) pins.pop()
      pins.push(pin)
      last.pins = pins
      last.clock = { ...last.clock, loop: next.clock.loop }
    } else if (last && !last.running && !next.running) {
      // The playhead was put somewhere else while stopped: that is where a section lands.
      last.clock = next.clock
    } else {
      if (last && last.fromFrame >= next.fromFrame) this.segments.pop()
      this.segments.push(next)
      // A start or a jump while a Keep waits: the playhead has left its section.
      const keeping = this.keeping
      if (keeping && next.running) {
        const at = Math.max(keeping.pressFrame, next.fromFrame)
        if (at <= keeping.cutFrame) {
          keeping.cutFrame = at
          keeping.cutBy = 'move'
        }
        keeping.heard?.()
      }
    }
    if (reason !== 'loop') this.showGhost(true)
  }

  // Cutting --------------------------------------------------------------------------

  /**
   * The sections in a window of the buffer that have not been kept yet,
   * oldest first. `exact` reads each one's first sound off the audio, to the
   * frame: what is cut wants that, what is drawn does not.
   */
  private plan(fromFrame: number, toFrame: number, exact = false): KeepPhrase[] {
    if (toFrame <= fromFrame || this.soundedUntil <= fromFrame) return []
    return planSections(this.blocks, this.segments, fromFrame, toFrame, {
      sampleRate: this.sampleRate,
      latencySec: this.latency(),
      taken: this.taken,
      breaks: this.breaks(),
      sectionGapSec: this.options.sectionGapSec?.() ?? KEEP_SECTION_GAP_SEC,
      ...(exact ? { onset: (from: number, to: number) => this.onset(from, to) } : {}),
    })
  }

  /**
   * The section `frame` names: the one that begins nearest to it, of those
   * it lies in (sections that fade across overlap, and a start is found a
   * little differently each time it is looked for). The newest when `frame`
   * is negative; null when the section has rolled out of the buffer.
   */
  private pick(sections: readonly KeepPhrase[], frame: number): KeepPhrase | null {
    if (frame < 0) return sections[sections.length - 1] ?? null
    const slack = KEEP_SAME_START_SEC * this.sampleRate
    let best: KeepPhrase | null = null
    let nearest = Infinity
    for (const section of sections) {
      if (frame < section.fromFrame - slack || frame >= section.toFrame) continue
      const away = Math.abs(section.fromFrame - frame)
      if (away < nearest) {
        nearest = away
        best = section
      }
    }
    return best
  }

  /** The first frame in `from`…`to` that is not silence, or null. */
  private onset(from: number, to: number): number | null {
    const channels = this.options.recorder.slice(from, to)
    const frames = channels[0]?.length ?? 0
    const silence = this.silencePeak()
    for (let index = 0; index < frames; index += 1) {
      for (const channel of channels) {
        if (Math.abs(channel[index]!) >= silence) return from + index
      }
    }
    return null
  }

  private layers(phrase: KeepPhrase): TakeLayer[] {
    return phraseLayers(phrase, { sampleRate: this.sampleRate, latencySec: this.latency() })
  }

  /** Resolves once every frame up to `frame` is in hand, or the audio thread has stopped sending. */
  private async arrived(frame: number): Promise<void> {
    const { recorder } = this.options
    const pause = this.options.wait ?? wait
    for (let attempt = 0; attempt < 4; attempt += 1) {
      let reached: number
      try {
        reached = await recorder.flush()
      } catch {
        // A context that is not running does not answer: what is in hand is all there is.
        return
      }
      // With nothing in hand yet (it began listening this moment) the capture's
      // own answer says how far it has got: no frame in hand is not frame 0.
      const have = Math.max(recorder.endFrame, reached)
      if (have >= frame) return
      // What was played up to now is still on its way in.
      await pause(((frame - have) / this.sampleRate) * 1000 + 5)
    }
  }

  private nextChunk(keeping: Keeping): Promise<void> {
    const pause = this.options.wait ?? wait
    return new Promise((resolve) => {
      let done = false
      const finish = () => {
        if (done) return
        done = true
        keeping.heard = null
        resolve()
      }
      keeping.heard = finish
      // A context that has stopped sends no chunk to wake this.
      void pause(250).then(finish)
    })
  }

  /** The notes sounding in frames `from` up to `to`, timed from `from` and held inside it. */
  private notesIn(from: number, to: number): KeptNote[] {
    const now = Math.max(this.endFrame, this.frameNow())
    const inside: KeptNote[] = []
    for (const note of this.notes) {
      const begin = Math.max(from, note.fromFrame)
      const end = Math.min(to, note.toFrame ?? now)
      if (end <= begin) continue
      const fingers = cutFingers(note.lines?.get(), (begin - note.fromFrame) / this.sampleRate, (end - note.fromFrame) / this.sampleRate)
      inside.push({
        pitch: note.pitch,
        gain: note.gain,
        startSec: (begin - from) / this.sampleRate,
        durationSec: (end - begin) / this.sampleRate,
        ...(fingers ? { fingers } : {}),
      })
    }
    return inside
  }

  /** A section's audio in one piece, and where each pass of it goes; `cut` when it ends in the middle of a sound. */
  private excise(phrase: KeepPhrase, cut: boolean): KeptPhrase | null {
    const layers = this.layers(phrase)
    const first = layers[0]
    const last = layers[layers.length - 1]
    if (!first || !last) return null
    const from = first.fromFrame
    const channels = this.options.recorder.slice(from, last.toFrame)
    const frames = channels[0]?.length ?? 0
    // A measured channel is never silent where a section is cut: both its ends are in the hiss.
    const soft = this.options.measured?.() === true
    const fade = (sec: number) => Math.min(Math.round(sec * this.sampleRate), Math.floor(frames / 2))
    const fadeIn = soft ? fade(KEEP_SOFT_IN_SEC) : phrase.cutIn ? fade(KEEP_DECLICK_SEC) : 0
    const fadeOut = soft ? fade(KEEP_SOFT_OUT_SEC) : cut || phrase.crossOut ? fade(KEEP_DECLICK_SEC) : 0
    for (const channel of channels) {
      for (let index = 0; index < fadeIn; index += 1) channel[index]! *= index / fadeIn
      for (let index = 0; index < fadeOut; index += 1) channel[frames - 1 - index]! *= index / fadeOut
    }
    return {
      audio: { sampleRate: this.sampleRate, channels },
      durationSec: frames / this.sampleRate,
      notes: this.notesIn(from, last.toFrame),
      layers: layers.map((layer, index) => ({
        startSec: layer.startSec,
        durationSec: layer.durationSec,
        offsetSec: (layer.fromFrame - from) / this.sampleRate,
        fadeInSec:
          index === 0 && phrase.cutIn
            ? Math.min(KEEP_CUT_IN_FADE_SEC, layer.durationSec * KEEP_FADE_SHARE)
            : 0,
        fadeOutSec:
          index !== layers.length - 1
            ? 0
            : phrase.crossOut
              ? Math.min(KEEP_CUT_IN_FADE_SEC, layer.durationSec * KEEP_FADE_SHARE)
              : cut
                ? Math.min(KEEP_CUT_OUT_FADE_SEC, layer.durationSec * KEEP_FADE_SHARE)
                : 0,
      })),
    }
  }

  // Drawing --------------------------------------------------------------------------

  /** Tells the field what the buffer holds now; `now` skips the wait between redraws. */
  private showGhost(now: boolean): void {
    const onGhost = this.options.onGhost
    if (!onGhost) return
    const end = this.endFrame
    if (!now && (end - this.ghostAt) / this.sampleRate < KEEP_GHOST_EVERY_SEC) return
    this.ghostAt = end
    const keeping = this.keeping
    const windowFrom = keeping ? keeping.windowFrom : this.windowFrom(end)
    const sections = this.plan(
      windowFrom,
      keeping ? Math.max(keeping.pressFrame, Math.min(end, keeping.cutFrame)) : end,
    )
    const waiting = keeping ? (this.pick(sections, keeping.section)?.fromFrame ?? null) : null
    if (sections.length === 0) {
      // Silence is said once.
      if (this.ghostShown) onGhost([], waiting)
      this.ghostShown = false
      return
    }
    this.ghostShown = true
    const newest = sections[sections.length - 1]
    // A section that begins within a pause of where the window does may have begun before it. Of one that is over
    // the end stands; the one that is still played is the only one whose end moves.
    const [oldest] = sections
    const cut = oldest && oldest.fromFrame - windowFrom < this.pauseFrames()
    const lasting = oldest === newest ? 'playing' : `to-${oldest?.toFrame}`
    onGhost(
      sections.flatMap((section) =>
        this.layers(section).map((layer) => ({
          section: section.fromFrame,
          ...(cut && section === oldest ? { lasting } : {}),
          startSec: layer.startSec,
          durationSec: layer.durationSec,
          peaks: this.peaks(layer.fromFrame, layer.toFrame),
          notes: this.notesIn(layer.fromFrame, layer.toFrame),
          newest: section === newest,
        })),
      ),
      waiting,
    )
  }

  /** The outline of frames `from` up to `to`, one bucket per captured chunk. */
  private peaks(from: number, to: number): WaveformPeaks {
    const inside = this.blocks.filter(
      (block) => block.startFrame < to && block.startFrame + block.frames > from,
    )
    const min = new Float32Array(inside.length)
    const max = new Float32Array(inside.length)
    inside.forEach((block, index) => {
      min[index] = block.min
      max[index] = block.max
    })
    return { min, max }
  }
}

function wait(ms: number): Promise<void> {
  return new Promise((resolve) => setTimeout(resolve, Math.max(0, ms)))
}
