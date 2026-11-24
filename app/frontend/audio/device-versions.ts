// A setting is a number, and what the number means is the device's to say.
// Twice the library changed what one means without changing its name
// (live-mix #156), and both devices went to version 2:
//
//   compressor  The browser's compressor adds a gain of its own behind its
//               curve, the more the harder it is set (3.66 dB as it comes).
//               At version 1 that was on top of Make-up; from 2 the device
//               takes it off again, and Make-up is all the gain there is.
//   filter      The browser reads the Q of a low-pass and of a high-pass in
//               decibels. At version 1 the knob's number went to it as it
//               stood; from 2 the knob is a plain ratio for every shape
//               (0.707 a cut with no peak) and the device turns it into
//               decibels for those two.
//
// So a compressor or a cut saved at version 1 would open quieter, or with
// another peak at its corner, though no number in it had changed. What is
// here rewrites those numbers once, as the thing comes in, so that it sounds
// as it did:
//
//   Make-up  what it was, and what the node was adding at this threshold,
//            knee and ratio (`compressorNodeMakeupDb`)
//   Q        ten to the power of a twentieth of what it was: the ratio whose
//            decibels are the old number
//
// Whether a thing is from before cannot be read off its numbers, so each
// kind of thing says which version its numbers are written for. A piece says
// it in its `meta` (`DEVICE_VERSIONS_META`), a made sound, preset or chain in
// an entry of its own beside its devices (`deviceVersions`), and a preset of
// one effect in the `deviceVersion` it always had. One that says nothing is
// from before, and is carried over. All three are kept by a build that does
// not know them, so nothing is carried over twice.
//
// Not everything can be carried. The parametric EQ's two cuts and the delay's
// damping lost the same peak, and no setting of theirs brings it back: they
// stand up to 3.7 dB lower at their corner than they did. A Make-up that
// would have to go over the knob's 24 dB stops there, and that compressor is
// quieter by the rest (`CarriedShort`). A lane written on the Q or the
// Make-up has its points moved with it, and the line between two points
// keeps its shape as it is written: on a cut's Q that is not the line it was
// (a straight leg ran straight in decibels, and now runs straight in the
// ratio). A lane on a threshold, a knee or a ratio is left, and the Make-up
// holds what the node added at the device's own three settings: old and new
// part where such a lane moves away from them. So do they where a lane turns
// a filter between a cut and another shape, and where a modulator swings a
// cut's Q. The app writes none of those; a piece from elsewhere can hold one.

import {
  COMPRESSOR_DESCRIPTOR,
  FILTER_DESCRIPTOR,
  clampParam,
  compressorNodeMakeupDb,
  filterTypeAt,
  isCutFilter,
  type DeviceDescriptor,
  type JsonObject,
  type PatchDevice,
  type PatchMaker,
  type Score,
  type ScoreDevice,
  type ScoreLane,
  type ScoreStrip,
} from '@kieranklaassen/live-mix'

import { currentDeviceId } from './device-ids'
import { ownKey } from './own-key'

/**
 * The entry of a piece's `meta` that says which version of a device its
 * numbers are written for: `{ compressor: 2, filter: 2 }`. A device it does
 * not name is at version 1, and a piece without the entry is from before
 * there was more than one.
 */
export const DEVICE_VERSIONS_META = 'deviceVersions'

/** The devices whose numbers have meant something else, each with the version its numbers mean what they mean today from. */
export const DEVICE_VERSIONS: Readonly<Record<string, number>> = {
  [COMPRESSOR_DESCRIPTOR.id]: 2,
  [FILTER_DESCRIPTOR.id]: 2,
}

/**
 * The Make-up each of the compressor's presets had at version 1, under the
 * name it still goes by. The library raised each by what the node was adding
 * under it, so the name sounds as it did; a compressor that is on one with a
 * threshold, knee or ratio of its own was getting another amount, and is
 * worked out from these.
 */
const EARLIER_COMPRESSOR_MAKEUP: Readonly<Record<string, number>> = {
  Gentle: 2,
  Voice: 4,
  Glue: 1,
  Limit: 0,
}

/** A Make-up is kept to a hundredth of a dB, as the library keeps its presets'. */
const MAKEUP_PLACES = 2
/** A Q is kept to four places: under a thousandth of a dB at its corner. */
const Q_PLACES = 4

/** A device as anything that keeps one holds it: a piece's, a patch's. */
type Settings = Pick<PatchDevice, 'deviceId' | 'preset' | 'params'>

