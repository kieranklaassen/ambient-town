// The desk a mix is on.
//
// The engine has seven mixing desks, each one device that knows its place: a
// channel, a group or the sum. A mix is on a desk when each of its channels
// ends in a strip of it and the master begins with its sum (`deskOperations`
// in live-mix, which says how they are laid). This file says which channels
// that is in this app, and what follows when a channel comes or goes.
//
// The document is the whole of the truth: a strip that was laid goes by an id
// of its own (`deskDeviceId`), so whether the mix is on a desk, and which
// channels are off it, is read off the chains. Only the desk the mix was on
// before is kept beside them (`DESK_META`), to hold the two against each
// other.
//
// A seat is a channel a person sees in the mixer: the keys, the live input,
// every sound that has strokes and each merged channel, and the master. The
// bus all painted sound runs through is no channel of the mix, and neither is
// the track of a sound that plays through another's: put on the desk as well
// they would send the same sound through it twice and three times.

import {
  DESKS,
  MASTER_OWNER,
  allDevices,
  apply as applyOperation,
  deskDeviceId,
  deskOperations,
  isDesk,
  type Clip,
  type DeskId,
  type JsonObject,
  type JsonValue,
  type Operation,
  type ParamSpec,
  type ParamTarget,
  type Score,
  type ScoreDevice,
} from '@kieranklaassen/live-mix'
import { STOCK_WASM_DEVICES } from '@kieranklaassen/live-mix/dsp'

import { INPUT_TRACK, SYNTH_TRACK, brushSampleId, brushTracksOf, channelSampleId, soundStripOwner } from './arrangement-score'
import { isLaidDesk, laidDesk } from './desk-strip'
import { ownKey } from './own-key'

export type { DeskId }

/** Where the document keeps the desk the mix was on before the one it is on. */
export const DESK_META = 'desk'

/** What `amount` is on a desk nobody has turned: the desk as it was built. */
export const DESK_AMOUNT_DEFAULT = 1
/** As far as `amount` goes: twice what the desk does. At 0 the desk adds nothing. */
export const DESK_AMOUNT_MAX = 2

/** The one plain word for what each desk does to a mix, and a line that says it whole. */
const SAID: Readonly<Record<DeskId, { word: string; line: string }>> = {
  'iron-desk': { word: 'Weight', line: 'Thick and heavy: the lows bloom in iron, and the middle steps forward.' },
  'valve-desk': { word: 'Bloom', line: 'Soft and glowing: what is loud sinks a little, turns fuller, and comes back slowly.' },
  'punch-desk': { word: 'Front', line: 'Quick and close: the front of every sound jumps out and its body thickens.' },
  'glue-desk': { word: 'Together', line: 'One thing out of many: the loud moments lean on each other and the mix moves as one.' },
  'broadcast-desk': { word: 'Clear', line: 'Open and plain: a little weight under the mix, and nothing in its way.' },
  'cassette-desk': { word: 'Worn', line: 'Small and used: tape that wavers a little, with its edges rubbed off.' },
  'club-mixer': { word: 'Loud', line: 'Warm and pushed: the lows swell as the mix leans on it.' },
}

/** The word a desk goes by beside its name; none for one this app has no word for. */
export function deskWord(desk: string): string {
  return isDesk(desk) ? (SAID[desk]?.word ?? '') : ''
}

/** What a desk does to a mix, in one line. */
export function deskLine(desk: string): string {
  return isDesk(desk) ? (SAID[desk]?.line ?? '') : ''
}

interface DeskDevice {
  readonly id: string
  readonly name: string
  readonly params: Readonly<Record<string, ParamSpec>>
}

/** What a build has of the desks: a test hands in fewer or more. */
export type DeskDevices = readonly DeskDevice[]

/**
 * The desks this build of the engine can play, in the engine's own order. The
 * engine names a desk before it has the device, and one it has only the name
 * of is left out: it is offered nowhere.
 */
export function desksHere(devices: DeskDevices = STOCK_WASM_DEVICES): readonly DeskId[] {
  return DESKS.filter((desk) => devices.some((device) => device.id === desk))
}

