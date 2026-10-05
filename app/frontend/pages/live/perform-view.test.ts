// What the perform deck and the perform bar of focus mode draw from: the
// words, the cells and the dots worked out from where a performance stands.

import { describe, expect, it, vi } from 'vitest'

import {
  DEFAULT_MORPH_BARS,
  PERFORM_FOLLOW_KINDS,
  emptyPerformSet,
  type PerformFollow,
  type PerformScene,
  type PerformSet,
} from '@kieranklaassen/live-mix'

import { KEYS_TRACK, PerformRig, soundTrack, type PerformSnapshot } from './perform'
import {
  DEFAULT_FOLLOW,
  FOLLOW_TARGETS,
  KEYS_SOUND,
  MORPH_CHOICES,
  QUANTIZE_CHOICES,
  cueIdFor,
  cueSampleId,
  deckSounds,
  followBars,
  followTargetKey,
  followTargetOf,
  followWords,
  freeName,
  lineWords,
  morphOf,
  morphWords,
  nextSceneName,
  sceneDots,
  sceneIdFor,
  silentTracks,
  soundCells,
  standingLine,
  type DeckSound,
} from './perform-view'

// Three painted sounds in the order they were first used, and the keys last.
const BED = soundTrack(7)
const BELL = soundTrack(8)
const WIND = soundTrack(9)
const TRACKS = [BED, BELL, WIND]
const SOUNDS: DeckSound[] = [
  { track: BED, sampleId: 7, name: 'Low hum', colour: 1, kind: 'drone' },
  { track: BELL, sampleId: 8, name: 'Bowl', colour: 2, kind: 'oneshot' },
  { track: WIND, sampleId: 9, name: 'Hill wind', colour: null, kind: null },
  KEYS_SOUND,
]
const REST = { energy: 1, space: 0.5, tone: 0.5 }

function scene(id: string, overrides: Partial<PerformScene> = {}): PerformScene {
  return { id, name: id, rides: {}, dials: {}, ...overrides }
}

function twoScenes(): PerformSet {
  return {
    ...emptyPerformSet(),
    scenes: [
      scene('dawn', { name: 'Dawn', rides: { [BED]: 1, [BELL]: 0 } }),
      scene('night', { name: 'Night', rides: { [BED]: 0.5, [BELL]: 1 } }),
    ],
  }
}

/** Where a performance of the three sounds stands: as composed, but for what a test says. */
function standing(over: Partial<PerformSnapshot> = {}, set: PerformSet = twoScenes()): PerformSnapshot {
  const rig = new PerformRig(set, { bpm: () => 120, seed: () => 1 })
  rig.setPiece(set, TRACKS)
  return { ...rig.snapshot, ...over }
}

const rule = (over: Partial<PerformFollow> = {}): PerformFollow => ({ ...DEFAULT_FOLLOW, ...over })

describe('the words for a line and a morph', () => {
  it('says each line the deck offers as it reads in a sentence', () => {
    expect(QUANTIZE_CHOICES.map((choice) => [choice.label, lineWords(choice.value)])).toEqual([
      ['Now', 'at once'],
      ['Beat', 'on the next beat'],
      ['Bar', 'on the next bar'],
      ['4 bars', 'on the next fourth bar'],
    ])
    // The line every set starts on is among them.
    expect(QUANTIZE_CHOICES.map((choice) => choice.value)).toContain(emptyPerformSet().quantize)
  })

  it('has words for a line the deck does not offer', () => {
    expect(lineWords(8)).toBe('on the next 8 bars')
    expect(lineWords(1)).toBe('on the next bar')
    expect(lineWords({ seconds: 3 })).toBe('on the next line')
  })

  it('says a morph in bars, and a cut as at once', () => {
    const words = ['at once', 'over 1 bar', 'over 2 bars', 'over 4 bars', 'over 8 bars']
    expect(MORPH_CHOICES.map(morphWords)).toEqual(words)
    expect(morphWords(0.5)).toBe('over 0.5 bars')
    expect(morphWords(-1)).toBe('at once')
    // The morph every set starts with is one the deck offers.
    expect(MORPH_CHOICES).toContain(emptyPerformSet().morphBars)
  })
})

