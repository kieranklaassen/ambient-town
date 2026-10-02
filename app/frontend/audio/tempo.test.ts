import { afterEach, describe, expect, it } from 'vitest'

import * as tempo from './tempo'
import {
  DEFAULT_BARS,
  DEFAULT_BPM,
  MAX_BARS,
  MAX_LOOP_LENGTH_SEC,
  MIN_BARS,
  MIN_BPM,
  barsLabel,
  clampBars,
  loopLengthAt,
  setFieldBars,
  setFieldTempo,
} from './tempo'

afterEach(() => {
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