/** A desk's name as the engine has it, and its id in words where this build lacks it. */
export function deskName(desk: string, devices: DeskDevices = STOCK_WASM_DEVICES): string {
  const device = devices.find((candidate) => candidate.id === desk)
  if (device) return device.name
  const words = desk.split(/[-_\s]+/).filter((word) => word.length > 0)
  return words.map((word) => word[0].toUpperCase() + word.slice(1)).join(' ')
}

function specOf(desk: string, param: string, devices: DeskDevices): ParamSpec | null {
  const params = devices.find((device) => device.id === desk)?.params
  return params && ownKey(params, param) ? params[param] : null
}

function clamped(value: number, min: number, max: number): number {
  return Math.min(max, Math.max(min, value))
}

export function clampDeskAmount(amount: number): number {
  return Number.isFinite(amount) ? clamped(amount, 0, DESK_AMOUNT_MAX) : DESK_AMOUNT_DEFAULT
}

/** Hiss from none (0) to all a desk has (1). */
export function clampDeskHiss(hiss: number): number {
  return Number.isFinite(hiss) ? clamped(hiss, 0, 1) : 0
}

/**
 * What the two knobs a mix has for its desk are on the desk's own devices.
 * The hiss is a place between a desk's least and its most: one desk counts it
 * from 0 to 1 and another in dB. What a desk has no knob for is left out.
 */
export function deskParams(
  desk: string,
  { amount, hiss }: { amount?: number; hiss?: number },
  devices: DeskDevices = STOCK_WASM_DEVICES,
): Record<string, number> {
  const params: Record<string, number> = {}
  const amounts = specOf(desk, 'amount', devices)
  if (amounts && amount !== undefined) params.amount = clamped(clampDeskAmount(amount), amounts.min, amounts.max)
  const hisses = specOf(desk, 'hiss', devices)
  if (hisses && hiss !== undefined) params.hiss = hisses.min + clampDeskHiss(hiss) * (hisses.max - hisses.min)
  return params
}

function valuesOf(device: ScoreDevice | null, devices: DeskDevices): { amount: number; hiss: number } {
  if (!device) return { amount: DESK_AMOUNT_DEFAULT, hiss: 0 }
  const hisses = specOf(device.deviceId, 'hiss', devices)
  const span = hisses ? hisses.max - hisses.min : 0
  return {
    amount: clampDeskAmount(device.params.amount ?? specOf(device.deviceId, 'amount', devices)?.default ?? DESK_AMOUNT_DEFAULT),
    hiss: hisses && span > 0 ? clampDeskHiss(((device.params.hiss ?? hisses.default) - hisses.min) / span) : 0,
  }
}

// Seats -------------------------------------------------------------------------------

/** Somewhere in the mix a desk has a strip or its sum. */
export interface DeskSeat {
  owner: string
  /** The strip or the sum laid there; null where there is none. */
  laid: ScoreDevice | null
}

/** True for the clip of a stroke that aged away: it waits in the document for the next edit (`stroke-age.ts`). */
function isGone(clip: Clip): boolean {
  return record(clip.meta?.paint)?.gone === true
}

/** The channels of the mix, the keys and the live input first, the master last. */
export function deskSeats(score: Score): DeskSeat[] {
  const owners = new Set<string>()
  for (const track of score.tracks) if (track.id === SYNTH_TRACK || track.id === INPUT_TRACK) owners.add(track.id)
  for (const { sampleId, track } of brushTracksOf(score)) {
    if (track.clips.some((clip) => !isGone(clip))) owners.add(soundStripOwner(score, sampleId))
  }
  owners.add(MASTER_OWNER)
  return [...owners].map((owner) => ({ owner, laid: laidDesk(score, owner) }))
}

/** The document as the engine is shown it to lay a desk: the channels of the mix and no other track or bus. */
function seated(score: Score, seats: readonly DeskSeat[]): Score {
  const owners = new Set(seats.map((seat) => seat.owner))
  return {
    ...score,
    tracks: score.tracks.filter((track) => owners.has(track.id)),
    groups: score.groups.filter((group) => owners.has(group.id)),
  }
}

