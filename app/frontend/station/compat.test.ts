import { afterEach, describe, expect, it } from 'vitest'

import {
  OPERATION_TYPES,
  SCORE_FORMAT_VERSION,
  emptyPerformSet,
  seededRandom,
  type JsonObject,
  type Score,
} from '@kieranklaassen/live-mix'
import { WAYS } from '@kieranklaassen/live-mix/dsp'
import { addVisual, emptyVisualSet } from '@kieranklaassen/live-mix/visuals'

import { BEATS_META, INSTRUMENT_META, TUNINGS_META, instrumentOf } from '@/audio/arrangement-score'
import { DEFAULT_CHORDS } from '@/audio/chords'
import { desksHere } from '@/audio/desks'
import { FACTORY_SAMPLES, variantSampleId } from '@/audio/factory-sounds'
import { ZONE_INSTRUMENT } from '@/audio/made-instruments'
import { KEYS_TUNED } from '@/audio/own-tuning'
import { drawStart, hostedStart } from '@/audio/piece-start'
import { DEFAULT_BARS, DEFAULT_BPM, DEFAULT_SIGNATURE, setFieldBars, setFieldTempo, setFieldTime } from '@/audio/tempo'
import { Arrangement } from '@/pages/live/arrangement'
import { ROOM_ROWS, createSampleRegion, type SampleRegion } from '@/pages/live/timeline-model'
import { STATION_COMPAT } from './compat'
import { MESSAGE_KINDS } from './wire'

// What `STATION_COMPAT` stands for. Two stations with the same number say
// the same kinds of message, apply the same operations, read the same
// serialized piece, and write the same words into it. The last matters
// because the arrangement rewrites a clip's `meta` whole: an older build
// paired with a newer one would strip the newer one's words from every
// stroke it touches, on every station alike, where no digest sees it.
//
// The fingerprint covers names, not the fields inside a message: the kinds
// of message, the operation types, and the keys this build writes (those of
// a piece's own edit of a sound of its made instrument among them). A change
// to what a message carries, or to what a key means, does not show here and
// is a reason to raise the number by hand all the same.

interface Fingerprint {
  /** Every kind of message a station can say. */
  kinds: readonly string[]
  /** Every type of operation the document takes. */
  operations: readonly string[]
  /** The serialized piece's format. */
  format: number
  /** The fields of a clip as the arrangement writes a stroke, the keys of its `meta`, and the keys of its paint. */
  clip: readonly string[]
  clipMeta: readonly string[]
  paint: readonly string[]
  /** How a variant is held: the fields of its source, and of that source's `meta`. */
  variantSource: readonly string[]
  variantMeta: readonly string[]
  /** The words of one edit a piece keeps of its own for a sound of the made instrument it plays (`meta.instrument.edits`). */
  soundEdit: readonly string[]
  /** Each entry of `score.meta` the build writes, and its keys. */
  meta: Readonly<Record<string, readonly string[]>>
}

