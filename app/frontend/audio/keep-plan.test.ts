// What Keep keeps, on made-up level blocks: 10 ms each at 48 kHz, loud where
// a test says something sounded.

import { describe, expect, it } from 'vitest'

import {
  KEEP_CROSS_SEC,
  KEEP_GAP_SEC,
  KEEP_LEAD_SEC,
  KEEP_TAIL_SEC,
  captureFrame,
  phraseLayers,
  planSections,
  ringsUntil,
  sectionClock,
  soundingRuns,
  soundingSpan,
  untaken,
  type KeepSegment,
  type LevelBlock,
} from './keep-plan'
import type { TakeClock } from './take-session'

const RATE = 48000
const BLOCK = 480
const LOOP = { enabled: true, lengthSec: 32 }
const f = (sec: number) => Math.round(sec * RATE)
const LEAD = f(KEEP_LEAD_SEC)
const TAIL = f(KEEP_TAIL_SEC)
const CROSS = f(KEEP_CROSS_SEC)

/** Blocks covering `0…totalSec`, loud inside each `[fromSec, toSec)` given. */
function blocks(totalSec: number, ...sounding: [number, number][]): LevelBlock[] {
  const made: LevelBlock[] = []
  for (let startFrame = 0; startFrame < f(totalSec); startFrame += BLOCK) {
    const loud = sounding.some(([from, to]) => startFrame >= f(from) && startFrame < f(to))
    made.push({ startFrame, frames: BLOCK, peak: loud ? 0.5 : 0 })
  }
  return made
}

/** The transport started from `positionSec` at capture second `atSec`. */
function running(atSec: number, positionSec = 0): KeepSegment {
  const clock: TakeClock = { contextTime: atSec, positionSec, loop: LOOP }
  return { fromFrame: f(atSec), running: true, clock }
}

/** The transport stood still at `positionSec` from capture second `atSec`. */
function stopped(atSec: number, positionSec = 0): KeepSegment {
  return { fromFrame: f(atSec), running: false, clock: { contextTime: 0, positionSec, loop: LOOP } }
}

const OPTIONS = { sampleRate: RATE }

describe('soundingRuns', () => {
  it('splits what sounds wherever the silence is as long as the gap', () => {
    const level = blocks(10, [1, 2], [2.2, 3], [6, 7])
    expect(soundingRuns(level, 0, f(10), f(2))).toEqual([
      { first: f(1), firstEnd: f(1) + BLOCK, last: f(3) },
      { first: f(6), firstEnd: f(6) + BLOCK, last: f(7) },
    ])
    expect(soundingRuns(level, 0, f(10), f(0.1))).toHaveLength(3)
  })

  it('reads only inside the window, clipping the blocks at its ends', () => {
    const level = blocks(10, [1, 3])
    expect(soundingRuns(level, f(1.5) + 7, f(2.5) + 7, f(2))).toEqual([
      { first: f(1.5) + 7, firstEnd: f(1.5) + BLOCK, last: f(2.5) + 7 },
    ])
    expect(soundingSpan(level, f(4), f(9))).toBeNull()
  })
})

describe('ringsUntil', () => {
  it('finds where the sound that was ringing died away', () => {
    const level = blocks(10, [0, 2.5], [2.6, 3], [5, 6])
    // The 0.1 s dip is not the end; the 2 s after 3 is.
    expect(ringsUntil(level, f(2), f(10), f(KEEP_GAP_SEC))).toBe(f(3))
  })

  it('runs to the end of the window when it never pauses that long', () => {
    expect(ringsUntil(blocks(4, [0, 4]), f(1), f(4), f(KEEP_GAP_SEC))).toBe(f(4))
  })
})

describe('untaken', () => {
  it('leaves what lies between the kept ranges', () => {
    expect(
      untaken(0, 100, [
        { from: 60, to: 70 },
        { from: 10, to: 20 },
        { from: 15, to: 30 },
      ]),
    ).toEqual([
      { from: 0, to: 10 },
      { from: 30, to: 60 },
      { from: 70, to: 100 },
    ])
    expect(untaken(0, 100, [{ from: -5, to: 200 }])).toEqual([])
    expect(untaken(0, 100, [])).toEqual([{ from: 0, to: 100 }])
  })
})

