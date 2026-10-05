// Merging two channels of the mix into one.
//
// A painted sound has a channel of its own: its track, with a strip (level,
// pan, mute, solo) and a chain of effects. Merging the channel of one sound
// into the channel of another makes one channel of the two: every stroke of
// the first sound plays through the second sound's track from then on, the
// ones painted later too, and the first has no strip in the mix any more.
//
// The channel dropped onto is the one that stays, with its name, its place
// in the mix, its level, pan, mute and solo. Of the two chains of effects one
// is kept. Where only one of the channels has effects it is that one,
// whichever channel it was on: nobody merges a sound into another to lose
// the effects they set up. Where both have, the person is asked, and the
// channel that stays is the choice marked. The chain that is kept from the
// channel that goes is moved, device by device, with whatever automation
// was drawn for it.
//
// The sound that gave up its channel keeps its track, its trim and its lane,
// empty, with whatever its strip was left at; split off again its strokes go
// back there. A channel merged on into a third takes its sounds with it.
//
// This file works out what a merge or a split takes; `arrangement.ts`
// writes it, as one undo step with the strokes it moves.

import {
  allDevices,
  findTrack,
  type Operation,
  type ParamTarget,
  type Score,
  type ScoreAudioTrack,
  type ScoreDevice,
} from '@kieranklaassen/live-mix'

import {
  brushTrackName,
  brushTracksOf,
  brushTrimId,
  channelOf,
  channelsOf,
  sampleSourceId,
  soundMeta,
} from '@/audio/arrangement-score'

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

/** The effects on a sound's own track, in signal order: everything but its level trim. */
export function trackEffects(score: Score, sampleId: number): readonly ScoreDevice[] {
  const trim = brushTrimId(sampleId)
  return audioTrack(score, sampleId)?.strip.inserts.filter((device) => device.id !== trim) ?? []
}

function side(score: Score, sampleId: number): MergeSide {
  const source = score.sources.find((candidate) => candidate.id === sampleSourceId(sampleId))
  return {
    sampleId,
    name: soundMeta(source).name ?? audioTrack(score, sampleId)?.name ?? `Sample ${sampleId}`,
    effects: trackEffects(score, sampleId),
  }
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

/**
 * The merged channels once the channel of `from` has gone into the channel
 * of `into` (both channels' own sounds): that sound, and every sound merged
 * into it before, play through `into`.
 */
export function mergedChannels(score: Score, from: number, into: number): Map<number, number> {
  const channels = new Map(channelsOf(score))
  for (const [sound, channel] of channels) if (channel === from) channels.set(sound, into)
  channels.set(from, into)
  channels.delete(into)
  return channels
}

/**
 * What it takes to leave the channel `into` with the chain `keep` names,
 * once `from` has gone into it. Its own chain: nothing. The other one: its
 * own effects come off and the other channel's are moved over, in order,
 * after the trim. A moved device gets an id of its own on the way: the
 * renderer builds a strip at a time and cannot have one id on two strips in
 * between. Whatever automation or modulation named the device is taken
 * along under the new id. A solo left on the channel that goes would
 * silence every other strip with no strip to show it, so it comes off.
 */
export function keptChainOps(score: Score, from: number, into: number, keep: KeptChain): Operation[] {
  const ops: Operation[] = []
  const going = audioTrack(score, from)
  const staying = audioTrack(score, into)
  if (!going || !staying) return ops
  if (keep === 'from') {
    const moving = trackEffects(score, from)
    for (const device of trackEffects(score, into)) ops.push({ type: 'device.remove', id: device.id })
    const first = staying.strip.inserts.findIndex((device) => device.id === brushTrimId(into)) + 1
    const taken = new Set(allDevices(score).map(({ device }) => device.id))
    moving.forEach((device, index) => {
      let n = 1
      while (taken.has(`${device.deviceId}-${n}`)) n += 1
      const id = `${device.deviceId}-${n}`
      taken.add(id)
      const names = (target: ParamTarget): boolean =>
        target.kind === 'device' && target.device === device.id
      const lanes = score.lanes.filter((lane) => names(lane.target))
      const routes = score.routes.filter((route) => names(route.target))
      // Removing the device takes its lanes and routes with it; they go back on under the new id.
      ops.push({ type: 'device.remove', id: device.id })
      ops.push({
        type: 'device.add',
        owner: staying.id,
        device: { ...device, id, params: { ...device.params } },
        index: first + index,
      })
      const renamed = (target: ParamTarget): ParamTarget =>
        target.kind === 'device' ? { ...target, device: id } : target
      for (const lane of lanes) {
        ops.push({ type: 'lane.add', lane: { ...lane, target: renamed(lane.target) } })
      }
      for (const route of routes) {
        ops.push({ type: 'route.add', route: { ...route, target: renamed(route.target) } })
      }
    })
  }
  if (going.strip.solo) ops.push({ type: 'strip.solo', owner: going.id, solo: false })
  return ops
}

/** The sounds merged into the channel a sound plays through, in the order they were first used; none for a channel of one sound. */
export function mergedInto(score: Score, sampleId: number): number[] {
  const channel = channelOf(score, sampleId)
  return brushTracksOf(score)
    .map((brush) => brush.sampleId)
    .filter((sound) => sound !== channel && channelOf(score, sound) === channel)
}

/**
 * What splitting `sampleId` off comes to: a sound merged into a channel
 * leaves it alone, and a channel gives up every sound merged into it. Null
 * when there is nothing to split.
 */
export function splitChannels(
  score: Score,
  sampleId: number,
): { channel: number; sounds: number[]; channels: Map<number, number> } | null {
  const channel = channelOf(score, sampleId)
  const sounds = channel === sampleId ? mergedInto(score, sampleId) : [sampleId]
  if (sounds.length === 0) return null
  const channels = new Map(channelsOf(score))
  for (const sound of sounds) channels.delete(sound)
  return { channel, sounds, channels }
}