describe('the sounds of the piece as the deck lists them', () => {
  it('lists every painted sound that has a stroke, in the order they were first used, then the keys', () => {
    const painted = [
      { sampleId: 7, name: 'Low hum', colour: 1, strokes: 2 },
      { sampleId: 8, name: 'Bowl', colour: 2, strokes: 0 },
      { sampleId: 9, name: 'Hill wind', colour: null, strokes: 1 },
    ]
    // The colour is the one the sound's strokes have on the field; the piece's own where the field has none.
    const colours = new Map([[9, 4]])
    expect(deckSounds(painted, colours, (sampleId) => (sampleId === 7 ? 'drone' : null))).toEqual([
      { track: BED, sampleId: 7, name: 'Low hum', colour: 1, kind: 'drone' },
      { track: WIND, sampleId: 9, name: 'Hill wind', colour: 4, kind: null },
      KEYS_SOUND,
    ])
    // A piece with nothing painted still has the keys.
    expect(deckSounds([], new Map())).toEqual([KEYS_SOUND])
  })

  it('has every sound in, in the order it was given them, the keys last', () => {
    const cells = soundCells(standing(), SOUNDS)
    expect(cells.map((cell) => [cell.track, cell.stand, cell.word, cell.level])).toEqual([
      [BED, 'in', 'In', 1],
      [BELL, 'in', 'In', 1],
      [WIND, 'in', 'In', 1],
      [KEYS_TRACK, 'in', 'In', 1],
    ])
    // Each cell is its sound, with where it stands.
    expect(cells[1]).toMatchObject(SOUNDS[1])
    expect(KEYS_SOUND).toEqual({ track: KEYS_TRACK, sampleId: null, name: 'Keys', colour: null, kind: null })
  })

  it('says a sound that is ridden out is out, and one held between is in at that level', () => {
    const cells = soundCells(standing({ rides: { [BELL]: 0, [WIND]: 0.5, [KEYS_TRACK]: 2 } }), SOUNDS)
    expect(cells.map((cell) => [cell.stand, cell.word, cell.level])).toEqual([
      ['in', 'In', 1],
      ['out', 'Out', 0],
      ['in', 'In', 0.5],
      ['in', 'In', 2],
    ])
  })

  it('says a sound that waits for its line is coming in or going out', () => {
    const cells = soundCells(
      standing({ rides: { [BELL]: 0 }, queuedRides: { [BED]: 0, [BELL]: 1, [WIND]: 0.5, [KEYS_TRACK]: 0 } }),
      SOUNDS,
    )
    expect(cells.map((cell) => [cell.stand, cell.word])).toEqual([
      ['going', 'Going out'],
      ['coming', 'Coming in'],
      // In and staying in, at another level: nothing crosses over.
      ['in', 'In'],
      ['going', 'Going out'],
    ])
    // Until the line it sounds as it stood.
    expect(cells.map((cell) => cell.level)).toEqual([1, 0, 1, 1])
    // Out and waiting to stay out is out.
    expect(soundCells(standing({ rides: { [BELL]: 0 }, queuedRides: { [BELL]: 0 } }), SOUNDS)[1].stand).toBe('out')
  })

  it('says a sound the Energy dial holds down is held by Energy, and never the first sound or the keys', () => {
    const cells = soundCells(standing({ dials: { ...REST, energy: 0 } }), SOUNDS)
    expect(cells.map((cell) => [cell.stand, cell.word, cell.level])).toEqual([
      ['in', 'In', 1],
      ['low', 'Energy', 0],
      ['low', 'Energy', 0],
      ['in', 'In', 1],
    ])
  })

  it('has a sound in once Energy has reached it, at the scene’s ride times what Energy leaves of it', () => {
    const cells = soundCells(standing({ rides: { [BELL]: 0.5 }, dials: { ...REST, energy: 0.375 } }), SOUNDS)
    expect(cells[1].stand).toBe('in')
    expect(cells[1].level).toBeCloseTo(0.25)
    expect(cells[2]).toMatchObject({ stand: 'low', level: 0 })
  })

  it('says out before it says Energy, and coming in before either', () => {
    const low = { ...REST, energy: 0 }
    const out = soundCells(standing({ rides: { [BELL]: 0 }, dials: low }), SOUNDS)[1]
    expect(out).toMatchObject({ stand: 'out', word: 'Out' })
    expect(
      soundCells(standing({ rides: { [BELL]: 0 }, queuedRides: { [BELL]: 1 }, dials: low }), SOUNDS)[1],
    ).toMatchObject({ stand: 'coming', level: 0 })
  })

  it('reads a sound a scene rides but the deck does not list as nothing to draw', () => {
    expect(soundCells(standing({ rides: { [soundTrack(404)]: 0 } }), SOUNDS).map((cell) => cell.stand)).toEqual([
      'in',
      'in',
      'in',
      'in',
    ])
    expect(soundCells(standing(), [])).toEqual([])
  })
})

