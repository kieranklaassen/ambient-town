import { afterEach, describe, expect, it, vi } from 'vitest'

import { FACTORY_SAMPLES } from '@/audio/factory-sounds'
import { DEFAULT_BPM, LOOP_LENGTH_SEC, setFieldTempo } from '@/audio/tempo'

import { Arrangement } from './arrangement'
import {
  ANSWERED_KEPT,
  MAX_WAITING,
  Proposals,
  proposalAt,
  proposalHint,
  proposalOnField,
  proposalsPastEnd,
  proposalsUnderErase,
  proposedLabel,
  type Proposal,
} from './proposals'
import { createSampleRegion, type SampleRegion } from './timeline-model'

function stroke(overrides: Partial<SampleRegion> = {}): SampleRegion {
  return {
    ...createSampleRegion({ sampleId: 7, name: 'Glass pad', url: '/pad.wav', startSec: 4, row: 2, rows: 2 }),
    durationSec: 8,
    sourceDurationSec: 8,
    ...overrides,
  }
}

function proposal(overrides: Partial<SampleRegion> = {}, note: string | null = null): Proposal {
  const region = stroke(overrides)
  return { id: region.id, stroke: region, note, by: 'Claude Code', at: 0 }
}

afterEach(() => {
  vi.useRealTimers()
})

