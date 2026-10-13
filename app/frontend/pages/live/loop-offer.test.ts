import { afterEach, describe, expect, it, vi } from 'vitest'

import { DEFAULT_BARS, DEFAULT_BPM, DEFAULT_SIGNATURE, LOOP_LENGTH_SEC, MAX_BARS, setFieldBars, setFieldTempo, setFieldTime } from '@/audio/tempo'

import { Arrangement } from './arrangement'
import {
  EXTEND_LOOP,
  KEEP_LOOP,
  LoopOffers,
  answerLoopOffer,
  extendLoopInfo,
  keepLoopInfo,
  loopOfferFor,
  loopOfferInfo,
  loopOfferQuestion,
  loopOfferText,
  strokeToSound,
  type PieceSpan,
} from './loop-offer'
import { droppedStroke, strokeAcross } from './sample-drag'
import { applySourceDuration } from './timeline-clips'
import { createSampleRegion, type SampleRegion } from './timeline-model'

afterEach(() => {
  setFieldTime('time', DEFAULT_SIGNATURE)
  setFieldTempo(DEFAULT_BPM)
  setFieldBars(DEFAULT_BARS)
})

// Sixteen bars of four at 120: the 32 seconds a new piece is.
const PIECE: PieceSpan = { bars: 16, bpm: 120, barBeats: 4 }
const RAIN = { sampleId: 7, name: 'Rain', url: '/rain.wav' }

/** Rain dropped at `startSec`, read as `soundSec` long: cut at the end of the loop where it runs over it, as a drop leaves it. */
function dropped(soundSec: number, startSec = 0, loopSec = 32): SampleRegion {
  const region = createSampleRegion({ ...RAIN, startSec })
  return { ...applySourceDuration(region, soundSec, loopSec), id: 'a' }
}

describe('the offer a stroke is up for', () => {
  it('is made for a sound longer than the loop, dropped whole: the first whole bar that holds it', () => {
    // 45 seconds are between 22 bars and 23.
    expect(loopOfferFor(dropped(45), PIECE)).toEqual({
      strokeId: 'a',
      soundId: 7,
      name: 'Rain',
      soundSec: 45,
      bars: 16,
      toBars: 23,
      cut: false,
    })
  })

  it('counts from where the stroke starts, so the whole sound is held', () => {
    // Dropped 8 seconds in, 45 seconds end at 53: 27 bars.
    expect(loopOfferFor(dropped(45, 8), PIECE)).toMatchObject({ toBars: 27, cut: false })
  })

  it('gives a sound that ends on a bar line that bar, and not one more for float dust', () => {
    expect(loopOfferFor(dropped(64), PIECE)).toMatchObject({ toBars: 32 })
    // A third of a beat at 98 bpm leaves dust in the seconds.
    const piece = { bars: 4, bpm: 98, barBeats: 4 }
    const barSec = 240 / 98
    const loop = { ...dropped(barSec * 8, 0, barSec * 4), startSec: 0 }
    expect(loopOfferFor(loop, piece)).toMatchObject({ toBars: 8 })
  })

  it('is not made for a sound no longer than the loop, wherever it is cut', () => {
    expect(loopOfferFor(dropped(32), PIECE)).toBeNull()
    expect(loopOfferFor(dropped(8), PIECE)).toBeNull()
    // Twenty seconds dropped at 16 are cut at the end, and the sound is still shorter than the loop.
    const cut = dropped(20, 16)
    expect(cut.durationSec).toBe(16)
    expect(loopOfferFor(cut, PIECE)).toBeNull()
  })

  it('is not made before the sound is read', () => {
    expect(loopOfferFor(createSampleRegion({ ...RAIN, startSec: 0 }), PIECE)).toBeNull()
  })

  it('is not made for a stroke given its length by hand: trimmed, moved, entered later or turned round', () => {
    const stroke = dropped(45)
    expect(loopOfferFor({ ...stroke, durationSec: 20 }, PIECE)).toBeNull()
    expect(loopOfferFor({ ...stroke, startSec: 4, durationSec: 20 }, PIECE)).toBeNull()
    expect(loopOfferFor({ ...stroke, offsetSec: 2 }, PIECE)).toBeNull()
    // A piece cut off a stroke inside a repeat: it begins partway into its sound.
    expect(loopOfferFor({ ...stroke, phaseSec: 2 }, PIECE)).toBeNull()
    expect(loopOfferFor({ ...stroke, reversed: true }, PIECE)).toBeNull()
  })

  it('offers the longest piece there is to a sound longer than that, and says it is still cut', () => {
    expect(loopOfferFor(dropped(600), PIECE)).toMatchObject({ toBars: MAX_BARS, cut: true })
    // In a piece as long as one can be there is nothing to offer.
    expect(loopOfferFor(dropped(600, 0, 512), { ...PIECE, bars: MAX_BARS })).toBeNull()
  })

  it('counts bars of the piece’s own signature', () => {
    // Bars of three at 120 are 1.5 s: sixteen are 24 s, and 45 s take thirty.
    const waltz = { bars: 16, bpm: 120, barBeats: 3 }
    expect(loopOfferFor(dropped(45, 0, 24), waltz)).toMatchObject({ bars: 16, toBars: 30 })
  })

  it('stands for what a drop and a Return lay', () => {
    const drop = droppedStroke(RAIN, { startSec: 4, row: 2, rows: 2 }, { decodedSec: 45, knownSec: null }, 'a')
    expect(loopOfferFor(drop)).toMatchObject({ toBars: 25 })
    const across = strokeAcross(RAIN, [], 2, 45, 'b')
    expect(across && loopOfferFor(across)).toMatchObject({ strokeId: 'b', toBars: 23 })
  })
})