describe('planSections under a running loop', () => {
  it('finds a section for each stretch of playing, each under the loop\'s clock', () => {
    const level = blocks(20, [3, 5], [9, 10], [10.5, 12])
    const segment = running(1, 4)
    const sections = planSections(level, [segment], 0, f(20), OPTIONS)
    expect(sections).toEqual([
      { fromFrame: f(3) - LEAD, toFrame: f(5) + TAIL, clock: segment.clock, cutIn: false, crossIn: false, cutOut: false, crossOut: false, ringing: false },
      { fromFrame: f(9) - LEAD, toFrame: f(12) + TAIL, clock: segment.clock, cutIn: false, crossIn: false, cutOut: false, crossOut: false, ringing: false },
    ])
    // Second 3 of the capture was second 6 of the loop: started from 4 at second 1.
    const [layer] = phraseLayers(sections[0]!, OPTIONS)
    expect(layer!.startSec).toBeCloseTo(6 - KEEP_LEAD_SEC, 6)
    expect(layer!.durationSec).toBeCloseTo(2 + KEEP_LEAD_SEC + KEEP_TAIL_SEC, 6)
  })

  it('says the newest still rings when it sounds at the end of the window', () => {
    const level = blocks(8, [1, 2], [5, 8])
    const sections = planSections(level, [running(0)], 0, f(8), OPTIONS)
    expect(sections.map((section) => section.ringing)).toEqual([false, true])
    expect(sections[1]!.toFrame).toBe(f(8))
  })

  it('begins a section in the middle of its sound where the buffer does', () => {
    const level = blocks(12, [0, 6])
    const [section] = planSections(level, [running(0)], f(4), f(12), OPTIONS)
    expect(section).toMatchObject({ fromFrame: f(4), cutIn: true, toFrame: f(6) + TAIL })
  })

  it('starts each section on its first sound to the frame when the audio can be asked', () => {
    const level = blocks(8, [2, 3])
    const [section] = planSections(level, [running(0)], 0, f(8), {
      ...OPTIONS,
      onset: (from, to) => (from <= f(2) + 100 && to > f(2) + 100 ? f(2) + 100 : null),
    })
    expect(section!.fromFrame).toBe(f(2) + 100 - LEAD)
  })

  it('cuts a section into two layers where a pass of the loop ends', () => {
    // Started from the top at second 0: the loop comes round at second 32.
    const level = blocks(40, [30, 35])
    const [section] = planSections(level, [running(0)], f(8), f(40), OPTIONS)
    const layers = phraseLayers(section!, OPTIONS)
    expect(layers).toHaveLength(2)
    expect(layers[0]!.startSec).toBeCloseTo(30 - KEEP_LEAD_SEC, 6)
    expect(layers[0]!.wrapped).toBe(true)
    expect(layers[1]!.startSec).toBe(0)
    expect(layers[1]!.fromFrame).toBe(f(32))
    expect(layers[1]!.durationSec).toBeCloseTo(3 + KEEP_TAIL_SEC, 6)
  })

  it('is empty when nothing sounded', () => {
    expect(planSections(blocks(10), [running(0)], 0, f(10), OPTIONS)).toEqual([])
  })
})

