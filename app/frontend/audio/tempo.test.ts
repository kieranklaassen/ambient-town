import { afterEach, describe, expect, it } from 'vitest'

import * as tempo from './tempo'
import {
  COMMON_SIGNATURES,
  TAP_GAP_MS,
  tappedTempo,
  DEFAULT_BARS,
  DEFAULT_BPM,
  DEFAULT_SIGNATURE,
  GRID_STEPS,
  MAX_BARS,
  MAX_FIELD_BEATS,
  MAX_LOOP_LENGTH_SEC,
  MIN_BARS,
  MIN_BPM,
  barBeatsOf,
  barPlaceLabel,
  barPlaceOf,
  barsLabel,
  clampBars,
  defaultGrid,
  gridBeatsOf,
  gridLabel,
  gridStepped,
  isSignature,
  loopLengthAt,
  maxBars,
  onFieldTime,
  sameSignature,
  setFieldBars,
  setFieldGrid,
  setFieldTempo,
  setFieldTime,
  signatureFrom,
  signatureLabel,
  unitBeatsOf,
  type FieldGrid,
  type GridStep,
} from './tempo'

afterEach(() => {
  // The signature first: the bars are counted in bars of it.
  setFieldTime('time', DEFAULT_SIGNATURE)
  setFieldGrid(defaultGrid())
  setFieldTempo(DEFAULT_BPM)
  setFieldBars(DEFAULT_BARS)
})

describe('how many bars the field is', () => {
  it('is sixteen bars of four beats until it is set: 32 seconds at 120 bpm', () => {
    expect(tempo.FIELD_BARS).toBe(16)
    expect(tempo.FIELD_BEATS).toBe(64)
    expect(tempo.LOOP_LENGTH_SEC).toBe(32)
    expect(loopLengthAt(DEFAULT_BPM, DEFAULT_BARS)).toBe(32)
  })

  it('is read by everyone the moment it is set: the bars, the beats and the loop in seconds', () => {
    setFieldBars(40)
    expect(tempo.FIELD_BARS).toBe(40)
    expect(tempo.FIELD_BEATS).toBe(160)
    expect(tempo.LOOP_LENGTH_SEC).toBe(80)
    // The beat and the grid are the tempo's alone.
    expect(tempo.BEAT_SEC).toBe(0.5)
    expect(tempo.SNAP_SEC).toBe(0.5)
  })

  it('keeps its bars when the tempo changes, and its tempo when the bars do', () => {
    setFieldBars(8)
    setFieldTempo(60)
    expect(tempo.FIELD_BARS).toBe(8)
    expect(tempo.LOOP_LENGTH_SEC).toBe(32)
    setFieldBars(24)
    expect(tempo.TEMPO_BPM).toBe(60)
    expect(tempo.LOOP_LENGTH_SEC).toBe(96)
  })

  it('takes whole bars from one to 256, whatever it is handed', () => {
    expect(clampBars(0)).toBe(MIN_BARS)
    expect(clampBars(-3)).toBe(1)
    expect(clampBars(7.4)).toBe(7)
    expect(clampBars(7.5)).toBe(8)
    expect(clampBars(9999)).toBe(MAX_BARS)
    expect(clampBars(Number.NaN)).toBe(DEFAULT_BARS)
    setFieldBars(1000)
    expect(tempo.FIELD_BARS).toBe(256)
  })

  it('is never longer in seconds than the longest piece at the slowest tempo', () => {
    expect(MAX_LOOP_LENGTH_SEC).toBe(loopLengthAt(MIN_BPM, MAX_BARS))
    expect(MAX_LOOP_LENGTH_SEC).toBe(1536)
    setFieldBars(MAX_BARS)
    setFieldTempo(MIN_BPM)
    expect(tempo.LOOP_LENGTH_SEC).toBe(MAX_LOOP_LENGTH_SEC)
  })

  it('reads as a count of bars', () => {
    expect(barsLabel(1)).toBe('1 bar')
    expect(barsLabel(16)).toBe('16 bars')
  })
})

