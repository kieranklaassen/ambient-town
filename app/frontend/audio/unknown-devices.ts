// What a piece names that this build does not have.
//
// A piece saved by a later build can put an instrument under the keys, an
// effect on a channel or a preset on a device that this build has never
// heard of, and an older piece can name one that has since left. This build
// cannot tell the two apart. The renderer refuses a document that names a
// device or a preset the registry lacks; taking them out of the document
// plays, and loses them: the next save writes the piece back without them,
// and the build that has them finds them gone.
//
// So they stay in the document as they came, and the registry is given what
// it takes to render them:
//
//   a device   a stand-in under its id, the way a hosted plug-in that is not
//              on this machine has one (`registerMissingNativeDevices`): an
//              instrument that plays nothing, an effect that passes its
//              sound through. It holds on to every setting, to its preset's
//              name and to its state. It goes by its name alone, and its
//              panel says that it is not in this build.
//   a preset   its name, beside the presets of the device that no list shows
//              (`retiredPresets`), with no settings of its own: the device
//              plays on its own defaults under whatever was turned on top,
//              and the document goes on naming the preset.
//
// A setting this build's device has no parameter for is the document's own
// to keep (`KEPT_META` in arrangement-score.ts).
//
// The registry is the page's one registry, so what is stood in for here is
// there for every engine made after it, an export's among them. A stand-in
// is in no picker (`unavailable`): it can be kept, and cannot be picked.
//
// What this cannot mend is a build that is already out: it does to a piece
// what it always did, until it is built again.

import {
  allDevices,
  MASTER_OWNER,
  hasPreset,
  type DeviceDescriptor,
  type DeviceRegistry,
  type ParamSpec,
  type PatchDevice,
  type PatchMaker,
  type Score,
} from '@kieranklaassen/live-mix'
import { MissingNativeDevice, isNativeDeviceId } from '@kieranklaassen/live-mix/native'

import {
  BUILT_IN_INSTRUMENT,
  INPUT_TRACK,
  SYNTH_TRACK,
  brushSampleId,
  channelSampleId,
  keptFor,
  keptParamsOf,
} from './arrangement-score'

/** `DeviceDescriptor.kind` of the stand-in for a device this build does not have. */
export const UNKNOWN_DEVICE_KIND = 'unknown'

/**
 * What is said of something this build lacks, once in each place it shows and
 * never in its name: the first words of its panel's line, and what stands
 * where the Instrument block names a preset when the piece keeps none for it.
 */
export const NOT_IN_THIS_BUILD = 'Not in this build'

/** Why a stand-in is silent, as the first sentence of its notice; the library says the rest (what it does meanwhile). */
const REASON = `${NOT_IN_THIS_BUILD}.`

const INSTRUMENT_INFO =
  'The piece was saved with an instrument this build does not have, most likely by a newer build. The keys play nothing here. It stays in the piece with every setting, so a save from here keeps it and a build that has it plays it again. Pick another instrument to play; Undo brings this one back.'
const EFFECT_INFO =
  'The piece was saved with an effect this build does not have, most likely by a newer build. The sound passes through it unchanged. It stays in the chain with every setting, so a save from here keeps it and a build that has it plays it again.'

/** What the info view says of the line that names what a piece holds that this build lacks (`unknownLine`). */
export const UNKNOWN_INFO =
  'The piece holds something this build does not have, most likely saved by a newer one. It is kept as it came, so a save from here loses nothing: an instrument plays nothing, an effect passes its sound through, a preset waits with its device, which plays on its own settings meanwhile. A build that has it plays it again.'

/** True for the stand-in of a device this build does not have, by its registry descriptor. */
export function isUnknownDevice(descriptor: Pick<DeviceDescriptor, 'kind'> | undefined): boolean {
  return descriptor?.kind === UNKNOWN_DEVICE_KIND
}

/**
 * The name a device goes by when its id is all this build has of it: the id
 * with its words set apart and capitalised (`wind-harp` is "Wind Harp").
 */
export function nameFromId(id: string): string {
  const words = id.split(/[-_\s]+/).filter((word) => word.length > 0)
  if (words.length === 0) return id
  return words.map((word) => word[0].toUpperCase() + word.slice(1)).join(' ')
}

