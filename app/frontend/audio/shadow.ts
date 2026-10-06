// A shadow of what is played: the line is taken a stretch at a time, each
// stretch `afterSec` long, and each stretch comes back once it is over, made
// into something else: at half speed (twice as long, an octave down),
// backwards, or an octave down in its own time.
//
//   the line   |--- 0 ---|--- 1 ---|--- 2 ---|
//   its shadow           |-- 0' ---|-- 1' ---|-- 2' ---|
//
// `shadowOf` makes one stretch's shadow; `renderShadow` lays the shadows of a
// whole line where they sounded. The page plays them one by one as the
// stretches end (`use-reel.ts`) and renders the same thing offline for Keep,
// so what is kept is what was heard. Pure.
//
// Boundary rule (plan KTD-8 / R16): no Inertia, pages, or server state here.

/** How a stretch comes back. */
export type ShadowKind = 'half' | 'back' | 'octave'
export const SHADOW_KINDS: readonly ShadowKind[] = ['half', 'back', 'octave']
export const SHADOW_KIND_LABELS: Record<ShadowKind, string> = { half: 'Half speed', back: 'Backwards', octave: 'Octave down' }

/** How long after it was played a stretch comes back, in seconds: what After may be set to. */
export const SHADOW_AFTER = { min: 1, max: 12, step: 0.5 } as const
export const SHADOW_AFTER_DEFAULT = 4
/** How long after a stretch ends its shadow begins: the time it takes to hear the end of it and make the shadow. */
export const SHADOW_LAG_SEC = 0.15
/** A shadow is faded over this at each end, so that it does not click where it begins and ends. */
export const SHADOW_EDGE_SEC = 0.008
/** A shadow is this much of the line's level: under it, not over it. */
export const SHADOW_GAIN = 0.8
/** The longest line held for Keep, in seconds: what came before falls out of it. */
export const SHADOW_MAX_SEC = 60
/** A stretch never louder than this (−60 dB) has no shadow. */
export const SHADOW_SILENCE_PEAK = 0.001
/** An octave down in its own time is made of grains this long, each read at half speed. */
export const SHADOW_GRAIN_SEC = 0.08

/** After, held to what it may be; the default for anything that is not a number. */
export function clampShadowAfter(sec: unknown): number {
  if (typeof sec !== 'number' || !Number.isFinite(sec)) return SHADOW_AFTER_DEFAULT
  return Math.min(SHADOW_AFTER.max, Math.max(SHADOW_AFTER.min, Math.round(sec / SHADOW_AFTER.step) * SHADOW_AFTER.step))
}

/** How many frames the shadow of a stretch of `frames` is. */
export function shadowFrames(frames: number, kind: ShadowKind): number {
  return kind === 'half' ? frames * 2 : frames
}

/** Whether anything in these channels is above silence. */
export function sounds(channels: readonly Float32Array[], threshold = SHADOW_SILENCE_PEAK): boolean {
  for (const channel of channels) {
    for (let index = 0; index < channel.length; index += 1) {
      if (Math.abs(channel[index]!) > threshold) return true
    }
  }
  return false
}

function half(source: Float32Array): Float32Array {
  const out = new Float32Array(source.length * 2)
  for (let index = 0; index < out.length; index += 1) {
    const whole = index >> 1
    const next = Math.min(source.length - 1, whole + 1)
    out[index] = index % 2 === 0 ? source[whole]! : (source[whole]! + source[next]!) / 2
  }
  return out
}

function back(source: Float32Array): Float32Array {
  const out = new Float32Array(source.length)
  for (let index = 0; index < out.length; index += 1) out[index] = source[source.length - 1 - index]!
  return out
}

