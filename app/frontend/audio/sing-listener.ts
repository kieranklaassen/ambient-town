// Listens to the live input as it comes in and says what was sung into it:
// in Voice, the pitch window by window and the notes it settles into; in
// Hits, each mouth sound as it lands and how bright it is. It is handed the
// capture's chunks, each with the frame of the audio clock it starts on, so
// everything it says is placed on that clock.
//
//   chunks ──→ Voice: every other sample ──→ pitch per window ──→ notes on/off
//          │                            └──→ how loud, and which vowel
//          └─→ Hits:  the last second and a half ──→ hits, each said once
//
// Beside its notes a voice has a loudness and a vowel (`sing-expression.ts`,
// `vowel.ts`): read from the same windows, they are how loud a note plays and
// what a knob can be moved by.
//
// What it has heard lately is kept for drawing (`track`, `notes`, `hits`):
// plain arrays read by whoever draws them, a frame at a time, with no React
// in between.
//
// No Web Audio here: a test hands it chunks made of numbers.
//
// Boundary rule (plan KTD-8 / R16): no Inertia, pages, or server state here.

import { createPitchDetector, hzToMidi, type PitchDetector } from './pitch'
import { LoudnessFollower, VowelFollower } from './sing-expression'
import { findHits, type HitBand } from './sing-hits'
import { NoteSettler, SING_FEEL, type SingFeel } from './sing-notes'
import { VOWEL_MAX_PITCH_HZ, createFormantReader, type FormantReader, type Formants } from './vowel'

export type SingMode = 'voice' | 'hits'

export const SING_MODES: readonly SingMode[] = ['voice', 'hits']

/** The pitch is read at about this rate: a voice has nothing a pitch needs above it, and it quarters the work. */
export const SING_PITCH_RATE = 22050
/** The window a pitch is read from, and how far on the next one starts, in samples at that rate. */
export const SING_WINDOW_FRAMES = 1024
export const SING_HOP_FRAMES = 256
/** A window quieter than this (−46 dB RMS) is not singing, however periodic it is. */
export const SING_GATE_RMS = 0.005
/** A pitch less sure than this is a breath or a consonant. */
export const SING_MIN_CLARITY = 0.8
/**
 * How long the pitch has to stay put before it is a note, and how long no
 * pitch ends one, in seconds, with the feel left as it comes: counted in
 * windows at whatever rate the device runs at, so a device at 16, 44.1, 48
 * or 96 kHz waits the same. Each feel has its own (`SING_FEEL`).
 */
export const SING_SETTLE_SEC = SING_FEEL.even.settleSec
export const SING_RELEASE_SEC = SING_FEEL.even.releaseSec
/** How much of the input the hits are looked for in, and how often, in seconds. */
export const HITS_WINDOW_SEC = 1.5
export const HITS_EVERY_SEC = 0.045
/** A hit is said once the sound just after it has been heard, and never from the very start of the window. */
export const HITS_SETTLE_SEC = 0.1
/** How long what was heard is kept for drawing. */
export const SING_SHOWN_SEC = 12

/** One window's pitch, as it is drawn. */
export interface TrackPoint {
  /** The frame of the audio clock at the middle of the window. */
  frame: number
  /** MIDI note number with fractions; NaN where there was no pitch. */
  midi: number
}

/** A note that was sung, on the audio clock. */
export interface SungNote {
  id: number
  /** The note it plays. */
  pitch: number
  /** Where the voice was. */
  sung: number
  /** How loud the voice was as the note was found, 0 (as soft as it gets) to 1 (as loud as it has been). */
  loud: number
  fromFrame: number
  /** One past its last frame; null while it sounds. */
  toFrame: number | null
}

/** A hit that was heard, on the audio clock. */
export interface HeardHit {
  frame: number
  band: HitBand
  peak: number
}

export interface SingListenerOptions {
  sampleRate: number
  /** What a settled pitch becomes: read each time, so a change of key or of the snap holds from the next note. */
  snap: (midi: number) => number
  onNoteOn: (note: SungNote) => void
  onNoteOff: (note: SungNote) => void
  onHit?: (hit: HeardHit) => void
  /** The frame the audio clock is at now, for measuring how late a note is known; left out, nothing is measured. */
  nowFrame?: () => number
  /**
   * The two vowels the voice is placed between: read each time, so a change
   * holds from the next window. Left out, the vowel is read and not placed.
   */
  vowelEnds?: () => readonly [Formants, Formants]
  /** Each window of a voice: how loud it is and where its vowel stands, as they are now. */
  onExpression?: (now: SingExpression) => void
}

