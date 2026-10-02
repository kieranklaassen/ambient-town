// The shape of the score document the workstation keeps its arrangement in.
//
// The document is live-mix's `Score`: what the engine plays, what is saved,
// and what undo walks back through. This module only knows the parts the
// audio side builds from it:
//
//   group  clips                 every painted sound sums here
//   track  synth                 what the keys play: the instrument as the
//                                track's own device, with its settings and,
//                                for a hosted plug-in, its state; its effects
//                                as the track's inserts
//   source <sampleId>            one per sound: name, colour, where to fetch it
//   track  brush-<sampleId>      that sound's strokes, as clips
//     insert brush-<id>-trim     a utility the level lane writes to
//   lane   brush-<id>-level      the strokes' level automation, in dB
//   meta   key, chords           the key of the scale bar and the chord loop
//   meta   depth                 how much a stroke's height on the field does to its sound
//   transport.seed               what everything left to chance is drawn from
//   meta   realign               how long before the piece comes round to the same place
//
// With a realign set, each sound's track has a loop length of its own
// (`loopLengthSec`), worked out from that one choice (`audio/realign.ts`).
//
// A sound's source, track and lane are made together the first time the sound
// is used and stay for good, so a mixer setting or an effect survives taking
// the last stroke off and painting again. What a stroke looks like on the
// field lives in each clip's `meta` (see `pages/live/arrangement.ts`).
//
// The synth track is there from the start. An arrangement saved before the
// instrument was part of the document has none; `upgradeOps` gives it one
// with the sine core on it, which is what such an arrangement played.

import {
  allDevices,
  createScore,
  defaultStrip,
  findTrack,
  groupDestination,
  masterDestination,
  validateScore,
  type DeviceRegistry,
  type JsonObject,
  type Operation,
  type Score,
  type ScoreAudioTrack,
  type ScoreDevice,
  type ScoreInstrumentTrack,
  type ScoreSource,
} from '@kieranklaassen/live-mix'

export const ARRANGEMENT_SCORE_ID = 'ambient-live'
/** The group every brush track feeds: one level and pan for all painted sound. */
export const CLIPS_GROUP = 'clips'
/** The loop the timeline paints onto, in seconds. */
export const LOOP_LENGTH_SEC = 32
/** How far ahead of the audio clock clip starts are handed to the graph. */
export const SCHEDULE_LOOKAHEAD_SEC = 0.2
/** The registry device a brush track's level lane drives. */
export const BRUSH_TRIM_DEVICE = 'utility'
export const BRUSH_TRIM_PARAM = 'gainDb'

/**
 * Entries of the document's own `meta`: what the app keeps beside the
 * strokes, saved and undone with them. `audio/play-tools.ts` and
 * `audio/chords.ts` read and write their values.
 */
export const KEY_META = 'key'
export const CHORDS_META = 'chords'
/**
 * The entry that holds the field's depth: `{ amount }`, 0..1.
 * `pages/live/paint-depth.ts` says what it does.
 */
export const DEPTH_META = 'depth'
/**
 * The entry that holds how long before the piece comes round: `{ every }`,
 * one of `audio/realign.ts`'s choices. Missing, the lanes all loop with the field.
 */
export const REALIGN_META = 'realign'
/**
 * The entry that holds how fast strokes age: `{ rows }`, the rows a stroke
 * left alone sinks each time the loop comes round. `pages/live/stroke-age.ts`
 * says what that does.
 */
export const AGE_META = 'age'

/** The seed a piece starts on (`audio/passes.ts` says what it is drawn for). */
export const NEW_PIECE_SEED = 1

/** The track the keys play. */
export const SYNTH_TRACK = 'synth'
/** The app's own sine core, as the engine's registry knows it: what the keys play until another instrument is picked. */
export const BUILT_IN_INSTRUMENT = 'sine'

const BRUSH_PREFIX = 'brush-'

export function sampleSourceId(sampleId: number): string {
  return String(sampleId)
}

export function brushTrackName(sampleId: number): string {
  return `${BRUSH_PREFIX}${sampleId}`
}