describe('a time signature', () => {
  it('makes a bar as many quarter notes long as its counts come to', () => {
    expect(barBeatsOf({ beats: 4, unit: 4 })).toBe(4)
    expect(barBeatsOf({ beats: 3, unit: 4 })).toBe(3)
    expect(barBeatsOf({ beats: 6, unit: 8 })).toBe(3)
    expect(barBeatsOf({ beats: 7, unit: 8 })).toBe(3.5)
    expect(barBeatsOf({ beats: 12, unit: 8 })).toBe(6)
    expect(barBeatsOf({ beats: 5, unit: 4 })).toBe(5)
  })

  it('counts in quarter notes over four, in halves of one over eight', () => {
    expect(unitBeatsOf({ beats: 3, unit: 4 })).toBe(1)
    expect(unitBeatsOf({ beats: 6, unit: 8 })).toBe(0.5)
    expect(unitBeatsOf({ beats: 2, unit: 2 })).toBe(2)
    expect(unitBeatsOf({ beats: 5, unit: 16 })).toBe(0.25)
  })

  it('is four four until a piece says another', () => {
    expect(DEFAULT_SIGNATURE).toEqual({ beats: 4, unit: 4 })
    expect(tempo.SIGNATURE).toBe(DEFAULT_SIGNATURE)
    expect(tempo.TIME_BASE).toBe('time')
    expect(tempo.BEATS_PER_BAR).toBe(4)
  })

  it('is one the field can be in when its counts are whole and its note is a half, a quarter, an eighth or a sixteenth', () => {
    expect(isSignature({ beats: 4, unit: 4 })).toBe(true)
    expect(isSignature({ beats: 7, unit: 8 })).toBe(true)
    expect(isSignature({ beats: 2, unit: 2 })).toBe(true)
    expect(isSignature({ beats: 5, unit: 16 })).toBe(true)
    // No note is a third of a whole one.
    expect(isSignature({ beats: 3, unit: 3 })).toBe(false)
    expect(isSignature({ beats: 4, unit: 32 })).toBe(false)
    expect(isSignature({ beats: 0, unit: 4 })).toBe(false)
    expect(isSignature({ beats: -3, unit: 4 })).toBe(false)
    expect(isSignature({ beats: 3.5, unit: 4 })).toBe(false)
    expect(isSignature({ beats: 3, unit: 4.5 })).toBe(false)
    expect(isSignature({ beats: Number.NaN, unit: 4 })).toBe(false)
    expect(isSignature({ beats: '3', unit: 4 })).toBe(false)
    expect(isSignature({ beats: 3, unit: null })).toBe(false)
  })

  it('counts no further than 32 to the bar', () => {
    // 32 sixteenths are eight quarter notes: a bar of a fair length.
    expect(isSignature({ beats: 32, unit: 16 })).toBe(true)
    // 33 of them are 8.25, a fair length too, and still one count too many.
    expect(isSignature({ beats: 33, unit: 16 })).toBe(false)
  })

  it('has a bar no shorter than one quarter note and no longer than sixteen', () => {
    expect(isSignature({ beats: 4, unit: 16 })).toBe(true)
    expect(isSignature({ beats: 3, unit: 16 })).toBe(false)
    expect(isSignature({ beats: 1, unit: 8 })).toBe(false)
    expect(isSignature({ beats: 16, unit: 4 })).toBe(true)
    expect(isSignature({ beats: 17, unit: 4 })).toBe(false)
    expect(isSignature({ beats: 8, unit: 2 })).toBe(true)
    expect(isSignature({ beats: 9, unit: 2 })).toBe(false)
    expect(isSignature({ beats: 32, unit: 8 })).toBe(true)
  })

  it('offers only signatures the field can be in, four four among them', () => {
    expect(COMMON_SIGNATURES.every((signature) => isSignature(signature))).toBe(true)
    expect(COMMON_SIGNATURES.some((signature) => sameSignature(signature, DEFAULT_SIGNATURE))).toBe(true)
    expect(new Set(COMMON_SIGNATURES.map(signatureLabel)).size).toBe(COMMON_SIGNATURES.length)
  })

  it('reads as its counts over its note', () => {
    expect(signatureLabel({ beats: 4, unit: 4 })).toBe('4/4')
    expect(signatureLabel({ beats: 12, unit: 8 })).toBe('12/8')
  })

  it('is read from what is typed, with a stroke or a space between and spaces around', () => {
    expect(signatureFrom('3/4')).toEqual({ beats: 3, unit: 4 })
    expect(signatureFrom('  6 / 8 ')).toEqual({ beats: 6, unit: 8 })
    expect(signatureFrom('6 8')).toEqual({ beats: 6, unit: 8 })
    expect(signatureFrom('12/8')).toEqual({ beats: 12, unit: 8 })
  })

  it('is nothing when what is typed is no signature the field can be in', () => {
    expect(signatureFrom('')).toBeNull()
    expect(signatureFrom('waltz')).toBeNull()
    expect(signatureFrom('4')).toBeNull()
    expect(signatureFrom('34')).toBeNull()
    expect(signatureFrom('3/4/4')).toBeNull()
    expect(signatureFrom('3.5/4')).toBeNull()
    expect(signatureFrom('-3/4')).toBeNull()
    expect(signatureFrom('100/4')).toBeNull()
    expect(signatureFrom('3/3')).toBeNull()
    expect(signatureFrom('0/4')).toBeNull()
    expect(signatureFrom('17/4')).toBeNull()
  })

  it('is the same as another with the same counts of the same note, and not as one that only sounds as long', () => {
    expect(sameSignature({ beats: 3, unit: 4 }, { beats: 3, unit: 4 })).toBe(true)
    expect(sameSignature({ beats: 3, unit: 4 }, { beats: 6, unit: 8 })).toBe(false)
    expect(sameSignature({ beats: 3, unit: 4 }, { beats: 4, unit: 4 })).toBe(false)
  })
})

