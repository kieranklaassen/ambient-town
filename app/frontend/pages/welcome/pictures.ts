/**
 * Pictures of the instrument itself: the built app photographed in a headless browser, a
 * piece on its field. Every picture is taken once in each of the nine themes, with the same
 * framing, so the page can show all of them in the theme a visitor picks. They are AVIF, and
 * each is asked for only when it comes near the screen, but for the first.
 *
 * The files are `pictures/<name>-<theme>.avif`, with a `-2x` beside it for the strips of the
 * app, and `pictures/pictures.json` says how large each name is.
 */

import type { PictureName, Scheme } from './copy'
import shapes from './pictures/pictures.json'

const files = import.meta.glob<string>('./pictures/*.avif', { eager: true, import: 'default' })

export interface Picture {
  src: string
  /** The same picture at other widths, for the browser to choose from. */
  srcSet?: string
  sizes?: string
  /** The shape of the picture, so the page keeps its place before it arrives. */
  width: number
  height: number
  alt: string
}

/** How wide a picture across the whole page is drawn: the page's width, less its margins. */
export const WIDE_SIZES = '(min-width: 1360px) 1280px, calc(100vw - 32px)'
/** How wide a part's picture is drawn: two thirds of the page beside the part's head, all of it under it. */
export const PART_SIZES = '(min-width: 1360px) 850px, (min-width: 981px) 62vw, calc(100vw - 32px)'
const PHONE_SIZES = '250px'

/** The pictures drawn across the whole page, over a part's head and its body. */
export const WIDE: readonly PictureName[] = ['agent']

const ALT: Record<PictureName, string> = {
  sketch: 'A box drawn on the field with the Sketch tool and a shape drawn in it, and under it a row with words for the sound and a Make button.',
  chords: 'The Chords panel under the field: a grid with the four places of the loop down and the seven chords of the key across, and how each is played beside it.',
  plates: 'An effect chain under the field: four effects, each a plate in its own colour with a display, and the edge of a fifth.',
  perform: 'The Perform deck under the field: four scenes, the sounds that are in and out, the dials Energy, Space and Tone, and two cues.',
  agent: 'Ambient Town with the agent pane open on the right: a request in plain words, a row for each thing the agent did, and on the field the strokes it proposed, drawn faint.',
  export: 'The Export panel over the field: Format, Shape, Fade in and Length, and a finished WAV and MP3 with their loudness and peak.',
  'phone-focus': 'Ambient Town on a phone in focus mode: the field with strokes on it, and a bar of five sounds at the foot.',
  'phone-app': 'Ambient Town on a phone outside focus mode: a menu bar, the tools and the field.',
}

export const PICTURE_NAMES = Object.keys(ALT) as PictureName[]

function file(name: string): string | undefined {
  return files[`./pictures/${name}.avif`]
}

/** One picture of the instrument, in one theme. */
export function picture(name: PictureName, scheme: Scheme): Picture {
  const { width, height } = shapes[name]
  const src = file(`${name}-${scheme}`)
  if (!src) throw new Error(`there is no picture of ${name} in ${scheme}`)
  const double = file(`${name}-${scheme}-2x`)
  return {
    src,
    srcSet: double ? `${src} ${width}w, ${double} ${width * 2}w` : undefined,
    sizes: height > width ? PHONE_SIZES : WIDE.includes(name) ? WIDE_SIZES : PART_SIZES,
    width,
    height,
    alt: ALT[name],
  }
}