// The desk of the mix -----------------------------------------------------------------

/** Whether a mix is on a desk at all: asked at every edit, and answered without going through the channels. */
export function isOnDesk(score: Score): boolean {
  return speaksFor(score) !== null
}

/** What the page and the agent are told of the desk a mix is on. */
export interface MixDesk {
  /** The desk, by the id of its device; null for a mix on none. It can be one this build does not have. */
  desk: string | null
  /** False for a desk this build does not have: the piece keeps it, and the sound passes through. */
  here: boolean
  amount: number
  /** From none (0) to all the desk has (1). */
  hiss: number
  /** The channels that were taken off the desk, by the owner of the strip; the master where its sum was. */
  off: string[]
  /** How many channels of the mix have a strip of it. */
  strips: number
  /** The desk to hold this one against: the one the mix was on before; null in it for none. Undefined where there was no other. */
  last?: string | null
}

/** Every strip and sum that is laid, wherever: on a channel that has left the mix too. */
function everyLaid(score: Score): ScoreDevice[] {
  return allDevices(score).flatMap(({ device, slot }) => (slot === 'insert' && isLaidDesk(device) ? [device] : []))
}

/** The device that says what the mix is on: the sum, and without one the last strip. */
function speaksFor(score: Score): ScoreDevice | null {
  const laid = everyLaid(score)
  return laidDesk(score, MASTER_OWNER) ?? laid[laid.length - 1] ?? null
}

export function mixDeskOf(score: Score, devices: DeskDevices = STOCK_WASM_DEVICES): MixDesk {
  const speaks = speaksFor(score)
  const last = lastDeskOf(score)
  const before = last && last.desk !== (speaks?.deviceId ?? null) ? { last: last.desk } : {}
  if (!speaks) return { desk: null, here: true, amount: DESK_AMOUNT_DEFAULT, hiss: 0, off: [], strips: 0, ...before }
  const seats = deskSeats(score)
  return {
    desk: speaks.deviceId,
    here: devices.some((device) => device.id === speaks.deviceId),
    ...valuesOf(speaks, devices),
    off: seats.flatMap(({ owner, laid }) => (laid ? [] : [owner])),
    strips: seats.filter(({ owner, laid }) => laid !== null && owner !== MASTER_OWNER).length,
    ...before,
  }
}

// Laying ------------------------------------------------------------------------------

/** What a strip was set to by hand, to put it back as it was. */
interface KeptStrip {
  params: Record<string, number>
  bypass?: true
}

/** The desk the mix was on before: enough to put it back as it stood. */
export interface LastDesk {
  /** Null for a mix that was on none. */
  desk: string | null
  strips: Record<string, KeptStrip>
  off: string[]
}

function record(value: JsonValue | undefined): JsonObject | null {
  return typeof value === 'object' && value !== null && !Array.isArray(value) ? value : null
}

/** The desk before, as the document keeps it; null where there was none, or where it is not in a shape this build reads. */
export function lastDeskOf(score: Score): LastDesk | null {
  const last = record(record(score.meta?.[DESK_META])?.last)
  if (!last || !(last.desk === null || typeof last.desk === 'string')) return null
  const strips: Record<string, KeptStrip> = {}
  for (const [owner, value] of Object.entries(record(last.strips) ?? {})) {
    const strip = record(value)
    if (!strip) continue
    const params = Object.entries(record(strip.params) ?? {}).filter(
      (entry): entry is [string, number] => typeof entry[1] === 'number' && Number.isFinite(entry[1]),
    )
    strips[owner] = { params: Object.fromEntries(params), ...(strip.bypass === true ? { bypass: true } : {}) }
  }
  const off = Array.isArray(last.off) ? last.off.filter((owner): owner is string => typeof owner === 'string') : []
  return { desk: last.desk, strips, off }
}