/** What became of a Make-up that could not be carried whole. */
export interface CarriedShort {
  /** How much quieter the compressor is than it was, in dB. */
  shortDb: number
}

function rounded(value: number, places: number): number {
  const scale = 10 ** places
  return Math.round(value * scale) / scale
}

/** The settings a device's preset names, by the names of today; none for no preset, or one the device does not have. */
function presetOf(descriptor: DeviceDescriptor, preset: string | undefined): Readonly<Record<string, number>> {
  const presets = (descriptor.presets ?? {}) as Record<string, Readonly<Record<string, number>>>
  return preset !== undefined && ownKey(presets, preset) ? presets[preset] : {}
}

/** One setting of a device as it stands: its own, else its preset's, else the device's. */
function settingOf(descriptor: DeviceDescriptor, device: Settings, name: string): number {
  const own = device.params ?? {}
  if (ownKey(own, name)) return own[name]
  const named = presetOf(descriptor, device.preset)
  return ownKey(named, name) ? named[name] : descriptor.params[name].default
}

interface CarriedMakeup {
  makeupDb: number
  /** What the node was adding under this threshold, knee and ratio. */
  addedDb: number
  /** How far short of as loud as before the top of the knob leaves it. */
  shortDb: number
  /** True when the compressor says that Make-up already: it is on a preset as the preset is today, with none of its own. */
  said: boolean
}

/**
 * The Make-up a compressor saved at version 1 needs to be as loud as it was.
 * Each setting is read as the device played it: held inside its knob, where
 * what is stored may lie outside it.
 */
function carriedMakeup(device: Settings): CarriedMakeup {
  const descriptor = COMPRESSOR_DESCRIPTOR as DeviceDescriptor
  const spec = descriptor.params.makeupDb
  const own = device.params ?? {}
  const written = ownKey(own, 'makeupDb')
  const preset = device.preset
  const earlier = clampParam(
    spec,
    written
      ? own.makeupDb
      : preset !== undefined && ownKey(EARLIER_COMPRESSOR_MAKEUP, preset)
        ? EARLIER_COMPRESSOR_MAKEUP[preset]
        : spec.default,
  )
  const played = (name: string): number => clampParam(descriptor.params[name], settingOf(descriptor, device, name))
  const addedDb = compressorNodeMakeupDb(played('threshold'), played('knee'), played('ratio'))
  const makeupDb = rounded(clampParam(spec, earlier + addedDb), MAKEUP_PLACES)
  return {
    makeupDb,
    addedDb,
    shortDb: Math.max(0, rounded(earlier + addedDb - makeupDb, MAKEUP_PLACES)),
    said: !written && settingOf(descriptor, device, 'makeupDb') === makeupDb,
  }
}

/** The Q a version-1 number is at version 2, for a low-pass or a high-pass: the ratio whose decibels it was. */
export function carriedCutQ(q: number): number {
  const spec = FILTER_DESCRIPTOR.params.q
  return rounded(clampParam(spec, 10 ** (clampParam(spec, q) / 20)), Q_PLACES)
}

/** The Q a filter saved at version 1 needs to keep its corner; null for a shape whose Q always was a plain number. */
function carriedQ(device: Settings): number | null {
  const descriptor = FILTER_DESCRIPTOR as DeviceDescriptor
  if (!isCutFilter(filterTypeAt(settingOf(descriptor, device, 'type')))) return null
  return carriedCutQ(settingOf(descriptor, device, 'q'))
}

interface Carried {
  /** The settings to write on the device, over its own. */
  params: Record<string, number>
  /** What a lane on one of them is moved by, point for point. */
  lanes: Record<string, (value: number) => number>
  short?: CarriedShort
}

/**
 * What it takes for a device saved at `version` to sound as it did on the
 * device of today. Null for another device, one saved at the version of
 * today, and a filter of a shape whose Q means what it meant.
 */
