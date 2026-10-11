import { preferPlaybackSession } from '@/audio/audio-session'

/**
 * The radio's two decks on their way out: a level for each, which is what a crossfade moves,
 * and one ear on the sum, which is what the field paints from (field.ts). The radio asks
 * it for fades and nothing else (radio.ts), and a test hands the radio a stand-in.
 */
export interface Mix {
  /**
   * Starts the sound's path. A browser lets that happen in a press and not before, so it is
   * called from every press. True when levels are kept exactly, which is whenever the
   * browser has an audio context to keep them in.
   */
  wake(): boolean
  /**
   * Moves a deck's level to `to`, from 0 to 1, over so many seconds, along the curve that
   * keeps two pieces crossing each other as loud as either: a sine up, a cosine down.
   */
  fade(deck: number, to: number, seconds: number): void
}

/** What the field reads of the sound. */
export interface Ear {
  /** Fills `into` with how loud each part of the spectrum is now, 0 to 255. False where there is nothing to read. */
  spectrum(into: Uint8Array<ArrayBuffer>): boolean
  /** How many parts the spectrum has, the frequency its last one ends at, and the decibels 0 and 255 stand for. */
  readonly bins: number
  readonly nyquist: number
  readonly floorDb: number
  readonly ceilingDb: number
}

/**
 * What a piece played live needs of the mix (live.ts, deck.ts): the audio context its engine
 * runs on, and where a deck's sound goes in, ahead of that deck's level. Both are nothing
 * until the first press, and for good where the browser has no audio context.
 */
export interface Stand {
  context(): AudioContext | null
  input(deck: number): AudioNode | null
}

/** The spectrum is read in 4,096 parts, five hertz or so each: fine enough to tell a low drone from the fifth over it. */
const FFT_SIZE = 8192
const FLOOR_DB = -100
const CEILING_DB = -10
/** A fade is handed to the audio clock as this many straight pieces of its curve. */
const STEPS = 24
/** How often a browser with no audio context has its decks' volumes moved, in milliseconds. */
const STEP_MS = 40

interface Fade {
  from: number
  to: number
  /** When it began, in seconds of whichever clock keeps it. */
  at: number
  seconds: number
}

/** A level on its way from one value to another, a part `t` of the way there. */
export function between(from: number, to: number, t: number): number {
  const part = Math.min(Math.max(t, 0), 1)
  return to > from ? from + (to - from) * Math.sin((part * Math.PI) / 2) : to + (from - to) * Math.cos((part * Math.PI) / 2)
}

/**
 * The mix of two audio elements. Until the first press nothing is made: an audio context
 * made before one starts suspended, and the elements are not routed into it until it can
 * sound. From then on each element plays through a gain of its own into one analyser, and a
 * fade is a ramp on the audio clock, which runs on while the page's own timers are slowed
 * down in a tab nobody is looking at. A piece that a deck plays live goes into that deck's
 * gain as its element does, so it is crossed, heard and painted as a file is.
 *
 * A browser with no audio context has the elements' own volumes moved on a timer instead,
 * and nothing for the field to read.
 */
export function createMix(elements: HTMLMediaElement[]): Mix & Ear & Stand {
  let context: AudioContext | null = null
  let gains: GainNode[] = []
  let analyser: AnalyserNode | null = null
  /** No audio context here, or it would not take the elements: found out at the first press. */
  let plain = false
  let timer: ReturnType<typeof setInterval> | null = null
  const fades: Fade[] = elements.map(() => ({ from: 1, to: 1, at: 0, seconds: 0 }))

  const clock = () => (context ? context.currentTime : performance.now() / 1000)
  const level = (deck: number) => {
    const fade = fades[deck]
    return fade.seconds > 0 ? between(fade.from, fade.to, (clock() - fade.at) / fade.seconds) : fade.to
  }

  function build() {
    const Context = window.AudioContext ?? (window as { webkitAudioContext?: typeof AudioContext }).webkitAudioContext
    if (!Context) {
      plain = true
      return
    }
    try {
      const made = new Context({ latencyHint: 'playback' })
      const ear = made.createAnalyser()
      ear.fftSize = FFT_SIZE
      ear.minDecibels = FLOOR_DB
      ear.maxDecibels = CEILING_DB
      ear.smoothingTimeConstant = 0.8
      ear.connect(made.destination)
      gains = elements.map((element, deck) => {
        const gain = made.createGain()
        gain.gain.value = fades[deck].to
        made.createMediaElementSource(element).connect(gain).connect(ear)
        return gain
      })
      context = made
      analyser = ear
      // The fades asked for so far were kept by the page's clock, and begin again on this one.
      for (const fade of fades) fade.seconds = 0
    } catch {
      plain = true
    }
  }

  /** Moves the elements' own volumes, until every fade has arrived. */
  function step() {
    let moving = false
    elements.forEach((element, deck) => {
      element.volume = level(deck)
      if (clock() < fades[deck].at + fades[deck].seconds) moving = true
    })
    if (!moving && timer) {
      clearInterval(timer)
      timer = null
    }
  }

  return {
    wake() {
      // On a phone a page's sound is muted by the ring switch unless it says it is music.
      preferPlaybackSession()
      if (!context && !plain) build()
      if (context && context.state !== 'running') void context.resume().catch(() => {})
      return context !== null
    },

    fade(deck, to, seconds) {
      const from = level(deck)
      const now = clock()
      fades[deck] = { from, to, at: now, seconds: Math.max(seconds, 0) }

      const gain = gains[deck]?.gain
      if (!context || !gain) {
        if (!timer && seconds > 0) timer = setInterval(step, STEP_MS)
        step()
        return
      }
      // What was asked before is taken back from now on, and the level it had reached is where this begins.
      gain.cancelScheduledValues(now)
      gain.setValueAtTime(from, now)
      if (seconds <= 0) {
        gain.setValueAtTime(to, now)
        return
      }
      for (let at = 1; at <= STEPS; at += 1) gain.linearRampToValueAtTime(between(from, to, at / STEPS), now + (seconds * at) / STEPS)
    },

    spectrum(into) {
      if (!analyser || context?.state !== 'running') return false
      analyser.getByteFrequencyData(into)
      return true
    },

    context: () => context,
    input: (deck) => gains[deck] ?? null,

    bins: FFT_SIZE / 2,
    get nyquist() {
      return (context?.sampleRate ?? 44_100) / 2
    },
    floorDb: FLOOR_DB,
    ceilingDb: CEILING_DB,
  }
}
