// Notes caught out of a stream of sound: an instrument played one note at a
// time into the live input, or a recording of one. Each note is found by its
// start (the level rises out of the room, or jumps while a note still rings),
// its end (it has died away, or the next note begins), and its pitch (the YIN
// tracker of `pitch.ts`, over the note's sounding part). A sound with a start
// and an end and no steady pitch is a hit.
//
//   level  ▁▁▁█▇▆▅▄▃▂▁▁▁▁█▇▆▅▄█▇▆▅▄▃▂▁▁
//             └── note ──┘   └───┘└─ note ─┘
//
// Pure DSP with no Web Audio in it: the page feeds it the chunks of an ear,
// a test or the Pull window a whole recording.
//
// Boundary rule (plan KTD-8 / R16): no Inertia, pages, or server state here.

import type { PlanarAudio } from '@kieranklaassen/live-mix'

import { createPitchDetector, hzToMidi } from './pitch'

/** How often the level is read, in seconds. */
export const CATCH_HOP_SEC = 0.005
/** A sound has to rise this far above the room's steady level to be a note. */
export const CATCH_RISE_DB = 15
/** And no note starts below this level, however quiet the room. */
export const CATCH_GATE_DB = -50
/** While a note rings, a jump of this much within `CATCH_JUMP_SEC` is the next note. */
export const CATCH_JUMP_DB = 6
export const CATCH_JUMP_SEC = 0.1
/** A note has ended when it has fallen this far under its loudest. */
export const CATCH_DECAY_DB = 45
/** The level has to stay down this long for the note to have ended. */
export const CATCH_HOLD_SEC = 0.03
/** What is kept before the rise, so the attack is whole. */
export const CATCH_PRE_SEC = 0.008
/** A note is at least this long; shorter is a click, and let go. */
export const CATCH_MIN_SEC = 0.08
/** A note is cut at this length. */
export const CATCH_MAX_SEC = 10
/** The lowest and highest pitch looked for: B0 to C8. */
export const CATCH_MIN_HZ = 30
export const CATCH_MAX_HZ = 4200
/** How nearly a window must repeat to count toward the pitch. */
export const CATCH_CLARITY = 0.8
/** The fades put on a caught note, in seconds: in, so it starts from nothing, and out, so it ends on nothing. */
export const CATCH_FADE_IN_SEC = 0.002
export const CATCH_FADE_OUT_SEC = 0.02

/** One note, or one hit, as it was caught. */
export interface CaughtNote {
  /** Counts up from the catcher's first id. */
  id: number
  /** Where it starts in what was heard, in frames. */
  fromFrame: number
  /** Its sound, trimmed and faded: one channel when both were the same. */
  audio: PlanarAudio
  durationSec: number
  /** The key it is nearest, as a MIDI note; null for a hit, which has no steady pitch. */
  key: number | null
  /** How far from that key it is, in cents: positive is sharp. 0 for a hit. */
  cents: number
  /** Its loudest level, in dB below full scale. */
  levelDb: number
}

export interface NoteCatcherOptions {
  /** The id of the first note. */
  firstId?: number
  /** Catch sounds without a pitch too, as hits; else they are counted and let go. */
  hits?: boolean
}

/** The level is smoothed over this many hops, and a jump is looked for across this many. */
const SMOOTH_HOPS = 8
const JUMP_HOPS = Math.max(2, Math.round(CATCH_JUMP_SEC / CATCH_HOP_SEC))

const dbOf = (meanSquare: number) => (meanSquare > 1e-12 ? 10 * Math.log10(meanSquare) : -120)

/** Whether two channels hold the same sound: a mono source on a stereo input. */
function sameChannels(left: Float32Array, right: Float32Array): boolean {
  for (let index = 0; index < left.length; index += 7) {
    if (Math.abs(left[index]! - right[index]!) > 1e-6) return false
  }
  return true
}

/**
 * The pitch of a note: the middle one of the pitches of the windows over its
 * sounding part, when most windows have one and they agree. Null for a hit.
 */
