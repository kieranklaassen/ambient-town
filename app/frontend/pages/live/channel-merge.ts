// Merging two channels of the mix into one.
//
// A painted sound has a channel of its own: its track, with a strip (level,
// pan, mute, solo) and a chain of effects. Merging the channel of one sound
// into the channel of another makes one channel of the two: both play
// through one strip and one chain from then on, and the first has no strip
// in the mix any more.
//
// Nothing about the strokes changes. Each sound keeps its track, and with it
// its strokes, the level curves drawn on them, and the length its lane comes
// round at; the tracks feed one bus (`channel-<sound>`, a group of the
// score), and that bus is the channel: the strip the mix shows, and the
// place its effects are.
//
// The channel dropped onto is the one that stays, with its name, its place
// in the mix, its level, pan, mute and solo. Of the two chains of effects one
// is kept. Where only one of the channels has effects it is that one,
// whichever channel it was on: nobody merges a sound into another to lose
// the effects they set up. Where both have, the person is asked, and the
// channel that stays is the choice marked. The other chain is taken off.
//
// A sound's own track under a bus is left at unity, in the middle, unmuted:
// what is heard is what the one strip shows. (But for a sound of an older
// piece that is turned down under its bus as its audio arrives,
// `audio/one-channel.ts`.) Split off again, a sound takes
// the channel's level, pan, mute and solo with it, so nothing jumps but the
// effects it leaves behind; and a bus left with only its own sound is taken
// away again, its level and its effects back on that sound's track.
//
// An effect that changes strip is a new device as far as the engine goes
// (it builds a strip at a time, and cannot have one id on two strips in
// between), so it is given an id of its own on the way, with its settings,
// and whatever automation or modulation named it is taken along.
//
// This file works out what a merge or a split takes; `arrangement.ts`
// writes it, as one undo step.

import {
  STRIP_PARAM_RANGES,
  defaultStrip,
  findTrack,
  groupDestination,
  type Operation,
  type ParamTarget,
  type Score,
  type ScoreAudioTrack,
  type ScoreDevice,
  type ScoreStrip,
} from '@kieranklaassen/live-mix'
import { isNativeDeviceId } from '@kieranklaassen/live-mix/native'

import {
  brushTrackName,
  brushTrimId,
  channelGroupName,
  channelGroupOf,
  channelOf,
  keptRenameOps,
  mergedInto,
  sampleSourceId,
  soundMeta,
  takenDeviceIds,
} from '@/audio/arrangement-score'
import { deskStripIndex, isLaidDesk } from '@/audio/desk-strip'

/** Which of the two chains of effects a merge keeps: the one of the channel that stays, or of the one merged into it. */
export type KeptChain = 'into' | 'from'

/** One side of a merge: the channel, as the sound it is named after. */
export interface MergeSide {
  sampleId: number
  name: string
  /** Its effects in signal order, without the level trim every sound's track starts with. */
  effects: readonly ScoreDevice[]
}

/** What a merge of two channels would do about their effects. */
export interface ChannelChoice {
  /** The channel that goes. */
  from: MergeSide
  /** The channel that stays. */
  into: MergeSide
  /** The chain that is kept unless someone says otherwise. */
  keep: KeptChain
  /** Both have effects: which chain is kept is the person's to say. */
  ask: boolean
}

function audioTrack(score: Score, sampleId: number): ScoreAudioTrack | null {
  const track = findTrack(score, brushTrackName(sampleId))
  return track?.kind === 'audio' ? track : null
}

/** The effects on a sound's own track, in signal order: everything but its level trim and the strip of a desk. */
function trackEffects(score: Score, sampleId: number): readonly ScoreDevice[] {
  const trim = brushTrimId(sampleId)
  return audioTrack(score, sampleId)?.strip.inserts.filter((device) => device.id !== trim && !isLaidDesk(device)) ?? []
}

