// What is behind the piece on its cover, and what lies over all of it. Both
// are choices of their own beside the style, so any drawing of the sound
// stands on any ground under any texture.
//
// The ground is the field's own colour, plain or coloured by the piece: its
// leading sounds tint it, quietly, so the marks drawn in those same colours
// still stand on it. The texture is what the whole square is seen through:
// fibres and dust as on tape, the grain of film, the tooth of paper, or
// nothing.

import type { CoverBand, CoverGrain, CoverNoise, CoverPalette, CoverWash } from './cover-art'
import { bandMiddle, bandSpan } from './cover-band'
import { lightnessOf, mix, tint } from './cover-colour'
import { COVER_SIZE } from './track-text'

/** The grounds, in the order the panel shows them. The first is the one a piece starts on. */
export const COVER_GROUNDS = ['plain', 'fade', 'mesh', 'glow'] as const
export type CoverGround = (typeof COVER_GROUNDS)[number]

export const COVER_GROUND_WORDS: Record<CoverGround, { label: string; info: string }> = {
  plain: { label: 'Plain', info: 'The ground is the field’s own colour, flat.' },
  fade: {
    label: 'Fade',
    info: 'The ground fades across the square from the colour of the piece’s leading sound to that of its second, both kept quiet. Another turns it.',
  },
  mesh: {
    label: 'Mesh',
    info: 'The ground is pools of the piece’s leading colours run together, each lying where its sound sits on the field.',
  },
  glow: {
    label: 'Glow',
    info: 'The ground is lit from where the piece is heaviest, in the colour of its leading sound, and falls off toward the edges.',
  },
}

/** The textures, in the order the panel shows them. The first is the one a piece starts with. */
export const COVER_TEXTURES = ['tape', 'film', 'paper', 'none'] as const
export type CoverTexture = (typeof COVER_TEXTURES)[number]

export const COVER_TEXTURE_WORDS: Record<CoverTexture, { label: string; info: string }> = {
  tape: { label: 'Tape', info: 'Hairlines along the loop and specks of dust, as on tape.' },
  film: { label: 'Film', info: 'The grain of film over the whole square, in light and dark, no colour of its own.' },
  paper: { label: 'Paper', info: 'The tooth of paper: short fibres both ways and a fine, even grain.' },
  none: {
    label: 'None',
    info: 'Nothing over the picture. A ground that fades keeps a breath of noise, too fine to see, so it fades without stripes.',
  },
}

export function isCoverGround(value: unknown): value is CoverGround {
  return typeof value === 'string' && (COVER_GROUNDS as readonly string[]).includes(value)
}

export function isCoverTexture(value: unknown): value is CoverTexture {
  return typeof value === 'string' && (COVER_TEXTURES as readonly string[]).includes(value)
}

// The ground -----------------------------------------------------------------------

/** How much of a sound's colour the ground takes at its strongest, and at its faintest. */
const TINT_STRONG = 0.85
const TINT_FAINT = 0.3
/** A fade is said in this many steps, each mixed where halfway looks halfway. */
const FADE_STOPS = 6
/** A fade runs one of this many ways across the square, and Another turns it on by this many of them: well round, and through every way in turn. */
export const FADE_WAYS = 8
export const FADE_TURN = 3
/** How many pools a mesh has at most: one for each of the piece's leading sounds. */
const MESH_POOLS = 3

/** A sound of the piece as the ground needs it: its colour, how much of the piece it is, and where it sits. */
interface Lead {
  color: string
  share: number
  x: number
  y: number
}

/**
 * The piece's sounds, the heaviest first: each by how much of the square its
 * bands cover and how loud they are, with the middle of where they lie.
 */
function leadsOf(bands: readonly CoverBand[]): Lead[] {
  const sounds = new Map<string, { size: number; x: number; y: number }>()
  for (const band of bands) {
    const { left, right } = bandSpan(band)
    const size = (right - left) * band.height * band.weight
    const sound = sounds.get(band.color) ?? { size: 0, x: 0, y: 0 }
    sound.size += size
    sound.x += size * Math.min(1, Math.max(0, (left + right) / 2))
    sound.y += size * Math.min(1, Math.max(0, bandMiddle(band)))
    sounds.set(band.color, sound)
  }
  const all = [...sounds.values()].reduce((sum, sound) => sum + sound.size, 0)
  return [...sounds.entries()]
    .filter(([, sound]) => sound.size > 0)
    .map(([color, sound]) => ({ color, share: sound.size / all, x: sound.x / sound.size, y: sound.y / sound.size }))
    .sort((a, b) => b.share - a.share)
}