describe('the stroke as long as its sound', () => {
  it('takes the whole sound where the piece has room for it', () => {
    expect(strokeToSound(dropped(45, 8), 54)).toMatchObject({ startSec: 8, durationSec: 45 })
  })

  it('is cut where the piece ends first, and left alone when it already is that long', () => {
    expect(strokeToSound(dropped(600), 512).durationSec).toBe(512)
    const whole = dropped(8)
    expect(strokeToSound(whole, 32)).toBe(whole)
  })
})

describe('the offer the note is drawn from', () => {
  it('is up for the last stroke asked about, while that stroke stands', () => {
    const offers = new LoopOffers()
    const heard = vi.fn()
    offers.onChange(heard)
    expect(offers.standing([dropped(45)], PIECE)).toBeNull()
    offers.ask('a')
    expect(heard).toHaveBeenCalledTimes(1)
    expect(offers.standing([dropped(45)], PIECE)).toMatchObject({ strokeId: 'a', toBars: 23 })
    // Asked again about the same stroke, nothing is said twice.
    offers.ask('a')
    expect(heard).toHaveBeenCalledTimes(1)
    // A newer drop takes its place.
    offers.ask('b')
    expect(offers.standing([dropped(45)], PIECE)).toBeNull()
    offers.clear()
    expect(offers.strokeId).toBeNull()
    expect(heard).toHaveBeenCalledTimes(3)
  })

  it('waits for a sound that is not read yet, and for a stroke an undo took off the field', () => {
    const offers = new LoopOffers()
    offers.ask('a')
    offers.settle([{ ...createSampleRegion({ ...RAIN, startSec: 0 }), id: 'a' }], PIECE)
    expect(offers.strokeId).toBe('a')
    offers.settle([], PIECE)
    expect(offers.strokeId).toBe('a')
    // Read, and longer than the loop: the offer stands.
    offers.settle([dropped(45)], PIECE)
    expect(offers.strokeId).toBe('a')
  })

  it('lets go of a stroke there is nothing left to ask about', () => {
    const offers = new LoopOffers()
    offers.ask('a')
    // Read, and it fits.
    offers.settle([dropped(8)], PIECE)
    expect(offers.strokeId).toBeNull()
    offers.ask('a')
    // Trimmed by hand: it is not asked about again when it is dragged back out to the end.
    offers.settle([{ ...dropped(45), durationSec: 20 }], PIECE)
    expect(offers.strokeId).toBeNull()
    expect(offers.standing([dropped(45)], PIECE)).toBeNull()
  })
})

