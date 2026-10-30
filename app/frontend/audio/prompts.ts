import { NOTE_NAMES, SCALES, type ScaleLock } from './play-tools'

// Play this: a small thing to play, made by rule from the piece's key and the
// chord that sounds: a chord, a pattern or a phrase. A prompt is a suggestion.
// Nothing listens for it and nothing is scored. Pure: no Web Audio, no page.
//
// Every prompt lies on the keys the page shows, C3 to E♭4, so that it can be
// lit there and played from the computer's keyboard without moving octave.

/** The lowest and the highest note a prompt may have: the keys on screen at their own octave. */
export const PROMPT_LOW = 48
export const PROMPT_HIGH = 63
/** Every prompt is this many beats long, in eight equal steps. */
export const PROMPT_BEATS = 4
const STEPS = 8

export const PROMPT_KINDS = ['chord', 'pattern', 'phrase'] as const
export type PromptKind = (typeof PROMPT_KINDS)[number]

export const PROMPT_KIND_LABELS: Record<PromptKind, string> = { chord: 'Chord', pattern: 'Pattern', phrase: 'Phrase' }

/** A note of a prompt: its pitch, and where it lies in the prompt, in beats. */
export interface PromptNote {
  note: number
  atBeat: number
  beats: number
}

/**
 * A shape: a name, a line of words, and the rule. The name is a feeling, a
 * place, a kind of weather or an hour, and never a person or a piece of music.
 *
 * A chord's rule is groups of chord notes, each with the step it enters on;
 * all are held to the end. A pattern's rule is a run of chord notes, each
 * with how many steps it lasts. A phrase's rule is the same over the notes of
 * the scale, counted up from the chord's lowest note; -1 is a rest. The
 * steps of a pattern or a phrase come to eight.
 */
export interface PromptShape {
  name: string
  words: string
  rule: readonly (readonly [number | readonly number[], number])[]
}