/**
 * What this module added to one device of a registry: the table that is its
 * descriptor's `retiredPresets`, and which of its names were added here.
 * The table of a device of this build also holds the presets the device has
 * retired itself, which are not unknown: they load as they always did.
 */
interface AddedPresets {
  table: Record<string, Record<string, number>>
  names: Set<string>
}

const unknownPresets = new WeakMap<DeviceRegistry, Map<string, AddedPresets>>()

function presetsOf(registry: DeviceRegistry): Map<string, AddedPresets> {
  let added = unknownPresets.get(registry)
  if (!added) unknownPresets.set(registry, (added = new Map()))
  return added
}

function standIn(id: string, instrument: boolean, presets: Record<string, Record<string, number>>): DeviceDescriptor {
  return {
    id,
    // The name alone, wherever a name goes: that it is not here is said beside it.
    name: nameFromId(id),
    kind: UNKNOWN_DEVICE_KIND,
    category: instrument ? 'instrument' : 'other',
    // What the info view says of its panel, and what a list of devices says of it.
    description: instrument ? INSTRUMENT_INFO : EFFECT_INFO,
    version: 1,
    // Its table is with the build that has it: every setting it was saved with is kept as it is.
    params: {},
    dynamicParams: true,
    unavailable: true,
    retiredPresets: presets,
    create: (context, options) => new UnknownDevice(context, id, options.params, REASON, instrument),
  }
}

/**
 * A knob for any name asked of it, and none to list. The renderer binds a
 * lane, or an LFO a later build put on one of the device's knobs, to the
 * device's own parameter of that name, and stops the whole pass where there
 * is none: with this the binding is made, and what it writes goes nowhere.
 * The range is not the knob's, which only the build that has it knows.
 */
const ANY_PARAM: Readonly<Record<string, ParamSpec>> = new Proxy(
  {},
  {
    get: (_table, name) =>
      typeof name === 'string' ? { id: 0, name, min: 0, max: 1, default: 0, taper: 'linear', unit: '' } : undefined,
  },
)

/**
 * The library's stand-in for a plug-in that is not there, for one of the
 * app's own devices: whatever asks whether a device is a stand-in (an export,
 * the agent's tools, the rack) is told it is, and it words its own notice.
 */
class UnknownDevice extends MissingNativeDevice {
  override readonly params = ANY_PARAM
}

/**
 * Gives `registry` what it takes to render everything `score` names that it
 * lacks: a stand-in for each device, and the name of each preset. Call it
 * before the score is rendered, after the devices that are here have been
 * registered (and after `registerMissingNativeDevices`, which has the
 * plug-ins). Asking again changes nothing.
 */
export function standInForUnknown(score: Score, registry: DeviceRegistry): void {
  const added = presetsOf(registry)
  for (const { device, slot, owner } of allDevices(score)) {
    const id = device.deviceId
    // A hosted plug-in that is not here has the library's own stand-in, and the sine core is made by hand.
    if (!registry.get(id) && !isNativeDeviceId(id) && id !== BUILT_IN_INSTRUMENT) {
      const table: Record<string, Record<string, number>> = {}
      // The device of a track that plays notes is an instrument; a return's is an effect like an insert.
      const instrument = slot === 'device' && score.tracks.some((track) => track.id === owner)
      registry.register(standIn(id, instrument, table))
      added.set(id, { table, names: new Set() })
    }
    if (device.preset === undefined) continue
    const descriptor = registry.get(id)
    if (!descriptor || hasPreset(descriptor, device.preset)) continue
    let mine = added.get(descriptor.id)
    if (!mine || descriptor.retiredPresets !== mine.table) {
      // A device of this build (or one registered again since): its descriptor is left as it is, and a
      // copy with a table of its own takes its place, holding what the device retired and what was added here.
      const table = { ...(descriptor.retiredPresets as Record<string, Record<string, number>> | undefined) }
      mine = { table, names: new Set(mine?.names) }
      for (const name of mine.names) table[name] ??= {}
      registry.register({ ...descriptor, retiredPresets: table }, { replace: true })
      added.set(descriptor.id, mine)
    }
    mine.table[device.preset] = {}
    mine.names.add(device.preset)
  }
}