describe('Proposals', () => {
  it('holds proposed strokes under the id each keeps as a stroke, in the order given', () => {
    const proposals = new Proposals()
    const first = stroke()
    const second = stroke({ startSec: 16 })
    const added = proposals.propose(
      [
        { stroke: first, note: 'a swell' },
        { stroke: second, note: null },
      ],
      'Claude Code',
    )
    expect(added.map((entry) => entry.id)).toEqual([first.id, second.id])
    expect(proposals.snapshot.waiting).toEqual(added)
    expect(added[0]).toMatchObject({ stroke: first, note: 'a swell', by: 'Claude Code' })
    expect(proposals.snapshot.answered).toEqual([])
    expect(proposals.room).toBe(MAX_WAITING - 2)
  })

  it('tells its listeners of every change, and of nothing when nothing changed', () => {
    const proposals = new Proposals()
    const heard = vi.fn()
    const stop = proposals.onChange(heard)
    proposals.propose([], 'Claude Code')
    expect(heard).not.toHaveBeenCalled()
    const [added] = proposals.propose([{ stroke: stroke(), note: null }], 'Claude Code')
    expect(heard).toHaveBeenCalledTimes(1)
    proposals.answer(['no-such-proposal'], 'kept', 'person')
    expect(heard).toHaveBeenCalledTimes(1)
    proposals.answer([added.id], 'dropped', 'person')
    expect(heard).toHaveBeenCalledTimes(2)
    stop()
    proposals.propose([{ stroke: stroke(), note: null }], 'Claude Code')
    expect(heard).toHaveBeenCalledTimes(2)
  })

  it('hands back what was answered, in the order proposed, and remembers the answer', () => {
    const proposals = new Proposals()
    const [a, b, c] = proposals.propose(
      [{ stroke: stroke(), note: null }, { stroke: stroke(), note: null }, { stroke: stroke(), note: null }],
      'Claude Code',
    )
    const kept = proposals.answer([c.id, a.id], 'kept', 'person')
    expect(kept.map((entry) => entry.id)).toEqual([a.id, c.id])
    expect(proposals.snapshot.waiting.map((entry) => entry.id)).toEqual([b.id])
    expect(proposals.snapshot.answered).toMatchObject([
      { id: a.id, soundId: 7, name: 'Glass pad', answer: 'kept', by: 'person' },
      { id: c.id, answer: 'kept', by: 'person' },
    ])

    proposals.answer([b.id], 'dropped', 'agent')
    expect(proposals.snapshot.waiting).toEqual([])
    expect(proposals.snapshot.answered[2]).toMatchObject({ id: b.id, answer: 'dropped', by: 'agent' })
  })

  it('answers a proposal once: a second answer finds nothing waiting', () => {
    const proposals = new Proposals()
    const [added] = proposals.propose([{ stroke: stroke(), note: null }], 'Claude Code')
    expect(proposals.answer([added.id], 'kept', 'person')).toHaveLength(1)
    expect(proposals.answer([added.id], 'dropped', 'person')).toEqual([])
    expect(proposals.snapshot.answered).toHaveLength(1)
    expect(proposals.snapshot.answered[0].answer).toBe('kept')
  })

  it('remembers only the latest answers', () => {
    const proposals = new Proposals()
    for (let round = 0; round < 3; round += 1) {
      const added = proposals.propose(
        Array.from({ length: 30 }, () => ({ stroke: stroke(), note: null })),
        'Claude Code',
      )
      proposals.answer(
        added.map((entry) => entry.id),
        'dropped',
        'person',
      )
    }
    expect(proposals.snapshot.answered).toHaveLength(ANSWERED_KEPT)
  })

  it('gives a ghost laid down before its sound was decoded the sound’s real length', () => {
    const proposals = new Proposals()
    const pending = createSampleRegion({ sampleId: 7, name: 'Glass pad', url: '/pad.wav', startSec: 4 })
    const fixed = { ...stroke({ durationSec: 3, fixedLength: true }), sourceDurationSec: null }
    const other = createSampleRegion({ sampleId: 8, name: 'Rain', url: '/rain.wav', startSec: 0 })
    proposals.propose(
      [{ stroke: pending, note: null }, { stroke: fixed, note: null }, { stroke: other, note: null }],
      'Claude Code',
    )
    proposals.sourceLoaded(7, 12)
    const [first, second, third] = proposals.snapshot.waiting.map((entry) => entry.stroke)
    expect(first).toMatchObject({ durationSec: 12, sourceDurationSec: 12 })
    // Proposed at a length, it keeps it.
    expect(second).toMatchObject({ durationSec: 3, sourceDurationSec: 12 })
    expect(third.sourceDurationSec).toBeNull()

    const before = proposals.snapshot
    proposals.sourceLoaded(7, 12)
    expect(proposals.snapshot).toBe(before)
  })

  it('keeps a ghost on its beat when the tempo changes', () => {
    const proposals = new Proposals()
    proposals.propose([{ stroke: stroke({ startSec: 4 }), note: null }], 'Claude Code')
    proposals.tempoChanged(120, 60)
    // Beat 8 is twice as many seconds in at half the tempo; it is as long as it was.
    expect(proposals.snapshot.waiting[0].stroke).toMatchObject({ startSec: 8, durationSec: 8 })
    const before = proposals.snapshot
    proposals.tempoChanged(60, 60)
    expect(proposals.snapshot).toBe(before)
  })

  describe('of a sound that keeps time', () => {
    afterEach(() => {
      setFieldTempo(DEFAULT_BPM)
    })

    // Found by what it is: the bank's sounds that keep time (a pulse, a drum loop) are still being written.
    const pulse = FACTORY_SAMPLES.find((sample) => sample.sound.bpm !== undefined)!
    const LENGTH = pulse.sound.durationSec
    /** From beat 8, half the pulse from a quarter of the way in, with fades of its own: every length a stroke holds in seconds. */
    const timed = (overrides: Partial<SampleRegion> = {}): SampleRegion =>
      stroke({
        sampleId: pulse.id,
        name: pulse.name,
        url: pulse.url,
        sourceDurationSec: LENGTH,
        offsetSec: LENGTH / 4,
        durationSec: LENGTH / 2,
        fadeInSec: LENGTH / 16,
        fadeOutSec: LENGTH / 8,
        ...overrides,
      })

    it('is as many beats long when the tempo changes, as a painted stroke of it is: its length, its place in the sound, its fades and the sound’s length', () => {
      const proposals = new Proposals()
      const ghost = timed()
      proposals.propose([{ stroke: ghost, note: 'a pulse' }], 'Claude Code')
      proposals.tempoChanged(120, 60)
      expect(proposals.snapshot.waiting[0]).toMatchObject({ id: ghost.id, note: 'a pulse' })
      expect(proposals.snapshot.waiting[0].stroke).toEqual({
        ...ghost,
        startSec: 8,
        durationSec: LENGTH,
        offsetSec: LENGTH / 2,
        fadeInSec: LENGTH / 8,
        fadeOutSec: LENGTH / 4,
        sourceDurationSec: 2 * LENGTH,
      })
      // And back: the ghost that was proposed, to the last digit.
      proposals.tempoChanged(60, 120)
      expect(proposals.snapshot.waiting[0].stroke).toEqual(ghost)
      // One that begins partway into a repeat begins as many beats into it.
      const partway = timed({ id: 'partway', durationSec: 2 * LENGTH, phaseSec: LENGTH / 4 })
      proposals.propose([{ stroke: partway, note: 'from a cut' }], 'Claude Code')
      proposals.tempoChanged(120, 60)
      expect(proposals.snapshot.waiting.find((each) => each.id === 'partway')!.stroke).toMatchObject({ offsetSec: LENGTH / 2, phaseSec: LENGTH / 2, durationSec: 4 * LENGTH })
      proposals.tempoChanged(60, 120)
      expect(proposals.snapshot.waiting.find((each) => each.id === 'partway')!.stroke).toEqual(partway)
      // Faster makes it shorter.
      proposals.tempoChanged(120, 240)
      expect(proposals.snapshot.waiting[0].stroke).toMatchObject({
        startSec: 2,
        durationSec: LENGTH / 4,
        offsetSec: LENGTH / 8,
        fadeInSec: LENGTH / 32,
        fadeOutSec: LENGTH / 16,
        sourceDurationSec: LENGTH / 2,
      })
    })

    it('leaves a ghost of a sound with no beat to it as many seconds long beside it: only where it starts moves', () => {
      const proposals = new Proposals()
      const plain = stroke({ startSec: 4, offsetSec: 1, durationSec: 4, fadeInSec: 0.5, fadeOutSec: 2 })
      proposals.propose([{ stroke: timed(), note: null }, { stroke: plain, note: null }], 'Claude Code')
      proposals.tempoChanged(120, 60)
      const [first, second] = proposals.snapshot.waiting.map((entry) => entry.stroke)
      expect(first.durationSec).toBe(LENGTH)
      expect(second).toEqual({ ...plain, startSec: 8 })
    })

    it('still has no length of its sound to go by when the sound has not loaded: there is none to make longer', () => {
      const proposals = new Proposals()
      proposals.propose([{ stroke: timed({ sourceDurationSec: null }), note: null }], 'Claude Code')
      proposals.tempoChanged(120, 60)
      expect(proposals.snapshot.waiting[0].stroke).toMatchObject({ durationSec: LENGTH, sourceDurationSec: null })
    })

    it('is, kept after the tempo changed, the stroke a painted one in its place is', () => {
      const arrangement = new Arrangement()
      arrangement.commit([timed({ id: 'painted' })], 'Paint')
      const proposals = new Proposals()
      const [ghost] = proposals.propose([{ stroke: timed({ id: 'ghost' }), note: null }], 'Claude Code')
      // As the page's changeTempo does (pages/live/index.tsx): the arrangement, then the ghosts.
      arrangement.setTempo(90)
      proposals.tempoChanged(120, 90)
      const painted = arrangement.strokes.find((entry) => entry.id === 'painted')!
      const [kept] = proposals.keep([ghost.id], 'person', LOOP_LENGTH_SEC)
      expect(kept.stroke).toEqual({ ...painted, id: 'ghost' })
    })
  })

  it('drops what was proposed with a sound that is deleted', () => {
    const proposals = new Proposals()
    const [gone, stays] = proposals.propose(
      [{ stroke: stroke({ sampleId: 7 }), note: null }, { stroke: stroke({ sampleId: 8 }), note: null }],
      'Claude Code',
    )
    proposals.dropSound(7)
    expect(proposals.snapshot.waiting.map((entry) => entry.id)).toEqual([stays.id])
    expect(proposals.snapshot.answered).toMatchObject([{ id: gone.id, answer: 'dropped' }])
  })

  it('keeps only the ghosts that start on the piece as long as it is now, each as it was proposed', () => {
    const proposals = new Proposals()
    const [inside, over, past] = proposals.propose(
      [
        { stroke: stroke({ startSec: 4, durationSec: 8 }), note: null },
        { stroke: stroke({ startSec: 12, durationSec: 8 }), note: null },
        { stroke: stroke({ startSec: 28, durationSec: 4 }), note: null },
      ],
      'Claude Code',
    )
    // The piece was made shorter since they were proposed: it ends at 16 s.
    const kept = proposals.keep([inside.id, over.id, past.id], 'person', 16)
    expect(kept.map((entry) => entry.id)).toEqual([inside.id, over.id])
    expect(kept[0].stroke).toBe(inside.stroke)
    // One that runs over the end is kept whole, as a stroke is that a faster tempo left ringing past it.
    expect(kept[1].stroke).toBe(over.stroke)
    // The one past the end is not on the field: it waits, unanswered, for a longer piece or a drop.
    expect(proposals.snapshot.waiting.map((entry) => entry.id)).toEqual([past.id])
    expect(proposals.snapshot.answered.map((entry) => entry.id)).toEqual([inside.id, over.id])
    expect(proposals.keep([past.id], 'person', 16)).toEqual([])
    // Made longer again, the piece has it as it was proposed.
    expect(proposals.keep([past.id], 'person', 32).map((entry) => entry.stroke)).toEqual([past.stroke])
  })

  describe('waiting for the answer', () => {
    it('is answered at once when none of them waits', async () => {
      const proposals = new Proposals()
      expect(await proposals.answered([], 1000)).toBe(true)
      expect(await proposals.answered(['long-gone'], 1000)).toBe(true)
    })

    it('does not wait when given no time', async () => {
      const proposals = new Proposals()
      const [added] = proposals.propose([{ stroke: stroke(), note: null }], 'Claude Code')
      expect(await proposals.answered([added.id], 0)).toBe(false)
    })

    it('resolves when the last of them is answered, not before', async () => {
      const proposals = new Proposals()
      const [a, b] = proposals.propose(
        [{ stroke: stroke(), note: null }, { stroke: stroke(), note: null }],
        'Claude Code',
      )
      let done: boolean | null = null
      void proposals.answered([a.id, b.id], 60_000).then((value) => {
        done = value
      })
      proposals.answer([a.id], 'kept', 'person')
      await Promise.resolve()
      expect(done).toBeNull()
      proposals.answer([b.id], 'dropped', 'person')
      await Promise.resolve()
      expect(done).toBe(true)
    })

    it('gives up when the time runs out, and stops listening', async () => {
      vi.useFakeTimers()
      const proposals = new Proposals()
      const [added] = proposals.propose([{ stroke: stroke(), note: null }], 'Claude Code')
      const waited = proposals.answered([added.id], 5000)
      await vi.advanceTimersByTimeAsync(5000)
      expect(await waited).toBe(false)
      expect(proposals.snapshot.waiting).toHaveLength(1)
    })

    it('is not ended by a proposal made after the wait began', async () => {
      const proposals = new Proposals()
      const [first] = proposals.propose([{ stroke: stroke(), note: null }], 'Claude Code')
      const waited = proposals.answered([first.id], 60_000)
      proposals.propose([{ stroke: stroke(), note: null }], 'Codex')
      proposals.answer([first.id], 'kept', 'person')
      expect(await waited).toBe(true)
      expect(proposals.snapshot.waiting).toHaveLength(1)
    })
  })
})