export const PROMPT_SHAPES: Record<PromptKind, readonly PromptShape[]> = {
  chord: [
    { name: 'Still water', words: 'Three notes close together, held without moving.', rule: [[[0, 1, 2], 0]] },
    { name: 'Open field', words: 'Two notes with room between them. Leave the middle empty.', rule: [[[0, 2], 0]] },
    { name: 'First light', words: 'Four notes from low to high, all at once.', rule: [[[0, 1, 2, 3], 0]] },
    { name: 'Low cloud', words: 'The two lowest notes, soft and close.', rule: [[[0, 1], 0]] },
    { name: 'Attic window', words: 'The upper three notes, with nothing under them.', rule: [[[1, 2, 3], 0]] },
    { name: 'Harbour at dusk', words: 'A low note, then a gap, then two above it.', rule: [[[0, 2, 3], 0]] },
    { name: 'Empty room', words: 'The lowest note and the highest, far apart.', rule: [[[0, 3], 0]] },
    { name: 'Frost on glass', words: 'Two notes from the middle, thin and bright.', rule: [[[1, 3], 0]] },
    { name: 'Slow tide', words: 'Roll it upward: each note comes in after the last, and all stay.', rule: [[[0], 0], [[1], 1], [[2], 2], [[3], 3]] },
    { name: 'Bell across the valley', words: 'One low note first, then two above it answer.', rule: [[[0], 0], [[2, 3], 2]] },
    { name: 'Hour before rain', words: 'Two notes in the middle wait, then the low one arrives.', rule: [[[1, 2], 0], [[0], 3]] },
    { name: 'Lamp in the hall', words: 'High note first, then the rest gather under it.', rule: [[[3], 0], [[0, 1], 2], [[2], 4]] },
  ],
  pattern: [
    { name: 'Steady rain', words: 'Up and back, even, like drops on a roof.', rule: [[0, 1], [1, 1], [2, 1], [1, 1], [0, 1], [1, 1], [2, 1], [1, 1]] },
    { name: 'Stairwell', words: 'Climb four steps, then come down again.', rule: [[0, 1], [1, 1], [2, 1], [3, 1], [2, 1], [1, 1], [0, 2]] },
    { name: 'Ferry crossing', words: 'Low, high, low, high: rock slowly from side to side.', rule: [[0, 2], [2, 2], [0, 2], [2, 2]] },
    { name: 'Streetlamps', words: 'One low note, then three bright ones, twice.', rule: [[0, 1], [2, 1], [3, 1], [2, 1], [0, 1], [2, 1], [3, 1], [2, 1]] },
    { name: 'Kettle on', words: 'Short notes rising, then one long one at the top.', rule: [[0, 1], [1, 1], [2, 1], [3, 5]] },
    { name: 'Wind in reeds', words: 'The top note keeps returning between the others.', rule: [[3, 1], [0, 1], [3, 1], [1, 1], [3, 1], [2, 1], [3, 2]] },
    { name: 'Snow falling', words: 'Come down slowly from the top, one note at a time.', rule: [[3, 2], [2, 2], [1, 2], [0, 2]] },
    { name: 'Early bus', words: 'Two quick, one long. Again.', rule: [[0, 1], [1, 1], [2, 2], [0, 1], [1, 1], [2, 2]] },
    { name: 'Tide pools', words: 'A long low note, then small ones gather above it.', rule: [[0, 4], [1, 1], [2, 1], [1, 1], [2, 1]] },
    { name: 'Clock in the hall', words: 'The same two notes, slow and exact.', rule: [[0, 2], [1, 2], [0, 2], [1, 2]] },
    { name: 'Swallows at noon', words: 'Leap up, fall back a little, leap again.', rule: [[0, 1], [2, 1], [1, 1], [3, 1], [2, 1], [3, 1], [1, 2]] },
    { name: 'Late train', words: 'Low twice, then up, and let the last note ring.', rule: [[0, 1], [0, 1], [1, 1], [2, 1], [1, 4]] },
  ],
  phrase: [
    { name: 'Long shadow', words: 'Start high and walk down, slower with each step.', rule: [[4, 1], [3, 1], [2, 2], [1, 4]] },
    { name: 'Paper boat', words: 'Three small steps up, then drift back down to where you began.', rule: [[0, 1], [1, 1], [2, 2], [1, 1], [0, 3]] },
    { name: 'Path uphill', words: 'Climb step by step and stop on the highest note.', rule: [[0, 1], [1, 1], [2, 1], [3, 1], [4, 4]] },
    { name: 'Coming home', words: 'Wander away and come back to the first note.', rule: [[0, 2], [2, 1], [3, 1], [1, 2], [0, 2]] },
    { name: 'Half asleep', words: 'Two notes, a breath, the same two notes again.', rule: [[2, 1], [1, 2], [-1, 1], [2, 1], [1, 3]] },
    { name: 'Open door', words: 'One long note, then a small turn after it.', rule: [[0, 4], [1, 1], [2, 1], [1, 2]] },
    { name: 'Far shore', words: 'Leap up at once, then come down gently.', rule: [[0, 1], [4, 3], [3, 1], [2, 3]] },
    { name: 'Morning frost', words: 'Short, short, long, at the top of your reach.', rule: [[3, 1], [4, 1], [3, 2], [-1, 1], [2, 3]] },
    { name: 'Last ferry', words: 'Rock between two neighbours, then settle on the lower.', rule: [[2, 1], [3, 1], [2, 1], [3, 1], [2, 4]] },
    { name: 'Small hours', words: 'Very few notes. Leave silence between them.', rule: [[1, 2], [-1, 2], [3, 2], [-1, 1], [0, 1]] },
    { name: 'Garden gate', words: 'Up one, down two, and rest where it feels like home.', rule: [[2, 2], [3, 1], [1, 1], [0, 4]] },
    { name: 'After the storm', words: 'Fall quickly, then rise slowly back.', rule: [[4, 1], [2, 1], [0, 2], [1, 2], [2, 2]] },
  ],
}

const stepsOf = (lock: ScaleLock): readonly number[] => SCALES.find((entry) => entry.id === lock.scale)?.steps ?? SCALES[0].steps

const pitchClass = (note: number) => ((note % 12) + 12) % 12

/** The notes of the scale on the keys shown, low to high. */
export function scaleOnKeys(lock: ScaleLock): number[] {
  const steps = stepsOf(lock)
  const notes: number[] = []
  for (let note = PROMPT_LOW; note <= PROMPT_HIGH; note += 1) {
    if (steps.includes(pitchClass(note - lock.root))) notes.push(note)
  }
  return notes
}