/**
 * The effects of the channel a sound plays through, in signal order: its
 * bus's, or its own track's. The strip of the desk the mix is on is none of
 * them: every channel has one, so it is no chain to keep or to give up, and
 * whoever merges or splits the channel gives it its own (`followDeskOps`).
 */
export function channelEffects(score: Score, sampleId: number): readonly ScoreDevice[] {
  const group = channelGroupOf(score, sampleId)
  return group ? group.strip.inserts.filter((device) => !isLaidDesk(device)) : trackEffects(score, channelOf(score, sampleId))
}

/**
 * Whether the channel any of these sounds plays through has a hosted plug-in
 * among its effects. A chain that changes strip is made again from what the
 * arrangement holds of it, so whoever merges or splits such a channel has the
 * engine read what its plug-ins hold into the arrangement first
 * (`LiveEngine.capturePluginState`).
 */
export function hostsPlugin(score: Score, ...sampleIds: number[]): boolean {
  return sampleIds.some((sampleId) =>
    channelEffects(score, sampleId).some((device) => isNativeDeviceId(device.deviceId)),
  )
}

/**
 * A merge or a split of these sounds' channels (`edit`), as the page makes it. A chain that changes strip
 * is made again from what the arrangement holds of it, so what a hosted plug-in in it holds besides its
 * knobs is read in first. That is a wait, and the edit was asked of the piece that was there: it is not
 * made in another that took the field meanwhile, where the same sounds may stand apart or merged
 * (`Arrangement.piece`; the agent's merge_channels and split_channel refuse the same).
 */
export function afterPluginState(
  arrangement: { readonly score: Score; readonly piece: number },
  engine: { capturePluginState(): Promise<unknown> } | null,
  sampleIds: readonly number[],
  edit: () => void,
): void {
  if (!engine || !hostsPlugin(arrangement.score, ...sampleIds)) {
    edit()
    return
  }
  const { piece } = arrangement
  const read = () => {
    if (arrangement.piece === piece) edit()
  }
  void engine.capturePluginState().then(read, read)
}

function soundName(score: Score, sampleId: number): string {
  const source = score.sources.find((candidate) => candidate.id === sampleSourceId(sampleId))
  return soundMeta(source).name ?? audioTrack(score, sampleId)?.name ?? `Sample ${sampleId}`
}

function side(score: Score, sampleId: number): MergeSide {
  return { sampleId, name: soundName(score, sampleId), effects: channelEffects(score, sampleId) }
}

/**
 * What merging the channel `from` plays through into the one `into` plays
 * through comes to: the two channels, and which chain of effects is kept.
 * Null when there is nothing to merge: a sound without a track, or two
 * sounds that play through one channel already.
 */
export function channelChoice(score: Score, from: number, into: number): ChannelChoice | null {
  if (!audioTrack(score, from) || !audioTrack(score, into)) return null
  const going = channelOf(score, from)
  const staying = channelOf(score, into)
  if (going === staying) return null
  const gone = side(score, going)
  const stays = side(score, staying)
  return {
    from: gone,
    into: stays,
    // The channel that has effects keeps them; with effects on both, the one that stays.
    keep: gone.effects.length > 0 && stays.effects.length === 0 ? 'from' : 'into',
    ask: gone.effects.length > 0 && stays.effects.length > 0,
  }
}

/** A strip with nothing set on it: unity, in the middle, neither muted nor soloed. */
const NEUTRAL = { level: 1, pan: 0, mute: false, solo: false } as const

type StripSetting = Pick<ScoreStrip, 'level' | 'pan' | 'mute' | 'solo'>

/** What it takes to leave the strip of `owner` at `to`, from where it stands. */
function stripOps(owner: string, strip: ScoreStrip, to: StripSetting): Operation[] {
  const ops: Operation[] = []
  if (strip.level !== to.level) ops.push({ type: 'strip.set', owner, param: 'level', value: to.level })
  if (strip.pan !== to.pan) ops.push({ type: 'strip.set', owner, param: 'pan', value: to.pan })
  if (strip.mute !== to.mute) ops.push({ type: 'strip.mute', owner, mute: to.mute })
  if (strip.solo !== to.solo) ops.push({ type: 'strip.solo', owner, solo: to.solo })
  return ops
}