describe('the sounds nothing is heard of', () => {
  it('is none for a piece as composed', () => {
    expect(silentTracks(standing())).toBe('')
    expect(silentTracks(standing({ rides: { [BED]: 1, [BELL]: 0.5 } }))).toBe('')
  })

  it('names the sounds a scene or a hand has out, in one text', () => {
    expect(silentTracks(standing({ rides: { [BELL]: 0 } }))).toBe(BELL)
    expect(silentTracks(standing({ rides: { [KEYS_TRACK]: 0, [WIND]: 0, [BED]: 0.001 } }))).toBe(
      `${BED} ${WIND} ${KEYS_TRACK}`,
    )
  })

  it('names the sounds the Energy dial holds down', () => {
    expect(silentTracks(standing({ dials: { ...REST, energy: 0 } }))).toBe(`${BELL} ${WIND}`)
    expect(silentTracks(standing({ dials: { ...REST, energy: 0.375 } }))).toBe(WIND)
    expect(silentTracks(standing({ dials: { ...REST, energy: 1 } }))).toBe('')
    // Out by a scene and held by Energy is said once.
    expect(silentTracks(standing({ rides: { [WIND]: 0 }, dials: { ...REST, energy: 0 } }))).toBe(`${BELL} ${WIND}`)
  })

  it('is the same text while a sound moves without crossing over', () => {
    const texts = [0.2, 0.3, 0.45].map((energy) => silentTracks(standing({ dials: { ...REST, energy } })))
    expect(new Set(texts)).toEqual(new Set([WIND]))
    const ridden = [1, 0.6, 0.1].map((ride) => silentTracks(standing({ rides: { [BELL]: ride } })))
    expect(new Set(ridden)).toEqual(new Set(['']))
  })

  it('does not count a sound that still waits for its line', () => {
    expect(silentTracks(standing({ queuedRides: { [BELL]: 0 } }))).toBe('')
    expect(silentTracks(standing({ rides: { [BELL]: 0 }, queuedRides: { [BELL]: 1 } }))).toBe(BELL)
  })

  it('reads a set with no Energy dial by its rides alone', () => {
    const bare = standing({ rides: { [BELL]: 0 } })
    expect(silentTracks({ ...bare, set: { ...bare.set, dials: [] }, dials: {} })).toBe(BELL)
  })
})

describe('a scene’s row of dots', () => {
  it('has a dot for each sound: in, out, or left as it is', () => {
    const dots = sceneDots(scene('thin', { rides: { [BED]: 0.5, [BELL]: 0, [KEYS_TRACK]: 0.001 } }), SOUNDS)
    expect(dots).toEqual([
      { track: BED, colour: 1, stand: 'in' },
      { track: BELL, colour: 2, stand: 'out' },
      { track: WIND, colour: null, stand: 'leaves' },
      // Too quiet to hear is out.
      { track: KEYS_TRACK, colour: null, stand: 'out' },
    ])
  })

  it('has no dot for a sound the scene names and the piece no longer has', () => {
    expect(sceneDots(scene('old', { rides: { [soundTrack(404)]: 1 } }), SOUNDS).map((dot) => dot.stand)).toEqual([
      'leaves',
      'leaves',
      'leaves',
      'leaves',
    ])
  })
})

