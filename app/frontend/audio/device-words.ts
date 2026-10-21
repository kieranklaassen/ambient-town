// What else a device is asked for by, beside its name and description. The
// devices that beat between the ears, pulse at a rate, colour noise and pace
// a breath say only what is heard: no device or preset of theirs is named for
// a band of brainwaves or a state of mind, so a search for "theta",
// "brainwave" or "sleep" found none of them. These words are never shown. The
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

const WORDS: Readonly<Record<string, readonly string[]>> = {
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

/** The devices that have words of their own. */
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