/** True when `preset` is one this build's device lacks, kept by its name alone (`standInForUnknown`). */
export function isUnknownPreset(registry: DeviceRegistry, deviceId: string, preset: string | undefined): boolean {
  if (preset === undefined) return false
  const descriptor = registry.get(deviceId)
  if (!descriptor || isUnknownDevice(descriptor)) return false
  return unknownPresets.get(registry)?.get(descriptor.id)?.names.has(preset) ?? false
}

/**
 * What a preset or a chain about to be loaded names that this build only
 * keeps and cannot pick (a stand-in, or a preset known by its name alone),
 * worded for a refusal; null when it names nothing of the kind. The registry
 * outlives the piece that brought a stand-in, and a load must not depend on
 * which pieces were opened before it.
 */
export function unknownInPatch(
  patch: { instrument?: PatchDevice; maker?: PatchMaker; effects: readonly PatchDevice[] },
  registry: DeviceRegistry,
): string | null {
  const voices = Object.values(patch.maker?.parts ?? {})
  const devices = [...(patch.instrument ? [patch.instrument] : []), ...voices, ...patch.effects]
  for (const device of devices) {
    const descriptor = registry.get(device.deviceId)
    if (isUnknownDevice(descriptor)) {
      const what = descriptor?.category === 'instrument' ? 'instrument' : 'effect'
      return `this build does not have the ${what} ${nameFromId(device.deviceId)}`
    }
    if (descriptor && isUnknownPreset(registry, device.deviceId, device.preset)) {
      return `this build does not have the preset ${device.preset} of ${descriptor.name}`
    }
  }
  return null
}

/** One thing a piece holds that this build does not have, and where it is. */
export type UnknownPart =
  /** A device this build lacks, standing where it was saved. */
  | { kind: 'instrument' | 'effect'; owner: string; device: string; deviceId: string; name: string }
  /** A preset this build's device lacks: the device is on its own defaults. */
  | { kind: 'preset'; owner: string; device: string; deviceId: string; name: string; preset: string }
  /** Settings this build's device has no parameter for, kept beside it. */
  | { kind: 'settings'; owner: string; device: string; deviceId: string; name: string; params: string[] }

/** What is said first: what is not heard at all, then what is heard without, then what only waits. */
const PART_ORDER: Record<UnknownPart['kind'], number> = { instrument: 0, effect: 1, preset: 2, settings: 3 }

/**
 * Everything `score` holds that this build does not have: its instruments
 * first, then its effects, its presets and its settings, each in the order
 * the document has its devices (the master's, then each track's). `owner`
 * is the strip the device is on (`SYNTH_TRACK`, a brush track, a merged
 * channel's bus, `MASTER_OWNER`), `device` its instance id, and `name` what
 * the device is called here. Empty for a piece this build has all of.
 */
export function unknownParts(score: Score, registry: DeviceRegistry): UnknownPart[] {
  const parts: UnknownPart[] = []
  const kept = keptParamsOf(score)
  for (const { device, slot, owner } of allDevices(score)) {
    const descriptor = registry.get(device.deviceId)
    const at = { owner, device: device.id, deviceId: device.deviceId }
    if (isUnknownDevice(descriptor) || (!descriptor && !isNativeDeviceId(device.deviceId))) {
      const instrument = descriptor ? descriptor.category === 'instrument' : slot === 'device'
      parts.push({ kind: instrument ? 'instrument' : 'effect', ...at, name: nameFromId(device.deviceId) })
      continue
    }
    if (!descriptor) continue
    if (isUnknownPreset(registry, device.deviceId, device.preset)) {
      parts.push({ kind: 'preset', ...at, name: descriptor.name, preset: device.preset! })
    }
    const held = keptFor(kept, device)
    if (held) parts.push({ kind: 'settings', ...at, name: descriptor.name, params: Object.keys(held.params) })
  }
  // A sort that keeps the document's order within a kind.
  return parts.sort((a, b) => PART_ORDER[a.kind] - PART_ORDER[b.kind])
}

