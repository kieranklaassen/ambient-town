// The instruments with a clock of their own, against the piece's. A few play
// a row of steps or an arpeggio by themselves while a key is down, at so many
// beats a minute, and that number is a knob of theirs: the engine does not
// tell a device the tempo. So a line that ran at 84 beside a piece at 90 fell
// off its beats, and stayed there when the tempo moved.
//
// In a piece that is counted in beats the knob goes with the piece. An
// instrument is put under the keys, on a preset or on nothing, with its clock
// at the piece's tempo, or at as many times twice or half of it as lies
// nearest to what it came with, so a slow row stays slow. When the tempo
// moves, a clock that is with it moves in the same step. One turned to any
// other number by hand is the person's and is left alone. A piece in minutes
// and seconds has no beats to be with: there each keeps its own.
//
// The row itself starts with the first key that is held, so where it falls in
// the bar is the player's.
//
// Pure: a document and a table of devices in, operations out.

import type { DeviceDescriptor, Operation, ParamSpec, Score } from '@kieranklaassen/live-mix'

import { instrumentOf, tempoOf, timeOf } from './arrangement-score'

type Specs = Readonly<Record<string, ParamSpec>>
type Clocked = Pick<DeviceDescriptor, 'params' | 'presets'>
type Describe = (deviceId: string) => Clocked | undefined

/** The knob that is a device's clock, in beats a minute; undefined for nearly every device. */
export function clockParamOf(specs: Specs): string | undefined {
  return Object.keys(specs).find((key) => specs[key].unit?.toLowerCase() === 'bpm')
}

/** The knobs a preset is told by: all but the clock, which is the piece's to say and not the preset's. */
export function withoutClock(specs: Specs): Specs {
  const clock = clockParamOf(specs)
  if (clock === undefined) return specs
  const { [clock]: _clock, ...rest } = specs
  return rest
}

/** The piece's own tempo is taken where it is this near to a clock, in octaves, before twice or half of it is. */
const NEAR = 0.75
/** A clock is with a tempo when it is a whole number of octaves from it, give or take this much of one. */
const WITH = 0.005

/** `bpm`, or twice or half of it as often as brings it nearest to `own`, inside the knob's range. */
export function clockAt(bpm: number, own: number, spec: Pick<ParamSpec, 'min' | 'max'>): number {
  const apart = Math.log2(own / bpm)
  let clock = Math.abs(apart) <= NEAR ? bpm : bpm * 2 ** Math.round(apart)
  while (clock > spec.max && clock / 2 >= spec.min) clock /= 2
  while (clock < spec.min && clock * 2 <= spec.max) clock *= 2
  return clock >= spec.min && clock <= spec.max ? clock : own
}

/** Whether a clock is at the tempo, or at twice or half of it however often. */
export function clockIsWith(clock: number, bpm: number): boolean {
  const apart = Math.log2(clock / bpm)
  return Math.abs(apart - Math.round(apart)) <= WITH
}

/** What a clock stands at: as it is set, else as the preset has it, else as the device starts it. */
function ownClock(device: Clocked, clock: string, params: Readonly<Record<string, number>>, preset: string | undefined): number {
  const named = preset === undefined ? undefined : device.presets?.[preset]?.[clock]
  return params[clock] ?? (typeof named === 'number' ? named : device.params[clock].default)
}

/** `params` with the clock of the device at the piece's tempo; the same object where it has none, or the piece no beats. */
export function paramsWithClock<Params extends Readonly<Record<string, number>>>(
  score: Score,
  device: Clocked | undefined,
  params: Params,
  preset?: string,
): Params | Record<string, number> {
  const clock = device && clockParamOf(device.params)
  if (!device || clock === undefined || timeOf(score).by !== 'bpm') return params
  return { ...params, [clock]: clockAt(tempoOf(score), ownClock(device, clock, params, preset), device.params[clock]) }
}

/** What a change of tempo does to the clock of what the keys play: nothing, or one knob. */
export function clockOps(score: Score, bpm: number, describe: Describe): Operation[] {
  const instrument = instrumentOf(score)
  const device = instrument && describe(instrument.deviceId)
  const clock = device && clockParamOf(device.params)
  if (!instrument || !device || !clock) return []
  const from = tempoOf(score)
  const own = ownClock(device, clock, instrument.params, instrument.preset)
  if (from === bpm || !clockIsWith(own, from)) return []
  // As many octaves from the new tempo as it was from the old one.
  const next = clockAt(bpm, bpm * 2 ** Math.round(Math.log2(own / from)), device.params[clock])
  return next === own ? [] : [{ type: 'device.setParams', device: instrument.id, params: { [clock]: next } }]
}