/** The number, and the fingerprint as it was when the number was last raised. */
const HELD: { compat: number; fingerprint: Fingerprint } = {
  compat: 12,
  fingerprint: {
    kinds: [
      'hello', 'here', 'claim', 'yield', 'gone', 'beat', 'back', 'snap', 'entry', 'need', 'op', 'no', 'call', 'ack',
      'answer', 'held', 'retract', 'status', 'look',
    ],
    operations: [
      'score.rename', 'score.setMeta', 'transport.loop', 'transport.seed', 'tempo.set', 'source.add',
      'source.remove', 'source.update', 'track.add', 'track.remove', 'track.move', 'track.loop', 'elementTrack.add',
      'elementTrack.remove', 'elementTrack.route', 'elementTrack.setClips', 'group.add', 'group.remove',
      'group.move', 'return.add', 'return.remove', 'return.move', 'strip.rename', 'strip.route', 'strip.set',
      'strip.mute', 'strip.solo', 'strip.soloSafe', 'clip.add', 'clip.remove', 'clip.move', 'clip.trim',
      'clip.update', 'clip.replaceFrom', 'device.add', 'device.remove', 'device.move', 'device.setParam',
      'device.setParams', 'device.preset', 'device.bypass', 'device.setState', 'device.replace', 'send.add',
      'send.remove', 'send.set', 'lane.add', 'lane.remove', 'lane.setBreakpoints', 'lane.addBreakpoint',
      'lane.removeBreakpoint', 'modulator.add', 'modulator.remove', 'modulator.update', 'route.add', 'route.remove',
      'route.update', 'transport.quantize', 'scene.add', 'scene.remove', 'scene.move', 'scene.rename', 'slot.add',
      'slot.remove', 'slot.update', 'batch', 'score.replace',
    ],
    format: 3,
    clip: [
      'chance', 'durationSec', 'fadeCurve', 'fadeInSec', 'fadeOutSec', 'gainDb', 'id', 'lowpassHz', 'meta', 'muted',
      'offsetSec', 'pan', 'reversed', 'sourceId', 'spaceDb', 'startSec', 'turns',
    ],
    clipMeta: ['paint'],
    paint: [
      'auto', 'chance', 'fadeIn', 'fadeOut', 'fixed', 'gain', 'gone', 'mute', 'off', 'pending', 'row', 'rows', 'stay',
      'way', 'z',
    ],
    variantSource: ['durationSec', 'id', 'meta', 'url'],
    variantMeta: ['of'],
    soundEdit: ['end', 'fadeIn', 'fadeOut', 'gainDb', 'sound', 'start'],
    meta: {
      age: ['rows'],
      beats: ['(clip id)'],
      chords: ['colours', 'degrees', 'drift', 'feel', 'length', 'octave', 'rhythm'],
      depth: ['amount'],
      desk: ['last'],
      deviceVersions: ['compressor', 'filter'],
      instrument: ['edits', 'id', 'name'],
      key: ['root', 'scale'],
      length: ['bars'],
      maker: ['bypass', 'makerId', 'params', 'parts', 'preset'],
      markers: ['bpm', 'list'],
      masterLimiter: ['given'],
      mix: ['held'],
      oneChannel: ['pan'],
      perform: ['cueQuantize', 'cues', 'dials', 'follow', 'morphBars', 'quantize', 'scenes', 'version'],
      realign: ['every'],
      reverb: ['mix'],
      start: ['device', 'key', 'plugin', 'seed', 'size', 'space'],
      time: ['beats', 'by', 'unit'],
      tuning: ['name', 'root'],
      tunings: ['name', 'preset', 'root'],
      vibe: ['amount', 'id'],
      visuals: ['grain', 'list', 'palette'],
    },
  },
}