describe('the length of a piece in another signature', () => {
  it('holds as many bars as fit in 1024 quarter notes', () => {
    expect(MAX_FIELD_BEATS).toBe(1024)
    expect(maxBars(4)).toBe(256)
    expect(maxBars(3)).toBe(341)
    expect(maxBars(1)).toBe(1024)
    expect(maxBars(3.5)).toBe(292)
    expect(maxBars(6)).toBe(170)
    expect(maxBars(16)).toBe(64)
    // The field's own bars where none are named.
    expect(maxBars()).toBe(256)
    setFieldTime('bpm', { beats: 3, unit: 4 })
    expect(maxBars()).toBe(341)
  })

  it('takes whole bars from one to the most its bars allow', () => {
    expect(clampBars(9999, 3)).toBe(341)
    expect(clampBars(300, 3)).toBe(300)
    expect(clampBars(300, 4)).toBe(256)
    expect(clampBars(0, 3)).toBe(1)
    expect(clampBars(20.5, 3)).toBe(21)
    expect(clampBars(100, 16)).toBe(64)
    expect(clampBars(Number.NaN, 3)).toBe(DEFAULT_BARS)
    // The field's own bars where none are named.
    setFieldTime('bpm', { beats: 3, unit: 4 })
    expect(clampBars(300)).toBe(300)
  })

  it('lasts its bars times the beats in each, at the tempo', () => {
    expect(loopLengthAt(120, 16, 4)).toBe(32)
    expect(loopLengthAt(120, 16, 3)).toBe(24)
    expect(loopLengthAt(60, 8, 3.5)).toBe(28)
    expect(loopLengthAt(90, 4, 6)).toBe(16)
    // The field's own bars where none are named.
    expect(loopLengthAt(120, 16)).toBe(32)
    setFieldTime('bpm', { beats: 3, unit: 4 })
    expect(loopLengthAt(120, 16)).toBe(24)
  })

  it('is read by everyone the moment the signature is set: the bar, the beats and the loop in seconds', () => {
    setFieldTime('bpm', { beats: 3, unit: 4 })
    expect(tempo.TIME_BASE).toBe('bpm')
    expect(tempo.SIGNATURE).toEqual({ beats: 3, unit: 4 })
    expect(tempo.BEATS_PER_BAR).toBe(3)
    // Still sixteen bars, now of three beats.
    expect(tempo.FIELD_BARS).toBe(16)
    expect(tempo.FIELD_BEATS).toBe(48)
    expect(tempo.LOOP_LENGTH_SEC).toBe(24)
    // The beat is the tempo's alone.
    expect(tempo.BEAT_SEC).toBe(0.5)
    setFieldBars(20)
    expect(tempo.FIELD_BEATS).toBe(60)
    expect(tempo.LOOP_LENGTH_SEC).toBe(30)
    setFieldTempo(60)
    expect(tempo.LOOP_LENGTH_SEC).toBe(60)
    setFieldBars(1000)
    expect(tempo.FIELD_BARS).toBe(341)
  })

  it('keeps its bar when only the way it is read changes', () => {
    setFieldTime('time', { beats: 6, unit: 8 })
    expect(tempo.TIME_BASE).toBe('time')
    expect(tempo.BEATS_PER_BAR).toBe(3)
    expect(tempo.LOOP_LENGTH_SEC).toBe(24)
    setFieldTime('bpm', { beats: 6, unit: 8 })
    expect(tempo.TIME_BASE).toBe('bpm')
    expect(tempo.LOOP_LENGTH_SEC).toBe(24)
  })
})

