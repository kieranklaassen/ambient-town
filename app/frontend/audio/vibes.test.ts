import { describe, expect, it } from 'vitest'

import {
  DEFAULT_SPACE,
  GRAIN_ECHOES_PER_SEC,
  MAX_SPACE_DRIFT_CENTS,
  MAX_SPACE_DRIVE_DB,
  MAX_SPACE_LEVEL_DB,
  MIN_SPACE_LEVEL_DB,
  ScoreDocument,
  createScore,
} from '@kieranklaassen/live-mix'

import {
  CLEAN_VIBE,
  DEFAULT_VIBE_AMOUNT,
  MEDIA,
  NO_VIBE,
  VIBES,
  VIBE_META,
  clampVibeAmount,
  isVibeId,
  readVibe,
  sameVibe,
  vibeMedium,
  vibeOf,
  vibeRoom,
  vibeSettingOf,
  vibeStrength,
} from './vibes'

describe('the vibes', () => {
  it('start with the clean one, which changes nothing', () => {
    expect(VIBES[0].id).toBe(CLEAN_VIBE)
    expect(VIBES[0].room).toEqual({})
    expect(VIBES[0].medium).toBeNull()
    expect(NO_VIBE).toEqual({ id: CLEAN_VIBE, amount: DEFAULT_VIBE_AMOUNT })
  })

  it('each have an id of their own, a name and words for what they sound like', () => {
    expect(new Set(VIBES.map((vibe) => vibe.id)).size).toBe(VIBES.length)
    expect(new Set(VIBES.map((vibe) => vibe.name)).size).toBe(VIBES.length)
    for (const vibe of VIBES) {
      expect(vibe.id, vibe.id).toMatch(/^[a-z]+$/)
      expect(vibe.text.length, vibe.id).toBeGreaterThan(20)
    }
  })

  it('every vibe but the clean one changes the room, and stays inside what a room can be', () => {
    for (const vibe of VIBES.slice(1)) {
      expect(Object.keys(vibe.room).length, vibe.id).toBeGreaterThan(0)
      const room = { ...DEFAULT_SPACE, ...vibe.room }
      expect(room.decaySec, vibe.id).toBeGreaterThan(1)
      expect(room.decaySec, vibe.id).toBeLessThanOrEqual(12)
      expect(room.brightHz, vibe.id).toBeGreaterThan(room.darkHz)
      expect(room.levelDb, vibe.id).toBeGreaterThanOrEqual(MIN_SPACE_LEVEL_DB)
      expect(room.levelDb, vibe.id).toBeLessThanOrEqual(MAX_SPACE_LEVEL_DB)
      expect(room.grain, vibe.id).toBeGreaterThanOrEqual(0)
      expect(room.grain, vibe.id).toBeLessThanOrEqual(1)
      expect(room.driveDb, vibe.id).toBeGreaterThanOrEqual(0)
      expect(room.driveDb, vibe.id).toBeLessThanOrEqual(MAX_SPACE_DRIVE_DB)
      expect(room.driftCents, vibe.id).toBeGreaterThanOrEqual(0)
      expect(room.driftCents, vibe.id).toBeLessThanOrEqual(MAX_SPACE_DRIFT_CENTS)
    }
    // A rough room is still a room: there is something to hear between the echoes.
    expect(GRAIN_ECHOES_PER_SEC).toBeGreaterThan(0)
  })

  it('a medium is one the device has, with every amount a part of one', () => {
    const media = VIBES.flatMap((vibe) => (vibe.medium ? [vibe.medium] : []))
    // Each medium is the heart of one vibe; the two with none are rooms only.
    expect(media.map((medium) => medium.medium).sort()).toEqual([...MEDIA].sort())
    expect(VIBES.filter((vibe) => vibe.id !== CLEAN_VIBE && !vibe.medium).map((vibe) => vibe.id)).toEqual([
      'fog',
      'glass',
    ])
    for (const medium of media) {
      for (const key of ['drive', 'wobble', 'wear', 'noise', 'tone'] as const) {
        expect(medium[key], `${medium.medium} ${key}`).toBeGreaterThanOrEqual(0)
        expect(medium[key], `${medium.medium} ${key}`).toBeLessThanOrEqual(1)
      }
      // A trim stays well inside what the device's output takes.
      expect(Math.abs(medium.outputDb ?? 0), medium.medium).toBeLessThanOrEqual(6)
    }
  })

  it('finds a vibe by id, and the clean one for an id it does not know', () => {
    expect(vibeOf('tape').name).toBe('Tape')
    expect(vibeOf('nope').id).toBe(CLEAN_VIBE)
    expect(isVibeId('fog')).toBe(true)
    expect(isVibeId('nope')).toBe(false)
    expect(isVibeId(3)).toBe(false)
  })
})