/** The desk the mix is on as `LastDesk` keeps it, each strip with its number: it comes back with the small faults it had. */
function standing(score: Score): LastDesk {
  const speaks = speaksFor(score)
  if (!speaks) return { desk: null, strips: {}, off: [] }
  const strips: Record<string, KeptStrip> = {}
  const off: string[] = []
  for (const { owner, laid } of deskSeats(score)) {
    if (!laid) {
      off.push(owner)
      continue
    }
    const { place: _place, ...params } = laid.params
    strips[owner] = { params, ...(laid.bypass ? { bypass: true } : {}) }
  }
  return { desk: speaks.deviceId, strips, off }
}

function keepLast(score: Score, last: LastDesk): Operation {
  const entry = record(score.meta?.[DESK_META]) ?? {}
  return { type: 'score.setMeta', patch: { [DESK_META]: { ...entry, last: last as unknown as JsonObject } } }
}

/** The strips of a desk that would be laid, each as `as` has it for its channel. Null leaves a channel off the desk. */
function layOps(
  score: Score,
  desk: DeskId,
  params: Record<string, number>,
  as: (owner: string) => KeptStrip | null | undefined,
): Operation[] {
  const seats = deskSeats(score)
  return deskOperations(seated(score, seats), { desk, params }).flatMap((op): Operation[] => {
    // A strip a person carried to another place in its chain stays there.
    if (op.type !== 'device.add' && op.type !== 'device.replace') return op.type === 'device.move' ? [] : [op]
    const owner = seats.find((seat) => deskDeviceId(seat.owner) === op.device.id)?.owner ?? ''
    const kept = as(owner)
    if (kept === null) return op.type === 'device.replace' ? [{ type: 'device.remove', id: op.id }] : []
    if (!kept) return [op]
    const { place } = op.device.params
    return [{ ...op, device: { ...op.device, params: { ...op.device.params, ...kept.params, place }, bypass: kept.bypass === true } }]
  })
}

/** Takes away the strips on what is no channel of the mix. */
function strayOps(score: Score): Operation[] {
  const seats = new Set(deskSeats(score).map(({ owner }) => deskDeviceId(owner)))
  return everyLaid(score).flatMap((device) => (seats.has(device.id) ? [] : [{ type: 'device.remove' as const, id: device.id }]))
}

/**
 * What it takes to put a mix on a desk, or on none. How much of the desk and
 * its hiss go along to the next one unless they are given, and so does what
 * is off the desk and what is bypassed; what was set by hand on one strip is
 * the desk's it was set on, and is kept with it for the way back. Nothing for
 * the desk the mix is on, unless a value is given.
 */
export function deskOps(
  score: Score,
  desk: DeskId | null,
  values: { amount?: number; hiss?: number } = {},
  devices: DeskDevices = STOCK_WASM_DEVICES,
): Operation[] {
  const now = mixDeskOf(score, devices)
  if (desk === now.desk) return desk === null ? [] : deskValueOps(score, values, devices)
  const was = standing(score)
  const ops: Operation[] = []
  if (desk === null) {
    ops.push(...deskOperations(score, null))
  } else {
    const off = new Set(was.off)
    const params = deskParams(desk, { amount: values.amount ?? now.amount, hiss: values.hiss ?? now.hiss }, devices)
    ops.push(
      ...strayOps(score),
      ...layOps(score, desk, params, (owner) =>
        off.has(owner) ? null : was.strips[owner]?.bypass ? { params: {}, bypass: true } : undefined,
      ),
    )
  }
  return ops.length === 0 ? [] : [...ops, keepLast(score, was)]
}

/** What it takes to turn how much of the desk there is, or its hiss, on every strip and the sum alike. */
export function deskValueOps(
  score: Score,
  values: { amount?: number; hiss?: number },
  devices: DeskDevices = STOCK_WASM_DEVICES,
): Operation[] {
  return everyLaid(score).flatMap((device): Operation[] => {
    const changed = Object.entries(deskParams(device.deviceId, values, devices)).filter(
      ([name, value]) => (device.params[name] ?? specOf(device.deviceId, name, devices)?.default) !== value,
    )
    return changed.length > 0 ? [{ type: 'device.setParams', device: device.id, params: Object.fromEntries(changed) }] : []
  })
}