/** What to call the thing a part is, for a line of text: "the instrument Flock", "the preset Dusk of Hall Reverb". */
export function unknownPartName(part: UnknownPart): string {
  switch (part.kind) {
    case 'instrument':
      return `the instrument ${part.name}`
    case 'effect':
      return `the effect ${part.name}`
    case 'preset':
      return `the preset ${part.preset} of ${part.name}`
    case 'settings':
      return `${part.params.length === 1 ? 'a setting' : `${part.params.length} settings`} of ${part.name}`
  }
}

/**
 * The channel of the device strip a part is on, as the strip and the agent's
 * tools name channels: the keys', the live input's, the master's, or a
 * sound's with the sound it is named after. Null for a strip the device
 * strip does not show.
 */
export function unknownPartChannel(
  part: UnknownPart,
): { channel: 'instrument' | 'input' | 'master' } | { channel: 'sound'; soundId: number } | null {
  if (part.owner === SYNTH_TRACK) return { channel: 'instrument' }
  if (part.owner === INPUT_TRACK) return { channel: 'input' }
  if (part.owner === MASTER_OWNER) return { channel: 'master' }
  const soundId = brushSampleId(part.owner) ?? channelSampleId(part.owner)
  return soundId === null ? null : { channel: 'sound', soundId }
}

/** How many parts a line names before it counts the rest. */
const NAMED_IN_A_LINE = 2

/**
 * One line for the instruments, effects and presets a piece holds that this
 * build does not have, or null for a piece it has all of: the first two by
 * name, the rest counted. A kept setting is not in it: this build cannot
 * tell a knob a later build added from one an earlier build had and dropped,
 * and a piece from before would carry the line for good. It is in the list
 * all the same (`unknownParts`), for whatever asks.
 */
export function unknownLine(parts: readonly UnknownPart[]): string | null {
  const said = parts.filter((part) => part.kind !== 'settings')
  if (said.length === 0) return null
  const named = said.slice(0, NAMED_IN_A_LINE).map(unknownPartName)
  const more = said.length - named.length
  const list = more > 0 ? `${named.join(', ')} and ${more} more` : named.join(' and ')
  return `This build does not have ${list}: ${said.length === 1 ? 'it is kept in the piece as it came' : 'they are kept in the piece as they came'}.`
}

/** A part by its own name alone, for where room is short: "Flock", "preset Dusk of Hall Reverb". */
function unknownPartShortName(part: UnknownPart): string {
  return part.kind === 'preset' ? `preset ${part.preset} of ${part.name}` : part.name
}

/**
 * The same line for where room is short (the status notes of a laptop's
 * window have under 150px): the names come first, so that what is cut is
 * the part that is the same for every piece. Null as `unknownLine` is.
 */
export function unknownShortLine(parts: readonly UnknownPart[]): string | null {
  const said = parts.filter((part) => part.kind !== 'settings')
  if (said.length === 0) return null
  const named = said.slice(0, NAMED_IN_A_LINE).map(unknownPartShortName)
  const more = said.length - named.length
  const list = more > 0 ? `${named.join(', ')} and ${more} more` : named.join(' and ')
  return `${list} ${said.length === 1 ? 'is' : 'are'} not in this build`
}

/** How many parts the info view names before it counts the rest. */
const NAMED_IN_THE_INFO = 6

/**
 * What the info view says of that line: every part by name (the line has
 * room for two, and for less in a narrow window), then what it means.
 */
export function unknownInfo(parts: readonly UnknownPart[]): string {
  const said = parts.filter((part) => part.kind !== 'settings')
  if (said.length === 0) return UNKNOWN_INFO
  const named = said.slice(0, NAMED_IN_THE_INFO).map(unknownPartName)
  const more = said.length - named.length
  const list = more > 0 ? `${named.join(', ')} and ${more} more` : named.length > 1 ? `${named.slice(0, -1).join(', ')} and ${named[named.length - 1]}` : named[0]
  return `This build does not have ${list}. ${UNKNOWN_INFO}`
}