describe('what a scene does when its time is up', () => {
  it('is nothing to say for a scene that stays', () => {
    expect(followWords(scene('dawn'), twoScenes())).toBe('')
  })

  it('is said in a few words, a scene by its name', () => {
    const set = twoScenes()
    expect(followWords(scene('dawn', { follow: DEFAULT_FOLLOW }), set)).toBe('next, after 8 bars')
    const split = rule({ a: { scene: 'night' }, b: 'other', chance: 0.7, after: { unit: 'bars', value: 1 } })
    expect(followWords(scene('dawn', { follow: split }), set)).toBe('Night 70%, any other 30%, after 1 bar')
    expect(followWords(scene('dawn', { follow: rule({ after: { unit: 'seconds', value: 30 } }) }), set)).toBe(
      'next, after 30 s',
    )
    // A scene that has gone since reads as staying.
    expect(followWords(scene('dawn', { follow: rule({ a: { scene: 'gone' }, chance: 0.5 }) }), set)).toBe(
      'stay, after 8 bars',
    )
  })
})

describe('the line on where a performance stands', () => {
  it('says the piece is as composed, or played by hand', () => {
    expect(standingLine(standing(), null)).toBe('As composed')
    expect(standingLine(standing({ performing: true }), null)).toBe('By hand')
  })

  it('names the scene in play', () => {
    expect(standingLine(standing({ scene: 'night', performing: true }), null)).toBe('Night')
    // A scene the set no longer has is nothing to name.
    expect(standingLine(standing({ scene: 'gone', performing: true }), null)).toBe('By hand')
  })

  it('says what waits, and in how many beats while it is counted', () => {
    const waiting = standing({ scene: 'dawn', queued: 'night', performing: true })
    expect(standingLine(waiting, 3)).toBe('Dawn · Night in 3 beats')
    expect(standingLine(waiting, 1)).toBe('Dawn · Night in 1 beat')
    expect(standingLine(standing({ queued: 'dawn' }), 2)).toBe('As composed · Dawn in 2 beats')
    // Where the line has dots around it already, the two are told apart by what the caller gives.
    expect(standingLine(waiting, 3, ' → ')).toBe('Dawn → Night in 3 beats')
  })

  it('says the line it waits for where there is no count', () => {
    const waiting = standing({ scene: 'dawn', queued: 'night', performing: true })
    expect(standingLine(waiting, null)).toBe('Dawn · Night on the next bar')
    const onFour = { ...waiting, set: { ...waiting.set, quantize: 4 } }
    expect(standingLine(onFour, null)).toBe('Dawn · Night on the next fourth bar')
    // A count with nothing waiting is not said.
    expect(standingLine(standing({ scene: 'dawn', performing: true }), 3)).toBe('Dawn')
    expect(standingLine(standing({ scene: 'dawn', queued: 'gone', performing: true }), 3)).toBe('Dawn')
  })
})