describe('proposalOnField', () => {
  it('is so for a ghost that starts before the end of the piece, though it runs over it', () => {
    const whole = proposal({ startSec: 4, durationSec: 8 })
    expect(proposalOnField(whole, 16)).toBe(true)
    expect(proposalOnField(whole, 12)).toBe(true)
    expect(proposalOnField(whole, 8)).toBe(true)
    expect(proposalOnField(whole, 4)).toBe(false)
    expect(proposalOnField(whole, 2)).toBe(false)
  })
})

describe('proposalAt', () => {
  // Rows 2 and 3, seconds 4 to 12.
  const under = proposal()
  // Rows 3 and 4, seconds 10 to 14: laid down later, so drawn on top.
  const over = proposal({ startSec: 10, durationSec: 4, row: 3 })
  const waiting = [under, over]

  it('finds the ghost under a point', () => {
    expect(proposalAt(waiting, 5, 2)).toBe(under)
    expect(proposalAt(waiting, 13, 4)).toBe(over)
  })

  it('takes the one drawn on top where two overlap', () => {
    expect(proposalAt(waiting, 11, 3)).toBe(over)
    expect(proposalAt(waiting, 11, 2)).toBe(under)
  })

  it('finds none off their rows or past their ends', () => {
    expect(proposalAt(waiting, 5, 1)).toBeNull()
    expect(proposalAt(waiting, 5, 4)).toBeNull()
    expect(proposalAt(waiting, 3.9, 2)).toBeNull()
    // A stroke ends where the next second starts.
    expect(proposalAt(waiting, 12, 2)).toBeNull()
    expect(proposalAt([], 5, 2)).toBeNull()
  })
})