export function brushTrimId(sampleId: number): string {
  return `${brushTrackName(sampleId)}-trim`
}

export function brushLaneId(sampleId: number): string {
  return `${brushTrackName(sampleId)}-level`
}

/** The sample a brush track plays, or null for any other track. */
export function brushSampleId(trackId: string): number | null {
  if (!trackId.startsWith(BRUSH_PREFIX)) return null
  const sampleId = Number(trackId.slice(BRUSH_PREFIX.length))
  return Number.isInteger(sampleId) && brushTrackName(sampleId) === trackId ? sampleId : null
}

/** An instance id for a new `deviceId` device that nothing in the document has: `tape-1`, `tape-2`, … */
export function freshDeviceId(score: Score, deviceId: string): string {
  const taken = new Set(allDevices(score).map(({ device }) => device.id))
  let n = 1
  while (taken.has(`${deviceId}-${n}`)) n += 1
  return `${deviceId}-${n}`
}

function synthTrack(score: Score): ScoreInstrumentTrack {
  return {
    kind: 'instrument',
    id: SYNTH_TRACK,
    name: 'Instrument',
    destination: masterDestination(),
    strip: defaultStrip(),
    device: {
      id: freshDeviceId(score, BUILT_IN_INSTRUMENT),
      deviceId: BUILT_IN_INSTRUMENT,
      params: {},
      bypass: false,
    },
  }
}

/** An arrangement with nothing painted: the clips group, the instrument and the loop. */
export function createArrangementScore(): Score {
  const score = createScore({ id: ARRANGEMENT_SCORE_ID, name: 'Ambient Town' })
  score.transport.loop = { enabled: true, lengthSec: LOOP_LENGTH_SEC }
  score.transport.seed = NEW_PIECE_SEED
  score.groups = [
    { id: CLIPS_GROUP, name: 'Clips', destination: masterDestination(), strip: defaultStrip() },
  ]
  score.tracks = [synthTrack(score)]
  return score
}

/** The instrument the document puts under the keys, or null in one that has no synth track yet. */
export function instrumentOf(score: Score): ScoreDevice | null {
  const track = findTrack(score, SYNTH_TRACK)
  return track?.kind === 'instrument' ? track.device : null
}

/**
 * What it takes to bring a document written by an earlier build up to this
 * one: the synth track and the seed, when it has none. Nothing for a current
 * document.
 */
export function upgradeOps(score: Score): Operation[] {
  const ops: Operation[] = []
  if (!findTrack(score, SYNTH_TRACK)) {
    ops.push({ type: 'track.add', track: synthTrack(score), index: 0 })
  }
  if (score.transport.seed === undefined) {
    ops.push({ type: 'transport.seed', seed: NEW_PIECE_SEED })
  }
  return ops
}

/** True for a document this app wrote: anything else is not loaded over the arrangement. */
export function isArrangementScore(score: Score): boolean {
  return score.groups.some((group) => group.id === CLIPS_GROUP)
}

/** Every brush track in the document, in the order the sounds were first used. */
export function brushTracksOf(score: Score): { sampleId: number; track: ScoreAudioTrack }[] {
  const out: { sampleId: number; track: ScoreAudioTrack }[] = []
  for (const track of score.tracks) {
    if (track.kind !== 'audio') continue
    const sampleId = brushSampleId(track.id)
    if (sampleId !== null) out.push({ sampleId, track })
  }
  return out
}

/** What the document keeps about one sound. */
export interface SoundSpec {
  sampleId: number
  name: string
  /** Where the audio can be fetched again after a reload; a file from the local folder has none. */
  url?: string
  /** Brush colour index. */
  colour?: number
  durationSec?: number | null
}

/** A source's `meta`: the sound's display name and brush colour, and whether it came from the local folder. */
export interface SoundMeta {
  name?: string
  colour?: number
  local?: boolean
}

