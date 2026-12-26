// What else a device is asked for by, beside its name and description. Two
// kinds of device need it. The ones that beat between the ears, pulse at a
// rate, colour noise and pace a breath say only what is heard: no device or
// preset of theirs is named for a band of brainwaves or a state of mind, so a
// search for "theta", "brainwave" or "sleep" found none of them. And an
// instrument or a desk has a name of its own where a person types what the
// thing is: "mixer", "acid line", "bongo". These words are never shown. The
// pickers, the Presets and Chains lists and the agent's lists find a device by
// them, and a preset or chain by the words of the devices it holds. A typed
// word finds one only from its start ("brain" finds brainwave), where the
// rest of a row is searched anywhere in it: "rain" and "wave" are asked for
// on their own, and are not these words.
//
// No word here has "beat" in it: that word finds the drums
// (`families.ts`), and a search for it is held to them.

import type { Patch } from '@kieranklaassen/live-mix'

/** What a person asks for when they mean any device of the family. */
const FAMILY = [
  'brainwave',
  'brainwaves',
  'entrainment',
  'relax',
  'relaxing',
  'calm',
  'sleep',
  'focus',
  'meditation',
  'meditate',
]

/** The bands a rate is named by, for the devices that beat or pulse at one. */
const RATES = ['binaural', 'delta', 'theta', 'alpha', 'beta', 'gamma', 'hertz']

/** What a person types who wants a mix to run through the electronics of a mixer. */
const DESK = ['console', 'mixer', 'mixing', 'desk', 'channel', 'preamp', 'summing', 'saturation', 'analog', 'analogue']

/** What a person types who wants a synthesizer and has no name for it. */
const SYNTH = ['synthesizer', 'synth', 'analog', 'analogue']
/** The same, for one that plays one note at a time. */
const LINE = [...SYNTH, 'mono', 'monosynth', 'lead', 'solo', 'portamento']

/** The single drums a kit has, by the names they are asked for by. */
const KIT = ['kick', 'snare', 'hats', 'hihat', 'toms', 'machine']

const BEAT_AND_BREATH: Readonly<Record<string, readonly string[]>> = {
  binaural: [...FAMILY, ...RATES, 'headphones'],
  isochronic: [...FAMILY, ...RATES, 'isochronic', '40hz'],
  'coloured-noise': [...FAMILY, 'colored', 'white', 'pink', 'brown'],
  'breath-pacer': [...FAMILY, 'breathing', 'breathwork'],
  'still-point': [...FAMILY, 'binaural'],
  'twin-bars': [...FAMILY, ...RATES],
  'ear-shift': [...FAMILY, ...RATES, 'headphones'],
  'band-pulse': [...FAMILY, ...RATES, 'isochronic', '40hz'],
  'winding-down': [...FAMILY, ...RATES, 'isochronic'],
}

const WHAT_IT_IS: Readonly<Record<string, readonly string[]>> = {
  // Instruments.
  'acid-bass': [...LINE, 'line', 'squelch'],
  'bowed-string': ['cello', 'violin', 'fiddle'],
  'club-kit': [...KIT, 'electronic'],
  'drum-kit': KIT,
  'double-bass': ['contrabass', 'upright', 'cello', 'bow', 'bowed', 'strings', 'solo', 'pizzicato'],
  'ensemble-poly': [...SYNTH, 'strings', 'polysynth', 'poly', 'chorus', 'arpeggio', 'arpeggiator'],
  fingertip: ['glass', 'bow', 'bowed', 'breath', 'touch', 'fingers', 'mpe', 'lead', 'solo'],
  'glow-organ': ['tubes', 'valves', 'electric', 'home', 'parlour', 'keyboard'],
  'ladder-bass': LINE,
  ribbon: ['singing', 'slide', 'glide', 'whistle', 'siren', 'touch', 'fingers', 'mpe', ...LINE],
  'solo-cello': ['bow', 'violoncello', 'violin', 'viola', 'solo', 'pizzicato'],
  'solo-viola': ['bow', 'violin', 'cello', 'solo', 'pizzicato'],
  'solo-violin': ['bow', 'fiddle', 'viola', 'cello', 'solo', 'pizzicato'],
  'step-line': [...LINE, 'acid', 'squelch', 'sequencer', 'steps', 'arpeggio', 'arpeggiator'],
  'string-section': ['orchestra', 'orchestral', 'ensemble', 'violins', 'violas', 'cellos', 'basses', 'bow', 'pizzicato', 'staccato', 'spiccato', 'tremolo'],
  'struck-filters': [...KIT, 'drums', 'electronic', 'analog', 'analogue', 'bongos', 'congas', 'clave', 'woodblock', 'resonator'],
  'three-waves': [...LINE, 'oscillators'],
  'two-gates': [...SYNTH, 'bongos', 'congas', 'percussion', 'folding', 'wavefolder', 'sequencer', 'steps'],
  // Effects.
  'broadcast-desk': [...DESK, 'radio', 'limiter', 'transformer'],
  'cassette-desk': [...DESK, 'tape', 'lofi', 'lo-fi', 'multitrack'],
  'channel-strip': [...DESK, 'eq', 'equaliser', 'equalizer', 'compressor'],
  'club-mixer': [...DESK, 'isolator', 'filter', 'dj'],
  'glue-desk': [...DESK, 'bus', 'compressor'],
  'iron-desk': [...DESK, 'transformer', 'coils'],
  'punch-desk': [...DESK, 'transformer', 'drums'],
  'two-echoes': ['tape', 'dub', 'delay'],
  'valve-desk': [...DESK, 'tubes', 'warm'],
}

const WORDS: Readonly<Record<string, readonly string[]>> = { ...BEAT_AND_BREATH, ...WHAT_IT_IS }

/** The devices that beat, pulse or pace a breath: the family the bands of brainwaves are asked for by. */
export const BEAT_AND_BREATH_DEVICES: readonly string[] = Object.keys(BEAT_AND_BREATH)

/** Every device that has words of its own. */
export const DEVICES_WITH_WORDS: readonly string[] = Object.keys(WORDS)

/** The words a device is found by beside its name and description; none for most. */
export function deviceWords(deviceId: string): readonly string[] {
  return Object.prototype.hasOwnProperty.call(WORDS, deviceId) ? WORDS[deviceId] : []
}

/** A typed word, lower case, finds one of these words when it starts it. */
export function wordsAnswer(words: readonly string[], typed: string): boolean {
  return words.some((word) => word.startsWith(typed))
}

/** The words of every device named, once each. */
export function devicesWords(deviceIds: Iterable<string>): string[] {
  const words = new Set<string>()
  for (const id of deviceIds) for (const word of deviceWords(id)) words.add(word)
  return [...words]
}

/** The words a preset or chain is found by: those of its instrument and its effects. */
export function patchWords(patch: Pick<Patch, 'instrument' | 'effects'>): string[] {
  return devicesWords([...(patch.instrument ? [patch.instrument.deviceId] : []), ...patch.effects.map((effect) => effect.deviceId)])
}
