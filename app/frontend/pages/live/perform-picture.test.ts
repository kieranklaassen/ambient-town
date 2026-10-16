// What the picture is told of a performance: how much of the sounds are in, how long the last move takes, and
// what a person or the agent is told of it in words.

import { describe, expect, it } from 'vitest'

import {
  DEFAULT_DIAL_GLIDE_SECONDS,
  DEFAULT_RESET_SECONDS,
  emptyPerformSet,
  type PerformScene,
  type PerformSet,
  type StorageLike,
} from '@kieranklaassen/live-mix'
import { DIAL_REST_SPAN, emptyVisualSet, fullnessOf, type Visual, type VisualSet } from '@kieranklaassen/live-mix/visuals'

import { TONE_DEAD } from '@/audio/tone-stage'

import { KEYS_TRACK, PerformRig, energyOf, soundTrack, type PerformSnapshot } from './perform'
import {
  PERFORM_PICTURE_STORAGE_KEY,
  PerformWatch,
  moveSeconds,
  performPicture,
  performShares,
  pictureFollows,
  pictureWords,
} from './perform-picture'
import { storeSwitch } from './workstation-layout'

// Four painted sounds in the order they were first used.
const BED = soundTrack(7)
const BELL = soundTrack(8)
const WIND = soundTrack(9)
const RAIN = soundTrack(10)
const TRACKS = [BED, BELL, WIND, RAIN]
/** A bar at 120 beats a minute, four beats to the bar. */
const BAR_SEC = 2

function scene(id: string, overrides: Partial<PerformScene> = {}): PerformScene {
  return { id, name: id, rides: {}, dials: {}, ...overrides }
}

function aSet(): PerformSet {
  return {
    ...emptyPerformSet(),
    morphBars: 2,
    scenes: [
      scene('dawn', { name: 'Dawn', rides: { [BED]: 1, [BELL]: 0, [WIND]: 0, [RAIN]: 1 }, morphBars: 4 }),
      scene('night', { name: 'Night', rides: { [BED]: 1, [BELL]: 0, [WIND]: 0, [RAIN]: 0 } }),
    ],
  }
}

/** Where a performance of the sounds stands: as composed, but for what a test says. */
function standing(over: Partial<PerformSnapshot> = {}, tracks: readonly string[] = TRACKS): PerformSnapshot {
  const set = aSet()
  const rig = new PerformRig(set, { bpm: () => 120, seed: () => 1 })
  rig.setPiece(set, tracks)
  return { ...rig.snapshot, ...over }
}

const REST = { energy: 1, space: 0.5, tone: 0.5 }

/** The shares of a performance of those sounds. */
function shares(over: Partial<PerformSnapshot> = {}, tracks: readonly string[] = TRACKS) {
  return performShares(standing(over, tracks), tracks)
}

function visual(id: string, over: Partial<Visual> = {}): Visual {
  return { id, kind: 'dot-globe', variation: 0, stroke: null, lane: 0, beat: 0, beats: null, knobs: {}, ...over }
}

function visuals(list: Visual[]): VisualSet {
  return { ...emptyVisualSet(), list }
}

