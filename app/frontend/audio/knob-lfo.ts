// An LFO on one knob of an effect. In the arrangement it is nothing new: a
// modulator (`lfo` or seeded `random`) and a route from it onto the device's
// parameter, which a score has always carried. So a piece with LFOs is a
// piece any build opens: this one hands the route to the effect's worklet,
// which works the value out on the audio thread; one from before plays the
// same route through the engine's matrix, in steps.
//
// Each knob has a modulator of its own (one LFO a knob, any number of knobs):
// the shape and the rate are the modulator's, how far it swings is the
// route's depth, and a ramp that falls is a saw with its depth turned over.
// A knob's LFO is found by what it is routed to, never by its id: the app
// gives a device a new id when its channel is merged or split, and carries
// the routes over.
//
// Pure: reads a score and gives operations. No React, no engine.

import {
  isModulatedDevice,
  type Device,
  type Operation,
  type Score,
  type ScoreModRoute,
  type ScoreModulator,
} from '@kieranklaassen/live-mix'

import { MASTER_LIMITER } from './arrangement-score'
import { ownKey } from './own-key'

/** The shapes an LFO on a knob can take, in the order the panel shows them. */
export const KNOB_LFO_SHAPES = ['sine', 'triangle', 'rampUp', 'rampDown', 'square', 'steps', 'drift'] as const

export type KnobLfoShape = (typeof KNOB_LFO_SHAPES)[number]

export const KNOB_LFO_SHAPE_NAMES: Readonly<Record<KnobLfoShape, string>> = {
  sine: 'Sine',
  triangle: 'Triangle',
  rampUp: 'Ramp up',
  rampDown: 'Ramp down',
  square: 'Square',
  steps: 'Steps',
  drift: 'Drift',
}

/** What each shape does to the knob, for the info view and the agent. */
export const KNOB_LFO_SHAPE_INFO: Readonly<Record<KnobLfoShape, string>> = {
  sine: 'Swings smoothly up and down around where the knob is set.',
  triangle: 'Goes up and down in straight lines, turning at each end.',
  rampUp: 'Rises steadily, then drops back and rises again.',
  rampDown: 'Falls steadily, then jumps back up and falls again.',
  square: 'Switches between the high end and the low end, half a cycle each.',
  steps: 'Jumps to a new random place once a cycle and holds it.',
  drift: 'Wanders between random places, gliding from each to the next.',
}

export interface KnobLfo {
  shape: KnobLfoShape
  /** Cycles a second, on the clock: not tied to the tempo. */
  rateHz: number
  /** How far the value swings each way from where the knob is set, as a share of the knob's travel (0 to 1). */
  depth: number
}

/** A knob's LFO as the arrangement holds it. */
export interface PlacedKnobLfo extends KnobLfo {
  /** The arrangement's id of the effect. */
  device: string
  param: string
  modulator: string
  route: string
}

/** One cycle in 100 seconds to 20 a second. */
export const KNOB_LFO_RATE = { min: 0.01, max: 20 } as const

/** A slow, shallow sine: something is heard to move, and nothing is thrown about. */
export const KNOB_LFO_DEFAULT: KnobLfo = { shape: 'sine', rateHz: 0.25, depth: 0.15 }

/** The ids this module gives its modulators and routes. */
const ID = /^knob-lfo-(\d+)$/

function clamp(value: number, min: number, max: number): number {
  return Math.min(max, Math.max(min, value))
}

/** The setting as it is kept: inside its ranges, whatever was asked. */
export function fitKnobLfo(lfo: KnobLfo): KnobLfo {
  return {
    shape: lfo.shape,
    rateHz: clamp(Number.isFinite(lfo.rateHz) ? lfo.rateHz : KNOB_LFO_DEFAULT.rateHz, KNOB_LFO_RATE.min, KNOB_LFO_RATE.max),
    depth: clamp(Number.isFinite(lfo.depth) ? lfo.depth : KNOB_LFO_DEFAULT.depth, 0, 1),
  }
}

function onKnob(route: ScoreModRoute, device: string, param: string): boolean {
  return route.target.kind === 'device' && route.target.device === device && route.target.param === param
}

/** What a modulator and its route are as a knob's LFO, or null when they are something else (a macro, a phase from outside). */
function read(modulator: ScoreModulator, route: ScoreModRoute): KnobLfo | null {
  const depth = Math.abs(route.depth)
  if (modulator.kind === 'random') {
    return { shape: modulator.smooth ? 'drift' : 'steps', rateHz: modulator.rateHz, depth }
  }
  if (modulator.kind !== 'lfo') return null
  const shape: KnobLfoShape =
    modulator.shape === 'saw' ? (route.depth < 0 ? 'rampDown' : 'rampUp') : modulator.shape
  // A modulator made elsewhere may swing less than fully: what is heard is the two together.
  return { shape, rateHz: modulator.rateHz, depth: depth * modulator.depth }
}