/** What the ground is: the flat colour under everything, and the washes of colour over it. */
export interface Ground {
  background: string
  washes: CoverWash[]
}

/**
 * The ground of a cover. A piece with nothing on it has no sound to take a
 * colour from: its ground is tinted with the text colour, a breath of it.
 * `turn` is which of its ways a fade runs, counted on past the last of them.
 */
export function groundOf(
  ground: CoverGround,
  palette: CoverPalette,
  bands: readonly CoverBand[],
  random: () => number,
  turn: number,
): Ground {
  const field = palette.background
  if (ground === 'plain') return { background: field, washes: [] }

  const leads = leadsOf(bands)
  const first = leads[0]?.color ?? palette.ink
  const second = leads[1]?.color ?? palette.ink
  // With no sound there is only the text colour to tint with, and it is kept fainter.
  const strong = leads.length > 0 ? TINT_STRONG : TINT_FAINT
  // A dark field falls off toward black at its edges and a light one toward its own shade.
  const dark = lightnessOf(field) < 0.5

  if (ground === 'fade') {
    const from = tint(field, first, strong)
    const to = tint(field, second, leads.length > 1 ? strong * 0.6 : TINT_FAINT)
    // One of eight ways across the square, and a little off it.
    const way = ((turn % FADE_WAYS) + FADE_WAYS) % FADE_WAYS
    const angle = (way * 2 * Math.PI) / FADE_WAYS + (random() - 0.5) * 0.3
    const stops = Array.from({ length: FADE_STOPS }, (_, stop) => {
      const at = stop / (FADE_STOPS - 1)
      return { at, color: mix(from, to, at) }
    })
    return { background: to, washes: [{ kind: 'fade', angle, stops }] }
  }

  if (ground === 'mesh') {
    const washes: CoverWash[] = []
    const pools = leads.slice(0, MESH_POOLS)
    pools.forEach((lead, index) => {
      washes.push({
        kind: 'pool',
        // Where its sound sits, pushed a little out from the middle so the pools do not pile up there.
        x: 0.5 + (lead.x - 0.5) * 1.25 + (random() - 0.5) * 0.12,
        y: 0.5 + (lead.y - 0.5) * 1.25 + (random() - 0.5) * 0.12,
        r: 0.52 + 0.2 * random() - 0.06 * index,
        color: tint(field, lead.color, strong - 0.1 * index),
        alpha: 0.92,
      })
    })
    // A piece of one sound has one pool: a second in the text colour, faint, keeps the ground from being one blot.
    if (pools.length < 2) {
      washes.push({
        kind: 'pool',
        x: 1 - (pools[0]?.x ?? 0.3) + (random() - 0.5) * 0.2,
        y: 1 - (pools[0]?.y ?? 0.3) + (random() - 0.5) * 0.2,
        r: 0.5 + 0.15 * random(),
        color: tint(field, palette.ink, TINT_FAINT),
        alpha: 0.9,
      })
    }
    return { background: tint(field, first, TINT_FAINT * 0.6), washes }
  }

  // Glow: lit from where the piece is heaviest.
  const weight = leads.reduce((sum, lead) => sum + lead.share, 0)
  const x = weight > 0 ? leads.reduce((sum, lead) => sum + lead.x * lead.share, 0) / weight : 0.5
  const y = weight > 0 ? leads.reduce((sum, lead) => sum + lead.y * lead.share, 0) / weight : 0.45
  const edge = dark ? mix(field, '#000000', 0.38) : mix(tint(field, first, TINT_FAINT), '#000000', 0.06)
  return {
    background: edge,
    washes: [
      { kind: 'pool', x: 0.5 + (x - 0.5) * 0.6, y: 0.5 + (y - 0.5) * 0.6, r: 0.86, color: tint(field, first, strong), alpha: 0.95 },
    ],
  }
}