/** A piece with every field set that the arrangement writes: every kind of stroke, and every setting kept in the piece. */
function fullPiece(): Score {
  const arrangement = new Arrangement()
  // A start with a hosted reverb as its space: the one start that writes every word a start has.
  const start = hostedStart(drawStart(seededRandom(1, 'start')), [{ id: 'hall', name: 'Hall', mixParam: 'mix' }], () => 0)
  arrangement.setStart(start!)
  arrangement.setBars(32)
  arrangement.setAge(4)
  const rain = (over: Partial<SampleRegion>): SampleRegion => ({
    ...createSampleRegion({ sampleId: 7, name: 'Rain', url: '/rain.wav', startSec: 1, sourceDurationSec: 10 }),
    durationSec: 2,
    ...over,
  })
  const sample = FACTORY_SAMPLES[1]
  arrangement.commit(
    [
      // Its own level, both fades, a level line, a painted length, backwards, muted, and not on every pass.
      rain({
        id: 'every',
        offsetSec: 1.5,
        fadeInSec: 0.5,
        fadeOutSec: 0.5,
        gainDb: -3,
        muted: true,
        reversed: true,
        chance: 0.5,
        automation: [
          [0, 1],
          [1, 0.5],
        ],
        fixedLength: true,
      }),
      // Its sound not decoded yet.
      { ...rain({ id: 'pending', startSec: 5, sourceDurationSec: null }), sampleId: 8, name: 'Wind', url: '/wind.wav' },
      // Low and quiet: the first to age away.
      rain({ id: 'fading', startSec: 9, row: ROOM_ROWS - 2, gainDb: -30 }),
      // A variant of its sound.
      {
        ...createSampleRegion({ sampleId: sample.id, name: sample.name, url: sample.url, startSec: 13, sourceDurationSec: 2 }),
        id: 'varied',
        variant: variantSampleId(sample.sound, 3, { touch: 25 }),
      },
      // Left to chance and kept on a pass: its clip says no chance, and its paint has that and the pass.
      rain({ id: 'staying', startSec: 17, chance: 0.5, stay: 0 }),
      // Played a way: its paint has the word, and its clip takes the way's passes in turn, each with a source.
      {
        ...createSampleRegion({ sampleId: sample.id, name: sample.name, url: sample.url, startSec: 21, sourceDurationSec: 2 }),
        id: 'played',
        way: { id: WAYS[0].id, seed: 1, far: 25, order: 'in-turn', holds: 1, takes: 3, round: [0, 1, 2] },
      },
    ],
    'Paint',
  )
  arrangement.setKey({ root: 2, scale: 'dorian' })
  // On a root of its own, and beside it a tuning of the Keys' own, on another, as a preset brings one.
  arrangement.setTuning('just', undefined, 7)
  arrangement.setOwnTuning(KEYS_TUNED, { tuning: 'blue', root: 9, preset: true })
  // A note maker with every word it can have.
  arrangement.setMaker(
    { makerId: 'mirror-on-d', preset: 'Upside down', params: { level: 0.5 }, parts: { mirror: { deviceId: 'choir' } }, bypass: true },
    'Notes',
  )
  arrangement.setChords({ ...DEFAULT_CHORDS, degrees: [0, 3, 4, 5], drift: true }, 'Chords')
  arrangement.setSeed(5)
  arrangement.setDepth(0.5)
  arrangement.setRealign('1h')
  arrangement.setMarkers([{ id: 'marker', sec: 2, name: 'Verse' }], 'Marker')
  arrangement.setPerform({ ...emptyPerformSet(), cues: [{ id: 'cue', name: 'Hit', sample: '7' }] }, 'Cues')
  arrangement.setVibe({ id: 'tape', amount: 0.4 })
  // On a second desk, so that the piece has the one before it to be held against.
  const [first, second] = desksHere()
  arrangement.setDesk(first)
  arrangement.setDesk(second)
  // One visual, linked to a stroke: the entry with every word it has.
  arrangement.setVisuals(addVisual(emptyVisualSet(), 'dot-globe', { stroke: 'every' }).set, 'Add visual')
  // The keys play a made instrument, and the piece keeps an edit of its own for one of its sounds, with every word an edit has.
  arrangement.document.apply({
    type: 'batch',
    label: 'Play Felt',
    ops: [
      {
        type: 'device.replace',
        id: instrumentOf(arrangement.score)!.id,
        device: { id: 'zone-sampler-1', deviceId: ZONE_INSTRUMENT, params: {}, bypass: false },
      },
      { type: 'score.setMeta', patch: { [INSTRUMENT_META]: { id: 'felt', name: 'Felt' } } },
    ],
  })
  arrangement.document.endGesture()
  expect(
    arrangement.nameMadeInstrument(
      { id: 'felt', name: 'Felt', edits: [{ sound: 'C3', start: 4800, end: 96000, fadeIn: 480, fadeOut: 960, gainDb: -3 }] },
      'Edit “C3” of Felt',
    ),
  ).toBe(true)
  // Read by BPM in three four: both words a piece's time has.
  arrangement.setSignature({ beats: 3, unit: 4 }, 'bpm')
  // The pass the strokes were painted in, and the one `fading` ages away on: it stays in the piece, marked gone.
  arrangement.age()
  expect(arrangement.age()).toEqual(['fading'])
  return arrangement.score
}

function object(value: unknown): JsonObject {
  return typeof value === 'object' && value !== null && !Array.isArray(value) ? (value as JsonObject) : {}
}

function list(value: unknown): unknown[] {
  return Array.isArray(value) ? value : []
}

/** Every key any of `values` has, in order. */
function keys(values: readonly unknown[]): string[] {
  return [...new Set(values.flatMap((value) => Object.keys(object(value))))].sort()
}

function fingerprint(): Fingerprint {
  const score = fullPiece()
  const clips = score.tracks.flatMap((track) => (track.kind === 'audio' ? track.clips : []))
  const variants = score.sources.filter((source) => object(source.meta).of !== undefined)
  const meta = Object.fromEntries(
    Object.entries(score.meta ?? {})
      .sort(([a], [b]) => (a < b ? -1 : 1))
      // The beats are kept by clip id, and the tunings of their own by track: maps, whose keys are the fixture's own.
      .map(([entry, value]) => [
        entry,
        entry === BEATS_META ? ['(clip id)'] : entry === TUNINGS_META ? keys(Object.values(object(value))) : keys([value]),
      ]),
  )
  return {
    kinds: [...MESSAGE_KINDS],
    operations: [...OPERATION_TYPES],
    format: SCORE_FORMAT_VERSION,
    clip: keys(clips),
    clipMeta: keys(clips.map((clip) => clip.meta)),
    paint: keys(clips.map((clip) => object(clip.meta).paint)),
    variantSource: keys(variants),
    variantMeta: keys(variants.map((source) => source.meta)),
    soundEdit: keys(list(object(score.meta?.[INSTRUMENT_META]).edits)),
    meta,
  }
}