/** What a voice does besides its notes, as it stands. */
export interface SingExpression {
  /** 0 with no voice, to 1 for as loud as it has been lately. */
  loudness: number
  /** Where the mouth stands between the two vowels, 0 to 1; null before a vowel was heard. It holds through a breath. */
  vowel: number | null
}

/** How many of the last notes the lag is the median of. */
const LAG_NOTES = 9
/**
 * How many windows back a reading of the vowel still is the vowel that is
 * sung: about 140 ms. Long enough for a held vowel to lose its pitch for a
 * moment (a creak, a catch of the breath) without reading as stopped, and
 * far shorter than the time a vowel has to be held to be learned.
 */
const VOWEL_FRESH_WINDOWS = 12

export class SingListener {
  readonly track: TrackPoint[] = []
  readonly notes: SungNote[] = []
  readonly hits: HeardHit[] = []
  private readonly options: SingListenerOptions
  private readonly step: number
  private readonly detector: PitchDetector
  private modeValue: SingMode = 'voice'
  // Voice: the window being filled, at the pitch rate.
  private readonly window: Float32Array
  private filled = 0
  private carry = 0
  private carried = 0
  private windows = 0
  private settler: NoteSettler
  private feelValue: SingFeel = 'even'
  private readonly formants: FormantReader
  private readonly loud: LoudnessFollower
  private readonly vowels: VowelFollower
  // The window a vowel was last read in.
  private vowelAt = -Infinity
  private sounding: SungNote | null = null
  private nextId = 1
  private readonly lags: number[] = []
  // Hits: the last stretch of the input at its own rate, and the frame after its last sample.
  private readonly recent: Float32Array
  private recentFilled = 0
  private sinceLook = 0
  private lastHitFrame = -Infinity
  /** The frame after the last sample heard. */
  private endFrame = 0
  /** How long the last chunk heard was, in frames: 0 before any. */
  private chunkFrames = 0
  /** The loudest sample of the last chunk, for a meter. */
  level = 0
  /** How loud the voice is and where its vowel stands, as of the last window. */
  readonly expression: { loudness: number; vowel: number | null } = { loudness: 0, vowel: null }

  constructor(options: SingListenerOptions) {
    this.options = options
    this.step = Math.max(1, Math.round(options.sampleRate / SING_PITCH_RATE))
    const rate = options.sampleRate / this.step
    this.detector = createPitchDetector(SING_WINDOW_FRAMES, rate)
    this.formants = createFormantReader(SING_WINDOW_FRAMES, rate)
    const hopSec = SING_HOP_FRAMES / rate
    this.loud = new LoudnessFollower(hopSec, SING_GATE_RMS)
    this.vowels = new VowelFollower(hopSec)
    this.window = new Float32Array(SING_WINDOW_FRAMES)
    this.recent = new Float32Array(Math.round(HITS_WINDOW_SEC * options.sampleRate))
    this.settler = this.newSettler()
  }

  get mode(): SingMode {
    return this.modeValue
  }

  /** Voice or Hits: what was being followed in the other ends here. */
  setMode(mode: SingMode): void {
    if (mode === this.modeValue) return
    this.silence()
    this.modeValue = mode
  }

  get feel(): SingFeel {
    return this.feelValue
  }

  /** How readily a turn of the voice is a new note: what sounds ends, and the next note is found the new way. */
  setFeel(feel: SingFeel): void {
    if (feel === this.feelValue) return
    this.feelValue = feel
    for (const event of this.settler.end(this.windows)) if (event.type === 'off') this.noteOff(this.endFrame)
    this.settler = this.newSettler()
  }

  /**
   * The sound of the mouth now, as its two lowest formants: the middle of
   * the last few windows of a sung vowel. Null while none is sung.
   */
  get vowelNow(): Formants | null {
    return this.vowels.formants
  }

  /**
   * The same, while it is being sung: null once the last reading is more
   * than a moment old (`VOWEL_FRESH_WINDOWS`), and at once in a silence. Through the tail of a note, a sound with no
   * pitch, or a note too high to show the mouth, `vowelNow` holds the vowel
   * that was last read, which is right for a knob (a hand left on a wheel)
   * and wrong for anything that asks what is sung now.
   */
  get vowelSung(): Formants | null {
    return this.windows - this.vowelAt <= VOWEL_FRESH_WINDOWS ? this.vowels.formants : null
  }