describe('planSections across the transport', () => {
  it('starts afresh when the transport is started: what came before has no place', () => {
    const level = blocks(20, [2, 4], [12, 13])
    const second = running(10, 0)
    const sections = planSections(level, [running(0), second], 0, f(20), OPTIONS)
    expect(sections).toHaveLength(1)
    expect(sections[0]).toMatchObject({ fromFrame: f(12) - LEAD, clock: second.clock })
  })

  it('goes back to the stretch before a jump when nothing sounded after it', () => {
    const level = blocks(20, [2, 4])
    const first = running(0)
    const sections = planSections(level, [first, running(10, 0)], 0, f(20), OPTIONS)
    expect(sections).toHaveLength(1)
    expect(sections[0]).toMatchObject({ fromFrame: f(2) - LEAD, toFrame: f(4) + TAIL, clock: first.clock, cutOut: false })
  })

  it('cuts a section that was sounding where the playhead was moved', () => {
    const level = blocks(20, [8, 12])
    const first = running(0)
    // Nothing of the new stretch is its own until the old sound has gone, so the old one is found by leaving it silent.
    const sections = planSections(blocks(10, [8, 10]), [first, running(10, 0)], 0, f(20), OPTIONS)
    expect(sections).toEqual([
      { fromFrame: f(8) - LEAD, toFrame: f(10), clock: first.clock, cutIn: false, crossIn: false, cutOut: true, crossOut: false, ringing: false },
    ])
    // With the sound running on, the new stretch has it, cut in at the jump.
    const after = planSections(level, [first, running(10, 0)], 0, f(20), OPTIONS)
    expect(after).toHaveLength(1)
    expect(after[0]).toMatchObject({ fromFrame: f(10), cutIn: true })
  })

  it('lets what rings on past a stop belong to what was played before it', () => {
    const level = blocks(20, [6, 9])
    const first = running(0, 2)
    const sections = planSections(level, [first, stopped(8, 10)], 0, f(20), OPTIONS)
    expect(sections).toEqual([
      { fromFrame: f(6) - LEAD, toFrame: f(9) + TAIL, clock: first.clock, cutIn: false, crossIn: false, cutOut: false, crossOut: false, ringing: false },
    ])
  })

  it('puts what is played with the loop stopped at the playhead, from its first sound', () => {
    const level = blocks(20, [6, 9], [12, 14])
    const sections = planSections(level, [running(0), stopped(8, 10)], 0, f(20), OPTIONS)
    expect(sections).toHaveLength(1)
    const [section] = sections
    expect(section).toMatchObject({ fromFrame: f(12) - LEAD, toFrame: f(14) + TAIL, cutIn: false, ringing: false })
    expect(section!.clock.positionSec).toBe(10)
    const [layer] = phraseLayers(section!, OPTIONS)
    expect(layer!.startSec).toBeCloseTo(10, 9)
    expect(layer!.fromFrame).toBe(f(12) - LEAD)
  })

  it('holds only the newest section while stopped: an older one has no place of its own', () => {
    const level = blocks(20, [2, 3], [8, 9], [9.5, 10])
    const sections = planSections(level, [stopped(0, 5)], 0, f(20), OPTIONS)
    expect(sections).toHaveLength(1)
    expect(sections[0]).toMatchObject({ fromFrame: f(8) - LEAD, toFrame: f(10) + TAIL })
  })

  it('moves a stopped section earlier by the round trip of an input', () => {
    const level = blocks(10, [4, 5])
    const [section] = planSections(level, [stopped(0, 3)], 0, f(10), { ...OPTIONS, latencySec: 0.1 })
    const [layer] = phraseLayers(section!, { ...OPTIONS, latencySec: 0.1 })
    expect(layer!.startSec).toBeCloseTo(3, 9)
  })
})

describe('planSections with sections already kept', () => {
  const level = blocks(20, [3, 5], [9, 12], [15, 16])

  it('leaves a kept section out and the others where they were', () => {
    const sections = planSections(level, [running(0)], 0, f(20), {
      ...OPTIONS,
      taken: [{ from: f(8.5), to: f(12) + TAIL }],
    })
    expect(sections.map((section) => [section.fromFrame, section.toFrame])).toEqual([
      [f(3) - LEAD, f(5) + TAIL],
      [f(15) - LEAD, f(16) + TAIL],
    ])
  })

  it('makes what sounds on after a kept section one of its own, cut in', () => {
    // The ring of the first note was cut at second 10 by the next note.
    const sections = planSections(level, [running(0)], 0, f(20), {
      ...OPTIONS,
      taken: [{ from: f(8.5), to: f(10) }],
    })
    expect(sections[1]).toMatchObject({ fromFrame: f(10), toFrame: f(12) + TAIL, cutIn: true })
    expect(sections).toHaveLength(3)
  })

  it('does not say the last section left rings because a kept one did', () => {
    const ringing = blocks(20, [3, 5], [18, 20])
    const sections = planSections(ringing, [running(0)], 0, f(20), {
      ...OPTIONS,
      taken: [{ from: f(17), to: f(20) }],
    })
    expect(sections).toHaveLength(1)
    expect(sections[0]).toMatchObject({ toFrame: f(5) + TAIL, ringing: false, cutOut: false })
  })

  it('brings nothing older back under the playhead once the newest was kept while stopped', () => {
    const sections = planSections(level, [stopped(0, 4)], 0, f(20), {
      ...OPTIONS,
      taken: [{ from: f(14.5), to: f(16) + TAIL }],
    })
    expect(sections).toEqual([])
  })

  it('holds what is played after a kept section while stopped', () => {
    const more = blocks(24, [15, 16], [20, 21])
    const [section] = planSections(more, [stopped(0, 4)], 0, f(24), {
      ...OPTIONS,
      taken: [{ from: f(14.5), to: f(16) + TAIL }],
    })
    expect(section).toMatchObject({ fromFrame: f(20) - LEAD, toFrame: f(21) + TAIL, cutIn: false })
    expect(section!.clock.positionSec).toBe(4)
  })
})