/** What is wrong between the fingerprint held, the one the build has now and the number; null when nothing is. */
function verdict(held: { compat: number; fingerprint: Fingerprint }, now: Fingerprint, compat: number): string | null {
  const changed = (Object.keys(now) as (keyof Fingerprint)[]).filter(
    (part) => JSON.stringify(now[part]) !== JSON.stringify(held.fingerprint[part]),
  )
  if (changed.length === 0) {
    if (compat === held.compat) return null
    return (
      `STATION_COMPAT is ${compat} and the fingerprint in compat.test.ts was stored at ${held.compat}. Nothing it covers ` +
      'has changed: store the number beside the fingerprint if it was raised for something the fingerprint does not see.'
    )
  }
  if (compat === held.compat) {
    return (
      `What two stations must agree on has changed (${changed.join(', ')}) and STATION_COMPAT is still ${compat}. ` +
      'Raise STATION_COMPAT in compat.ts, then store the new number and fingerprint in compat.test.ts.'
    )
  }
  return `STATION_COMPAT was raised to ${compat}. Store it and the new fingerprint (${changed.join(', ')}) in compat.test.ts.`
}

// The field's tempo, length and time are the page's, and the piece above set them.
afterEach(() => {
  setFieldTempo(DEFAULT_BPM)
  setFieldTime('time', DEFAULT_SIGNATURE)
  setFieldBars(DEFAULT_BARS)
})

describe('the compatibility number', () => {
  it('stands for the messages, operations and words in a piece that the fingerprint holds', () => {
    const now = fingerprint()
    expect(verdict(HELD, now, STATION_COMPAT), `The fingerprint now:\n${JSON.stringify(now, null, 2)}`).toBeNull()
  })

  it('has a piece to read with every field set', () => {
    const now = fingerprint()
    // Every word a stroke can put in its paint, and a clip that carries each field a stroke can set.
    expect(now.paint).toEqual(
      expect.arrayContaining(['auto', 'chance', 'fadeIn', 'fadeOut', 'fixed', 'gain', 'gone', 'mute', 'off', 'pending', 'row', 'rows', 'stay', 'way', 'z']),
    )
    expect(now.clip).toEqual(expect.arrayContaining(['chance', 'muted', 'reversed', 'meta', 'sourceId', 'turns']))
    expect(now.variantMeta).toEqual(['of'])
    expect(Object.keys(now.meta)).toEqual(
      expect.arrayContaining(['age', 'beats', 'chords', 'depth', 'key', 'length', 'markers', 'perform', 'realign', 'start', 'time', 'vibe']),
    )
    expect(now.meta.start).toContain('plugin')
    // A made instrument under the keys, with an edit of the piece's own that has every word an edit can have.
    expect(now.meta.instrument).toEqual(['edits', 'id', 'name'])
    expect(now.soundEdit).toEqual(['end', 'fadeIn', 'fadeOut', 'gainDb', 'sound', 'start'])
  })

  it('says to raise the number when any part of the fingerprint changes without it', () => {
    const now = fingerprint()
    const held = { compat: STATION_COMPAT, fingerprint: now }
    expect(verdict(held, now, STATION_COMPAT)).toBeNull()
    const changes: Partial<Fingerprint>[] = [
      { kinds: [...now.kinds, 'wave'] },
      { operations: now.operations.slice(1) },
      { format: now.format + 1 },
      { clip: [...now.clip, 'warp'] },
      { clipMeta: [...now.clipMeta, 'note'] },
      { paint: [...now.paint, 'tilt'] },
      { variantSource: now.variantSource.slice(1) },
      { variantMeta: [...now.variantMeta, 'amounts'] },
      { soundEdit: [...now.soundEdit, 'tune'] },
      { meta: { ...now.meta, instrument: [...now.meta.instrument, 'layers'] } },
      { meta: { ...now.meta, vibe: [...now.meta.vibe, 'tone'] } },
      { meta: { ...now.meta, swing: ['amount'] } },
    ]
    for (const change of changes) {
      const sentence = verdict(held, { ...now, ...change }, STATION_COMPAT)
      expect(sentence, Object.keys(change)[0]).toContain('Raise STATION_COMPAT in compat.ts')
      expect(sentence).toContain(Object.keys(change)[0])
    }
  })

  it('asks for the new number and fingerprint to be stored once the number is raised', () => {
    const now = fingerprint()
    const held = { compat: STATION_COMPAT, fingerprint: now }
    const raised = verdict(held, { ...now, kinds: [...now.kinds, 'wave'] }, STATION_COMPAT + 1)
    expect(raised).toContain('Store it and the new fingerprint (kinds)')
    expect(verdict(held, now, STATION_COMPAT + 1)).toContain('Nothing it covers has changed')
  })
})