/** An octave down in the stretch's own time: overlapping grains, each read at half speed from where it stands. */
function octave(source: Float32Array, sampleRate: number): Float32Array {
  const out = new Float32Array(source.length)
  const grain = Math.max(2, Math.round((SHADOW_GRAIN_SEC * sampleRate) / 2) * 2)
  const hop = grain / 2
  for (let start = -hop; start < source.length; start += hop) {
    for (let index = 0; index < grain; index += 1) {
      const at = start + index
      if (at < 0 || at >= out.length) continue
      // Read at half speed from the grain's own start: half a grain of the line, twice as slow.
      const place = start + index / 2
      if (place < 0) continue
      const whole = Math.floor(place)
      if (whole >= source.length) continue
      const next = Math.min(source.length - 1, whole + 1)
      const part = place - whole
      // A raised cosine: two that overlap by half add up to one.
      const window = 0.5 - 0.5 * Math.cos((2 * Math.PI * (index + 0.5)) / grain)
      out[at]! += (source[whole]! * (1 - part) + source[next]! * part) * window
    }
  }
  return out
}

/** The shadow of one stretch: every channel made over, at the shadow's level, faded at both ends. */
export function shadowOf(stretch: readonly Float32Array[], kind: ShadowKind, sampleRate: number): Float32Array[] {
  return stretch.map((channel) => {
    const made = kind === 'half' ? half(channel) : kind === 'back' ? back(channel) : octave(channel, sampleRate)
    const fade = Math.min(Math.round(SHADOW_EDGE_SEC * sampleRate), Math.floor(made.length / 2))
    for (let index = 0; index < made.length; index += 1) {
      const edge = Math.min(index, made.length - 1 - index)
      made[index]! *= SHADOW_GAIN * (edge < fade ? edge / fade : 1)
    }
    return made
  })
}

/** How many frames a stretch is, and how long after a stretch begins its shadow does. */
export function shadowTiming(afterSec: number, sampleRate: number): { stretch: number; lag: number } {
  return { stretch: Math.max(1, Math.round(afterSec * sampleRate)), lag: Math.round(SHADOW_LAG_SEC * sampleRate) }
}

/**
 * The shadows of a whole line, where they sounded: the line begins on the
 * first frame of a stretch. Answers the sound and how many frames after the
 * line's first frame it begins; null when no stretch of the line has a
 * shadow. Only stretches that are over have one: what is left at the end of
 * the line, shorter than a stretch, has none yet.
 */
export function renderShadow(
  line: readonly Float32Array[],
  sampleRate: number,
  afterSec: number,
  kind: ShadowKind,
): { channels: Float32Array[]; offset: number } | null {
  const frames = line[0]?.length ?? 0
  const { stretch, lag } = shadowTiming(afterSec, sampleRate)
  const whole = Math.floor(frames / stretch)
  if (whole === 0) return null
  const offset = stretch + lag
  const length = (whole - 1) * stretch + shadowFrames(stretch, kind)
  const channels = line.map(() => new Float32Array(length))
  let any = false
  for (let index = 0; index < whole; index += 1) {
    const cut = line.map((channel) => channel.subarray(index * stretch, (index + 1) * stretch))
    if (!sounds(cut)) continue
    any = true
    shadowOf(cut, kind, sampleRate).forEach((made, channel) => {
      const out = channels[channel]!
      const at = index * stretch
      for (let frame = 0; frame < made.length; frame += 1) out[at + frame]! += made[frame]!
    })
  }
  return any ? { channels, offset } : null
}

/** The stretch of these channels that sounds: its first and one past its last frame above silence; null when none is. */
export function soundingSpan(channels: readonly Float32Array[], threshold = SHADOW_SILENCE_PEAK): { from: number; to: number } | null {
  let from = Infinity
  let to = -1
  for (const channel of channels) {
    for (let index = 0; index < Math.min(from, channel.length); index += 1) {
      if (Math.abs(channel[index]!) > threshold) {
        from = index
        break
      }
    }
    for (let index = channel.length - 1; index > to; index -= 1) {
      if (Math.abs(channel[index]!) > threshold) {
        to = index
        break
      }
    }
  }
  return to < 0 ? null : { from, to: to + 1 }
}
