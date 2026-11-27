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
import { factorySample, isVariantSampleId, type VaryAmounts } from '@/audio/factory-sounds'
import { isWayTakeSampleId } from '@/audio/way-takes'
import type { EffectChannel, EffectHost, LiveEngine } from '@/audio/live-engine'
import { braceLengthSec, type LoopBrace } from '@/audio/loop-brace'
import { isMadeSampleId } from '@/audio/made-sounds'
import { describeStart, keyName, sizeWord, startSpace, type PieceStart } from '@/audio/piece-start'
import { isTakeSampleId } from '@/audio/takes'
import { isUnknownDevice } from '@/audio/unknown-devices'
import { BEATS_PER_BAR, LOOP_LENGTH_SEC, TEMPO_BPM, bpmLabel, loopLengthAt } from '@/audio/tempo'
import { vibeOf, vibeStrength, type VibeSetting } from '@/audio/vibes'
import { DEVICE_CHANNELS, type ActiveSound } from '@/pages/live/device-strip'
import type { LoopOffer } from '@/pages/live/loop-offer'
import type { RemoteRefusal } from '@/pages/live/remote-sounds'
import { variantToLay } from '@/pages/live/stroke-variants'
import type { SampleRegion } from '@/pages/live/timeline-model'
import type { StationRemote } from '@/station/station'

import type { AgentHost, SoundEntry } from '../host'
import { mainStationNamed } from '../station-routes'
import { boolean, choice, fail, integer, object, round, string } from '../tool'

/**
 * An address of the site in full, so it can be handed to the person as it
 * is; as given where there is no page to read it against.
 */
export function absoluteUrl(url: string): string {
  try {
    return new URL(url, globalThis.location?.href).href
  } catch {
    return url
  }
}

/**
 * The offer to extend the loop as a tool tells it: the stroke and its sound,
 * how long the sound is, and the piece as it is and as it would be, in bars
 * and in seconds.
 */
export function describeLoopOffer(offer: LoopOffer) {
  return {
    strokeId: offer.strokeId,
    soundId: offer.soundId,
    name: offer.name,
    soundSec: round(offer.soundSec),
    bars: offer.bars,
    loopLengthSec: round(loopLengthAt(TEMPO_BPM, offer.bars, BEATS_PER_BAR), 4),
    extendedBars: offer.toBars,
    extendedLoopLengthSec: round(loopLengthAt(TEMPO_BPM, offer.toBars, BEATS_PER_BAR), 4),
    // The sound is longer than the longest piece: extended, its stroke is still cut at the end.
    ...(offer.cut ? { stillCutAtEnd: true } : {}),
  }
}

/** The offer that is up now, as a tool tells it; null while the page asks nothing. */
export function loopOfferOf(host: AgentHost) {
  const offer = host.loopOffers.standing(host.arrangement.strokes)
  return offer ? describeLoopOffer(offer) : null
}

/** What a tool says beside an offer that is up: who is asked, and what gives their answer. */
export const LOOP_OFFER_HINT =
  'A sound dropped on the field is longer than the loop, so its stroke is cut at the loop\'s end (loopOffer): a window in the middle of the page asks the person whether to extend the loop, and the page takes no other press until it is answered. answer_loop_offer gives their answer: extend true makes the piece long enough for the whole sound, extend false keeps it.'

/**
 * The loop brace as a tool tells it: where on the timeline the loop comes
 * round while it is on, where that is a part of the piece (`audio/loop-brace.ts`).
 * Null where the loop is the whole piece.
 */
export function loopBraceOf(brace: LoopBrace | null) {
  return brace && { fromSec: round(brace.startSec, 4), toSec: round(brace.endSec, 4), lengthSec: round(braceLengthSec(brace), 4) }
}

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

/** The most passes ahead a tool goes: far more than a sitting lasts (a pass is 32 s at 120 bpm). */
export const PASS_MAX = 9999

/** What a tool that laid something adds while there is no engine to sound it. */
export const NOTHING_SOUNDS = 'The audio engine is not there yet, so nothing sounds: start_audio, then set_transport playing.'

/** What perform says of its moves and cues while there is no engine. */
export const MOVES_UNHEARD =
  'The sound is off, so a move stands at once and nothing is heard, and a cue cannot be played: start_audio waits for the sound.'

/** The same of the main station's sound, as a station in control mode is told it. */
export const MOVES_UNHEARD_THERE =
  'The sound of the main station is off, so a move stands at once and nothing is heard, and a cue cannot be played until it is on: get_state says when it is live.'

/** How a cue that was not played for want of an engine ends. */
export const CUE_WAITS_FOR_AUDIO = 'a cue needs the audio engine. start_audio waits for it; then call this again.'