function placed(score: Score, route: ScoreModRoute): PlacedKnobLfo | null {
  if (route.target.kind !== 'device') return null
  const modulator = score.modulators.find((candidate) => candidate.id === route.source)
  const lfo = modulator ? read(modulator, route) : null
  if (!modulator || !lfo) return null
  return { ...lfo, device: route.target.device, param: route.target.param, modulator: modulator.id, route: route.id }
}

/** The LFO on one knob of an effect, or null when it has none. */
export function knobLfoOf(score: Score, device: string, param: string): PlacedKnobLfo | null {
  for (const route of score.routes) {
    if (!onKnob(route, device, param)) continue
    const found = placed(score, route)
    if (found) return found
  }
  return null
}

/** Every knob LFO of the arrangement, or of one effect: one a knob, in the order they were added. */
export function knobLfos(score: Score, device?: string): PlacedKnobLfo[] {
  const found = new Map<string, PlacedKnobLfo>()
  for (const route of score.routes) {
    if (route.target.kind !== 'device') continue
    if (device !== undefined && route.target.device !== device) continue
    const key = `${route.target.device}\u0000${route.target.param}`
    if (found.has(key)) continue
    const lfo = placed(score, route)
    if (lfo) found.set(key, lfo)
  }
  return [...found.values()]
}

/** A modulator for a shape; `seed` only matters to the two random ones. */
function modulatorFor(id: string, lfo: KnobLfo, seed: number): ScoreModulator {
  if (lfo.shape === 'steps' || lfo.shape === 'drift') {
    return { id, kind: 'random', rateHz: lfo.rateHz, seed, smooth: lfo.shape === 'drift' }
  }
  const shape = lfo.shape === 'rampUp' || lfo.shape === 'rampDown' ? 'saw' : lfo.shape
  return { id, kind: 'lfo', rateHz: lfo.rateHz, shape, depth: 1, phase: 0 }
}

/** The route's depth for a setting: a falling ramp is a saw turned over. */
function routeDepth(lfo: KnobLfo): number {
  return lfo.shape === 'rampDown' ? -lfo.depth : lfo.depth
}

/** The lowest number no modulator and no route of the score is named by yet. */
function freeNumber(score: Score, spared: ReadonlySet<string>): number {
  const taken = new Set<number>()
  for (const { id } of [...score.modulators, ...score.routes]) {
    const match = ID.exec(id)
    if (match && !spared.has(id)) taken.add(Number(match[1]))
  }
  let number = 1
  while (taken.has(number)) number += 1
  return number
}

/**
 * The modulators of knob LFOs that move nothing any more: their effect was
 * taken out, which takes its routes with it and leaves the modulator. They
 * go with the next LFO that is added, in the same undo step, so a piece does
 * not gather them. Undo is in order, so the step that took the effect out is
 * only undone after this one, which puts them back first.
 */
function strays(score: Score): string[] {
  const routed = new Set(score.routes.map((route) => route.source))
  return score.modulators.filter(({ id }) => ID.test(id) && !routed.has(id)).map(({ id }) => id)
}

/**
 * The operation that gives a knob an LFO, or changes the one it has: what
 * `patch` leaves out stays (the defaults, for a new one). Null when nothing
 * would change. A change of the rate, or of the depth, is one plain
 * operation, so a drag of either folds into one undo step.
 */
export function setKnobLfoOp(
  score: Score,
  device: string,
  param: string,
  patch: Partial<KnobLfo> = {},
): Operation | null {
  const present = knobLfoOf(score, device, param)
  const next = fitKnobLfo({ ...(present ?? KNOB_LFO_DEFAULT), ...patch })
  const target = { kind: 'device' as const, device, param }

  if (!present) {
    const gone = strays(score)
    const number = freeNumber(score, new Set(gone))
    const id = `knob-lfo-${number}`
    return {
      type: 'batch',
      label: 'Add LFO',
      ops: [
        ...gone.map((stray): Operation => ({ type: 'modulator.remove', id: stray })),
        { type: 'modulator.add', modulator: modulatorFor(id, next, number) },
        { type: 'route.add', route: { id, source: id, target, depth: routeDepth(next), polarity: 'bipolar' } },
      ],
    }
  }

  const modulator = score.modulators.find((candidate) => candidate.id === present.modulator)
  const route = score.routes.find((candidate) => candidate.id === present.route)
  if (!modulator || !route) return null
  const shared = score.routes.some((other) => other.source === modulator.id && other.id !== route.id)
  const wanted = modulatorFor(modulator.id, next, modulator.kind === 'random' ? modulator.seed : freeNumber(score, new Set()))
  const depth = routeDepth(next)

  // Another kind of source (a wave for noise, or back), or a source other
  // knobs ride too: this knob gets a modulator of its own, in one step.
  if (wanted.kind !== modulator.kind || shared) {
    const id = shared ? `knob-lfo-${freeNumber(score, new Set())}` : modulator.id
    return {
      type: 'batch',
      label: 'Change LFO',
      ops: [
        shared ? { type: 'route.remove', id: route.id } : { type: 'modulator.remove', id: modulator.id },
        { type: 'modulator.add', modulator: { ...wanted, id } },
        { type: 'route.add', route: { id: shared ? id : route.id, source: id, target, depth, polarity: 'bipolar' } },
      ],
    }
  }

  const ops: Operation[] = []
  if (wanted.kind === 'lfo' && modulator.kind === 'lfo') {
    const changed: { rateHz?: number; shape?: typeof wanted.shape; depth?: number } = {}
    if (wanted.rateHz !== modulator.rateHz) changed.rateHz = wanted.rateHz
    if (wanted.shape !== modulator.shape) changed.shape = wanted.shape
    // The depth is the route's: a modulator made elsewhere that swings less is opened up.
    if (modulator.depth !== 1) changed.depth = 1
    if (Object.keys(changed).length > 0) ops.push({ type: 'modulator.update', id: modulator.id, patch: changed })
  } else if (wanted.kind === 'random' && modulator.kind === 'random') {
    const changed: { rateHz?: number; smooth?: boolean } = {}
    if (wanted.rateHz !== modulator.rateHz) changed.rateHz = wanted.rateHz
    if (wanted.smooth !== modulator.smooth) changed.smooth = wanted.smooth
    if (Object.keys(changed).length > 0) ops.push({ type: 'modulator.update', id: modulator.id, patch: changed })
  }
  if (depth !== route.depth || route.polarity !== 'bipolar') {
    ops.push({ type: 'route.update', id: route.id, depth, polarity: 'bipolar' })
  }
  if (ops.length === 0) return null
  return ops.length === 1 ? ops[0] : { type: 'batch', label: 'Change LFO', ops }
}