describe('a vibe setting', () => {
  it('keeps the amount in whole percents between none and all of it', () => {
    expect(clampVibeAmount(0.333)).toBe(0.33)
    expect(clampVibeAmount(-1)).toBe(0)
    expect(clampVibeAmount(7)).toBe(1)
    expect(clampVibeAmount(Number.NaN)).toBe(DEFAULT_VIBE_AMOUNT)
  })

  it('is read from the arrangement, and is the clean one where there is none or it makes no sense', () => {
    expect(readVibe(undefined)).toEqual(NO_VIBE)
    expect(readVibe('tape')).toEqual(NO_VIBE)
    expect(readVibe([1])).toEqual(NO_VIBE)
    expect(readVibe({ id: 'tape', amount: 0.4 })).toEqual({ id: 'tape', amount: 0.4 })
    expect(readVibe({ id: 'tape' })).toEqual({ id: 'tape', amount: DEFAULT_VIBE_AMOUNT })
    expect(readVibe({ id: 'gone', amount: 2 })).toEqual({ id: CLEAN_VIBE, amount: 1 })

    const document = new ScoreDocument(createScore())
    expect(vibeSettingOf(document.score)).toEqual(NO_VIBE)
    document.apply({ type: 'score.setMeta', patch: { [VIBE_META]: { id: 'dust', amount: 0.5 } } })
    expect(vibeSettingOf(document.score)).toEqual({ id: 'dust', amount: 0.5 })
  })

  it('is the same as another by vibe and amount', () => {
    expect(sameVibe({ id: 'tape', amount: 0.5 }, { id: 'tape', amount: 0.5 })).toBe(true)
    expect(sameVibe({ id: 'tape', amount: 0.5 }, { id: 'tape', amount: 0.6 })).toBe(false)
    expect(sameVibe({ id: 'tape', amount: 0.5 }, { id: 'dust', amount: 0.5 })).toBe(false)
  })

  it('has no strength as the clean vibe, whatever its amount', () => {
    expect(vibeStrength({ id: CLEAN_VIBE, amount: 1 })).toBe(0)
    expect(vibeStrength({ id: 'tape', amount: 0.4 })).toBe(0.4)
    expect(vibeStrength({ id: 'tape', amount: 0 })).toBe(0)
  })
})