function carry(device: Settings, version: number): Carried | null {
  const deviceId = currentDeviceId(device.deviceId)
  if (!ownKey(DEVICE_VERSIONS, deviceId) || version >= DEVICE_VERSIONS[deviceId]) return null
  if (deviceId === COMPRESSOR_DESCRIPTOR.id) {
    const makeup = carriedMakeup(device)
    const spec = COMPRESSOR_DESCRIPTOR.params.makeupDb
    return {
      params: makeup.said ? {} : { makeupDb: makeup.makeupDb },
      // Each point of a lane was under the same threshold, knee and ratio: the device's own.
      lanes: { makeupDb: (value) => rounded(clampParam(spec, clampParam(spec, value) + makeup.addedDb), MAKEUP_PLACES) },
      ...(makeup.shortDb > 0 ? { short: { shortDb: makeup.shortDb } } : {}),
    }
  }
  const q = carriedQ(device)
  return q === null ? null : { params: { q }, lanes: { q: carriedCutQ } }
}

/** A device with `params` written over its own; the same object when there are none to write. */
function withParams<D extends Settings>(device: D, params: Readonly<Record<string, number>>): D {
  return Object.keys(params).length === 0 ? device : { ...device, params: { ...device.params, ...params } }
}

/** The versions a record of them names, each a whole number of one or more; anything else is left out. */
function versionsFrom(value: unknown): Record<string, number> {
  const out: Record<string, number> = {}
  if (typeof value !== 'object' || value === null || Array.isArray(value)) return out
  for (const [deviceId, version] of Object.entries(value)) {
    if (typeof version === 'number' && Number.isInteger(version) && version >= 1) out[deviceId] = version
  }
  return out
}

/** The version of `deviceId` a thing's numbers are written for: 1 where it does not say. */
function versionIn(versions: Readonly<Record<string, number>>, deviceId: string): number {
  return ownKey(versions, deviceId) ? versions[deviceId] : 1
}

/** True when the versions are at least today's for every device that has had more than one. */
function upToDate(versions: Readonly<Record<string, number>>): boolean {
  return Object.entries(DEVICE_VERSIONS).every(([deviceId, version]) => versionIn(versions, deviceId) >= version)
}

/** What a thing says once it has been carried over: what it said, with today's versions in it. */
function broughtUp(versions: Readonly<Record<string, number>>): Record<string, number> {
  const out = { ...versions }
  for (const [deviceId, version] of Object.entries(DEVICE_VERSIONS)) {
    out[deviceId] = Math.max(version, versionIn(versions, deviceId))
  }
  return out
}

/** The versions a new thing is written for: today's. */
export function currentDeviceVersions(): Record<string, number> {
  return { ...DEVICE_VERSIONS }
}

/** The versions a piece's numbers are written for, as it says them. */
export function deviceVersionsOf(score: Score): Record<string, number> {
  return versionsFrom(score.meta?.[DEVICE_VERSIONS_META])
}

/** A compressor of a piece that could not be carried whole: which one, and by how much it is quieter. */
export interface ShortDevice extends CarriedShort {
  /** The device's instance id in the piece. */
  id: string
}

export interface CarriedScore {
  score: Score
  /** The compressors whose Make-up stopped at the top of the knob. */
  short: readonly ShortDevice[]
}

/**
 * A piece with its numbers written for the devices of today, and what could
 * not be carried. A piece saved before a device's numbers changed their
 * meaning has each such device, and each lane on it, rewritten so that it
 * sounds as it did, and says from then on which versions it is written for:
 * it is not rewritten again, here or by a build that does not know the entry
 * and saves it back. The same object for a piece that is up to date.
 */
export function carryScoreOver(score: Score): CarriedScore {
  const versions = deviceVersionsOf(score)
  if (upToDate(versions)) return { score, short: [] }
  const short: ShortDevice[] = []
  const lanes = new Map<string, Carried['lanes']>()
  const current = (device: ScoreDevice): ScoreDevice => {
    const carried = carry(device, versionIn(versions, currentDeviceId(device.deviceId)))
    if (!carried) return device
    lanes.set(device.id, carried.lanes)
    if (carried.short) short.push({ id: device.id, ...carried.short })
    return withParams(device, carried.params)
  }
  const inStrip = (strip: ScoreStrip): ScoreStrip => ({ ...strip, inserts: strip.inserts.map(current) })
  const out: Score = {
    ...score,
    master: { ...score.master, inserts: score.master.inserts.map(current) },
    tracks: score.tracks.map((track) =>
      track.kind === 'instrument'
        ? { ...track, strip: inStrip(track.strip), device: current(track.device) }
        : { ...track, strip: inStrip(track.strip) },
    ),
    groups: score.groups.map((group) => ({ ...group, strip: inStrip(group.strip) })),
    returns: score.returns.map((ret) => ({ ...ret, strip: inStrip(ret.strip), device: current(ret.device) })),
    meta: { ...score.meta, [DEVICE_VERSIONS_META]: broughtUp(versions) } as JsonObject,
  }
  out.lanes = score.lanes.map((lane): ScoreLane => {
    if (lane.target.kind !== 'device') return lane
    const moves = lanes.get(lane.target.device)
    // A setting of its own, not a name every object answers to ("valueOf"): a stored lane can name anything.
    if (!moves || !ownKey(moves, lane.target.param)) return lane
    const move = moves[lane.target.param]
    // With no point a lane holds its setting at the value it rests at: 0 where it says none.
    const rests = lane.defaultValue !== undefined || lane.breakpoints.length === 0
    return {
      ...lane,
      ...(rests ? { defaultValue: move(lane.defaultValue ?? 0) } : {}),
      breakpoints: lane.breakpoints.map((point) => ({ ...point, value: move(point.value) })),
    }
  })
  return { score: out, short }
}