export function pitchOfNote(mono: Float32Array, sampleRate: number): { midi: number } | null {
  // The longest window the note has room for: the lower the pitch, the longer a window it takes.
  const scale = sampleRate / 48000
  const skip = Math.round(0.02 * sampleRate)
  let windowFrames = 0
  for (const frames of [4096, 2048, 1024]) {
    const scaled = 2 ** Math.round(Math.log2(frames * scale))
    if (mono.length >= skip + scaled) {
      windowFrames = scaled
      break
    }
  }
  if (windowFrames === 0) return null
  const minHz = Math.max(CATCH_MIN_HZ, (2.2 * sampleRate) / windowFrames)
  const detector = createPitchDetector(windowFrames, sampleRate, { minHz, maxHz: CATCH_MAX_HZ })
  let loudest = 0
  const levels: number[] = []
  const starts: number[] = []
  for (let at = skip; at + windowFrames <= mono.length && starts.length < 8; at += windowFrames >> 1) {
    let sum = 0
    for (let index = at; index < at + windowFrames; index += 4) sum += mono[index]! * mono[index]!
    starts.push(at)
    levels.push(sum)
    loudest = Math.max(loudest, sum)
  }
  const found: number[] = []
  let tried = 0
  starts.forEach((at, index) => {
    // A window 30 dB under the loudest is the tail: the room, not the note.
    if (levels[index]! < loudest * 0.001) return
    tried += 1
    const pitch = detector.detect(mono.subarray(at, at + windowFrames))
    if (pitch && pitch.clarity >= CATCH_CLARITY) found.push(hzToMidi(pitch.hz))
  })
  if (tried === 0 || found.length < Math.max(1, Math.ceil(tried * 0.6))) return null
  found.sort((a, b) => a - b)
  const midi = found[found.length >> 1]!
  const agree = found.filter((one) => Math.abs(one - midi) <= 0.6).length
  if (agree < Math.ceil(found.length * 0.7)) return null
  return { midi }
}

/**
 * Catches notes out of sound pushed to it a chunk at a time. What is not
 * part of a note is let go as it passes; a note is held from its rise to its
 * end and handed over by `takeNotes`.
 */
export class NoteCatcher {
  readonly sampleRate: number
  private readonly hits: boolean
  private readonly hop: number
  private readonly pre: number
  private nextId: number
  /** Frames heard so far. */
  private heard = 0
  /** The hop being measured. */
  private hopSum = 0
  private hopFill = 0
  /** The room's steady level, followed slowly. */
  private floorDb = -70
  /** The power of the last hops, their level smoothed over them, and their level as it was: newest last. */
  private powers: number[] = []
  private recent: number[] = []
  private raw: number[] = []
  /** The last few milliseconds heard while no note sounds: the start of the next one. */
  private readonly tail: [Float32Array, Float32Array]
  private tailAt = 0
  private tailFill = 0
  /** The note that sounds now. */
  private open: { fromFrame: number; left: Float32Array[]; right: Float32Array[]; frames: number; peakDb: number; quietHops: number; hops: number } | null = null
  private readonly done: CaughtNote[] = []
  /** Frames still to be passed over unheard: the app's own ring of a key. */
  private deaf = 0
  /** Sounds that had no pitch and were let go. */
  unpitched = 0

  constructor(sampleRate: number, options: NoteCatcherOptions = {}) {
    this.sampleRate = sampleRate
    this.hits = options.hits ?? false
    this.nextId = options.firstId ?? 1
    this.hop = Math.max(16, Math.round(CATCH_HOP_SEC * sampleRate))
    this.pre = Math.max(this.hop, Math.round(CATCH_PRE_SEC * sampleRate))
    this.tail = [new Float32Array(this.pre + this.hop), new Float32Array(this.pre + this.hop)]
  }

  /** How long it has listened, in seconds. */
  get heardSec(): number {
    return this.heard / this.sampleRate
  }

  /** A note is sounding now. */
  get sounding(): boolean {
    return this.open !== null
  }

  /** Passes over the next `seconds` unheard, and lets go of a note that sounds: the app is about to make a sound of its own. */
  mute(seconds: number): void {
    this.open = null
    this.recent = []
    this.raw = []
    this.powers = []
    this.tailFill = 0
    this.deaf = Math.max(this.deaf, Math.round(seconds * this.sampleRate))
  }