describe('planSections where the playing began anew while the sound rang on', () => {
  // A pad that never goes silent from second 2 to second 14; notes struck at 2, 7 and 11 after a pause each time.
  const level = blocks(20, [2, 14])

  it('ends a section on the note the next begins with, the two overlapping by a crossfade', () => {
    const sections = planSections(level, [running(0)], 0, f(20), { ...OPTIONS, breaks: [f(2), f(7), f(11)] })
    expect(sections.map((section) => [section.fromFrame, section.toFrame])).toEqual([
      [f(2) - LEAD, f(7)],
      [f(7) - CROSS, f(11)],
      [f(11) - CROSS, f(14) + TAIL],
    ])
    expect(sections.map((section) => section.cutIn)).toEqual([false, true, true])
    expect(sections.map((section) => section.crossOut)).toEqual([true, true, false])
    expect(sections.every((section) => !section.cutOut && !section.ringing)).toBe(true)
  })

  it('ends a section where its sound died when the next came out of silence, with no fade either side', () => {
    // A second and a half of silence between them: not a pause by the sound, but the keys were let go.
    const sections = planSections(blocks(20, [2, 5], [6.5, 9]), [running(0)], 0, f(20), {
      ...OPTIONS,
      breaks: [f(2), f(6.5)],
    })
    expect(sections).toMatchObject([
      { fromFrame: f(2) - LEAD, toFrame: f(5) + TAIL, cutIn: false, crossIn: false, crossOut: false },
      { fromFrame: f(6.5) - LEAD, toFrame: f(9) + TAIL, cutIn: false, crossIn: false, crossOut: false },
    ])
  })

  it('says only the last of them still rings', () => {
    const sections = planSections(blocks(12, [2, 12]), [running(0)], 0, f(12), { ...OPTIONS, breaks: [f(7)] })
    expect(sections.map((section) => section.ringing)).toEqual([false, true])
    expect(sections[1]!.toFrame).toBe(f(12))
  })

  it('does not cut on the note a section begins with, nor on one struck outside it', () => {
    const sections = planSections(blocks(20, [2, 6], [12, 14]), [running(0)], 0, f(20), {
      ...OPTIONS,
      breaks: [f(2), f(9), f(12)],
    })
    expect(sections.map((section) => [section.fromFrame, section.crossOut])).toEqual([
      [f(2) - LEAD, false],
      [f(12) - LEAD, false],
    ])
  })

  it('leaves the sections either side of a kept one running through the fades they shared with it', () => {
    // The middle section was kept: it took from its first note to a crossfade before the next.
    const sections = planSections(level, [running(0)], 0, f(20), {
      ...OPTIONS,
      breaks: [f(2), f(7), f(11)],
      taken: [{ from: f(7), to: f(11) - CROSS }],
    })
    expect(sections.map((section) => [section.fromFrame, section.toFrame])).toEqual([
      [f(2) - LEAD, f(7)],
      [f(11) - CROSS, f(14) + TAIL],
    ])
    expect(sections[0]).toMatchObject({ cutIn: false, crossIn: false, crossOut: true })
    expect(sections[1]).toMatchObject({ cutIn: true, crossIn: true, crossOut: false })
  })

  it('begins what is left after a kept section inside the fade it ended with', () => {
    // The first section was kept: it took up to a crossfade before the note at 7.
    const sections = planSections(level, [running(0)], 0, f(20), {
      ...OPTIONS,
      breaks: [f(2), f(7), f(11)],
      taken: [{ from: f(1), to: f(7) - CROSS }],
    })
    expect(sections.map((section) => [section.fromFrame, section.toFrame, section.cutIn])).toEqual([
      [f(7) - CROSS, f(11), true],
      [f(11) - CROSS, f(14) + TAIL, true],
    ])
  })

  it('holds only what was begun last while stopped', () => {
    const [section] = planSections(level, [stopped(0, 6)], 0, f(20), { ...OPTIONS, breaks: [f(2), f(7), f(11)] })
    expect(section).toMatchObject({ fromFrame: f(11) - CROSS, toFrame: f(14) + TAIL, cutIn: true, crossOut: false })
    const [layer] = phraseLayers(section!, OPTIONS)
    expect(layer!.startSec).toBeCloseTo(6, 9)
  })

  it('takes a whole pass as one thing when no pause is long enough', () => {
    const sections = planSections(blocks(20, [1, 2], [8, 9], [15, 16]), [running(0)], 0, f(20), {
      ...OPTIONS,
      sectionGapSec: Infinity,
    })
    expect(sections.map((section) => [section.fromFrame, section.toFrame])).toEqual([[f(1) - LEAD, f(16) + TAIL]])
  })
})