/** `carryScoreOver`'s piece alone, for where what fell short is nobody's to say. */
export function withCurrentSettings(score: Score): Score {
  return carryScoreOver(score).score
}

/** A made sound, preset or chain as it is kept: a patch that says which versions its numbers are written for. */
export type VersionedPatch<T> = T & { deviceVersions?: Readonly<Record<string, number>> }

type PatchLike = { instrument?: PatchDevice; maker?: PatchMaker; effects: readonly PatchDevice[] }

/** True when a patch holds a device whose numbers have meant something else: only such a patch says anything. */
function holdsVersioned(patch: PatchLike): boolean {
  const devices = [...(patch.instrument ? [patch.instrument] : []), ...Object.values(patch.maker?.parts ?? {}), ...patch.effects]
  return devices.some((device) => ownKey(DEVICE_VERSIONS, currentDeviceId(device.deviceId)))
}

/**
 * A patch (or anything shaped like one) with its numbers written for the
 * devices of today, saying so from then on. One kept before a device's
 * numbers changed their meaning says nothing, and its devices are rewritten
 * so that it sounds as it did. The same object for one that is up to date,
 * and for one that holds no such device: it is the same recipe as it was,
 * wherever a copy of it is compared with it.
 */
export function withCurrentPatchSettings<T extends PatchLike>(patch: VersionedPatch<T>): VersionedPatch<T> {
  const versions = versionsFrom(patch.deviceVersions)
  if (upToDate(versions) || !holdsVersioned(patch)) return patch
  const current = <D extends PatchDevice>(device: D): D => {
    const carried = carry(device, versionIn(versions, currentDeviceId(device.deviceId)))
    return carried ? withParams(device, carried.params) : device
  }
  return {
    ...patch,
    ...(patch.instrument ? { instrument: current(patch.instrument) } : {}),
    ...(patch.maker?.parts
      ? { maker: { ...patch.maker, parts: Object.fromEntries(Object.entries(patch.maker.parts).map(([part, device]) => [part, current(device)])) } }
      : {}),
    effects: patch.effects.map(current),
    deviceVersions: broughtUp(versions),
  }
}

/**
 * A patch that is written for the devices of today, saying so: one made on
 * them, which says nothing yet. The same object for one that says it
 * already, and for one that holds no device it would say it of.
 */
export function stampedPatch<T extends PatchLike>(patch: VersionedPatch<T>): VersionedPatch<T> {
  const versions = versionsFrom(patch.deviceVersions)
  return upToDate(versions) || !holdsVersioned(patch) ? patch : { ...patch, deviceVersions: broughtUp(versions) }
}

/** A preset of one device with every knob written out, as a person saves one: the version says what its numbers mean. */
interface WholePreset {
  deviceId: string
  deviceVersion: number
  params: Readonly<Record<string, number>>
}

/**
 * A saved preset of one effect with its numbers written for the effect of
 * today, at today's version from then on. The same object for a preset of
 * another effect, or one saved at the version of today.
 */
export function withCurrentPresetSettings<T extends WholePreset>(preset: T): T {
  const deviceId = currentDeviceId(preset.deviceId)
  if (!ownKey(DEVICE_VERSIONS, deviceId) || preset.deviceVersion >= DEVICE_VERSIONS[deviceId]) return preset
  const carried = carry(preset, preset.deviceVersion)
  return {
    ...preset,
    deviceVersion: DEVICE_VERSIONS[deviceId],
    params: { ...preset.params, ...carried?.params },
  }
}