  /** How long one pitch window's step is, in frames of the audio clock. */
  get hopFrames(): number {
    return SING_HOP_FRAMES * this.step
  }

  /**
   * How long after a note began it is known to have begun, in seconds: the
   * time its pitch took to settle and the capture took to arrive, as measured
   * over the last few notes. 0 before any note, or with no clock to measure by.
   */
  get lagSec(): number {
    if (this.lags.length === 0) return 0
    const sorted = [...this.lags].sort((a, b) => a - b)
    return sorted[sorted.length >> 1]! / this.options.sampleRate
  }

  /**
   * `lagSec` as it is expected to be before a note has been measured: the
   * time the pitch takes to settle, with the feel as it is; half a window,
   * since a note begins at the middle of the first window that held it; and
   * a chunk of the capture, which is waited for before any of it is heard.
   * A recording that begins before the first note is placed by it.
   */
  get expectedLagSec(): number {
    const frames = (SING_WINDOW_FRAMES * this.step) / 2 + this.chunkFrames
    return SING_FEEL[this.feelValue].settleSec + frames / this.options.sampleRate
  }

  /** Nothing is listened to any more: the note that sounds ends, and what was half heard is dropped. */
  silence(): void {
    for (const event of this.settler.end(this.windows)) if (event.type === 'off') this.noteOff(this.endFrame)
    this.settler = this.newSettler()
    this.filled = 0
    this.carried = 0
    this.carry = 0
    this.recentFilled = 0
    this.sinceLook = 0
    this.level = 0
    this.loud.silence()
    this.vowels.breath()
    this.vowelAt = -Infinity
    // The loudness falls to nothing; the vowel holds where it was, as a hand left on a wheel.
    if (this.expression.loudness !== 0) {
      this.expression.loudness = 0
      this.options.onExpression?.(this.expression)
    }
  }

  /** Forgets what was heard, as well. */
  clear(): void {
    this.silence()
    this.track.length = 0
    this.notes.length = 0
    this.hits.length = 0
    this.lags.length = 0
    this.vowels.silence()
    this.expression.vowel = null
  }

  /** The next chunk of the input: its first channel is listened to. */
  heard(chunk: { startFrame: number; channels: readonly Float32Array[] }): void {
    const samples = chunk.channels[0]
    if (!samples || samples.length === 0) return
    // Frames that never arrived (the context was held, the input replaced): what was half heard is not carried over them.
    if (this.endFrame !== 0 && chunk.startFrame !== this.endFrame) this.silence()
    let peak = 0
    for (let index = 0; index < samples.length; index += 1) peak = Math.max(peak, Math.abs(samples[index]!))
    this.level = peak
    if (this.modeValue === 'voice') this.hearVoice(samples, chunk.startFrame)
    else this.hearHits(samples, chunk.startFrame)
    this.endFrame = chunk.startFrame + samples.length
    this.chunkFrames = samples.length
    this.forget()
  }

  // Voice ---------------------------------------------------------------------

  private newSettler(): NoteSettler {
    const windows = (sec: number) => Math.max(2, Math.round((sec * this.options.sampleRate) / this.hopFrames))
    const feel = SING_FEEL[this.feelValue]
    return new NoteSettler({
      snap: (midi) => this.options.snap(midi),
      settleWindows: windows(feel.settleSec),
      releaseWindows: windows(feel.releaseSec),
      holdSemitones: feel.holdSemitones,
      driftSemitones: feel.driftSemitones,
      spreadSemitones: feel.spreadSemitones,
    })
  }

  private hearVoice(samples: Float32Array, startFrame: number): void {
    const { step, window } = this
    for (let index = 0; index < samples.length; index += 1) {
      // Neighbours are averaged down to the pitch rate.
      this.carry += samples[index]!
      this.carried += 1
      if (this.carried < step) continue
      window[this.filled] = this.carry / step
      this.filled += 1
      this.carry = 0
      this.carried = 0
      if (this.filled < SING_WINDOW_FRAMES) continue
      // The window ends on this sample; its middle is half a window back.
      this.readWindow(startFrame + index + 1 - (SING_WINDOW_FRAMES * step) / 2)
      // The next one starts a step on: what the two share moves to the front.
      window.copyWithin(0, SING_HOP_FRAMES)
      this.filled = SING_WINDOW_FRAMES - SING_HOP_FRAMES
    }
  }