describe('the answer', () => {
  /** Rain, 45 s long, dropped at the start of a new piece. */
  function piece(soundSec = 45, startSec = 0) {
    const arrangement = new Arrangement()
    arrangement.commit([dropped(soundSec, startSec)], 'Drop sample')
    const offers = new LoopOffers()
    offers.ask('a')
    return { arrangement, offers }
  }
  const spans = (arrangement: Arrangement) => arrangement.strokes.map((kept) => [kept.startSec, kept.durationSec])

  it('extends the piece to hold the sound and the stroke to the sound’s length, in one undo step', () => {
    const { arrangement, offers } = piece()
    expect(spans(arrangement)).toEqual([[0, 32]])
    const steps = arrangement.undoSteps.length
    expect(answerLoopOffer(offers, arrangement, true)).toMatchObject({ offer: { toBars: 23 }, bars: 23 })
    expect(arrangement.bars).toBe(23)
    expect(LOOP_LENGTH_SEC).toBe(46)
    expect(arrangement.score.transport.loop).toMatchObject({ lengthSec: 46 })
    expect(spans(arrangement)).toEqual([[0, 45]])
    // The note is gone, and there is nothing left to offer.
    expect(offers.strokeId).toBeNull()
    expect(loopOfferFor(arrangement.strokes[0])).toBeNull()
    expect(arrangement.undoSteps).toHaveLength(steps + 1)
    // One undo brings the loop and the cut stroke back, and the note does not come back with them.
    expect(arrangement.undo()).toBe(true)
    expect(arrangement.bars).toBe(16)
    expect(spans(arrangement)).toEqual([[0, 32]])
    expect(offers.standing(arrangement.strokes)).toBeNull()
  })

  it('keeps the piece and the stroke as they are, and puts the note away', () => {
    const { arrangement, offers } = piece()
    const steps = arrangement.undoSteps.length
    expect(answerLoopOffer(offers, arrangement, false)).toMatchObject({ offer: { strokeId: 'a' }, bars: null })
    expect(arrangement.bars).toBe(16)
    expect(spans(arrangement)).toEqual([[0, 32]])
    expect(arrangement.undoSteps).toHaveLength(steps)
    expect(offers.strokeId).toBeNull()
  })

  it('leaves every other stroke and the markers where they are', () => {
    const { arrangement, offers } = piece(45, 8)
    const pad = { ...createSampleRegion({ sampleId: 9, name: 'Pad', url: '/pad.wav', startSec: 20, sourceDurationSec: 4, row: 6 }), id: 'p' }
    arrangement.commit([...arrangement.strokes, pad], 'Paint')
    arrangement.setMarkers([{ id: 'm1', sec: 4, name: 'In' }], 'Set markers')
    answerLoopOffer(offers, arrangement, true)
    expect(arrangement.bars).toBe(27)
    expect(spans(arrangement)).toEqual([
      [8, 45],
      [20, 4],
    ])
    expect(arrangement.snapshot.markers.map((marker) => marker.sec)).toEqual([4])
  })

  it('takes the longest piece there is for a sound longer than that, with the stroke cut at its end', () => {
    const { arrangement, offers } = piece(600)
    expect(answerLoopOffer(offers, arrangement, true)).toMatchObject({ offer: { cut: true }, bars: MAX_BARS })
    expect(spans(arrangement)).toEqual([[0, 512]])
  })

  it('answers nothing when no offer stands, and extends nothing for a stroke that is up for none', () => {
    const arrangement = new Arrangement()
    arrangement.commit([dropped(8)], 'Drop sample')
    const offers = new LoopOffers()
    offers.ask('a')
    const steps = arrangement.undoSteps.length
    expect(answerLoopOffer(offers, arrangement, true)).toBeNull()
    expect(arrangement.extendToHold('a')).toBeNull()
    expect(arrangement.extendToHold('nobody')).toBeNull()
    expect(arrangement.bars).toBe(16)
    expect(arrangement.undoSteps).toHaveLength(steps)
  })

  it('is a step of its own under a drag that is open, which goes on after it', () => {
    const { arrangement, offers } = piece()
    arrangement.setMarkers([{ id: 'm1', sec: 4, name: '' }], 'Set marker')
    const steps = arrangement.undoSteps.length
    const move = (sec: number) => arrangement.setMarkers([{ id: 'm1', sec, name: '' }], 'Move marker')
    arrangement.beginGesture()
    move(5)
    answerLoopOffer(offers, arrangement, true)
    move(6)
    arrangement.endGesture()
    // The move before it, the extension, the move after it.
    expect(arrangement.undoSteps).toHaveLength(steps + 3)
    arrangement.undo()
    expect(arrangement.bars).toBe(23)
    arrangement.undo()
    expect(arrangement.bars).toBe(16)
  })

  it('extends a piece read by tempo in bars of its signature', () => {
    const arrangement = new Arrangement()
    arrangement.setSignature({ beats: 3, unit: 4 }, 'bpm')
    // Sixteen bars of three at 120 are 24 s.
    expect(LOOP_LENGTH_SEC).toBe(24)
    arrangement.commit([dropped(45, 0, 24)], 'Drop sample')
    expect(arrangement.extendToHold('a')).toBe(30)
    expect(LOOP_LENGTH_SEC).toBe(45)
    expect(spans(arrangement)).toEqual([[0, 45]])
  })
})