/**
 * What it takes to go back to the desk the mix was on before, as it stood
 * there, with this one kept to come back to. A channel that has come since is
 * put on it like the rest. Nothing where there was no other, or where it is
 * one this build cannot play.
 */
export function compareOps(score: Score, devices: DeskDevices = STOCK_WASM_DEVICES): Operation[] {
  const last = lastDeskOf(score)
  const was = standing(score)
  if (!last || last.desk === was.desk) return []
  if (last.desk === null) return [...deskOperations(score, null), keepLast(score, was)]
  const { desk } = last
  if (!isDesk(desk) || !devices.some((device) => device.id === desk)) return []
  const off = new Set(last.off)
  // A channel nobody set anything on by hand has what the sum has.
  const { amount, hiss } = valuesOf(
    { id: '', deviceId: desk, params: last.strips[MASTER_OWNER]?.params ?? {}, bypass: false },
    devices,
  )
  const ops = layOps(score, desk, deskParams(desk, { amount, hiss }, devices), (owner) =>
    off.has(owner) ? null : last.strips[owner],
  )
  return [...strayOps(score), ...ops, keepLast(score, was)]
}

/** What it takes to put channels that are off the desk back on it: every one of them, or the ones named. */
export function putBackOps(
  score: Score,
  owners?: readonly string[],
  devices: DeskDevices = STOCK_WASM_DEVICES,
): Operation[] {
  const { desk, amount, hiss, off } = mixDeskOf(score, devices)
  if (desk === null || !isDesk(desk) || !devices.some((device) => device.id === desk)) return []
  const back = new Set(off.filter((owner) => owners === undefined || owners.includes(owner)))
  if (back.size === 0) return []
  return addsOnly(layOps(score, desk, deskParams(desk, { amount, hiss }, devices), (owner) => (back.has(owner) ? undefined : null)))
}

function addsOnly(ops: readonly Operation[]): Operation[] {
  return ops.filter((op) => op.type === 'device.add')
}

/** What it takes to take one channel off the desk, or the desk's sum off the master. */
export function takeOffOps(score: Score, owner: string): Operation[] {
  const laid = laidDesk(score, owner)
  return laid ? [{ type: 'device.remove', id: laid.id }] : []
}

// Channels that come and go -----------------------------------------------------------

function applied(score: Score, ops: readonly Operation[]): Score {
  return ops.length === 0 ? score : applyOperation(score, { type: 'batch', ops: [...ops] })
}

/**
 * What an edit of the piece owes the desk its mix is on: a strip for each
 * channel it brings into the mix, and none left where a channel has gone. The
 * strips go in the same step as the edit, so one undo takes back both.
 *
 * A channel that comes out of another, as two that are merged and one that is
 * split off do, has what that one had on its strip, with the lanes and the
 * routes that moved it, and is off the desk where that one was. Every other
 * comes on the desk as the mix is on it. Nothing in a mix that is on none.
 * `before` and `after` are the piece on either side of the edit.
 */