describe('names and ids for what is added to a set', () => {
  it('names the next scene by its place, past any name already taken', () => {
    expect(nextSceneName(emptyPerformSet())).toBe('Scene 1')
    expect(nextSceneName(twoScenes())).toBe('Scene 3')
    const taken = { ...twoScenes(), scenes: [scene('a', { name: 'Scene 3' }), scene('b', { name: 'Scene 4' })] }
    expect(nextSceneName(taken)).toBe('Scene 5')
    // A name freed by a delete further down is not gone back for.
    expect(nextSceneName({ ...taken, scenes: [scene('b', { name: 'Scene 4' })] })).toBe('Scene 2')
  })

  it('passes a name another scene has in other capitals, since a scene is gone to by name however it is typed', () => {
    expect(nextSceneName({ ...twoScenes(), scenes: [scene('a', { name: 'scene 2' })] })).toBe('Scene 3')
    expect(nextSceneName({ ...twoScenes(), scenes: [scene('a', { name: 'SCENE 2 ' })] })).toBe('Scene 3')
  })

  it('keeps a name nothing else has, and numbers one that is taken', () => {
    expect(freeName([], 'Dusk')).toBe('Dusk')
    expect(freeName(['Dawn', 'Night'], 'Dusk')).toBe('Dusk')
    expect(freeName(['Dusk'], 'Dusk')).toBe('Dusk 2')
    expect(freeName(['Dusk', 'Dusk 2'], 'Dusk')).toBe('Dusk 3')
    // The first number that is free, not one past the highest.
    expect(freeName(['Dusk', 'Dusk 3'], 'Dusk')).toBe('Dusk 2')
    expect(freeName(['Dusk 2', 'Dusk 3'], 'Dusk')).toBe('Dusk')
  })

  it('takes a name typed in other capitals as the same name, and keeps it as it was typed', () => {
    expect(freeName(['dusk'], 'Dusk')).toBe('Dusk 2')
    // A name that ends in a number counts on from it.
    expect(freeName(['Dusk 2'], 'Dusk 2')).toBe('Dusk 3')
    expect(freeName(['Dusk 2', 'Dusk 3'], 'dusk 2')).toBe('dusk 4')
    expect(freeName(['DUSK', 'dusk 2'], 'Dusk')).toBe('Dusk 3')
    expect(freeName(['Dusk'], 'dusk')).toBe('dusk 2')
  })

  it('takes a number too long to count on from as part of the name', () => {
    // Past 2^53 one more is the same number again: the count stood still on a name that was taken, and
    // the page with it. The guard makes a count that never ends a failure and not a hang.
    const has = Set.prototype.has
    let asked = 0
    const guard = vi.spyOn(Set.prototype, 'has').mockImplementation(function (this: Set<unknown>, value: unknown) {
      asked += 1
      if (asked > 1000) throw new Error('freeName is still counting after a thousand names')
      return has.call(this, value)
    })
    try {
      expect(freeName(['Dusk 10000000000000000'], 'Dusk 10000000000000000')).toBe('Dusk 10000000000000000 2')
      expect(freeName(['Dusk 10000000000000000', 'Dusk 10000000000000000 2'], 'dusk 10000000000000000')).toBe(
        'dusk 10000000000000000 3',
      )
      // A date and a time to the millisecond, as a scene might be named: no number a count can hold, so
      // its copy was numbered one out (…124), and the copy of that one was the name that never ended.
      expect(freeName(['Dusk 20261005123045123'], 'Dusk 20261005123045123')).toBe('Dusk 20261005123045123 2')
      // Every number a count can hold is counted on from as it always was: sixteen figures, noughts in front.
      expect(freeName(['Dusk 999999999999999'], 'Dusk 999999999999999')).toBe('Dusk 1000000000000000')
      expect(freeName(['Dusk 2026100512304512'], 'Dusk 2026100512304512')).toBe('Dusk 2026100512304513')
      expect(freeName(['Dusk 00000000000000000007'], 'Dusk 00000000000000000007')).toBe('Dusk 8')
      // The last one a count can hold, 2^53 - 1: the number after it cannot be told from the one after that.
      expect(freeName(['Dusk 9007199254740990'], 'Dusk 9007199254740990')).toBe('Dusk 9007199254740991')
      expect(freeName(['Dusk 9007199254740991'], 'Dusk 9007199254740991')).toBe('Dusk 9007199254740991 2')
    } finally {
      guard.mockRestore()
    }
  })

  it('makes an id from a scene’s name that no scene has', () => {
    const set = twoScenes()
    expect(sceneIdFor(set, 'Scene 3')).toBe('scene-3')
    expect(sceneIdFor(set, '  Low & Slow!  ')).toBe('low-slow')
    expect(sceneIdFor(set, 'Dawn')).toBe('dawn-2')
    expect(sceneIdFor({ ...set, scenes: [...set.scenes, scene('dawn-2')] }, 'dawn')).toBe('dawn-3')
    // A name with nothing to make an id of.
    expect(sceneIdFor(set, '***')).toBe('scene')
    expect(sceneIdFor({ ...set, scenes: [scene('scene')] }, '')).toBe('scene-2')
    // An accent is dropped with the letter kept; a long name is cut.
    expect(sceneIdFor(set, 'Café')).toBe('cafe')
    expect(sceneIdFor(set, 'a very long name for a scene indeed').length).toBeLessThanOrEqual(24)
    expect(sceneIdFor(set, 'a name that is cut right at a gap').endsWith('-')).toBe(false)
  })

  it('makes an id for a cue among the cues, whatever the scenes are called', () => {
    const set = { ...twoScenes(), cues: [{ id: 'bell', name: 'Bell', sample: '8' }] }
    expect(cueIdFor(set, 'Bell')).toBe('bell-2')
    expect(cueIdFor(set, 'Dawn')).toBe('dawn')
    expect(cueIdFor(set, '…')).toBe('cue')
  })

  it('reads the sample a cue plays as the number the page knows it by', () => {
    expect(cueSampleId({ id: 'bell', name: 'Bell', sample: '8' })).toBe(8)
    expect(cueSampleId({ id: 'bell', name: 'Bell', sample: '1000000123' })).toBe(1_000_000_123)
    expect(cueSampleId({ id: 'bell', name: 'Bell', sample: '' })).toBeNull()
    expect(cueSampleId({ id: 'bell', name: 'Bell', sample: '0x10' })).toBeNull()
    expect(cueSampleId({ id: 'bell', name: 'Bell', sample: '-4' })).toBe(-4)
    // One that names something else: a sample of a game's own.
    expect(cueSampleId({ id: 'bell', name: 'Bell', sample: 'bell' })).toBeNull()
    expect(cueSampleId({ id: 'bell', name: 'Bell', sample: '1.5' })).toBeNull()
  })
})