describe('the grid', () => {
  const grid = (step: GridStep, triplet = false, snap = true): FieldGrid => ({ step, triplet, snap })

  it('starts on a line for every count of the signature, landing on them', () => {
    expect(defaultGrid()).toEqual({ step: '1/4', triplet: false, snap: true })
    expect(defaultGrid({ beats: 6, unit: 8 })).toEqual({ step: '1/8', triplet: false, snap: true })
    expect(defaultGrid({ beats: 2, unit: 2 }).step).toBe('1/2')
    expect(defaultGrid({ beats: 5, unit: 16 }).step).toBe('1/16')
    expect(tempo.FIELD_GRID).toEqual(defaultGrid())
  })

  it('has its lines a step apart, in quarter notes, for every step in four four', () => {
    expect(GRID_STEPS.map((step) => gridBeatsOf(grid(step), 4))).toEqual([32, 16, 8, 4, 2, 1, 0.5, 0.25, 0.125])
  })

  it('counts a step of bars in bars of the signature, and a note the same in any', () => {
    expect(gridBeatsOf(grid('1 bar'), 3)).toBe(3)
    expect(gridBeatsOf(grid('2 bars'), 3.5)).toBe(7)
    expect(gridBeatsOf(grid('8 bars'), 6)).toBe(48)
    expect(gridBeatsOf(grid('1/8'), 3)).toBe(0.5)
    // The field's own bars where none are named.
    expect(gridBeatsOf(grid('1 bar'))).toBe(4)
    setFieldTime('bpm', { beats: 3, unit: 4 })
    expect(gridBeatsOf(grid('1 bar'))).toBe(3)
  })

  it('puts three lines in the room of two for triplets, and leaves bars whole', () => {
    expect(gridBeatsOf(grid('1/4', true), 4)).toBeCloseTo(2 / 3, 12)
    expect(gridBeatsOf(grid('1/8', true), 4)).toBeCloseTo(1 / 3, 12)
    expect(gridBeatsOf(grid('1/2', true), 4)).toBeCloseTo(4 / 3, 12)
    // Three eighth triplets are one quarter note.
    expect(gridBeatsOf(grid('1/8', true), 4) * 3).toBeCloseTo(1, 12)
    expect(gridBeatsOf(grid('1 bar', true), 4)).toBe(4)
    expect(gridBeatsOf(grid('2 bars', true), 3)).toBe(6)
  })

  it('reads as its step, with a T after a note in triplets', () => {
    expect(gridLabel(grid('1/16'))).toBe('1/16')
    expect(gridLabel(grid('1/8', true))).toBe('1/8T')
    expect(gridLabel(grid('2 bars'))).toBe('2 bars')
    expect(gridLabel(grid('2 bars', true))).toBe('2 bars')
    expect(gridLabel(grid('1 bar', true))).toBe('1 bar')
  })

  it('steps narrower and wider one step at a time, keeping its triplets and its snap', () => {
    expect(gridStepped(grid('1/4'), 1)).toEqual(grid('1/8'))
    expect(gridStepped(grid('1/4'), -1)).toEqual(grid('1/2'))
    expect(gridStepped(grid('1/2'), -1)).toEqual(grid('1 bar'))
    expect(gridStepped(grid('1/8', true, false), 1)).toEqual(grid('1/16', true, false))
  })

  it('is the grid itself at either end', () => {
    const widest = grid('8 bars')
    const finest = grid('1/32')
    expect(gridStepped(widest, -1)).toBe(widest)
    expect(gridStepped(finest, 1)).toBe(finest)
    expect(gridStepped(widest, 1)).toEqual(grid('4 bars'))
    expect(gridStepped(finest, -1)).toEqual(grid('1/16'))
  })
})