describe('how much of the sounds a performance leaves in', () => {
  it('reads a piece as composed as all of them, both ways', () => {
    expect(shares()).toEqual({ rides: 1, ladder: 1 })
  })

  it('counts what the rides leave in above the one sound that never leaves', () => {
    // Two of four out: one of the three that can leave is still in.
    expect(shares({ rides: { [BELL]: 0, [WIND]: 0 } }).rides).toBeCloseTo(1 / 3)
    expect(shares({ rides: { [BELL]: 0, [WIND]: 0, [RAIN]: 0 } }).rides).toBe(0)
    // A sound held between counts as far as it is in.
    expect(shares({ rides: { [BELL]: 0.5 } }).rides).toBeCloseTo(2.5 / 3)
  })

  it('reads the Energy dial apart from the rides', () => {
    const down = shares({ dials: { ...REST, energy: 0 } })
    expect(down).toEqual({ rides: 1, ladder: 0 })
    const half = shares({ dials: { ...REST, energy: 0.5 } }).ladder
    expect(half).toBeGreaterThan(0)
    expect(half).toBeLessThan(1)
  })

  it('counts a sound once that the Energy dial and a hand both have out', () => {
    // Energy half way holds some of the sounds out. One of those taken out by hand as well changes nothing.
    const half = standing({ dials: { ...REST, energy: 0.5 } })
    const held = TRACKS.filter((track) => energyOf(half.set, half.dials, track) === 0)
    const through = TRACKS.filter((track) => energyOf(half.set, half.dials, track) === 1)
    expect(held.length).toBeGreaterThan(0)
    expect(through.length).toBeGreaterThan(1)
    expect(performShares({ ...half, rides: { [held[0]]: 0 } }, TRACKS)).toEqual(performShares(half, TRACKS))
    // One that Energy lets through, taken out by hand, is one sound fewer of those that are in.
    const fewer = performShares({ ...half, rides: { [through[through.length - 1]]: 0 } }, TRACKS)
    expect(fewer.ladder).toBe(performShares(half, TRACKS).ladder)
    expect(fewer.rides).toBeLessThan(1)
  })

  it('multiplies to the sounds that are in, wherever the dial and the rides stand', () => {
    for (const energy of [0, 0.2, 0.35, 0.5, 0.65, 0.8, 1]) {
      for (const rides of [{}, { [BELL]: 0 }, { [RAIN]: 0 }, { [BED]: 0.5, [WIND]: 0 }, { [BELL]: 0, [WIND]: 0, [RAIN]: 0 }]) {
        const state = standing({ dials: { ...REST, energy }, rides })
        let sounding = 0
        for (const track of TRACKS) {
          sounding += energyOf(state.set, state.dials, track) * Math.min(1, state.rides[track] ?? 1)
        }
        const full = Math.min(1, Math.max(0, (sounding - 1) / (TRACKS.length - 1)))
        expect(fullnessOf(performShares(state, TRACKS)), `Energy ${energy}`).toBeCloseTo(full, 9)
      }
    }
  })

  it('leaves the keys out of the count', () => {
    expect(shares({ rides: { [KEYS_TRACK]: 0 } })).toEqual({ rides: 1, ladder: 1 })
  })

  it('counts a ride above 1 as 1', () => {
    expect(shares({ rides: { [BED]: 2, [BELL]: 0 } }).rides).toBeCloseTo(2 / 3)
  })

  it('reads a piece of one painted sound, or none, as full at any Energy', () => {
    const low = { dials: { ...REST, energy: 0 }, rides: { [BED]: 0 } }
    expect(shares(low, [BED])).toEqual({ rides: 1, ladder: 1 })
    expect(shares(low, [])).toEqual({ rides: 1, ladder: 1 })
  })
})

describe('how long the move that was made last takes', () => {
  const composed = standing()

  it('takes a scene its own morph, and the set’s where it has none', () => {
    const dawn = { ...composed, scene: 'dawn', rides: { [BELL]: 0, [WIND]: 0 } }
    expect(moveSeconds(composed, dawn, BAR_SEC)).toBe(4 * BAR_SEC)
    const night = { ...dawn, scene: 'night', rides: { [BELL]: 0, [WIND]: 0, [RAIN]: 0 } }
    expect(moveSeconds(dawn, night, BAR_SEC)).toBe(2 * BAR_SEC)
    // At another tempo the same bars are other seconds.
    expect(moveSeconds(dawn, night, 3)).toBe(6)
  })

  it('takes a sound brought in or out by hand the set’s morph', () => {
    const out = { ...composed, rides: { [BELL]: 0 } }
    expect(moveSeconds(composed, out, BAR_SEC)).toBe(2 * BAR_SEC)
    // The last one brought back in keeps its ride listed, so it is no Reset.
    expect(moveSeconds(out, { ...out, rides: { [BELL]: 1 } }, BAR_SEC)).toBe(2 * BAR_SEC)
  })

  it('follows a dial turned by hand as fast as the sound does', () => {
    const turned = { ...composed, performing: true, dials: { ...REST, tone: 0 } }
    expect(moveSeconds(composed, turned, BAR_SEC)).toBe(DEFAULT_DIAL_GLIDE_SECONDS)
  })

  it('takes Reset half a second, with a scene in play or without', () => {
    const dawn = { ...composed, scene: 'dawn', rides: { [BELL]: 0, [WIND]: 0 }, dials: { ...REST, tone: 0 } }
    expect(moveSeconds(dawn, composed, BAR_SEC)).toBe(DEFAULT_RESET_SECONDS)
    const byHand = { ...composed, rides: { [BELL]: 0, [WIND]: 0 } }
    expect(moveSeconds(byHand, { ...composed, rides: {} }, BAR_SEC)).toBe(DEFAULT_RESET_SECONDS)
    // A scene that sets only dials leaves no ride: leaving it is still half a second.
    const dialsOnly = { ...composed, scene: 'dawn', dials: { ...REST, space: 1 } }
    expect(moveSeconds(dialsOnly, composed, BAR_SEC)).toBe(DEFAULT_RESET_SECONDS)
    // Dials turned by hand and nothing else: what brings the piece back as composed is read as Reset.
    const turned = { ...composed, performing: true, dials: { ...REST, tone: 0, space: 1 } }
    expect(moveSeconds(turned, composed, BAR_SEC)).toBe(DEFAULT_RESET_SECONDS)
    // One of two dials put back by hand is still a hand's turn.
    expect(moveSeconds(turned, { ...turned, dials: { ...REST, space: 1 } }, BAR_SEC)).toBe(DEFAULT_DIAL_GLIDE_SECONDS)
  })

  it('reads no new move where nothing the picture follows has changed', () => {
    expect(moveSeconds(composed, composed, BAR_SEC)).toBeNull()
    expect(moveSeconds(composed, { ...composed, queued: 'dawn', following: false }, BAR_SEC)).toBeNull()
    // The first reading has nothing before it.
    expect(moveSeconds(null, composed, BAR_SEC)).toBeNull()
  })
})

