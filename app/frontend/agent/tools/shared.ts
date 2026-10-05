// What several tool groups need: finding the sound, patch or channel a call
// names, and saying no in words the caller can act on.

import type { DeviceDescriptor, JsonSchema } from '@kieranklaassen/live-mix'
import {
  FACTORY_CHAIN_CATEGORIES,
  FACTORY_PRESET_CATEGORIES,
  STOCK_WASM_DEVICES,
} from '@kieranklaassen/live-mix/dsp'
import { isNativeDeviceId } from '@kieranklaassen/live-mix/native'

import {
  CHAINS,
  PRESETS,
  SINE_DESCRIPTOR,
  describeFactoryDevice,
  type ChainPatch,
  type PresetPatch,
} from '@/audio/factory'
import { packChains, packPresets } from '@/audio/factory-packs'
import { factorySample, isVariantSampleId } from '@/audio/factory-sounds'
import type { EffectChannel, EffectHost, LiveEngine } from '@/audio/live-engine'
import { isMadeSampleId } from '@/audio/made-sounds'
import { describeStart, keyName, sizeWord, startSpace, type PieceStart } from '@/audio/piece-start'
import { isTakeSampleId } from '@/audio/takes'
import { LOOP_LENGTH_SEC, TEMPO_BPM, bpmLabel } from '@/audio/tempo'
import { vibeOf, vibeStrength, type VibeSetting } from '@/audio/vibes'
import { DEVICE_CHANNELS, type ActiveSound } from '@/pages/live/device-strip'

import type { AgentHost, SoundEntry } from '../host'
import { boolean, choice, fail, integer, object, round, string } from '../tool'

/**
 * Refuses a time past the end of the loop. A tool's schema can only hold the
 * longest the loop ever is (at the slowest tempo); how long it is now depends
 * on the tempo, so that is checked when the tool runs.
 */
export function withinLoop(name: string, sec: number | undefined): void {
  if (sec === undefined || Math.abs(sec) <= LOOP_LENGTH_SEC + 1e-9) return
  fail(
    `${name} ${sec} is past the end of the loop, which is ${round(LOOP_LENGTH_SEC, 2)} seconds at ${bpmLabel(TEMPO_BPM)} bpm.`,
  )
}

export const AUDIO_OFF =
  'The audio engine is not there yet: it starts by itself when the page opens. Call start_audio to wait for it, or to try again if it failed.'

export const AUDIO_HELD =
  'The browser is holding sound back until the person clicks or presses a key anywhere in Ambient Town. Everything works meanwhile, but nothing is heard: ask them to click once.'

export function needEngine(host: AgentHost): LiveEngine {
  return host.engine() ?? fail(AUDIO_OFF)
}

// The vibe ------------------------------------------------------------------------

/** The vibe as the paint toolbar shows it, with whether it is doing anything. */
export function describeVibe(setting: VibeSetting) {
  const vibe = vibeOf(setting.id)
  return {
    id: vibe.id,
    name: vibe.name,
    amount: setting.amount,
    // Clean at any amount, and any vibe at 0, is the piece as it is.
    heard: vibeStrength(setting) > 0,
    medium: vibe.medium?.medium ?? null,
  }
}

// The start ----------------------------------------------------------------------

/** What the piece started on, as the empty field says it; null for a plain start. */
export function describePieceStart(start: PieceStart | null) {
  if (!start) return null
  return {
    space: start.space,
    name: start.plugin?.name ?? startSpace(start.space)?.name ?? null,
    size: start.size,
    sizeWord: sizeWord(start.size),
    key: keyName(start.key),
    seed: start.seed,
    text: describeStart(start),
  }
}

// Sounds --------------------------------------------------------------------------

export const SOUND_ID = integer(
  'A sound id from list_sounds (factory sounds are 1000000000 and up, made sounds 2000000000 and up, recorded takes 3000000000 and up, library samples small positive numbers, local files negative).',
)