describe('the step what is placed lands on', () => {
  it('is a beat, always landed on, while the piece is read by time, whatever the grid says', () => {
    expect(tempo.SNAP_SEC).toBe(0.5)
    expect(tempo.SNAP_ON).toBe(true)
    setFieldGrid({ step: '1/16', triplet: true, snap: false })
    expect(tempo.FIELD_GRID).toEqual({ step: '1/16', triplet: true, snap: false })
    expect(tempo.SNAP_SEC).toBe(tempo.BEAT_SEC)
    expect(tempo.SNAP_ON).toBe(true)
    setFieldTempo(60)
    expect(tempo.SNAP_SEC).toBe(1)
    // In another signature too: a beat is a quarter note.
    setFieldTime('time', { beats: 6, unit: 8 })
    expect(tempo.SNAP_SEC).toBe(tempo.BEAT_SEC)
    expect(tempo.SNAP_ON).toBe(true)
  })

  it('is the grid’s step at the tempo while the piece is read by tempo', () => {
    setFieldTime('bpm', DEFAULT_SIGNATURE)
    // A quarter note until the grid is set.
    expect(tempo.SNAP_SEC).toBe(0.5)
    setFieldGrid({ step: '1/16', triplet: false, snap: true })
    expect(tempo.SNAP_SEC).toBe(0.125)
    setFieldTempo(60)
    expect(tempo.SNAP_SEC).toBe(0.25)
    setFieldGrid({ step: '1/8', triplet: true, snap: true })
    expect(tempo.SNAP_SEC).toBeCloseTo(1 / 3, 12)
    setFieldGrid({ step: '2 bars', triplet: false, snap: true })
    expect(tempo.SNAP_SEC).toBe(8)
  })

  it('is a bar of the signature for a grid of bars', () => {
    setFieldGrid({ step: '1 bar', triplet: false, snap: true })
    setFieldTime('bpm', { beats: 3, unit: 4 })
    expect(tempo.SNAP_SEC).toBe(1.5)
    setFieldTime('bpm', { beats: 7, unit: 8 })
    expect(tempo.SNAP_SEC).toBe(1.75)
    setFieldTime('bpm', DEFAULT_SIGNATURE)
    expect(tempo.SNAP_SEC).toBe(2)
  })

  it('is landed on or not as the grid says while the piece is read by tempo, and is still a step either way', () => {
    setFieldTime('bpm', DEFAULT_SIGNATURE)
    expect(tempo.SNAP_ON).toBe(true)
    setFieldGrid({ step: '1/8', triplet: false, snap: false })
    expect(tempo.SNAP_ON).toBe(false)
    expect(tempo.SNAP_SEC).toBe(0.25)
    setFieldGrid({ step: '1/8', triplet: false, snap: true })
    expect(tempo.SNAP_ON).toBe(true)
    // Back to time with the snap off: beats again, landed on.
    setFieldGrid({ step: '1/8', triplet: false, snap: false })
    setFieldTime('time', DEFAULT_SIGNATURE)
    expect(tempo.SNAP_ON).toBe(true)
    expect(tempo.SNAP_SEC).toBe(0.5)
  })

  it('tells whoever listens that the reading, the signature or the grid changed, and not when none did', () => {
    const seen: string[] = []
    const off = onFieldTime(() => seen.push(`${tempo.TIME_BASE} ${signatureLabel(tempo.SIGNATURE)} ${gridLabel(tempo.FIELD_GRID)}`))
    setFieldTime('bpm', DEFAULT_SIGNATURE)
    setFieldTime('bpm', { beats: 3, unit: 4 })
    setFieldGrid({ step: '1/8', triplet: true, snap: true })
    // The listener reads the field as it now is.
    expect(seen).toEqual(['bpm 4/4 1/4', 'bpm 3/4 1/4', 'bpm 3/4 1/8T'])
    // What it already has is no change.
    setFieldTime('bpm', { beats: 3, unit: 4 })
    setFieldGrid({ step: '1/8', triplet: true, snap: true })
    expect(seen).toHaveLength(3)
    // The snap alone is one.
    setFieldGrid({ step: '1/8', triplet: true, snap: false })
    expect(seen).toHaveLength(4)
    off()
    setFieldTime('time', DEFAULT_SIGNATURE)
    setFieldGrid(defaultGrid())
    expect(seen).toHaveLength(4)
  })

  it('lets one listener go without the others', () => {
    let first = 0
    let second = 0
    const offFirst = onFieldTime(() => (first += 1))
    const offSecond = onFieldTime(() => (second += 1))
    setFieldTime('bpm', DEFAULT_SIGNATURE)
    offFirst()
    setFieldTime('time', DEFAULT_SIGNATURE)
    offSecond()
    expect([first, second]).toEqual([1, 2])
  })
})

