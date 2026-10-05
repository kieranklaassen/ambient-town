/**
 * Pictures of the instrument itself: the built app photographed in a headless browser, a
 * piece on its field. They are AVIF, which every browser the site lets in reads, and each is
 * asked for only when it comes near the screen, but for the first.
 */

import type { PictureName, Scheme } from './copy'
import chords from './pictures/chords.avif'
import chords2x from './pictures/chords-2x.avif'
import exported from './pictures/export.avif'
import exported2x from './pictures/export-2x.avif'
import fieldChalk from './pictures/field-chalk.avif'
import fieldDusk from './pictures/field-dusk.avif'
import fieldGraphite from './pictures/field-graphite.avif'
import fieldGraphite2x from './pictures/field-graphite-2x.avif'
import fieldGroovebox from './pictures/field-groovebox.avif'
import fieldMist from './pictures/field-mist.avif'
import fieldNight from './pictures/field-night.avif'
import fieldPaper from './pictures/field-paper.avif'
import fieldSand from './pictures/field-sand.avif'
import fieldWater from './pictures/field-water.avif'
import ghosts from './pictures/ghosts.avif'
import ghosts2x from './pictures/ghosts-2x.avif'
import perform from './pictures/perform.avif'
import perform2x from './pictures/perform-2x.avif'
import phoneApp from './pictures/phone-app.avif'
import phoneFocus from './pictures/phone-focus.avif'
import plates from './pictures/plates.avif'
import plates2x from './pictures/plates-2x.avif'
import sketch from './pictures/sketch.avif'
import sketch2x from './pictures/sketch-2x.avif'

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

/** How wide the first picture is drawn: the page's width, less its margins. */
const FIELD_SIZES = '(min-width: 1360px) 1280px, calc(100vw - 32px)'
/** How wide a part's picture is drawn: two thirds of the page beside the part's head, all of it under it. */
const PART_SIZES = '(min-width: 1360px) 850px, (min-width: 981px) 62vw, calc(100vw - 32px)'

const FIELD_ALT =
  'Ambient Town with a piece on the field: eleven strokes of sound drawn as waveforms on a loop of 32 seconds, the list of sounds beside it and the mixer under it.'

function field(src: string, theme: string): Picture {
  return { src, width: 2000, height: 1250, sizes: FIELD_SIZES, alt: `${FIELD_ALT} In the ${theme} theme.` }
}

/** The instrument in each of its nine themes. Graphite is the one the page opens with. */
export const FIELD: Record<Scheme, Picture> = {
  graphite: {
    src: fieldGraphite,
    srcSet: `${fieldGraphite} 1440w, ${fieldGraphite2x} 2880w`,
    sizes: FIELD_SIZES,
    width: 1440,
    height: 900,
    alt: FIELD_ALT,
  },
  paper: field(fieldPaper, 'Paper'),
  water: field(fieldWater, 'Water'),
  dusk: field(fieldDusk, 'Dusk'),
  night: field(fieldNight, 'Night'),
  sand: field(fieldSand, 'Sand'),
  groovebox: field(fieldGroovebox, 'Groovebox'),
  chalk: field(fieldChalk, 'Chalk'),
  mist: field(fieldMist, 'Mist'),
}

function part(src: string, src2x: string, width: number, height: number, alt: string): Picture {
  return { src, srcSet: `${src} ${width}w, ${src2x} ${width * 2}w`, sizes: PART_SIZES, width, height, alt }
}

function phone(src: string, alt: string): Picture {
  return { src, width: 780, height: 1688, sizes: '250px', alt }
}

export const PICTURES: Record<PictureName, Picture> = {
  sketch: part(sketch, sketch2x, 800, 450, 'A box drawn on the field with the Sketch tool and a shape drawn in it, and under it a row with the words "a far bell, slow" and a Make button.'),
  chords: part(chords, chords2x, 900, 300, 'The Chords panel under the field: a grid with the four places of the loop down and the seven chords of the key across, and how each is played beside it.'),
  plates: part(plates, plates2x, 900, 238, 'An effect chain under the field: Tape Echo, Shimmer, Ambient EQ and Vinyl, each a plate in its own colour with a display, and the edge of a fifth.'),
  perform: part(perform, perform2x, 900, 281, 'The Perform deck under the field: four scenes, the sounds that are in and out, the dials Energy, Space and Tone, and two cues.'),
  ghosts: part(ghosts, ghosts2x, 900, 450, 'The field with five strokes drawn faint and marked proposed among the painted ones, and 5 proposed, Keep all and Drop all in the toolbar.'),
  export: part(exported, exported2x, 900, 506, 'The Export panel over the field: Format, Shape, Fade in and Length, and a finished WAV and MP3 with their loudness and peak.'),
  'phone-focus': phone(phoneFocus, 'Ambient Town on a phone in focus mode: the field with strokes on it, and a bar of five sounds at the foot.'),
  'phone-app': phone(phoneApp, 'Ambient Town on a phone outside focus mode: a menu bar, the tools and the field.'),
}