export function soundMeta(source: Pick<ScoreSource, 'meta'> | undefined): SoundMeta {
  const meta = source?.meta ?? {}
  return {
    name: typeof meta.name === 'string' ? meta.name : undefined,
    colour: typeof meta.colour === 'number' ? meta.colour : undefined,
    local: meta.local === true ? true : undefined,
  }
}

function soundSource(sound: SoundSpec): ScoreSource {
  const meta: JsonObject = { name: sound.name }
  if (sound.colour != null) meta.colour = sound.colour
  // Local files get negative ids and object URLs, which mean nothing after a
  // reload: the name is what relinks them when the folder is opened again.
  if (sound.sampleId < 0) meta.local = true
  const source: ScoreSource = { id: sampleSourceId(sound.sampleId), meta }
  if (sound.url && !sound.url.startsWith('blob:')) source.url = sound.url
  if (sound.durationSec != null) source.durationSec = sound.durationSec
  return source
}

/**
 * What it takes to give a sound its place in the document: its source, its
 * track with the trim insert, and its level lane. Only what is missing, so
 * asking twice changes nothing.
 */
export function soundOps(score: Score, sound: SoundSpec): Operation[] {
  const ops: Operation[] = []
  const { sampleId } = sound
  if (!score.sources.some((source) => source.id === sampleSourceId(sampleId))) {
    ops.push({ type: 'source.add', source: soundSource(sound) })
  }
  if (!findTrack(score, brushTrackName(sampleId))) {
    ops.push({
      type: 'track.add',
      track: {
        kind: 'audio',
        id: brushTrackName(sampleId),
        name: sound.name,
        destination: groupDestination(CLIPS_GROUP),
        strip: defaultStrip({
          inserts: [
            { id: brushTrimId(sampleId), deviceId: BRUSH_TRIM_DEVICE, params: {}, bypass: false },
          ],
        }),
        lookaheadSec: SCHEDULE_LOOKAHEAD_SEC,
        clips: [],
      },
    })
  }
  if (!score.lanes.some((lane) => lane.id === brushLaneId(sampleId))) {
    ops.push({
      type: 'lane.add',
      lane: {
        id: brushLaneId(sampleId),
        target: { kind: 'device', device: brushTrimId(sampleId), param: BRUSH_TRIM_PARAM },
        defaultValue: 0,
        breakpoints: [],
      },
    })
  }
  return ops
}

/**
 * A saved arrangement can name an effect this build no longer has, or a
 * parameter or preset it has dropped. The renderer refuses a document like
 * that outright, so those are taken out first: the effect goes, the rest of
 * the arrangement plays.
 */
export function repairOps(score: Score, devices: DeviceRegistry): Operation[] {
  const ops: Operation[] = []
  for (const { device, slot } of allDevices(score)) {
    const descriptor = devices.get(device.deviceId)
    if (!descriptor) {
      if (slot === 'insert') ops.push({ type: 'device.remove', id: device.id })
      // An instrument this build no longer has: the keys go back to the sine core.
      else if (instrumentOf(score)?.id === device.id && device.deviceId !== BUILT_IN_INSTRUMENT) {
        ops.push({ type: 'device.replace', id: device.id, device: synthTrack(score).device })
      }
      continue
    }
    // A hosted plug-in's parameters are only known once it is loaded: nothing to check them against.
    const unknown = descriptor.dynamicParams
      ? []
      : Object.keys(device.params).filter((name) => !(name in descriptor.params))
    const stalePreset = device.preset !== undefined && !(device.preset in (descriptor.presets ?? {}))
    if (stalePreset) {
      const params = Object.fromEntries(
        Object.entries(device.params).filter(([name]) => name in descriptor.params),
      )
      ops.push({ type: 'device.preset', device: device.id, preset: null, params })
    } else if (unknown.length > 0) {
      ops.push({
        type: 'device.setParams',
        device: device.id,
        params: Object.fromEntries(unknown.map((name) => [name, null])),
      })
    }
  }
  return ops
}

/** True when the engine can render the document as it stands. */
export function isRenderable(score: Score, devices: DeviceRegistry): boolean {
  return validateScore(score, { devices }).length === 0
}