describe('a place in bars and beats', () => {
  const FOUR_FOUR = { beats: 4, unit: 4 }
  const THREE_FOUR = { beats: 3, unit: 4 }
  const SIX_EIGHT = { beats: 6, unit: 8 }

  it('is bar one, count one at the start', () => {
    expect(barPlaceOf(0, FOUR_FOUR)).toEqual({ bar: 1, beat: 1, part: 0 })
    expect(barPlaceLabel(0, FOUR_FOUR)).toBe('1.1.1')
    expect(barPlaceLabel(0, SIX_EIGHT)).toBe('1.1.1')
    // Nothing is before the start.
    expect(barPlaceLabel(-2, FOUR_FOUR)).toBe('1.1.1')
  })

  it('is count one of the next bar on a bar line', () => {
    expect(barPlaceOf(4, FOUR_FOUR)).toMatchObject({ bar: 2, beat: 1 })
    expect(barPlaceOf(4, FOUR_FOUR).part).toBeCloseTo(0, 6)
    expect(barPlaceLabel(4, FOUR_FOUR)).toBe('2.1.1')
    expect(barPlaceLabel(60, FOUR_FOUR)).toBe('16.1.1')
    expect(barPlaceLabel(3, THREE_FOUR)).toBe('2.1.1')
    expect(barPlaceLabel(45, THREE_FOUR)).toBe('16.1.1')
    expect(barPlaceLabel(3, SIX_EIGHT)).toBe('2.1.1')
    expect(barPlaceLabel(7, { beats: 7, unit: 8 })).toBe('3.1.1')
  })

  it('counts the quarter notes of a bar of three four', () => {
    // Beat 4 is the second count of the second bar: four four would call it a bar line.
    expect(barPlaceOf(4, THREE_FOUR)).toMatchObject({ bar: 2, beat: 2 })
    expect(barPlaceLabel(4, THREE_FOUR)).toBe('2.2.1')
    expect(barPlaceLabel(5, THREE_FOUR)).toBe('2.3.1')
    // Half way through the second count of the third bar.
    const place = barPlaceOf(7.5, THREE_FOUR)
    expect(place).toMatchObject({ bar: 3, beat: 2 })
    expect(place.part).toBeCloseTo(0.5, 6)
    expect(barPlaceLabel(7.5, THREE_FOUR)).toBe('3.2.3')
  })

  it('counts the eighths of a bar of six eight: two to the quarter note', () => {
    expect(barPlaceLabel(0.5, SIX_EIGHT)).toBe('1.2.1')
    expect(barPlaceLabel(2.5, SIX_EIGHT)).toBe('1.6.1')
    expect(barPlaceLabel(4, SIX_EIGHT)).toBe('2.3.1')
    // A quarter note and a sixteenth in: half way through the third eighth.
    const place = barPlaceOf(1.25, SIX_EIGHT)
    expect(place).toMatchObject({ bar: 1, beat: 3 })
    expect(place.part).toBeCloseTo(0.5, 6)
    expect(barPlaceLabel(1.25, SIX_EIGHT)).toBe('1.3.3')
  })

  it('writes the sixteenths of a count last, from one to four', () => {
    expect(barPlaceLabel(4.25, FOUR_FOUR)).toBe('2.1.2')
    expect(barPlaceLabel(4.5, FOUR_FOUR)).toBe('2.1.3')
    expect(barPlaceLabel(4.75, FOUR_FOUR)).toBe('2.1.4')
    expect(barPlaceLabel(9.5, FOUR_FOUR)).toBe('3.2.3')
    // Nearly the next count is still the fourth sixteenth of this one.
    expect(barPlaceLabel(4.99, FOUR_FOUR)).toBe('2.1.4')
  })

  it('takes a beat a hair under a line as on it: a place that came by way of seconds is not in the bar before', () => {
    expect(barPlaceOf(3.9999999, FOUR_FOUR)).toMatchObject({ bar: 2, beat: 1 })
    expect(barPlaceLabel(3.9999999, FOUR_FOUR)).toBe('2.1.1')
    expect(barPlaceLabel(2.99999995, THREE_FOUR)).toBe('2.1.1')
    expect(barPlaceLabel(0.99999995, FOUR_FOUR)).toBe('1.2.1')
    // 7.5 s at 132 bpm is beat 16.5 with dust on it.
    expect(barPlaceLabel((7.5 * 132) / 60, FOUR_FOUR)).toBe('5.1.3')
    // A place well short of the line is where it is.
    expect(barPlaceLabel(3.999, FOUR_FOUR)).toBe('1.4.4')
  })

  it('is counted in the field’s own signature where none is named', () => {
    expect(barPlaceLabel(4)).toBe('2.1.1')
    setFieldTime('bpm', THREE_FOUR)
    expect(barPlaceLabel(4)).toBe('2.2.1')
    expect(barPlaceOf(4)).toMatchObject({ bar: 2, beat: 2 })
  })
})

