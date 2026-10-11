import type { Device, PlanarAudio } from '@kieranklaassen/live-mix'

import type { KeptPhrase } from './keep-buffer'
import type { TakeChunk, TakeRecorder } from './take-recorder'

// A voice of a record mode: a device the engine makes for itself, outside the
// arrangement, that sounds straight into the master, with a capture of its
// own behind it. Freeze holds a moment in one, Grains plays a sound in one.
//
//   what drives it ──→ device ──→ out ──→ master
//                                  └────→ capture ──→ the phrase Keep takes
//
// Nothing of it is in the piece: the device, its settings and what it holds
// are gone when the page is. What it sounded becomes a take through Keep
// (`use-keep.ts`), as sound.
//
// The capture keeps one phrase: everything the voice sounded since it was
// last driven out of a rest. A rest is `VOICE_PAUSE_SEC` with nothing driving
// it and nothing sounding. A phrase that is cut is gone from it.

/** A stretch never louder than this (−60 dB) has nothing in it. */
export const VOICE_SILENCE_PEAK = 0.001
/** Nothing driving the voice and nothing sounding for this long ends the phrase: the next press begins another. */
export const VOICE_PAUSE_SEC = 2
/** How long a cut waits for the voice to ring out once it is let go. */
export const VOICE_RING_MAX_SEC = 6
/** Quiet this long, the ring is over. */
export const VOICE_RING_OVER_SEC = 0.15
/** How much is kept ahead of the press and after the last sound. */
export const VOICE_LEAD_SEC = 0.02
export const VOICE_TAIL_SEC = 0.05
/** A phrase that still sounds where it is cut fades out over this. */
export const VOICE_CUT_FADE_SEC = 0.03
/** The shortest phrase worth a take. */
export const VOICE_MIN_SEC = 0.1

/** What the capture needs of a `TakeRecorder`. */
export type VoiceRecorder = Pick<TakeRecorder, 'start' | 'flush' | 'slice' | 'release' | 'onChunk' | 'endFrame'>

export interface VoiceCaptureOptions {
  recorder: VoiceRecorder
  sampleRate: number
  /** The frame of the audio clock now. */
  nowFrame: () => number
  /** The longest phrase held, in seconds: what came before falls out of it. */
  maxSec: () => number
  /** Waits between looks at the ring; a test hands in its own. */
  wait?: (ms: number) => Promise<void>
}

/** What a cut hands back: the phrase's sound, and the frame of the audio clock it began on. */
export interface VoicePhrase {
  audio: PlanarAudio
  fromFrame: number
  durationSec: number
}

/** The phrase a voice is sounding, cut out of its capture when it is kept. */
export class VoiceCapture {
  private readonly options: VoiceCaptureOptions
  private readonly leave: () => void
  // The frame the phrase in hand began on; null when there is none.
  private fromFrame: number | null = null
  // One past the last frame that was above silence.
  private loudUntil = 0
  private driven = false
  // The frame it was last let go on.
  private restedAt = 0
  private cutting = false

  constructor(options: VoiceCaptureOptions) {
    this.options = options
    this.leave = options.recorder.onChunk((chunk) => this.heard(chunk))
    options.recorder.start()
  }

  /** Something is in hand to keep. */
  get holding(): boolean {
    return this.fromFrame !== null && this.loudUntil > this.fromFrame
  }

  /** How long the phrase in hand is so far, in seconds. */
  get heldSec(): number {
    if (this.fromFrame === null || this.loudUntil <= this.fromFrame) return 0
    return (this.loudUntil - this.fromFrame) / this.options.sampleRate
  }

  /**
   * The voice is being driven from now: a hold, a pressed spot, a key. It
   * goes on with the phrase in hand unless the voice had come to rest, or
   * `afresh` asks for a new one.
   */
  drive(afresh = false): void {
    const now = this.options.nowFrame()
    const { sampleRate } = this.options
    const rested =
      !this.driven && now - Math.max(this.restedAt, this.loudUntil) >= VOICE_PAUSE_SEC * sampleRate
    if (this.fromFrame === null || afresh || rested) {
      this.fromFrame = Math.max(0, now - Math.round(VOICE_LEAD_SEC * sampleRate))
      this.loudUntil = this.fromFrame
      this.options.recorder.release(this.fromFrame)
    }
    this.driven = true
  }