describe('sectionClock, where the transport was pinned again as it ran', () => {
  /** Started from 0 at second 0, run 6% fast from second 4 to second 10, the loop switched at second 12. */
  const taped: KeepSegment = {
    ...running(0),
    pins: [
      { fromFrame: 0, contextTime: 0, positionSec: 0, rate: 1, loop: LOOP },
      { fromFrame: f(4), contextTime: 4, positionSec: 4, rate: 1.06, loop: LOOP },
      { fromFrame: f(10), contextTime: 10, positionSec: 10.36, rate: 1, loop: LOOP },
      { fromFrame: f(12), contextTime: 12, positionSec: 12.36, rate: 1, loop: LOOP },
    ],
  }

  it('is the stretch\'s own clock when it was never pinned again', () => {
    const segment = running(1, 4)
    expect(sectionClock(segment, f(9), RATE)).toBe(segment.clock)
  })

  it('places a frame by the pin in force when it was played', () => {
    expect(sectionClock(taped, f(2), RATE)).toEqual({ contextTime: 2, positionSec: 2, loop: LOOP })
    expect(sectionClock(taped, f(6), RATE).positionSec).toBeCloseTo(4 + 2 * 1.06, 9)
    expect(sectionClock(taped, f(11), RATE).positionSec).toBeCloseTo(11.36, 9)
    expect(sectionClock(taped, f(20), RATE).positionSec).toBeCloseTo(20.36, 9)
  })

  it('wraps where the loop of that pin did', () => {
    const late: KeepSegment = { ...running(0), pins: [{ fromFrame: 0, contextTime: 0, positionSec: 30, rate: 2, loop: LOOP }] }
    expect(sectionClock(late, f(3), RATE).positionSec).toBeCloseTo(4, 9)
  })

  it('reads an input earlier by its round trip', () => {
    const clock = sectionClock(taped, f(6), RATE, 0.25)
    expect(clock.contextTime).toBeCloseTo(5.75, 9)
    expect(clock.positionSec).toBeCloseTo(4 + 1.75 * 1.06, 9)
  })

  it('lays what was played after a push where the playhead had got to', () => {
    const level = blocks(20, [1, 2], [14, 15])
    const sections = planSections(level, [taped], 0, f(20), OPTIONS)
    expect(sections).toHaveLength(2)
    expect(phraseLayers(sections[0]!, OPTIONS)[0]!.startSec).toBeCloseTo(1 - KEEP_LEAD_SEC, 6)
    const [layer] = phraseLayers(sections[1]!, OPTIONS)
    expect(layer!.startSec).toBeCloseTo(14.36 - KEEP_LEAD_SEC, 6)
    expect(layer!.durationSec).toBeCloseTo(1 + KEEP_LEAD_SEC + KEEP_TAIL_SEC, 6)
  })
})

describe('captureFrame', () => {
  it('is the frame that holds what is played at a time on the audio clock', () => {
    expect(captureFrame(2, RATE)).toBe(f(2))
    expect(captureFrame(2, RATE, 0.25)).toBe(f(2.25))
  })
})