describe('vibeRoom', () => {
  it('is the stock room for the clean vibe and for any vibe at nothing', () => {
    expect(vibeRoom(NO_VIBE)).toEqual({})
    expect(vibeRoom({ id: CLEAN_VIBE, amount: 1 })).toEqual({})
    for (const vibe of VIBES) expect(vibeRoom({ id: vibe.id, amount: 0 }), vibe.id).toEqual({})
  })

  it('is the vibe’s own room at all of it', () => {
    for (const vibe of VIBES) expect(vibeRoom({ id: vibe.id, amount: 1 }), vibe.id).toEqual(vibe.room)
  })

  it('moves each setting part of the way with the amount: lengths and levels evenly, frequencies by ratio', () => {
    const half = vibeRoom({ id: 'fog', amount: 0.5 })
    const fog = vibeOf('fog').room
    expect(half.decaySec).toBe((DEFAULT_SPACE.decaySec + fog.decaySec!) / 2)
    expect(half.levelDb).toBe(fog.levelDb! / 2)
    expect(half.driftCents).toBe(fog.driftCents! / 2)
    // Half way between two frequencies by ear is their geometric mean.
    expect(half.brightHz).toBeCloseTo(Math.sqrt(DEFAULT_SPACE.brightHz * fog.brightHz!), 3)
    expect(half.darkHz).toBeCloseTo(Math.sqrt(DEFAULT_SPACE.darkHz * fog.darkHz!), 3)
    // The low cut starts above nothing here too, and moves evenly like a length.
    expect(half.lowCutHz).toBe((DEFAULT_SPACE.lowCutHz + fog.lowCutHz!) / 2)
  })

  it('keeps how fast the tail drifts the vibe’s own at any amount', () => {
    expect(vibeRoom({ id: 'tape', amount: 0.1 }).driftHz).toBe(vibeOf('tape').room.driftHz)
    expect(vibeRoom({ id: 'tape', amount: 0.1 }).driftCents).toBeCloseTo(0.9, 6)
  })

  it('leaves out what the vibe leaves as it is, so the stock room fills it in', () => {
    const grit = vibeRoom({ id: 'grit', amount: 0.5 })
    expect(grit).not.toHaveProperty('decaySec')
    expect(grit).not.toHaveProperty('seed')
    expect(grit.driveDb).toBe(12)
  })

  it('grows steadily: more of the vibe is never less of what it changes', () => {
    for (const vibe of VIBES.slice(1)) {
      let before = 0
      for (const amount of [0.25, 0.5, 0.75, 1]) {
        const drive = vibeRoom({ id: vibe.id, amount }).driveDb ?? 0
        expect(drive, `${vibe.id} at ${amount}`).toBeGreaterThanOrEqual(before)
        before = drive
      }
    }
  })
})

describe('vibeMedium', () => {
  it('is nothing for the clean vibe, for a vibe that is a room only, and at nothing', () => {
    expect(vibeMedium(NO_VIBE)).toBeNull()
    expect(vibeMedium({ id: 'fog', amount: 1 })).toBeNull()
    expect(vibeMedium({ id: 'glass', amount: 1 })).toBeNull()
    expect(vibeMedium({ id: 'tape', amount: 0 })).toBeNull()
  })

  it('names the medium by its place among the device’s choices', () => {
    expect(vibeMedium({ id: 'tape', amount: 1 })?.medium).toBe(MEDIA.indexOf('Reel'))
    expect(vibeMedium({ id: 'cassette', amount: 1 })?.medium).toBe(MEDIA.indexOf('Cassette'))
    expect(vibeMedium({ id: 'dust', amount: 1 })?.medium).toBe(MEDIA.indexOf('Vinyl'))
    expect(vibeMedium({ id: 'radio', amount: 1 })?.medium).toBe(MEDIA.indexOf('Radio'))
    expect(vibeMedium({ id: 'crunch', amount: 1 })?.medium).toBe(MEDIA.indexOf('Sampler'))
    expect(vibeMedium({ id: 'grit', amount: 1 })?.medium).toBe(MEDIA.indexOf('Valve'))
  })

  it('grows the four amounts from nothing with the vibe, all of the mix through it', () => {
    const full = vibeOf('cassette').medium!
    expect(vibeMedium({ id: 'cassette', amount: 1 })).toEqual({
      medium: 1,
      drive: full.drive,
      wobble: full.wobble,
      wear: full.wear,
      noise: full.noise,
      tone: full.tone,
      output: 0,
      mix: 1,
    })
    const half = vibeMedium({ id: 'cassette', amount: 0.5 })!
    expect(half.drive).toBeCloseTo(full.drive / 2, 4)
    expect(half.wobble).toBeCloseTo(full.wobble / 2, 4)
    expect(half.wear).toBeCloseTo(full.wear / 2, 4)
    expect(half.noise).toBeCloseTo(full.noise / 2, 4)
    expect(half.mix).toBe(1)
    // A trim, where a medium has one, grows with the vibe like the rest.
    expect(vibeMedium({ id: 'grit', amount: 1 })?.output).toBe(vibeOf('grit').medium!.outputDb)
    expect(vibeMedium({ id: 'grit', amount: 0.5 })?.output).toBe(vibeOf('grit').medium!.outputDb! / 2)
    expect(vibeMedium({ id: 'radio', amount: 1 })?.output).toBeGreaterThan(0)
    const little = vibeMedium({ id: 'cassette', amount: 0.01 })!
    for (const key of ['drive', 'wobble', 'wear', 'noise'] as const) expect(little[key]).toBeLessThan(0.01)
  })
})