describe('proposalsUnderErase', () => {
  const early = proposal({ startSec: 0, durationSec: 4, row: 0, rows: 1 })
  const late = proposal({ startSec: 8, durationSec: 4, row: 0, rows: 2 })
  const below = proposal({ startSec: 0, durationSec: 16, row: 5, rows: 1 })
  const waiting = [early, late, below]

  it('takes every ghost the drag passes on its row, in either direction', () => {
    expect(proposalsUnderErase(waiting, 0, 2, 9)).toEqual([early, late])
    expect(proposalsUnderErase(waiting, 0, 9, 2)).toEqual([early, late])
    expect(proposalsUnderErase(waiting, 1, 0, 16)).toEqual([late])
    expect(proposalsUnderErase(waiting, 5, 6, 7)).toEqual([below])
  })

  it('leaves a ghost the drag only reaches the edge of', () => {
    expect(proposalsUnderErase(waiting, 0, 4, 8)).toEqual([])
    expect(proposalsUnderErase(waiting, 3, 0, 16)).toEqual([])
  })

  it('leaves a ghost that lies only a hair into the drag: beats in seconds leave float dust', () => {
    // At 100 bpm a beat is 0.6 s, and no two sums of beats need agree to the last digit.
    const beat = 0.6
    // Proposed over beats 3 to 18, a ghost ends at 10.8 s; beat 18 is 10.799999999999999.
    const before = proposal({ startSec: 3 * beat, durationSec: 18 * beat - 3 * beat, row: 0, rows: 1 })
    expect(before.stroke.startSec + before.stroke.durationSec).toBeGreaterThan(18 * beat)
    expect(proposalsUnderErase([before], 0, 18 * beat, 20 * beat)).toEqual([])
    // One that starts at 12.599999999999998, where a stroke over beats 7 to 21 ends; beat 21 is 12.6.
    const after = proposal({ startSec: 7 * beat + (21 * beat - 7 * beat), row: 0, rows: 1 })
    expect(after.stroke.startSec).toBeLessThan(21 * beat)
    expect(proposalsUnderErase([after], 0, 19 * beat, 21 * beat)).toEqual([])
    // A hundredth of a second into either and the eraser is across it.
    expect(proposalsUnderErase([before, after], 0, 18 * beat - 0.01, 21 * beat + 0.01)).toEqual([before, after])
  })
})