describe('how a scene comes in and hands over, as the editor reads it', () => {
  it('takes a scene’s own morph, a cut too, and the set’s for one that has none', () => {
    const set = { ...twoScenes(), morphBars: 4 }
    expect(morphOf(scene('a', { morphBars: 8 }), set)).toBe(8)
    expect(morphOf(scene('a', { morphBars: 0 }), set)).toBe(0)
    expect(morphOf(scene('a'), set)).toBe(4)
    expect(morphOf(scene('a'), emptyPerformSet())).toBe(DEFAULT_MORPH_BARS)
  })

  it('lists every target a rule can name but a scene, each once', () => {
    expect([...FOLLOW_TARGETS.map((target) => target.value)].sort()).toEqual([...PERFORM_FOLLOW_KINDS].sort())
    expect(FOLLOW_TARGETS.map((target) => target.label)).toEqual([
      'Next',
      'Previous',
      'First',
      'Last',
      'Any',
      'Any other',
      'Stay',
    ])
  })

  it('writes a target as the text a select holds, and reads it back', () => {
    for (const { value } of FOLLOW_TARGETS) {
      expect(followTargetKey(value)).toBe(value)
      expect(followTargetOf(followTargetKey(value))).toBe(value)
    }
    expect(followTargetKey({ scene: 'night' })).toBe('scene:night')
    expect(followTargetOf('scene:night')).toEqual({ scene: 'night' })
    // An id with a colon of its own comes back whole.
    expect(followTargetOf(followTargetKey({ scene: 'part:two' }))).toEqual({ scene: 'part:two' })
    // A text that is no target stays.
    expect(followTargetOf('sideways')).toBe('stay')
    expect(followTargetOf('')).toBe('stay')
  })

  it('gives a scene its first rule: on to the next after eight bars, every time', () => {
    expect(DEFAULT_FOLLOW).toEqual({ a: 'next', b: 'stay', chance: 1, after: { unit: 'bars', value: 8 } })
    expect(followBars(DEFAULT_FOLLOW)).toBe(8)
  })

  it('reads how long a rule waits in bars, one in seconds as the bars nearest to it at 120', () => {
    expect(followBars(rule({ after: { unit: 'bars', value: 3 } }))).toBe(3)
    expect(followBars(rule({ after: { unit: 'seconds', value: 16 } }))).toBe(8)
    expect(followBars(rule({ after: { unit: 'seconds', value: 5 } }))).toBe(3)
    // Never less than a bar.
    expect(followBars(rule({ after: { unit: 'seconds', value: 0.2 } }))).toBe(1)
  })
})
