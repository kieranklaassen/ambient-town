// Chord timing, ported from the engine of kkfonie's Lilt (Source/ChordEngine.h,
// `lilt::Engine`). The plugin walks a host block sample by sample; this walks a
// window of beats event by event, since its caller is a timer on the audio
// clock and not an audio callback. The grid, gate, strum, swing and humanize
// are Lilt's, and fixtures rendered by the C++ engine hold the two together
// (lilt/engine-fixtures.json). Voicings come from Lilt's own TypeScript.
//
// One addition, off unless `join` is set: where the plugin waits for the next
// hit, a held chord already in progress is sounded at once. A chord here can
// last sixteen seconds, too long to answer Play or Generate with silence.
// Only a change to the chord that sounds does that: swapping another of the
// four can respace this one through the voice leading, and that waits for
// its next hit, so editing ahead never restrikes what is playing.

import { chordColor, getDegrees, scales, voiceChords } from './lilt/music'

/** Lilt's parameter record, in the units its WebUI uses (percentages, choice indexes). */
export type ChordParameters = Record<string, number>

/**
 * `beat` is in quarter notes, on the same axis as the window being processed.
 * `again` is true for a note-on of a note the hit before struck too, held
 * to the change or ended by its gate: the same key struck again at the
 * change of chord.
 */
export type ChordEmit = (beat: number, note: number, velocity: number, on: boolean, again?: boolean) => void

export interface ChordEngineOptions {
  beatsPerMinute?: number
  /** Quarter notes per bar. */
  beatsPerBar?: number
  /** Sound a held chord in progress instead of waiting for the next one. */
  join?: boolean
}

interface Voice {
  note: number
  again: boolean
  velocity: number
  start: number
  end: number
  pending: boolean
  on: boolean
}

interface Timing {
  chordLength: number
  interval: number
  offset: number
  swing: number
}

/** A held chord is joined only while at least this many beats of it are left. */
const JOIN_MIN_BEATS = 1

const HARMONY_KEYS = [
  'root',
  'scale',
  'style',
  'degree1',
  'degree2',
  'degree3',
  'degree4',
  'color',
  'chordColor1',
  'chordColor2',
  'chordColor3',
  'chordColor4',
  'octave',
  'voiceLeading',
] as const

function clamp(value: number, low: number, high: number): number {
  return Math.min(high, Math.max(low, value))
}

function wrap(value: number, size: number): number {
  return ((value % size) + size) % size
}

/** C's lround: halves go away from zero. */
function roundAway(value: number): number {
  return Math.sign(value) * Math.round(Math.abs(value))
}

function timingOf(p: ChordParameters, beatsPerBar: number): Timing {
  const chordLength = (1 << clamp(Math.round(p.bars), 0, 3)) * beatsPerBar
  return {
    chordLength,
    interval: p.rhythm === 0 ? chordLength : p.rhythm === 1 ? 2 : p.rhythm === 3 ? 0.5 : 1,
    offset: p.rhythm === 4 ? 0.5 : 0,
    swing: p.rhythm === 3 ? clamp(p.swing / 100, 0, 0.6) : 0,
  }
}

function sameTiming(a: Timing, b: Timing): boolean {
  return (
    Math.abs(a.interval - b.interval) <= 1e-9 &&
    Math.abs(a.offset - b.offset) <= 1e-9 &&
    Math.abs(a.swing - b.swing) <= 1e-9 &&
    Math.abs(a.chordLength - b.chordLength) <= 1e-9
  )
}

function tickTime(timing: Timing, tick: number): number {
  const swung = Math.abs(tick % 2) === 1 ? timing.swing * timing.interval * 0.5 : 0
  return tick * timing.interval + timing.offset + swung
}

function widthStage(p: ChordParameters): number {
  return p.width < 25 ? 0 : p.width < 50 ? 1 : p.width < 80 ? 2 : 3
}

/** Voicings change with the harmony and with the width's stage, not with every width value. */
function harmonyKey(p: ChordParameters): string {
  return `${HARMONY_KEYS.map((key) => p[key]).join(',')},${widthStage(p)}`
}