describe('what the toolbar says', () => {
  it('counts the ghosts', () => {
    expect(proposedLabel(1)).toBe('1 proposed')
    expect(proposedLabel(12)).toBe('12 proposed')
  })

  it('says how many of them a shorter piece left past its end', () => {
    expect(proposedLabel(3, 0)).toBe('3 proposed')
    expect(proposedLabel(3, 1)).toBe('3 proposed, 1 past the end')
    const waiting = [proposal({ startSec: 4 }), proposal({ startSec: 30 }), proposal({ startSec: 32 }), proposal({ startSec: 40 })]
    // One that starts before the end and runs over it is on the field; one that starts at the end is not.
    expect(proposalsPastEnd(waiting, 32)).toBe(2)
    expect(proposalsPastEnd(waiting, 64)).toBe(0)
    expect(proposalsPastEnd([], 32)).toBe(0)
  })

  it('reads out who proposed a ghost and why, then what the tool in hand does to it', () => {
    const noted = proposal({}, 'a swell into the second half')
    expect(proposalHint(noted, 'paint')).toBe(
      'Claude Code: a swell into the second half. Click or drag over it to keep it.',
    )
    expect(proposalHint(noted, 'erase')).toBe(
      'Claude Code: a swell into the second half. Click or drag over it to drop it.',
    )
    expect(proposalHint(noted, 'select')).toBe(
      'Claude Code: a swell into the second half. Click to hear its sound. Paint over it to keep it, erase it to drop it.',
    )
    // The Sketch tool does neither: it says what a drag here does, then how to answer the ghost.
    expect(proposalHint(noted, 'sketch')).toBe(
      'Claude Code: a swell into the second half. A drag here draws a sketch. Paint over it to keep it, erase it to drop it.',
    )
    expect(proposalHint(noted, 'automate')).toBe(
      'Claude Code: a swell into the second half. Paint over it to keep it, erase it to drop it.',
    )
  })

  it('does not double the full stop of a note that brings its own', () => {
    expect(proposalHint(proposal({}, 'More air here. '), 'paint')).toBe(
      'Claude Code: More air here. Click or drag over it to keep it.',
    )
  })

  it('names the proposer alone when there is no note', () => {
    expect(proposalHint(proposal(), 'automate')).toBe(
      'Proposed by Claude Code. Paint over it to keep it, erase it to drop it.',
    )
  })
})
