// Add a filter, in Sing: the quick way to what a vowel is for. A low-pass on
// the Keys, closed to a dark sound with a little edge, whose frequency is
// given to the vowel: O is dark, and opening to A opens the filter. After it
// the filter is an effect like any other, and its knob one the voice moves.
//
// Boundary rule (plan KTD-8 / R16): no Inertia, pages, or server state here.

import { findDevice, type ControlTarget, type PatchDevice } from '@kieranklaassen/live-mix'

import type { LiveEngine } from './live-engine'

/** The filter as it is added: a low-pass at 400 Hz with a little resonance. */
export const VOWEL_FILTER: PatchDevice = { deviceId: 'filter', params: { type: 0, frequency: 400, q: 2 } }
/** How far the vowel opens it, as a share of its knob's travel: about 5 kHz. */
export const VOWEL_FILTER_OPEN = 0.8
/** Where its knob stands as it is added, as a share of its travel, for when the surface cannot be asked. */
export const VOWEL_FILTER_CLOSED = 0.43
/** What its knob is called where the voice's knobs are listed. */
export const VOWEL_FILTER_LABEL = 'Filter Frequency'

/**
 * The frequency of a filter on the Keys among these knobs, if one is there:
 * Add a filter was pressed before, and a second filter after the first would
 * only close further.
 */
export function vowelFilterAmong(engine: LiveEngine, targets: readonly ControlTarget[]): ControlTarget | null {
  const onKeys = new Set(engine.synth.strip.inserts.map((device) => engine.renderer.deviceIdFor(device)))
  for (const target of targets) {
    if (target.kind !== 'device' || target.param !== 'frequency' || !onKeys.has(target.device)) continue
    if (findDevice(engine.arbiter.score, target.device)?.device.deviceId === VOWEL_FILTER.deviceId) return target
  }
  return null
}

/** Why Add a filter was not done, as it is said. */
export const VOWEL_FILTER_REFUSALS = {
  silent: 'Audio has not started yet: click anywhere on the page once, then add the filter.',
  there: 'Your vowel already moves a filter on the Keys: a second one after it would only close further. Set its range beside it, or take it off first.',
  busy: 'The filter is being added.',
  failed: 'The filter could not be added to the Keys.',
} as const

/**
 * Adds the filter after the effects of the Keys and answers its frequency as
 * the surface names it; null when it could not be added. `add` is how an
 * effect is added to the Keys where this is called from: one edit of the
 * piece, and one undo step.
 */
export async function addVowelFilter(
  engine: LiveEngine,
  add: (effect: PatchDevice) => Promise<boolean> = (effect) => engine.addEffect('instrument', effect),
): Promise<ControlTarget | null> {
  const ids = () =>
    engine.synth.strip.inserts.map((device) => engine.renderer.deviceIdFor(device)).filter((id) => id !== undefined)
  const before = new Set(ids())
  if (!(await add(VOWEL_FILTER))) return null
  const id = ids().find((one) => !before.has(one))
  return id ? { kind: 'device', device: id, param: 'frequency' } : null
}