/** What makes the chord in one place the chord it is, whatever its neighbours are. */
function placeKey(p: ChordParameters, step: number): string {
  return [
    p.root,
    p.scale,
    p.style,
    p[`degree${step + 1}`],
    chordColor(p, step),
    p.octave,
    p.voiceLeading,
    widthStage(p),
  ].join(',')
}

/** Repeatable velocity variation, -1 to 1, for one voice of one hit. */
function variation(tick: number, voice: number): number {
  let hash = (Math.imul(tick, 747796405) + Math.imul(voice, 2891336453) + 12345) >>> 0
  hash = Math.imul(hash ^ (hash >>> 16), 2246822519) >>> 0
  return ((hash % 2001) - 1000) / 1000
}

/** The pitch class of the root of the chord at `step` (0 to 3). */
export function chordRootOf(p: ChordParameters, step: number): number {
  const degree = getDegrees(p)[step]
  const row = scales[p.scale]
  return wrap(p.root + row[wrap(degree, 7)], 12)
}

export class ChordEngine {
  private beatsPerMinute: number
  private readonly beatsPerBar: number
  private readonly join: boolean
  private voices: Voice[] = []
  private chords: number[][] = []
  private chordsKey: string | null = null
  private wasPlaying = false
  private expected = 0
  private nextTick = 0
  private timing: Timing | null = null
  private stepValue = -1
  /** `placeKey` of the chord the last hit played. */
  private cued: string | null = null
  private rootValue: number | null = null
  /** The notes the hit before struck, kept by the last `silence` at a hit: the next hit strikes them again. */
  private ended = new Set<number>()

  constructor(options: ChordEngineOptions = {}) {
    this.beatsPerMinute = options.beatsPerMinute ?? 120
    this.beatsPerBar = options.beatsPerBar ?? 4
    this.join = options.join ?? false
  }

  /** The tempo the strum (set in milliseconds) is counted in beats at; a change is heard from the next hit. */
  set tempo(beatsPerMinute: number) {
    if (Number.isFinite(beatsPerMinute) && beatsPerMinute > 0) this.beatsPerMinute = beatsPerMinute
  }

  /** Which of the four chords the last hit played; -1 while silent. */
  get step(): number {
    return this.stepValue
  }

  /** The pitch class of the root of the chord the last hit played; null while silent. */
  get chordRoot(): number | null {
    return this.rootValue
  }

  /** How long the four chords take to come round, in beats. */
  loopBeats(p: ChordParameters): number {
    return timingOf(p, this.beatsPerBar).chordLength * 4
  }

  /**
   * Ends every sounding note and forgets the ones still to come. At a hit
   * (`hit`), the next chord's notes that the hit before struck, whether its
   * gate ended them already or not, are struck again.
   */
  silence(emit: ChordEmit, beat: number, hit = false): void {
    this.ended = hit ? new Set(this.voices.filter((voice) => !voice.pending).map((voice) => voice.note)) : new Set()
    for (const voice of this.voices) if (voice.on) emit(beat, voice.note, 0, false)
    this.voices = []
    this.stepValue = -1
    this.rootValue = null
  }

  /** Silence, and the next window starts as if nothing had played. */
  stop(emit: ChordEmit, beat: number): void {
    this.silence(emit, beat)
    this.wasPlaying = false
  }