describe('the words', () => {
  const offer = loopOfferFor(dropped(45), PIECE)!

  it('say the sound and the loop in the window\'s title, and the two answers by name', () => {
    expect(loopOfferText(offer)).toBe('Rain is longer than the loop')
    expect(EXTEND_LOOP).toBe('Extend the loop')
    expect(KEEP_LOOP).toBe('Keep the loop')
  })

  it('say in the window why it asks and what extending comes to, in seconds or in bars', () => {
    expect(loopOfferQuestion(offer, false, 120)).toBe(
      'It is 45 seconds long and the piece is 32 seconds, so its stroke is cut at the end of the loop. Extend the loop makes the piece 46 seconds: room for the whole sound, and it still comes round as a loop.',
    )
    expect(loopOfferQuestion(offer, true, 120)).toBe(
      'It is 45 seconds long and the piece is 16 bars, so its stroke is cut at the end of the loop. Extend the loop makes the piece 23 bars: room for the whole sound, and it still comes round as a loop.',
    )
    const long = loopOfferFor(dropped(600), PIECE)!
    expect(loopOfferQuestion(long, false, 120)).toContain('Extend the loop makes the piece 512 seconds, the longest a piece can be: the sound is still cut at the end.')
  })

  it('say seconds in a piece read by time, and nothing of bars', () => {
    const texts = [loopOfferInfo(offer, false, 120), extendLoopInfo(offer, false, 120), keepLoopInfo(offer, false, 120)]
    expect(texts[0]).toContain('Rain is 45 seconds long and the piece 32 seconds')
    expect(texts[1]).toContain('Makes the piece 46 seconds long')
    expect(texts[2]).toContain('Leaves the piece 32 seconds long')
    expect(texts[2]).toContain('Length, in the row over the field')
    for (const text of texts) expect(text).not.toMatch(/\bbars?\b|\bbeats?\b/i)
  })

  it('say bars in a piece read by tempo', () => {
    expect(loopOfferInfo(offer, true, 120)).toContain('the piece 16 bars')
    expect(extendLoopInfo(offer, true, 120)).toContain('Makes the piece 23 bars long')
    expect(keepLoopInfo(offer, true, 120)).toContain('Bars, in the row over the field')
  })

  it('say when the sound is still cut at the end of the longest piece', () => {
    const long = loopOfferFor(dropped(600), PIECE)!
    expect(extendLoopInfo(long, false, 120)).toContain('the longest a piece can be')
    expect(extendLoopInfo(long, false, 120)).toContain('Rain is still cut at the end')
    expect(extendLoopInfo(offer, false, 120)).not.toContain('still cut')
  })

  it('fit the info view: about 300 characters each', () => {
    const long = loopOfferFor({ ...dropped(600), name: 'A field recording with a long name' }, PIECE)!
    for (const each of [offer, long]) {
      for (const byTempo of [false, true]) {
        for (const text of [loopOfferInfo(each, byTempo, 120), extendLoopInfo(each, byTempo, 120), keepLoopInfo(each, byTempo, 120)]) {
          expect(text.length, text).toBeLessThanOrEqual(300)
        }
      }
    }
  })
})