  /** The notes that have ended since this was last asked, oldest first. */
  takeNotes(): CaughtNote[] {
    return this.done.splice(0)
  }

  /** Hears a chunk: one channel or two, of the same length. */
  push(channels: readonly Float32Array[]): void {
    const left = channels[0]
    if (!left) return
    const right = channels[1] ?? left
    let from = 0
    while (from < left.length) {
      if (this.deaf > 0) {
        const skipped = Math.min(this.deaf, left.length - from)
        this.deaf -= skipped
        this.heard += skipped
        from += skipped
        continue
      }
      const take = Math.min(this.hop - this.hopFill, left.length - from)
      const l = left.subarray(from, from + take)
      const r = right.subarray(from, from + take)
      for (let index = 0; index < take; index += 1) {
        const mono = (l[index]! + r[index]!) * 0.5
        this.hopSum += mono * mono
      }
      if (this.open) {
        this.open.left.push(l.slice())
        this.open.right.push(r.slice())
        this.open.frames += take
      } else {
        this.keepTail(l, r)
      }
      this.hopFill += take
      this.heard += take
      from += take
      if (this.hopFill >= this.hop) {
        const power = this.hopSum / this.hop
        this.hopSum = 0
        this.hopFill = 0
        this.measured(dbOf(power), power)
      }
    }
  }

  /** The sound is over: a note that still rings ends here. */
  end(): void {
    if (this.open) this.close(this.open.frames)
  }

  private keepTail(left: Float32Array, right: Float32Array): void {
    const size = this.tail[0].length
    for (let index = 0; index < left.length; index += 1) {
      this.tail[0][this.tailAt] = left[index]!
      this.tail[1][this.tailAt] = right[index]!
      this.tailAt = (this.tailAt + 1) % size
    }
    this.tailFill = Math.min(size, this.tailFill + left.length)
  }

  /** One hop has been measured. */
  private measured(level: number, power: number): void {
    // The level over the last few hops: a low note's level swings within each of its periods, and this does not.
    this.powers.push(power)
    if (this.powers.length > SMOOTH_HOPS) this.powers.shift()
    const smooth = dbOf(this.powers.reduce((sum, one) => sum + one, 0) / this.powers.length)
    const lowest = this.recent.length > 0 ? Math.min(...this.recent) : smooth
    this.recent.push(smooth)
    if (this.recent.length > JUMP_HOPS) this.recent.shift()
    this.raw.push(level)
    if (this.raw.length > JUMP_HOPS) this.raw.shift()
    const now = this.open
    if (!now) {
      if (level > Math.max(this.floorDb + CATCH_RISE_DB, CATCH_GATE_DB)) {
        this.begin(level)
        return
      }
      // The room: followed down at once, up slowly, so a sound that stays becomes the room.
      this.floorDb = level < this.floorDb ? level : Math.min(level, this.floorDb + 3 * CATCH_HOP_SEC)
      this.floorDb = Math.max(-90, Math.min(-40, this.floorDb))
      return
    }
    now.hops += 1
    const minHops = Math.round(CATCH_MIN_SEC / CATCH_HOP_SEC)
    // The next note, struck while this one rings.
    if (now.hops >= minHops + SMOOTH_HOPS && smooth >= lowest + CATCH_JUMP_DB && smooth > Math.max(this.floorDb + CATCH_RISE_DB, CATCH_GATE_DB)) {
      // It was struck in the hop that rose the most of the last few: this note ends there, and the next begins.
      let struck = this.raw.length - 1
      let rise = -Infinity
      for (let index = 1; index < this.raw.length; index += 1) {
        if (this.raw[index]! - this.raw[index - 1]! > rise) {
          rise = this.raw[index]! - this.raw[index - 1]!
          struck = index
        }
      }
      const since = this.raw.length - struck
      const kept = this.close(now.frames - since * this.hop - this.pre)
      this.begin(level, kept)
      return
    }
    now.peakDb = Math.max(now.peakDb, smooth)
    const quiet = smooth < Math.max(now.peakDb - CATCH_DECAY_DB, this.floorDb + 6, -66)
    now.quietHops = quiet ? now.quietHops + 1 : 0
    if (now.quietHops >= Math.round(CATCH_HOLD_SEC / CATCH_HOP_SEC)) {
      this.close(now.frames - (now.quietHops - 1) * this.hop)
      return
    }
    if (now.frames >= CATCH_MAX_SEC * this.sampleRate) this.close(now.frames)
  }