describe('a tempo tapped in', () => {
  it('says nothing for the first tap, and a tempo from the second on', () => {
    const first = tappedTempo([], 1000)
    expect(first).toEqual({ taps: [1000], bpm: null })
    // Half a second apart: 120.
    expect(tappedTempo(first.taps, 1500)).toEqual({ taps: [1000, 1500], bpm: 120 })
  })

  it('is the mean of the taps kept, to a whole beat a minute', () => {
    // 480, 520 and 500 ms: half a second on the whole.
    expect(tappedTempo([0, 480, 1000], 1500).bpm).toBe(120)
    // 0.47 s apart is 127.66.
    expect(tappedTempo([0], 470).bpm).toBe(128)
  })

  it('keeps the last five taps, so the tempo follows a hand that changes its mind', () => {
    let run = { taps: [] as number[], bpm: null as number | null }
    for (const at of [0, 1000, 2000, 3000, 4000]) run = tappedTempo(run.taps, at)
    expect(run.bpm).toBe(60)
    // Faster from here: each tap pushes a slow one out.
    for (const at of [4500, 5000, 5500, 6000]) run = tappedTempo(run.taps, at)
    expect(run.taps).toEqual([4000, 4500, 5000, 5500, 6000])
    expect(run.bpm).toBe(120)
  })

  it('starts over after a pause', () => {
    expect(tappedTempo([0, 500], 500 + TAP_GAP_MS)).toEqual({ taps: [0, 500, 500 + TAP_GAP_MS], bpm: 48 })
    expect(tappedTempo([0, 500], 501 + TAP_GAP_MS)).toEqual({ taps: [501 + TAP_GAP_MS], bpm: null })
  })

  it('starts over for a clock that went back, and never divides by nothing', () => {
    expect(tappedTempo([1000, 1500], 1500)).toEqual({ taps: [1500], bpm: null })
    expect(tappedTempo([1000, 1500], 1200)).toEqual({ taps: [1200], bpm: null })
  })

  it('stays inside what the field can go at', () => {
    // A tenth of a second apart would be 600.
    expect(tappedTempo([0], 100).bpm).toBe(240)
    // 1.9 s apart would be 31.6.
    expect(tappedTempo([0], 1900).bpm).toBe(MIN_BPM)
  })
})
