// The vibe: the sound of the whole piece. Depth says how far back a stroke
// sits; the vibe says what the piece is made on and what room is behind it.
// One choice sets two things at once:
//
//   the room    what a stroke further back is sent into (`paint-depth.ts`):
//               how long it rings, how bright or dark it is, whether it is
//               smooth or rough, whether what goes into it is driven and
//               whether its tail drifts in pitch. So a vibe changes what the
//               back of the field sounds like, and leaves the front alone.
//   the medium  what the whole mix is put on after the master's reverb:
//               reel tape, cassette, a record, a radio, an early sampler or a
//               hot valve preamp, with its saturation, wobble, narrowed band
//               and its own noise (the library's Patina device).
//
// `amount` is how much of the vibe there is: 0 is the clean piece, whatever
// vibe is picked, and 1 is all of it. Everything a vibe changes moves with
// the amount, so it can be faded in from nothing.
//
// The setting is `{ id, amount }` in the arrangement's `meta`, so it is
// saved, undone and exported with the strokes. Every number is here: the
// engine (`live-engine.ts`) only does what `vibeRoom` and `vibeMedium` say.
//
// Boundary rule (plan KTD-8 / R16): this module imports nothing from Inertia,
// pages, or server-derived state.

import { DEFAULT_SPACE, type JsonValue, type Score, type SpaceOptions } from '@kieranklaassen/live-mix'

/** The entry of the arrangement's `meta` that holds the vibe: `{ id, amount }`. */
export const VIBE_META = 'vibe'

/** The registry id of the device a vibe's medium is. */
export const MEDIUM_DEVICE = 'patina'

/** The choices of the medium device's `medium` parameter, in its order. */
export const MEDIA = ['Reel', 'Cassette', 'Vinyl', 'Radio', 'Sampler', 'Valve'] as const
export type Medium = (typeof MEDIA)[number]

/** A vibe's medium with every amount at its full value. */
export interface VibeMedium {
  medium: Medium
  /** How hard the mix is pushed into it, 0..1. */
  drive: number
  /** How unsteady it is: pitch on tape and vinyl, level on a radio or a valve, 0..1. */
  wobble: number
  /** How worn it is: the band narrows, and each medium fails its own way, 0..1. */
  wear: number
  /** The medium's own noise, 0..1. */
  noise: number
  /** Brightness of what comes back, 0..1; 0.5 leaves it as the medium gives it. */
  tone: number
  /**
   * Trim after the medium in dB, where it would otherwise change how loud the
   * piece is: a hard-driven stage brings up everything under its reference
   * level, and a mix here sits well under it. Left out, there is none.
   */
  outputDb?: number
}

/** The room of a vibe: only what differs from the stock room. */
export type VibeRoom = Omit<SpaceOptions, 'seed'>

export interface Vibe {
  id: string
  name: string
  /** One or two sentences on what it sounds like, for the control's help and the agent. */
  text: string
  room: VibeRoom
  medium: VibeMedium | null
}

export const CLEAN_VIBE = 'clean'