// The texture ----------------------------------------------------------------------

/** The thinnest mark: a pixel of the full-size cover. */
const HAIR = 1 / COVER_SIZE

const FIBRES = 520
const SPECKS = 1400

/**
 * Tape: fibres are hairlines along the loop; specks are dust. Most are knocked
 * out to the ground, so they show where a band is and leave the bare ground
 * alone.
 */
function tapeOf(random: () => number): CoverGrain[] {
  const grain: CoverGrain[] = []
  for (let index = 0; index < FIBRES; index += 1) {
    const width = 0.03 + 0.3 * random() ** 2
    const ground = random() < 0.7
    grain.push({
      // A fibre may start off the left edge, so the edge has as many as the middle.
      x: random() * (1 + width) - width,
      y: random(),
      width,
      height: HAIR,
      tone: ground ? 'ground' : 'ink',
      alpha: ground ? 0.1 + 0.25 * random() : 0.03 + 0.05 * random(),
    })
  }
  for (let index = 0; index < SPECKS; index += 1) {
    const size = HAIR * (1 + 2 * random())
    const ground = random() < 0.6
    grain.push({
      x: random(),
      y: random(),
      width: size,
      height: size,
      tone: ground ? 'ground' : 'ink',
      alpha: ground ? 0.15 + 0.35 * random() : 0.05 + 0.15 * random(),
    })
  }
  return grain
}

const PAPER_FIBRES = 900

/** Paper: short fibres lying both ways, most of them knocked out to the ground. */
function paperOf(random: () => number): CoverGrain[] {
  const grain: CoverGrain[] = []
  for (let index = 0; index < PAPER_FIBRES; index += 1) {
    const length = 0.008 + 0.03 * random()
    const across = random() < 0.5
    const ground = random() < 0.55
    grain.push({
      x: random(),
      y: random(),
      width: across ? length : HAIR,
      height: across ? HAIR : length,
      tone: ground ? 'ground' : 'ink',
      alpha: ground ? 0.08 + 0.16 * random() : 0.03 + 0.06 * random(),
    })
  }
  return grain
}

/** How strong film's grain is and how large one grain of it, in pixels of the full-size cover; paper's is finer and fainter. */
const FILM = { amount: 1, cell: 2.6 * HAIR }
const TOOTH = { amount: 0.5, cell: 1.6 * HAIR }
/**
 * A ground that fades is given a breath of noise whatever the texture: too
 * little to see, enough that a slow fade between two dark colours does not
 * show as stripes.
 */
const DITHER = { amount: 0.07, cell: HAIR }

/** What lies over the picture: the marks of the texture, and its noise. */
export interface Texture {
  grain: CoverGrain[]
  noise: CoverNoise | null
}

/** A grain of the kind the ground hides (light on light, dark on dark) keeps all its strength; the kind that shows keeps this much at the least. */
const NOISE_HELD = 0.45

/**
 * The texture of a cover. `ground` is the colour under the picture and
 * `fades` whether that ground is more than one flat colour.
 */
export function textureOf(
  texture: CoverTexture,
  ground: string,
  fades: boolean,
  random: () => number,
  seed: () => number,
): Texture {
  // Light grains on a dark ground lift it toward grey, and dark ones on a light ground dirty it: each is held back by how far the ground is from its own tone.
  const lightness = lightnessOf(ground)
  const noise = (of: { amount: number; cell: number }): CoverNoise => ({
    ...of,
    seed: Math.floor(seed() * 0x7fffffff),
    light: NOISE_HELD + (1 - NOISE_HELD) * lightness,
    dark: NOISE_HELD + (1 - NOISE_HELD) * (1 - lightness),
  })
  switch (texture) {
    case 'tape':
      return { grain: tapeOf(random), noise: fades ? noise(DITHER) : null }
    case 'film':
      return { grain: [], noise: noise(FILM) }
    case 'paper':
      return { grain: paperOf(random), noise: noise(TOOTH) }
    case 'none':
      return { grain: [], noise: fades ? noise(DITHER) : null }
  }
}