  /**
   * Emits what falls in the window of beats from `from` up to, not including,
   * `to`. Windows that follow on from each other give the same events however
   * they are cut; a window that starts anywhere else is a jump: sounding notes
   * end and the grid is picked up at the new place.
   */
  process(p: ChordParameters, from: number, to: number, emit: ChordEmit): void {
    if (!(to > from)) return
    if (!p.enabled || !Number.isFinite(from) || !Number.isFinite(to) || Math.abs(from) > 1e10) {
      this.stop(emit, Number.isFinite(from) ? from : 0)
      return
    }
    const timing = timingOf(p, this.beatsPerBar)
    const jumped = !this.wasPlaying || Math.abs(from - this.expected) > 1e-7
    const retimed = this.timing !== null && !sameTiming(timing, this.timing)
    const revoiced = this.voice(p)
    if (jumped || retimed || revoiced) {
      if (jumped || retimed) {
        this.silence(emit, from)
        this.nextTick = Math.floor((from - timing.offset) / timing.interval)
        while (tickTime(timing, this.nextTick) < from - 1e-10) this.nextTick += 1
      }
      if (this.join && p.rhythm === 0) this.joinHeld(p, timing, from, emit)
    }
    for (;;) {
      const tickAt = tickTime(timing, this.nextTick)
      this.flush(Math.min(tickAt, to), emit)
      if (tickAt >= to) break
      // A hit: whatever still sounds ends first, also at a full gate.
      this.silence(emit, tickAt, true)
      this.cue(p, timing, this.nextTick, tickAt)
      this.nextTick += 1
    }
    this.wasPlaying = true
    this.expected = to
    this.timing = timing
  }

  /**
   * Recomputes the voicings when the harmony changed; true if the chord
   * being held is another now. One that only sits differently because a
   * neighbour changed is still the same chord.
   */
  private voice(p: ChordParameters): boolean {
    const key = harmonyKey(p)
    if (key === this.chordsKey) return false
    const held = this.chords[this.stepValue]
    this.chords = voiceChords(p)
    this.chordsKey = key
    const now = this.chords[this.stepValue]
    if (held === undefined || this.cued === placeKey(p, this.stepValue)) return false
    return held.length !== now.length || held.some((note, i) => note !== now[i])
  }

  /** Starts the hit before `nextTick`, late, if enough of its chord is left to be worth hearing. */
  private joinHeld(p: ChordParameters, timing: Timing, from: number, emit: ChordEmit): void {
    const tick = this.nextTick - 1
    const beat = tickTime(timing, tick)
    const end = beat + this.duration(p, timing, tick)
    if (beat >= from || end - from < JOIN_MIN_BEATS) return
    this.silence(emit, from)
    this.cue(p, timing, tick, from)
  }

  private duration(p: ChordParameters, timing: Timing, tick: number): number {
    const untilNext = tickTime(timing, tick + 1) - tickTime(timing, tick)
    return untilNext * clamp(p.gate / 100, 0.1, 1)
  }

  /** Lines up the voices of one hit, the first of them at `first` (the hit's own beat, or later when joining). */
  private cue(p: ChordParameters, timing: Timing, tick: number, first: number): void {
    const beat = tickTime(timing, tick)
    this.stepValue = wrap(Math.floor((beat + 1e-8) / timing.chordLength) % 4, 4)
    this.cued = placeKey(p, this.stepValue)
    this.rootValue = chordRootOf(p, this.stepValue)
    const chord = this.chords[this.stepValue]
    const end = beat + this.duration(p, timing, tick)
    const strum = (clamp(p.strum, 0, 80) * this.beatsPerMinute) / 60000
    const spread = Math.min(strum, (end - first) * 0.75)
    const ended = this.ended
    this.ended = new Set()
    this.voices = chord.map((note, i) => ({
      note,
      again: ended.has(note),
      velocity: clamp(p.velocity + roundAway(variation(tick, i) * p.humanize), 1, 127),
      start: first + (spread * i) / Math.max(1, chord.length - 1),
      end,
      pending: true,
      on: false,
    }))
  }

  /** Starts and ends what is due before `limit`. Within a hit every start comes before the shared end. */
  private flush(limit: number, emit: ChordEmit): void {
    for (const voice of this.voices) {
      if (voice.pending && voice.start < limit) {
        emit(voice.start, voice.note, voice.velocity, true, voice.again)
        voice.pending = false
        voice.on = true
      }
    }
    for (const voice of this.voices) {
      if (voice.on && voice.end < limit) {
        emit(voice.end, voice.note, 0, false)
        voice.on = false
      }
    }
  }
}