  /** Nothing drives the voice any more: what it sounds from here is its ring. */
  rest(): void {
    if (!this.driven) return
    this.driven = false
    this.restedAt = this.options.nowFrame()
  }

  /** Lets go of the phrase in hand. */
  drop(): void {
    this.fromFrame = null
    this.options.recorder.release(this.options.recorder.endFrame)
  }

  private heard(chunk: TakeChunk): void {
    const frames = chunk.channels[0]?.length ?? 0
    const end = chunk.startFrame + frames
    if (this.fromFrame === null) {
      // Nothing is being kept of this: it is let go as it comes.
      if (!this.cutting) this.options.recorder.release(end)
      return
    }
    let last = -1
    for (const channel of chunk.channels) {
      for (let index = frames - 1; index > last; index -= 1) {
        if (Math.abs(channel[index]!) > VOICE_SILENCE_PEAK) {
          last = index
          break
        }
      }
    }
    if (last >= 0) this.loudUntil = Math.max(this.loudUntil, chunk.startFrame + last + 1)
    // An endless hold is as long as it may be kept: the oldest of it falls away.
    const most = Math.round(this.options.maxSec() * this.options.sampleRate)
    if (end - this.fromFrame > most) {
      this.fromFrame = end - most
      this.options.recorder.release(this.fromFrame)
    }
  }

  /**
   * Cuts the phrase in hand out of the capture. The voice should have been
   * let go first: its ring is waited for, until it is over or
   * `VOICE_RING_MAX_SEC` has passed, and a phrase that still sounds then
   * fades out. Null when there is nothing in hand, or nothing in it.
   */
  async cut(): Promise<VoicePhrase | null> {
    if (this.fromFrame === null || this.cutting) return null
    const { recorder, sampleRate, nowFrame } = this.options
    const wait = this.options.wait ?? ((ms: number) => new Promise<void>((done) => setTimeout(done, ms)))
    this.cutting = true
    try {
      const pressed = nowFrame()
      const over = Math.round(VOICE_RING_OVER_SEC * sampleRate)
      const latest = pressed + Math.round(VOICE_RING_MAX_SEC * sampleRate)
      let end = await recorder.flush()
      while (!this.driven && end - this.loudUntil < over && end < latest) {
        await wait(50)
        end = await recorder.flush()
      }
      const from = this.fromFrame
      if (from === null) return null
      const rings = end - this.loudUntil < over
      const to = rings ? end : Math.min(end, this.loudUntil + Math.round(VOICE_TAIL_SEC * sampleRate))
      const frames = to - from
      this.fromFrame = null
      if (this.loudUntil <= from || frames < VOICE_MIN_SEC * sampleRate) {
        recorder.release(end)
        return null
      }
      const channels = recorder.slice(from, to)
      recorder.release(end)
      if (rings) {
        const fade = Math.min(Math.round(VOICE_CUT_FADE_SEC * sampleRate), Math.floor(frames / 2))
        for (const channel of channels) {
          for (let index = 0; index < fade; index += 1) channel[frames - 1 - index]! *= index / fade
        }
      }
      return { audio: { sampleRate, channels }, fromFrame: from, durationSec: frames / sampleRate }
    } finally {
      this.cutting = false
    }
  }

  dispose(): void {
    this.leave()
  }
}

/**
 * A voice phrase as Keep takes it: one stroke where it began, and where the
 * loop runs another from the top for what ran past its end. `startSec` is
 * where the playhead was as the phrase began; `loopSec` the loop's length,
 * or null where the timeline does not come round.
 */