/** A sound the browser lists, or one the arrangement still names though its audio is gone. */
export function findSound(host: AgentHost, soundId: number): SoundEntry {
  const listed = host.state().sounds.find((sound) => sound.id === soundId)
  if (listed) return listed
  // A pack's sound that arrived this moment, before the page has listed it: it is a factory sound all the same, whether or not the piece already names it.
  // (A variant a stroke plays is not a sound of its own: it is laid by add_strokes, never asked for by id.)
  const packed = isVariantSampleId(soundId) ? undefined : factorySample(soundId)
  if (packed) {
    const { name, url, sound } = packed
    return { id: soundId, name, url, source: 'factory', kind: sound.kind, durationSec: sound.durationSec, description: sound.description, pack: sound.pack }
  }
  const known = host.arrangement.snapshot.sounds.find((sound) => sound.sampleId === soundId)
  if (known) {
    const source = isTakeSampleId(soundId) ? 'take' : isMadeSampleId(soundId) ? 'made' : known.local ? 'local' : 'library'
    return { id: soundId, name: known.name, url: known.url, source }
  }
  return fail(`There is no sound ${soundId}. Call list_sounds for the ids there are.`)
}

/**
 * Refuses when a sound a tool found has gone while the tool waited on it.
 * Reading a sound's length may load it, which takes a while for one that is
 * rendered or decoded then, and a sound that nothing holds yet can be deleted
 * in that wait: put on the field after it, a stroke would name a sound that
 * is not there. `left` is what was not done, as the refusal says it.
 */
export function stillThere(host: AgentHost, sound: SoundEntry, left: string): void {
  const there =
    host.state().sounds.some((listed) => listed.id === sound.id) ||
    Boolean(factorySample(sound.id)) ||
    host.arrangement.snapshot.sounds.some((known) => known.sampleId === sound.id)
  if (!there) fail(`"${sound.name}" was deleted or closed while it was read, so ${left}.`)
}

/**
 * Refuses when another piece has taken the field while a tool waited: New, a
 * session opened, or the engine's empty piece over one it cannot play. What
 * the tool worked out (a free row, a variant, a length) was for the piece
 * that left, and written now it would land in one that never asked for it.
 * `piece` is `host.arrangement.piece` as it was when the call was made;
 * `left` is what was not done, as the refusal says it.
 */
export function samePiece(host: AgentHost, piece: number, left: string): void {
  if (host.arrangement.piece !== piece) fail(`Another piece took the field while this was read, so ${left}.`)
}

/** The sound as the device strip's Sound channel names it. */
export function activeSoundOf(host: AgentHost, sound: SoundEntry): ActiveSound {
  return {
    sampleId: sound.id,
    name: sound.name,
    colour: host.state().brushColours.get(sound.id) ?? null,
  }
}

// Devices -------------------------------------------------------------------------

/** Every device the app ships: the library's, then the app's own sine. What a made sound's recipe can name. */
export const DEVICES: readonly DeviceDescriptor[] = [SINE_DESCRIPTOR, ...STOCK_WASM_DEVICES]

/**
 * Every device a channel can take. Once audio runs that is the engine's own
 * list, which in the desktop app also holds the VST3 and Audio Unit plug-ins
 * its host found. The engine's list has the sine core in it too: it is listed
 * once, first.
 */
export function listDevices(host: AgentHost): readonly DeviceDescriptor[] {
  const engine = host.engine()
  if (!engine) return DEVICES
  const listed = engine.engine.devices.list().filter((device) => device.id !== SINE_DESCRIPTOR.id)
  return [SINE_DESCRIPTOR, ...listed]
}

/** True for a VST3 or Audio Unit plug-in the desktop app's host found. */
export function isPlugin(descriptor: DeviceDescriptor): boolean {
  return isNativeDeviceId(descriptor.id)
}

/** True for a device that only runs on a channel: nothing an offline render of a made sound can use. */
export function isChannelOnly(descriptor: DeviceDescriptor): boolean {
  return describeFactoryDevice(descriptor.id) === undefined
}

/** How a channel's devices are looked up: the shipped ones, then whatever else the engine has. */
export function describeDevice(host: AgentHost): (deviceId: string) => DeviceDescriptor | undefined {
  return (deviceId) => describeFactoryDevice(deviceId) ?? host.engine()?.engine.devices.get(deviceId)
}

export function findDeviceDescriptor(host: AgentHost, deviceId: string): DeviceDescriptor {
  return (
    describeDevice(host)(deviceId) ??
    fail(`There is no device "${deviceId}". Call list_devices for the ids there are.`)
  )
}