/**
 * The sentences above as a station in control mode is to read them, when the
 * main station it asked has no audio yet: the audio is the main station's,
 * and a remote has none to start (`run.ts` says them this way to a station).
 */
export const FOR_ANOTHER_STATION: readonly (readonly [string, string])[] = [
  [
    AUDIO_OFF,
    'The audio of the main station is not there yet: it starts by itself when its page opens, and nothing is to be started from a station in control mode. get_state says when it is live.',
  ],
  [
    AUDIO_HELD,
    'The browser of the main station is holding sound back until someone clicks or presses a key in Ambient Town there. Everything works meanwhile, but nothing is heard: ask the person to click once on the main station.',
  ],
  [NOTHING_SOUNDS, 'The audio of the main station is not there yet, so nothing sounds until it is: get_state says when it is live.'],
  [MOVES_UNHEARD, MOVES_UNHEARD_THERE],
  [CUE_WAITS_FOR_AUDIO, 'a cue needs the audio of the main station, which is not there yet. get_state says when it is live; then call this again.'],
]

// Waiting -------------------------------------------------------------------------

/** How often a wait looks at the page again. */
const WAIT_POLL_MS = 100

/** Looks at the page until `done` says so or the time is up; true when it was done. */
export async function waitUntil(done: () => boolean, sec: number): Promise<boolean> {
  const deadline = Date.now() + sec * 1000
  while (!done()) {
    if (Date.now() >= deadline) return false
    await new Promise((resolve) => setTimeout(resolve, WAIT_POLL_MS))
  }
  return true
}

// The account ---------------------------------------------------------------------

const NO_SERVER =
  'There is no account to save to here: the static build has none, and the desktop app has one only once its server has answered. The session is kept in this browser by itself, save_session_file writes it to a file, and new_session still works.'
const SIGNED_OUT =
  'Nobody is signed in, so there is no account to save to. Signing in is the person\'s: ask them to use Sign in at the top right, or under File in the desktop app. The session is kept in this browser meanwhile.'

/**
 * Stops a tool that needs the account where there is none, saying what there
 * is instead. `said` is the two sentences for a tool that saves nothing, in
 * words about what it would have done.
 */
export function requireAccount(
  host: AgentHost,
  said: { none: string; signedOut: string } = { none: NO_SERVER, signedOut: SIGNED_OUT },
): void {
  if (!host.state().session.available) fail(said.none)
  if (host.state().session.account === null) fail(said.signedOut)
}

// Stations ------------------------------------------------------------------------

/** A station in control mode, a remote, as a tool finds it. */
export interface Remote extends StationRemote {
  /** The main station's name, for a sentence; null while there is none to name. */
  main: string | null
  /** The main station is gone: the piece stays as it was, and nothing done here is kept. */
  waiting: boolean
}

/**
 * What this station has of its main station while it is a remote: the calls
 * it sends there and the status it is told. Null on a station that plays,
 * and where the page has no station.
 */
export function remoteOf(host: AgentHost): Remote | null {
  const snapshot = host.station?.snapshot()
  if (!snapshot?.follows || !snapshot.remote) return null
  return { ...snapshot.remote, main: snapshot.main?.name ?? null, waiting: snapshot.role !== 'remote' }
}

/**
 * The variant a stroke laid on this station plays (`variantToLay`), counted
 * among the strokes `among` gives. Undefined on a remote: the stroke takes
 * the sound as it is listed, and which variant comes next is the main
 * station's to say.
 */
export function variantToLayHere(
  host: AgentHost,
  among: () => readonly SampleRegion[],
  soundId: number,
  seed: number,
  vary: VaryAmounts,
): number | undefined {
  return remoteOf(host) ? undefined : variantToLay(among(), soundId, seed, vary)
}

/** What an agent that sets Vary on a remote is told, as the app tells the person in the place of Vary. */
export const VARY_OFF_ON_REMOTE =
  'Vary is off on a station in control mode: a stroke laid here takes its sound as it is listed, whatever these amounts are. They are kept in this browser, and vary the strokes laid once this station plays here again.'

/**
 * Whether what a tool just laid is heard without more being done: this
 * station has an engine, or it is a remote and its main station sounds it.
 */
export function isHeard(host: AgentHost): boolean {
  return host.engine() !== null || remoteOf(host) !== null
}