  /** A note begins with the hop just measured; `carried` is the end of the note before it, which is this one's start. */
  private begin(level: number, carried: [Float32Array, Float32Array] | null = null): void {
    const size = this.tail[0].length
    let left: Float32Array
    let right: Float32Array
    if (carried) {
      ;[left, right] = carried
    } else {
      const frames = this.tailFill
      left = new Float32Array(frames)
      right = new Float32Array(frames)
      for (let index = 0; index < frames; index += 1) {
        const at = (this.tailAt - frames + index + size * 2) % size
        left[index] = this.tail[0][at]!
        right[index] = this.tail[1][at]!
      }
    }
    this.tailFill = 0
    this.open = { fromFrame: this.heard - left.length, left: [left], right: [right], frames: left.length, peakDb: level, quietHops: 0, hops: 0 }
  }

  /**
   * Ends the note that sounds at `frames` of what it holds, and hands it
   * over if it is one. Answers what it held past that: the start of a note
   * that was struck over it.
   */
  private close(frames: number): [Float32Array, Float32Array] {
    const now = this.open!
    this.open = null
    const whole = [join(now.left, now.frames), join(now.right, now.frames)] as const
    const length = Math.max(0, Math.min(now.frames, frames))
    const rest: [Float32Array, Float32Array] = [whole[0].slice(length), whole[1].slice(length)]
    if (length < CATCH_MIN_SEC * this.sampleRate) return rest
    const left = whole[0].slice(0, length)
    const right = whole[1].slice(0, length)
    const mono = sameChannels(left, right)
    const mixed = mono ? left : left.map((sample, index) => (sample + right[index]!) * 0.5)
    const pitch = pitchOfNote(mixed, this.sampleRate)
    if (!pitch && !this.hits) {
      this.unpitched += 1
      return rest
    }
    const channels = mono ? [left] : [left, right]
    const fadeIn = Math.min(length >> 1, Math.round(CATCH_FADE_IN_SEC * this.sampleRate))
    const fadeOut = Math.min(length >> 1, Math.round(CATCH_FADE_OUT_SEC * this.sampleRate))
    for (const channel of channels) {
      for (let index = 0; index < fadeIn; index += 1) channel[index]! *= index / fadeIn
      for (let index = 0; index < fadeOut; index += 1) channel[length - 1 - index]! *= index / fadeOut
    }
    const key = pitch ? Math.max(0, Math.min(127, Math.round(pitch.midi))) : null
    this.done.push({
      id: this.nextId,
      fromFrame: now.fromFrame,
      audio: { sampleRate: this.sampleRate, channels },
      durationSec: length / this.sampleRate,
      key,
      cents: pitch && key !== null ? Math.round((pitch.midi - key) * 100) : 0,
      levelDb: Math.round(now.peakDb * 10) / 10,
    })
    this.nextId += 1
    return rest
  }
}

function join(parts: readonly Float32Array[], frames: number): Float32Array {
  const whole = new Float32Array(frames)
  let at = 0
  for (const part of parts) {
    whole.set(part, at)
    at += part.length
  }
  return whole
}

/** Every note and hit of a whole recording, in the order they sound. */
export function catchNotes(audio: PlanarAudio, options: NoteCatcherOptions = {}): CaughtNote[] {
  const catcher = new NoteCatcher(audio.sampleRate, { hits: true, ...options })
  const frames = audio.channels[0]?.length ?? 0
  const chunk = 8192
  for (let at = 0; at < frames; at += chunk) catcher.push(audio.channels.slice(0, 2).map((channel) => channel.subarray(at, Math.min(frames, at + chunk))))
  catcher.end()
  return catcher.takeNotes()
}