export const PATCH_DEVICE: JsonSchema = object(
  {
    deviceId: string('A device id from list_devices, e.g. "tape-echo".'),
    preset: string("One of the device's own presets by name (see get_device); params overlay it."),
    params: {
      type: 'object',
      description:
        "Parameter values by name, in the parameter's own units and range (see get_device). Anything left out follows the preset, else the default.",
      additionalProperties: { type: 'number' },
    },
    bypass: boolean('Loaded switched off.'),
  },
  ['deviceId'],
)

// Channels ------------------------------------------------------------------------

export const CHANNEL = choice(
  'Which channel: "instrument" (what the keys, MIDI and chords play), "sound" (every stroke of one sound; needs soundId), "input" (the live input) or "master" (everything).',
  DEVICE_CHANNELS.map((channel) => channel.id),
)

export const CHANNEL_ARGUMENTS = {
  channel: CHANNEL,
  soundId: integer('For the "sound" channel: the sound whose strokes the effects are on.'),
}

export interface ChannelTarget {
  channel: EffectChannel
  sound: SoundEntry | null
  target: EffectHost
}

/**
 * Where a channel's effects are. A sound that has no track yet (nothing
 * painted with it so far) is given one first, as the device strip does when
 * its Sound channel shows a brush.
 */
export async function resolveChannel(
  host: AgentHost,
  args: { channel: EffectChannel; soundId?: number },
): Promise<ChannelTarget> {
  const engine = needEngine(host)
  // An undo, a redo or the person's own edit may still be on its way into the
  // graph, and an effect is found by its place there.
  await engine.whenRendered()
  if (args.channel !== 'sound') {
    return { channel: args.channel, sound: null, target: engine.effectHost(args.channel)! }
  }
  if (args.soundId == null) fail('The "sound" channel needs a soundId: which sound\'s strokes?')
  const sound = findSound(host, args.soundId)
  if (!engine.brushTrack(sound.id)) {
    host.ensureSound(sound.id, sound.name, sound.url)
    await engine.whenRendered()
  }
  const target =
    engine.effectHost('sound', sound.id) ??
    fail(`"${sound.name}" has no track yet. Add a stroke of it first.`)
  return { channel: 'sound', sound, target }
}

// Patches -------------------------------------------------------------------------

export type PatchType = 'preset' | 'chain'

export type PatchEntry =
  /** `pack` is the id of the pack a factory preset or chain belongs to; the bank's own have none. */
  | { patch: PresetPatch; type: 'preset'; made: boolean; pack?: string }
  | { patch: ChainPatch; type: 'chain'; made: boolean; pack?: string }

export function allPatches(host: AgentHost): PatchEntry[] {
  const { presets, chains } = host.made.snapshot
  return [
    ...presets.map((patch): PatchEntry => ({ patch, type: 'preset', made: true })),
    ...PRESETS.map((patch): PatchEntry => ({ patch, type: 'preset', made: false })),
    // The packs' presets, once fetched: the tool runner waits for them (run.ts).
    ...packPresets().map((patch): PatchEntry => ({ patch, type: 'preset', made: false, pack: patch.pack })),
    ...chains.map((patch): PatchEntry => ({ patch, type: 'chain', made: true })),
    ...CHAINS.map((patch): PatchEntry => ({ patch, type: 'chain', made: false })),
    // And the packs' chains, which the runner waits for as well.
    ...packChains().map((patch): PatchEntry => ({ patch, type: 'chain', made: false, pack: patch.pack })),
  ]
}

export function findPatch(host: AgentHost, patchId: string): PatchEntry {
  return (
    allPatches(host).find((entry) => entry.patch.id === patchId) ??
    fail(`There is no preset or chain "${patchId}". Call list_patches for the ids there are.`)
  )
}

/** Refuses a name that is only space: the row a list gives it would have nothing on it. */
export function needName(name: string): void {
  if (name.trim() === '') fail('A name of spaces alone would leave its row blank: give it a name.')
}

export const PRESET_CATEGORY_IDS = FACTORY_PRESET_CATEGORIES.map((category) => category.id)
export const CHAIN_CATEGORY_IDS = FACTORY_CHAIN_CATEGORIES.map((category) => category.id)