export function followDeskOps(before: Score, after: Score, devices: DeskDevices = STOCK_WASM_DEVICES): Operation[] {
  const { desk, amount, hiss } = mixDeskOf(before, devices)
  if (desk === null) return []
  const had = new Map(deskSeats(before).map((seat) => [seat.owner, seat.laid]))
  // What the edit itself did to a strip that was there, such as taking a channel off the desk, stands.
  const came = deskSeats(after).filter(({ owner, laid }) => laid === null && !had.has(owner))
  const gone = strayOps(after)
  if (came.length === 0 && gone.length === 0) return []

  const from = new Map<string, ScoreDevice | null>()
  for (const { owner } of came) {
    const sampleId = channelSampleId(owner) ?? brushSampleId(owner)
    if (sampleId === null) continue
    const source = soundStripOwner(before, sampleId)
    const laid = had.get(source)
    if (laid !== undefined) from.set(owner, laid)
  }
  if (!isDesk(desk) || !devices.some((device) => device.id === desk)) return gone

  const cameOwners = new Set(came.map(({ owner }) => owner))
  const numbered = new Set<string>()
  const adds = addsOnly(
    layOps(applied(after, gone), desk, deskParams(desk, { amount, hiss }, devices), (owner) => {
      if (!cameOwners.has(owner)) return null
      const source = from.get(owner)
      if (source === undefined) return undefined
      if (source === null || source.deviceId !== desk) return source === null ? null : undefined
      const { strip, ...params } = source.params
      // The number goes along where the strip leaves its channel; one that stays keeps it, and the new one gets its own.
      const leaves = everyLaid(after).every((device) => device.id !== source.id) || gone.some((op) => op.type === 'device.remove' && op.id === source.id)
      const first = !numbered.has(source.id)
      numbered.add(source.id)
      return { params: leaves && first && strip !== undefined ? { ...params, strip } : params, ...(source.bypass ? { bypass: true } : {}) }
    }),
  )
  return [...gone, ...adds, ...movedAutomation(before, from, adds)]
}

/** The lanes and the routes of a strip whose channel plays through another now, on the strip that took its place. */
function movedAutomation(before: Score, from: ReadonlyMap<string, ScoreDevice | null>, adds: readonly Operation[]): Operation[] {
  const laid = new Set(adds.flatMap((op) => (op.type === 'device.add' ? [op.device.id] : [])))
  const taken = new Set<string>()
  return [...from].flatMap(([owner, source]): Operation[] => {
    const id = deskDeviceId(owner)
    // A strip two channels came out of moves with the first of them.
    if (!source || !laid.has(id) || taken.has(source.id)) return []
    taken.add(source.id)
    const names = (target: ParamTarget) => target.kind === 'device' && target.device === source.id
    const moved = <T extends { target: ParamTarget }>(it: T): T => ({ ...it, target: { ...it.target, device: id } as ParamTarget })
    return [
      ...before.lanes.filter((lane) => names(lane.target)).map((lane): Operation => ({ type: 'lane.add', lane: moved(lane) })),
      ...before.routes.filter((route) => names(route.target)).map((route): Operation => ({ type: 'route.add', route: moved(route) })),
    ]
  })
}

/**
 * What gives back their channels to strips that go by another's name: a build
 * from before the desks gives the sounds of a piece it takes in new numbers
 * (`renumberSounds`), and the strips it did not know keep the old ones. A
 * strip whose channel has one of its own, or has left the mix, goes.
 */
export function renamedStripOps(score: Score): Operation[] {
  return allDevices(score).flatMap(({ owner, slot, index, device }): Operation[] => {
    const id = deskDeviceId(owner)
    if (slot !== 'insert' || !isLaidDesk(device) || device.id === id) return []
    const remove: Operation = { type: 'device.remove', id: device.id }
    if (laidDesk(score, owner) || !deskSeats(score).some((seat) => seat.owner === owner)) return [remove]
    return [remove, { type: 'device.add', owner, device: { ...device, id }, index }]
  })
}

/**
 * What puts a mix right whose strips are not all of the desk it is on: two
 * stations changed the desk and brought in a channel at the same moment.
 * Nothing for a mix that is on one desk, or on none.
 */
export function evenDeskOps(score: Score, devices: DeskDevices = STOCK_WASM_DEVICES): Operation[] {
  const { desk, amount, hiss } = mixDeskOf(score, devices)
  const gone = strayOps(score)
  if (desk === null || !isDesk(desk) || !devices.some((device) => device.id === desk)) return gone
  if (everyLaid(score).every((device) => device.deviceId === desk)) return gone
  const seats = new Map(deskSeats(score).map((seat) => [seat.owner, seat.laid]))
  const other = layOps(score, desk, deskParams(desk, { amount, hiss }, devices), (owner) => (seats.get(owner) ? undefined : null))
  return [...gone, ...other.filter((op) => op.type === 'device.replace')]
}

export { isLaidDesk, laidDesk }