export const VIBES: readonly Vibe[] = [
  {
    id: CLEAN_VIBE,
    name: 'Clean',
    text: 'No vibe: the piece as it is, in the stock room.',
    room: {},
    medium: null,
  },
  {
    id: 'tape',
    name: 'Tape',
    text: 'Reel tape. Soft saturation, a slow wow and a little hiss on the whole mix; the room behind is warm, a little driven, and drifts in pitch.',
    room: {
      decaySec: 6,
      brightHz: 5000,
      darkHz: 700,
      levelDb: 1.5,
      driveDb: 9,
      driftCents: 9,
      driftHz: 0.45,
    },
    medium: { medium: 'Reel', drive: 0.5, wobble: 0.45, wear: 0.4, noise: 0.35, tone: 0.5 },
  },
  {
    id: 'cassette',
    name: 'Cassette',
    text: 'A worn four-track cassette. Squashed, dull and hissy, with wow, flutter and dropouts; the room is short, dark, driven and unsteady.',
    room: {
      decaySec: 4.5,
      brightHz: 3800,
      darkHz: 600,
      lowCutHz: 200,
      driveDb: 14,
      driftCents: 16,
      driftHz: 0.8,
    },
    medium: { medium: 'Cassette', drive: 0.65, wobble: 0.6, wear: 0.65, noise: 0.5, tone: 0.5 },
  },
  {
    id: 'dust',
    name: 'Dust',
    text: 'An old record. Crackle and the odd pop, a narrower band, the slow turn of the platter; the room is a little rough and turns with it.',
    room: {
      decaySec: 5.5,
      brightHz: 4500,
      darkHz: 800,
      grain: 0.25,
      driveDb: 6,
      driftCents: 6,
      driftHz: 0.556,
    },
    medium: { medium: 'Vinyl', drive: 0.35, wobble: 0.5, wear: 0.5, noise: 0.6, tone: 0.5 },
  },
  {
    id: 'radio',
    name: 'Radio',
    text: 'A far station. A narrow band, static and a faint hum, the signal fading in and out; the room is small, boxy and driven.',
    room: {
      decaySec: 2.5,
      brightHz: 3000,
      darkHz: 1200,
      lowCutHz: 300,
      grain: 0.15,
      driveDb: 12,
    },
    // The narrow band and the fading take about 3 dB off whatever goes in; the trim gives it back.
    medium: { medium: 'Radio', drive: 0.5, wobble: 0.5, wear: 0.75, noise: 0.45, tone: 0.5, outputDb: 3 },
  },
  {
    id: 'crunch',
    name: 'Crunch',
    text: 'An early sampler. Few bits and a low rate, so tails crumble and the top folds back on itself; the room is bright and grainy.',
    room: {
      decaySec: 4,
      brightHz: 9000,
      darkHz: 2500,
      grain: 0.55,
    },
    medium: { medium: 'Sampler', drive: 0.55, wobble: 0.2, wear: 0.5, noise: 0.3, tone: 0.5 },
  },
  {
    id: 'grit',
    name: 'Grit',
    text: 'A preamp driven hard. Thick harmonics on everything, loud passages that bloom and sag; what sits far back goes into the room distorted.',
    room: {
      brightHz: 6000,
      darkHz: 800,
      levelDb: -1,
      driveDb: 24,
    },
    // Driven this hard it brings a quiet mix up by 6 dB and leaves a loud one where it was: the trim splits that.
    medium: { medium: 'Valve', drive: 0.7, wobble: 0.35, wear: 0.4, noise: 0.15, tone: 0.5, outputDb: -3 },
  },
  {
    id: 'fog',
    name: 'Fog',
    text: 'No grit. A long, dark room that swells in slowly and comes back louder, so what sits far back sinks into it.',
    room: {
      decaySec: 11,
      predelaySec: 0.04,
      attackSec: 0.35,
      brightHz: 3500,
      darkHz: 450,
      lowCutHz: 120,
      levelDb: 4,
      driftCents: 5,
      driftHz: 0.2,
    },
    medium: null,
  },
  {
    id: 'glass',
    name: 'Glass',
    text: 'No grit. A long, bright, thin room: clear and cold, with the low end kept out of it.',
    room: {
      decaySec: 9,
      attackSec: 0.1,
      brightHz: 16_000,
      darkHz: 5000,
      lowCutHz: 250,
      levelDb: 2,
      driftCents: 4,
      driftHz: 0.3,
    },
    medium: null,
  },
]

/** What a new piece, and one saved before there were vibes, sounds like. */
export const DEFAULT_VIBE = CLEAN_VIBE
/** How much of a vibe there is until the amount is set. */
export const DEFAULT_VIBE_AMOUNT = 0.7

/** The vibe of a piece: which one, and how much of it. */
export interface VibeSetting {
  id: string
  /** 0..1. */
  amount: number
}

export const NO_VIBE: VibeSetting = { id: DEFAULT_VIBE, amount: DEFAULT_VIBE_AMOUNT }