describe('the reading the desk is handed', () => {
  it('keeps the seconds of the last move until another is made', () => {
    const watch = new PerformWatch()
    const composed = standing()
    expect(watch.read(composed, TRACKS, BAR_SEC)).toEqual({ rides: 1, ladder: 1, overSec: DEFAULT_DIAL_GLIDE_SECONDS })
    const dawn = { ...composed, scene: 'dawn', rides: { [BELL]: 0, [WIND]: 0 } }
    const read = watch.read(dawn, TRACKS, BAR_SEC)
    expect(read.overSec).toBe(4 * BAR_SEC)
    expect(read.rides).toBeCloseTo(1 / 3)
    // Read again every frame: the same answer, and the same object while nothing changes.
    expect(watch.read(dawn, TRACKS, BAR_SEC)).toBe(read)
    // A cue waiting changes the snapshot and not the move.
    expect(watch.read({ ...dawn, queued: 'night' }, TRACKS, BAR_SEC).overSec).toBe(4 * BAR_SEC)
    expect(watch.read(composed, TRACKS, BAR_SEC).overSec).toBe(DEFAULT_RESET_SECONDS)
  })

  it('takes the seconds the engine said the move takes, ahead of what the snapshot looks like', () => {
    const watch = new PerformWatch()
    const composed = standing()
    watch.read(composed, TRACKS, BAR_SEC)
    // A sound cut out at once, as a turn of a pad's encoder does it: read off the snapshot it is the set's morph.
    const cut = { ...composed, performing: true, rides: { [BELL]: 0 } }
    watch.moved(0)
    expect(watch.read(cut, TRACKS, BAR_SEC).overSec).toBe(0)
    // A scene gone to again after a dial was turned by hand glides the dial back over its morph.
    const dawn = { ...composed, performing: true, scene: 'dawn', rides: { [BELL]: 0, [WIND]: 0 } }
    watch.moved(4 * BAR_SEC)
    watch.read(dawn, TRACKS, BAR_SEC)
    const turned = { ...dawn, dials: { ...REST, tone: 0 } }
    watch.moved(DEFAULT_DIAL_GLIDE_SECONDS)
    expect(watch.read(turned, TRACKS, BAR_SEC).overSec).toBe(DEFAULT_DIAL_GLIDE_SECONDS)
    watch.moved(4 * BAR_SEC)
    expect(watch.read(dawn, TRACKS, BAR_SEC).overSec).toBe(4 * BAR_SEC)
    // What was said is used once: a move the engine did not report is read off the snapshot again.
    expect(watch.read({ ...dawn, queued: 'night' }, TRACKS, BAR_SEC).overSec).toBe(4 * BAR_SEC)
    expect(watch.read(composed, TRACKS, BAR_SEC).overSec).toBe(DEFAULT_RESET_SECONDS)
  })
})