/** The notes of the chord on `degree` of the key (every other note of the scale from there) on the keys shown, low to high. */
export function chordOnKeys(lock: ScaleLock, degree: number): number[] {
  const steps = stepsOf(lock)
  const size = steps.length
  const classes = [0, 2, 4].map((up) => pitchClass(lock.root + steps[(((degree + up) % size) + size) % size]!))
  return scaleOnKeys(lock).filter((note) => classes.includes(pitchClass(note)))
}

/** A prompt as it is shown: which shape, in which key and on which chord, and its notes. */
export interface Prompt {
  kind: PromptKind
  /** Which of the kind's shapes. */
  index: number
  name: string
  words: string
  notes: PromptNote[]
  beats: number
}

const pick = (from: readonly number[], index: number): number => from[((index % from.length) + from.length) % from.length]!

/**
 * The prompt of a shape in a key, on the chord on `degree` (0 is the key's
 * own chord). The same shape, key and chord always give the same notes.
 */
export function makePrompt(kind: PromptKind, index: number, lock: ScaleLock, degree: number): Prompt {
  const shapes = PROMPT_SHAPES[kind]
  const at = ((index % shapes.length) + shapes.length) % shapes.length
  const shape = shapes[at]!
  const chord = chordOnKeys(lock, degree)
  const stepBeats = PROMPT_BEATS / STEPS
  const notes: PromptNote[] = []
  if (kind === 'chord') {
    const taken = new Set<number>()
    for (const [tones, step] of shape.rule) {
      for (const tone of tones as readonly number[]) {
        const note = pick(chord, tone)
        // A chord with fewer notes on the keys than the shape asks for has each note once.
        if (taken.has(note)) continue
        taken.add(note)
        notes.push({ note, atBeat: step * stepBeats, beats: (STEPS - step) * stepBeats })
      }
    }
  } else {
    // A phrase walks the scale from the chord's lowest note up.
    const scale = scaleOnKeys(lock)
    const ladder = kind === 'pattern' ? chord : scale.slice(Math.max(0, scale.indexOf(chord[0] ?? scale[0]!)))
    let step = 0
    for (const [tone, steps] of shape.rule) {
      if ((tone as number) >= 0) {
        notes.push({ note: pick(ladder, tone as number), atBeat: step * stepBeats, beats: steps * stepBeats })
      }
      step += steps
    }
  }
  return { kind, index: at, name: shape.name, words: shape.words, notes, beats: PROMPT_BEATS }
}

/** Another shape of the kind than the one shown, drawn by lot. */
export function anotherShape(kind: PromptKind, index: number, random: () => number = Math.random): number {
  const count = PROMPT_SHAPES[kind].length
  if (count < 2) return 0
  const step = 1 + Math.min(count - 2, Math.floor(random() * (count - 1)))
  return (index + step) % count
}

/** The shape of a kind by its name, whatever its case; -1 when there is none. */
export function shapeNamed(kind: PromptKind, name: string): number {
  const wanted = name.trim().toLowerCase()
  return PROMPT_SHAPES[kind].findIndex((shape) => shape.name.toLowerCase() === wanted)
}

// --- The stave ---------------------------------------------------------------------

/** Where a note stands on a stave: how many lines and spaces above the bass stave's bottom line (G2), and its sign. */
export interface StaveNote {
  /** 0 is the bottom line, 1 the space over it, 8 the top line (A3); 10 is middle C on its own short line. */
  step: number
  /** '♯' or '♭' where the note has one, as the page spells its notes. */
  sign: '' | '♯' | '♭'
}

const LETTERS = ['C', 'D', 'E', 'F', 'G', 'A', 'B']
/** G2: the bottom line of the bass stave, as letters counted from C0. */
const BOTTOM_LINE = 2 * 7 + 4

/** A note on the bass stave, spelled as the page spells its notes (C♯, E♭, F♯, A♭, B♭). */
export function staveNote(note: number): StaveNote {
  const name = NOTE_NAMES[pitchClass(note)]!
  const octave = Math.floor(note / 12) - 1
  return {
    step: octave * 7 + LETTERS.indexOf(name[0]!) - BOTTOM_LINE,
    sign: name.includes('♯') ? '♯' : name.includes('♭') ? '♭' : '',
  }
}