export function isVibeId(id: unknown): id is string {
  return typeof id === 'string' && VIBES.some((vibe) => vibe.id === id)
}

export function vibeOf(id: string): Vibe {
  return VIBES.find((vibe) => vibe.id === id) ?? VIBES[0]
}

export function clampVibeAmount(amount: number): number {
  if (!Number.isFinite(amount)) return DEFAULT_VIBE_AMOUNT
  // Whole percents: what the field shows is what is saved.
  return Math.round(Math.min(1, Math.max(0, amount)) * 100) / 100
}

/** A vibe setting read from a `meta` entry: an unknown vibe is the clean one. */
export function readVibe(json: JsonValue | undefined): VibeSetting {
  if (typeof json !== 'object' || json === null || Array.isArray(json)) return NO_VIBE
  return {
    id: isVibeId(json.id) ? json.id : DEFAULT_VIBE,
    amount: typeof json.amount === 'number' ? clampVibeAmount(json.amount) : DEFAULT_VIBE_AMOUNT,
  }
}

/** The vibe of an arrangement. */
export function vibeSettingOf(score: Score): VibeSetting {
  return readVibe(score.meta?.[VIBE_META])
}

export function sameVibe(a: VibeSetting, b: VibeSetting): boolean {
  return a.id === b.id && a.amount === b.amount
}

/** How much of its vibe a setting has: nothing for the clean one, whatever its amount says. */
export function vibeStrength(setting: VibeSetting): number {
  return setting.id === CLEAN_VIBE ? 0 : clampVibeAmount(setting.amount)
}

/** Room settings that are frequencies: they move by ratio, the way pitch is heard. */
const BY_RATIO = new Set<keyof VibeRoom>(['brightHz', 'darkHz'])

/**
 * The room a setting's strokes are sent into: the stock room at amount 0,
 * the vibe's at 1, and between the two each setting part of the way. With
 * nothing asked of it the result is `{}`, the stock room exactly.
 */
export function vibeRoom(setting: VibeSetting): VibeRoom {
  const strength = vibeStrength(setting)
  if (strength <= 0) return {}
  const room: VibeRoom = {}
  const target = vibeOf(setting.id).room
  for (const key of Object.keys(target) as (keyof VibeRoom)[]) {
    const from = DEFAULT_SPACE[key]
    const to = target[key]
    if (to === undefined || to === from) continue
    if (key === 'driftHz') {
      // How fast a tail drifts is the vibe's own at any amount: less of the
      // vibe is a smaller drift, not one on its way to another speed.
      room.driftHz = to
      continue
    }
    // A setting that starts at nothing has no ratio to move by.
    const value =
      BY_RATIO.has(key) && from > 0 && to > 0
        ? from * (to / from) ** strength
        : from + (to - from) * strength
    room[key] = Number(value.toFixed(4))
  }
  return room
}

/** The parameters of the medium device, by the names it gives them. */
export interface MediumParams {
  medium: number
  drive: number
  wobble: number
  wear: number
  noise: number
  tone: number
  output: number
  mix: number
}

/**
 * What the medium device is set to, or null when the mix goes past it: the
 * clean vibe, a vibe with no medium, or any vibe at amount 0. The four
 * amounts grow from nothing with the vibe's amount, and the device is clean
 * when all four are 0, so a medium fades in instead of switching on.
 */
export function vibeMedium(setting: VibeSetting): MediumParams | null {
  const strength = vibeStrength(setting)
  const medium = vibeOf(setting.id).medium
  if (strength <= 0 || !medium) return null
  const part = (full: number): number => Number((full * strength).toFixed(4))
  return {
    medium: MEDIA.indexOf(medium.medium),
    drive: part(medium.drive),
    wobble: part(medium.wobble),
    wear: part(medium.wear),
    noise: part(medium.noise),
    tone: Number((0.5 + (medium.tone - 0.5) * strength).toFixed(4)),
    output: part(medium.outputDb ?? 0),
    mix: 1,
  }
}