describe('what the performance does to the picture, in words', () => {
  const three = visuals([visual('a'), visual('b'), visual('c')])

  it('says nothing is moved for a piece as composed', () => {
    const picture = performPicture(standing(), TRACKS, three, true)
    expect(picture).toMatchObject({ on: true, moves: [], full: 1, whole: 3, shown: 3, causes: [] })
    expect(pictureWords(picture)).toBeNull()
  })

  it('names the Energy dial when it took the sounds out', () => {
    const picture = performPicture(standing({ dials: { ...REST, energy: 0 } }), TRACKS, three, true)
    expect(picture.full).toBe(0)
    expect(picture.shown).toBe(1)
    expect(picture.causes).toEqual([{ by: 'energy' }])
    expect(picture.moves).toEqual([{ from: 'sounds', does: 'thins', amount: 1 }])
    expect(pictureWords(picture)).toBe('Now the Energy dial has thinned it to 1 of its 3 visuals. Reset gives the picture back.')
  })

  it('names the scene by its name, and a hand, each for the sounds it took out', () => {
    const dawn = standing({ scene: 'dawn', rides: { [BED]: 1, [BELL]: 0, [WIND]: 0, [RAIN]: 1 } })
    expect(performPicture(dawn, TRACKS, three, true).causes).toEqual([{ by: 'scene', name: 'Dawn', tracks: [BELL, WIND] }])
    const byHand = standing({ rides: { [BELL]: 0, [WIND]: 0 } })
    const picture = performPicture(byHand, TRACKS, three, true)
    expect(picture.causes).toEqual([{ by: 'hand', tracks: [BELL, WIND] }])
    expect(pictureWords(picture)).toMatch(/^Now sounds taken out by hand have thinned it to 2 of its 3 visuals\./)
    // A scene in play and a sound it left alone, taken out by hand, with Energy down: all three are named.
    const all = standing({
      scene: 'dawn',
      rides: { [BED]: 1, [BELL]: 0, [WIND]: 0, [RAIN]: 0 },
      dials: { ...REST, energy: 0.5 },
    })
    expect(performPicture(all, TRACKS, three, true).causes).toEqual([
      { by: 'energy' },
      { by: 'scene', name: 'Dawn', tracks: [BELL, WIND] },
      { by: 'hand', tracks: [RAIN] },
    ])
  })

  it('says what Tone and Space do, each way', () => {
    const low = performPicture(standing({ dials: { ...REST, tone: 0, space: 1 } }), TRACKS, three, true)
    expect(low.moves.map((move) => [move.from, move.does])).toEqual([
      ['tone', 'softens'],
      ['space', 'rings'],
    ])
    expect(pictureWords(low)).toBe('Now Tone softens and dims it, and Space lets its light ring on. Reset gives the picture back.')
    const high = performPicture(standing({ dials: { ...REST, tone: 1, space: 0 } }), TRACKS, three, true)
    expect(pictureWords(high)).toBe('Now Tone takes its broad light away, and Space cuts its trails short. Reset gives the picture back.')
  })

  it('counts only the visuals that paint for the whole piece', () => {
    const mixed = visuals([visual('a'), visual('linked', { stroke: 'stroke-1' }), visual('stretch', { beats: 8 }), visual('b')])
    const picture = performPicture(standing({ dials: { ...REST, energy: 0 } }), TRACKS, mixed, true)
    expect(picture).toMatchObject({ whole: 2, shown: 1 })
  })

  it('says a thinned piece with one visual, or none, in other words', () => {
    const down = standing({ dials: { ...REST, energy: 0 } })
    expect(pictureWords(performPicture(down, TRACKS, visuals([visual('a')]), true))).toBe('Now the Energy dial has it dimmer and further off. Reset gives the picture back.')
    expect(pictureWords(performPicture(down, TRACKS, visuals([]), true))).toBe('Now the Energy dial has it dimmer and further off. Reset gives the picture back.')
  })

  it('reports no move while the link is off', () => {
    const picture = performPicture(standing({ dials: { ...REST, energy: 0, tone: 0 } }), TRACKS, three, false)
    expect(picture).toMatchObject({ on: false, moves: [], full: 1, whole: 3, shown: 3, causes: [] })
    expect(pictureWords(picture)).toBeNull()
  })
})

describe('the rest of Tone', () => {
  it('is the same span in the picture as in the sound', () => {
    expect(DIAL_REST_SPAN).toBe(TONE_DEAD)
  })
})

describe('the switch as the browser keeps it', () => {
  function storage(): StorageLike {
    const kept = new Map<string, string>()
    return {
      getItem: (key: string) => kept.get(key) ?? null,
      setItem: (key: string, value: string) => void kept.set(key, value),
      removeItem: (key: string) => void kept.delete(key),
    }
  }

  it('is on with nothing kept, off once kept off, and on again once kept on', () => {
    const kept = storage()
    expect(pictureFollows(kept)).toBe(true)
    expect(pictureFollows(null)).toBe(true)
    storeSwitch(kept, PERFORM_PICTURE_STORAGE_KEY, false)
    expect(pictureFollows(kept)).toBe(false)
    storeSwitch(kept, PERFORM_PICTURE_STORAGE_KEY, true)
    expect(pictureFollows(kept)).toBe(true)
  })
})