export function voicePhraseKept(phrase: VoicePhrase, startSec: number, loopSec: number | null): KeptPhrase {
  const layers: KeptPhrase['layers'] = []
  const whole = phrase.durationSec
  if (loopSec === null || !(loopSec > 0)) {
    layers.push({ startSec: Math.max(0, startSec), durationSec: whole, offsetSec: 0, fadeInSec: 0, fadeOutSec: 0 })
  } else {
    // Never more than one pass: what came round again would lie over itself.
    const length = Math.min(whole, loopSec)
    let at = ((startSec % loopSec) + loopSec) % loopSec
    let offsetSec = 0
    while (offsetSec < length - 1e-6) {
      const durationSec = Math.min(length - offsetSec, loopSec - at)
      layers.push({ startSec: at, durationSec, offsetSec, fadeInSec: 0, fadeOutSec: 0 })
      offsetSec += durationSec
      at = 0
    }
  }
  return { audio: phrase.audio, durationSec: whole, layers, notes: [] }
}

/** How many bands a voice's drawing has. */
export const VOICE_SCOPE_BINS = 128

/** A device of the engine's own with its way out and its capture. */
export class RecordVoice<D extends Device = Device> {
  readonly device: D
  /** Where the voice leaves for the master: its level. */
  readonly out: GainNode
  readonly capture: VoiceCapture
  private readonly recorder: Pick<TakeRecorder, 'connect' | 'dispose'>
  // What the voice sounds, for a drawing of it.
  private readonly scope: AnalyserNode
  // What feeds the device now, so that it can be taken away again.
  private fed: AudioNode[] = []
  private readonly context: BaseAudioContext
  // When the newest of them was connected, on the audio clock; null while nothing feeds it.
  private fedAt: number | null = null

  constructor(
    device: D,
    recorder: TakeRecorder,
    context: BaseAudioContext,
    destination: AudioNode,
    maxSec: () => number,
  ) {
    this.device = device
    this.recorder = recorder
    this.context = context
    this.out = context.createGain()
    device.output.connect(this.out)
    this.out.connect(destination)
    recorder.connect(this.out)
    this.scope = context.createAnalyser()
    this.scope.fftSize = VOICE_SCOPE_BINS * 2
    this.scope.smoothingTimeConstant = 0.6
    this.out.connect(this.scope)
    this.capture = new VoiceCapture({
      recorder,
      sampleRate: context.sampleRate,
      nowFrame: () => context.currentTime * context.sampleRate,
      maxSec,
    })
  }

  /** How loud each band of what the voice sounds is now, 0 to 255, low to high: `VOICE_SCOPE_BINS` of them. */
  spectrum(into: Uint8Array<ArrayBuffer>): void {
    this.scope.getByteFrequencyData(into)
  }

  /** Points the device's input at these sources, in place of what fed it. */
  feed(sources: readonly AudioNode[]): void {
    const same = sources.length === this.fed.length && sources.every((source, index) => source === this.fed[index])
    if (same) return
    const added = sources.some((source) => !this.fed.includes(source))
    for (const source of this.fed) {
      try {
        source.disconnect(this.device.input)
      } catch {
        // A source the graph has already taken down is not connected any more.
      }
    }
    this.fed = [...sources]
    for (const source of this.fed) source.connect(this.device.input)
    if (this.fed.length === 0) this.fedAt = null
    else if (added || this.fedAt === null) this.fedAt = this.context.currentTime
  }

  /**
   * How long the device has heard all of what feeds it, in seconds: since
   * the newest of its sources was connected. Nothing when nothing feeds it.
   * A device that looks back over a stretch of its input (Sustain catching a
   * moment) has only that much of the newest source to look at.
   */
  get heardSec(): number {
    return this.fedAt === null ? 0 : Math.max(0, this.context.currentTime - this.fedAt)
  }

  dispose(): void {
    this.feed([])
    this.capture.dispose()
    this.recorder.dispose()
    this.out.disconnect()
    this.scope.disconnect()
    this.device.dispose()
  }
}