/** The operation that takes a knob's LFO off, leaving the knob where it is set. Null when it has none. */
export function removeKnobLfoOp(score: Score, device: string, param: string): Operation | null {
  const present = knobLfoOf(score, device, param)
  if (!present) return null
  const shared = score.routes.some((other) => other.source === present.modulator && other.id !== present.route)
  // A modulator takes its routes with it; one that other knobs ride stays for them.
  return shared ? { type: 'route.remove', id: present.route } : { type: 'modulator.remove', id: present.modulator }
}

/**
 * Why a knob cannot take an LFO, in words for the person, or null when it
 * can. The value is worked out on the audio thread by the effect's own
 * worklet, so that it is smooth and is in an export; an effect that is not
 * one of the app's own (a plug-in, the plain filter, EQ, compressor and
 * delay) has no such worklet yet. The limiter is held too: a file gets it
 * in one pass over the finished render, with its knobs where they are set.
 */
export function knobLfoBlock(device: Device | undefined, scored: boolean, param: string): string | null {
  if (!device || !ownKey(device.params, param)) return 'There is no such knob.'
  if (!scored) return 'This effect is not kept with the piece, so nothing can be routed to it.'
  if (!isModulatedDevice(device)) {
    return 'This effect cannot take an LFO yet: its knobs are not moved on the audio thread, so an export would not carry it.'
  }
  // Last on the master with its Auto gain on, an export runs it over the finished file (`wholeFileLimiter`), where no clock moves a knob.
  if (device.id === MASTER_LIMITER) {
    return 'The limiter takes no LFO: an export runs it over the finished file, where nothing would move its knobs.'
  }
  return null
}

/** A rate as it is shown: seconds a cycle while it is slower than once a second, cycles a second above. */
export function formatKnobLfoRate(rateHz: number): string {
  if (rateHz < 1) {
    const seconds = 1 / rateHz
    return `${seconds >= 10 ? seconds.toFixed(0) : seconds.toFixed(1)} s`
  }
  return `${rateHz >= 10 ? rateHz.toFixed(1) : rateHz.toFixed(2)} Hz`
}

/**
 * A rate as a person types it, in hertz: `8 s` and `250 ms` are how long a
 * cycle takes, `2 Hz` how many there are in a second. A bare figure is of the
 * kind that stands there, which `shown` says. NaN when it is no rate.
 */
export function readKnobLfoRate(text: string, shown: number): number {
  const typed = /^\s*(\d*[.,]?\d+)\s*(hz|ms|s)?\s*$/i.exec(text)
  if (!typed) return NaN
  const figure = Number(typed[1].replace(',', '.'))
  const unit = typed[2]?.toLowerCase() ?? (shown < 1 ? 's' : 'hz')
  if (!(figure > 0)) return NaN
  return unit === 'hz' ? figure : (unit === 'ms' ? 1000 : 1) / figure
}

/** A depth as it is shown: the share of the knob's travel, each way. */
export function formatKnobLfoDepth(depth: number): string {
  return `±${Math.round(depth * 100)}%`
}

/** An LFO in a line, for a list and for the info view: "Sine, 4.0 s, ±15%". */
export function describeKnobLfo(lfo: KnobLfo): string {
  return `${KNOB_LFO_SHAPE_NAMES[lfo.shape]}, ${formatKnobLfoRate(lfo.rateHz)}, ${formatKnobLfoDepth(lfo.depth)}`
}