/** Why a remote does not paint with a sound, said to an agent: what the sound is, and what to paint with instead. */
const NOT_PAINTED: Readonly<Record<RemoteRefusal, (name: string, main: string) => string>> = {
  made: (name, main) =>
    `"${name}" was made on this station and is kept in its browser, and the piece on the field is that of ${main}, which does not have it.`,
  take: (name, main) =>
    `"${name}" is a take recorded on this station and is kept in its browser, and the piece on the field is that of ${main}, which does not have it.`,
  local: (name, main) =>
    `"${name}" is a file of this station's local folder, and the piece on the field is that of ${main}, which cannot read it.`,
  variant: (name, main) => `"${name}" is a variant no stroke of the piece plays: which variant a new stroke takes is for ${main} to say.`,
  pass: (name) => `"${name}" is one pass of the way a stroke is played, not a sound to paint with: paint with the sound, then set its way.`,
  pack: (name, main) => `"${name}" is from a pack that ${main} has not said it can play.`,
  library: (name, main) => `"${name}" is in the account's Library, which ${main} cannot play.`,
  unknown: (name, main) => `"${name}" is not a sound this station knows ${main} can play.`,
}

/**
 * Refuses a sound a remote may not paint with. Its strokes are played by the
 * main station, so it paints what the piece has and what the main station
 * can play, and nothing of this browser's own. Says nothing on a station
 * that plays.
 */
function mayPaint(host: AgentHost, sound: SoundEntry): void {
  const remote = remoteOf(host)
  const asked = remote && host.station?.mayPaint(sound.id)
  if (!remote || !asked || asked.ok) return
  fail(
    `${NOT_PAINTED[asked.why](sound.name, mainStationNamed(remote.main))} This station is in control mode and paints the sounds the main station can play: list_sounds lists them. set_station with mode "alone" plays here again, with this station's own sounds. Nothing was changed.`,
  )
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
  // (A variant a stroke plays is not a sound of its own: it is laid by add_strokes, never asked for by id. Nor is a pass of a way.)
  const packed = isVariantSampleId(soundId) || isWayTakeSampleId(soundId) ? undefined : factorySample(soundId)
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

/** A sound to put into the piece, as a stroke, in the hand or as a cue: found as `findSound` finds it, and on a remote refused when the main station cannot play it. */
export function paintSound(host: AgentHost, soundId: number): SoundEntry {
  const sound = findSound(host, soundId)
  mayPaint(host, sound)
  return sound
}

/** Whether a sound is one this station paints with: every sound on a station that plays, and on a remote the ones its main station can play. */
export function isOffered(host: AgentHost, soundId: number): boolean {
  return !remoteOf(host) || (host.station?.mayPaint(soundId).ok ?? true)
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
  // A stand-in for a device this build does not have is no device to take: it is there for the piece that names it.
  const listed = engine.engine.devices
    .list()
    .filter((device) => device.id !== SINE_DESCRIPTOR.id && !isUnknownDevice(device))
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

/**
 * The same, for a device about to be put on a channel: a stand-in for one
 * this build does not have (`audio/unknown-devices.ts`) is kept where a piece
 * has it and cannot be picked, so it is no device here.
 */
export function describePickable(host: AgentHost): (deviceId: string) => DeviceDescriptor | undefined {
  const describe = describeDevice(host)
  return (deviceId) => {
    const descriptor = describe(deviceId)
    return isUnknownDevice(descriptor) ? undefined : descriptor
  }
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
  /** `pack` is the id of the pack a factory preset or chain belongs to; the bank's own have none. In an instrument's pack a preset has its `direction` too. */
  | { patch: PresetPatch; type: 'preset'; made: boolean; pack?: string; direction?: string }
  | { patch: ChainPatch; type: 'chain'; made: boolean; pack?: string; direction?: undefined }

export function allPatches(host: AgentHost): PatchEntry[] {
  const { presets, chains } = host.made.snapshot
  return [
    ...presets.map((patch): PatchEntry => ({ patch, type: 'preset', made: true })),
    ...PRESETS.map((patch): PatchEntry => ({ patch, type: 'preset', made: false })),
    // The packs' presets, once fetched: the tool runner waits for them (run.ts).
    ...packPresets().map((patch): PatchEntry => ({ patch, type: 'preset', made: false, pack: patch.pack, direction: patch.direction })),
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

// Revisions -----------------------------------------------------------------------

/**
 * The piece as it stands, in eight hex digits: a hash of its document (its
 * strokes, mixer, effects and settings) and the export panel's passes, which
 * say how long the exported loop is. Any edit gives another; the same piece
 * gives the same one again. render_audio_preview checks it.
 */
export function pieceRevision(host: AgentHost): string {
  const text = `${host.state().exportPasses}:${JSON.stringify(host.arrangement.score)}`
  // FNV-1a over the UTF-16 units: quick, and for telling two states of one piece apart there is no need for more.
  let hash = 0x811c9dc5
  for (let at = 0; at < text.length; at += 1) {
    hash ^= text.charCodeAt(at)
    hash = Math.imul(hash, 0x01000193)
  }
  return (hash >>> 0).toString(16).padStart(8, '0')
}