const [LEVEL_MIN, LEVEL_MAX] = STRIP_PARAM_RANGES.level
const [PAN_MIN, PAN_MAX] = STRIP_PARAM_RANGES.pan

/**
 * Where a track's strip stands once it plays without the bus it fed: the two
 * in a row as one, so the sound is as loud and as far to one side as it was,
 * and heard where it was heard: a sound that leaves a soloed channel is
 * soloed, or it would fall silent under the solo it has just left.
 * A track under a bus is left with nothing set, and then this is the bus's
 * own setting; a take turned down under it (`layer-fade.ts`) stays turned down.
 */
function withoutBus(track: ScoreStrip, bus: ScoreStrip): StripSetting {
  return {
    level: Math.min(LEVEL_MAX, Math.max(LEVEL_MIN, track.level * bus.level)),
    pan: Math.min(PAN_MAX, Math.max(PAN_MIN, track.pan + bus.pan)),
    mute: track.mute || bus.mute,
    solo: track.solo || bus.solo,
  }
}

/** Effects on their way to another strip: each under an id of its own, with the automation that follows it there. */
interface MovedChain {
  devices: ScoreDevice[]
  /** The lanes and routes that named the devices, under their new ids: added once the devices are. */
  after: Operation[]
}

function movedChain(score: Score, devices: readonly ScoreDevice[], taken: Set<string>): MovedChain {
  const out: MovedChain = { devices: [], after: [] }
  // The id each device had, to the one it gets: the settings a build keeps beside a device go with it.
  const renames = new Map<string, string>()
  for (const device of devices) {
    let n = 1
    while (taken.has(`${device.deviceId}-${n}`)) n += 1
    const id = `${device.deviceId}-${n}`
    taken.add(id)
    renames.set(device.id, id)
    out.devices.push({ ...device, id, params: { ...device.params } })
    const names = (target: ParamTarget): boolean => target.kind === 'device' && target.device === device.id
    const renamed = (target: ParamTarget): ParamTarget =>
      target.kind === 'device' ? { ...target, device: id } : target
    // Taking a device off its strip takes its lanes and routes with it; they go back on under the new id.
    for (const lane of score.lanes.filter((candidate) => names(candidate.target))) {
      out.after.push({ type: 'lane.add', lane: { ...lane, target: renamed(lane.target) } })
    }
    for (const route of score.routes.filter((candidate) => names(candidate.target))) {
      out.after.push({ type: 'route.add', route: { ...route, target: renamed(route.target) } })
    }
  }
  out.after.push(...keptRenameOps(score, renames))
  return out
}

/**
 * What it takes to merge the channel `from` into the channel `into` (both
 * the sounds their channels are named after), keeping the chain `keep`
 * names. Empty when either has no track or the two are one.
 *
 * The channel that stays gets a bus if it has none: the bus takes its level,
 * pan, mute and solo and the chain that is kept, and its own track is left
 * with nothing set. Every sound of the channel that goes then feeds that
 * bus; its own bus, if it had one, is taken away, and its own track is left
 * with nothing set either. A solo left on a track nobody sees would silence
 * every other strip with no strip to show it.
 */