  private readWindow(middleFrame: number): void {
    const { window } = this
    let squares = 0
    for (let index = 0; index < window.length; index += 1) squares += window[index]! * window[index]!
    const rms = Math.sqrt(squares / window.length)
    const loud = rms >= SING_GATE_RMS
    const pitch = loud ? this.detector.detect(window) : null
    const voiced = pitch !== null && pitch.clarity >= SING_MIN_CLARITY
    const midi = voiced ? hzToMidi(pitch.hz) : null
    this.track.push({ frame: middleFrame, midi: midi ?? Number.NaN })
    this.express(rms, voiced ? pitch.hz : null)
    const index = this.windows
    this.windows += 1
    // A window back from this one began where its own middle was.
    const frameOf = (at: number) => middleFrame - (index - at) * this.hopFrames
    for (const event of this.settler.push(midi, index)) {
      if (event.type === 'off') {
        this.noteOff(frameOf(event.window))
        continue
      }
      const note: SungNote = {
        id: this.nextId++,
        pitch: event.pitch,
        sung: event.sung,
        loud: this.loud.value,
        fromFrame: frameOf(event.window),
        toFrame: null,
      }
      this.sounding = note
      this.notes.push(note)
      const now = this.options.nowFrame?.()
      if (now !== undefined && Number.isFinite(now)) {
        this.lags.push(Math.max(0, now - note.fromFrame))
        if (this.lags.length > LAG_NOTES) this.lags.shift()
      }
      this.options.onNoteOn(note)
    }
  }

  /**
   * How loud this window is and which vowel it holds. A vowel is read from a
   * sung window alone, and not above where the harmonics stand too far apart
   * to show the mouth (a whistle, a very high note): there it holds.
   */
  private express(rms: number, pitchHz: number | null): void {
    const { expression, vowels } = this
    const loudness = this.loud.push(rms)
    let vowel = expression.vowel
    if (pitchHz !== null && pitchHz <= VOWEL_MAX_PITCH_HZ) {
      const read = this.formants.read(this.window, pitchHz)
      if (read) {
        vowels.push(read)
        this.vowelAt = this.windows
      }
      const ends = this.options.vowelEnds?.()
      if (ends) vowel = vowels.between(ends[0], ends[1])
    } else if (pitchHz === null && loudness === 0) {
      // A breath: the next vowel is read afresh.
      vowels.breath()
    }
    if (loudness === expression.loudness && vowel === expression.vowel) return
    expression.loudness = loudness
    expression.vowel = vowel
    this.options.onExpression?.(expression)
  }

  private noteOff(frame: number): void {
    const note = this.sounding
    if (!note) return
    this.sounding = null
    note.toFrame = Math.max(note.fromFrame + 1, frame)
    this.options.onNoteOff(note)
  }

  // Hits ----------------------------------------------------------------------

  private hearHits(samples: Float32Array, startFrame: number): void {
    const { recent } = this
    const count = Math.min(samples.length, recent.length)
    recent.copyWithin(0, count)
    recent.set(samples.subarray(samples.length - count), recent.length - count)
    this.recentFilled = Math.min(recent.length, this.recentFilled + count)
    this.sinceLook += samples.length
    const rate = this.options.sampleRate
    if (this.sinceLook < HITS_EVERY_SEC * rate) return
    this.sinceLook = 0
    const held = recent.subarray(recent.length - this.recentFilled)
    const heldFrom = startFrame + samples.length - held.length
    const settle = HITS_SETTLE_SEC * rate
    for (const hit of findHits([held], rate)) {
      const at = hit.atSec * rate
      // Not yet sure of it, or it is where the window was cut.
      if (at > held.length - settle || (at < settle && this.recentFilled === recent.length)) continue
      const frame = Math.round(heldFrom + at)
      // Found again a look later, a sample or two off: it has been said.
      if (frame <= this.lastHitFrame + settle / 2) continue
      this.lastHitFrame = frame
      const heard: HeardHit = { frame, band: hit.band, peak: hit.peak }
      this.hits.push(heard)
      this.options.onHit?.(heard)
    }
  }

  /** Lets go of what is too old to draw. */
  private forget(): void {
    const horizon = this.endFrame - SING_SHOWN_SEC * this.options.sampleRate
    const { track, notes, hits } = this
    let drop = 0
    while (drop < track.length && track[drop]!.frame < horizon) drop += 1
    if (drop > 64) track.splice(0, drop)
    while (notes.length > 0 && notes[0]!.toFrame !== null && notes[0]!.toFrame < horizon) notes.shift()
    while (hits.length > 0 && hits[0]!.frame < horizon) hits.shift()
  }
}