export function mergeOps(score: Score, from: number, into: number, keep: KeptChain): Operation[] {
  const going = audioTrack(score, from)
  const staying = audioTrack(score, into)
  if (!going || !staying || from === into) return []
  if (channelOf(score, from) !== from || channelOf(score, into) !== into) return []
  const goingBus = channelGroupOf(score, from)
  const stayingBus = channelGroupOf(score, into)
  const taken = takenDeviceIds(score)
  const ops: Operation[] = []
  const after: Operation[] = []

  const goingEffects = channelEffects(score, from)
  const stayingEffects = channelEffects(score, into)
  const members = [from, ...mergedInto(score, from)]

  // The channel that goes: its effects come off whichever strip they were on.
  if (goingBus) {
    ops.push({ type: 'group.remove', id: goingBus.id })
  } else {
    for (const device of goingEffects) ops.push({ type: 'device.remove', id: device.id })
    ops.push(...stripOps(going.id, going.strip, NEUTRAL))
  }

  const bus = channelGroupName(into)
  if (stayingBus) {
    if (keep === 'from') {
      for (const device of stayingEffects) ops.push({ type: 'device.remove', id: device.id })
      const moved = movedChain(score, goingEffects, taken)
      // A bus that ends in the strip of a desk has the chain in front of it.
      const strips = deskStripIndex(score, bus) === undefined ? 0 : 1
      moved.devices.forEach((device, index) =>
        ops.push({ type: 'device.add', owner: bus, device, ...(strips > 0 ? { index } : {}) }),
      )
      after.push(...moved.after)
    }
  } else {
    for (const device of stayingEffects) ops.push({ type: 'device.remove', id: device.id })
    const moved = movedChain(score, keep === 'from' ? goingEffects : stayingEffects, taken)
    const { level, pan, mute, solo } = staying.strip
    ops.push({
      type: 'group.add',
      group: {
        id: bus,
        name: staying.name,
        destination: staying.destination,
        strip: defaultStrip({ level, pan, mute, solo, inserts: moved.devices }),
      },
    })
    after.push(...moved.after)
    ops.push(...stripOps(staying.id, staying.strip, NEUTRAL))
    ops.push({ type: 'strip.route', id: staying.id, destination: groupDestination(bus) })
  }

  for (const sound of members) {
    ops.push({ type: 'strip.route', id: brushTrackName(sound), destination: groupDestination(bus) })
  }
  return [...ops, ...after]
}

/** What splitting a sound off its channel comes to. */
export interface ChannelSplit {
  /** The channel, as the sound it is named after. */
  channel: number
  /** The sounds that leave it. */
  sounds: number[]
  ops: Operation[]
}

/**
 * What splitting `sampleId` off comes to: a sound merged into a channel
 * leaves it alone, and the sound a channel is named after gives up every
 * sound merged into it. Null when there is nothing to split.
 *
 * A sound that leaves takes the channel's level, pan, mute and solo to its
 * own track, which then plays where the bus does. A bus left with only its
 * own sound is taken away: its level, pan, mute, solo and effects go back on
 * that sound's track.
 */
export function splitOps(score: Score, sampleId: number): ChannelSplit | null {
  const bus = channelGroupOf(score, sampleId)
  if (!bus) return null
  const channel = channelOf(score, sampleId)
  const merged = mergedInto(score, channel)
  const sounds = channel === sampleId ? merged : [sampleId]
  if (sounds.length === 0) return null
  const own = audioTrack(score, channel)
  if (!own) return null

  const ops: Operation[] = []
  const dissolve = sounds.length === merged.length
  // Taking the bus away sends everything that fed it where the bus went.
  if (dissolve) ops.push({ type: 'group.remove', id: bus.id })
  for (const sound of sounds) {
    const track = audioTrack(score, sound)
    if (!track) continue
    if (!dissolve) ops.push({ type: 'strip.route', id: track.id, destination: bus.destination })
    ops.push(...stripOps(track.id, track.strip, withoutBus(track.strip, bus.strip)))
  }
  if (dissolve) {
    const taken = takenDeviceIds(score)
    const moved = movedChain(score, channelEffects(score, channel), taken)
    ops.push(...stripOps(own.id, own.strip, withoutBus(own.strip, bus.strip)))
    for (const device of moved.devices) ops.push({ type: 'device.add', owner: own.id, device })
    ops.push(...moved.after)
  }
  return { channel, sounds, ops }
}
