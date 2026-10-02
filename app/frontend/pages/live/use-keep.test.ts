import { describe, expect, it } from 'vitest'

import type { KeepGhost, KeptPhrase } from '@/audio/keep-buffer'
import { takeSampleId, takeUrl } from '@/audio/takes'

import { TAKE_ROWS } from './take-rows'
import { LOOP_LENGTH_SEC, createSampleRegion } from './timeline-model'
import {
  KEEP_SOURCES,
  KEEP_SOURCE_HINTS,
  KEEP_SOURCE_KEY,
  KEEP_MEET_SEC,
  KEEP_SOURCE_LABELS,
  keepGhostStrokes,
  keepLands,
  keptStrokes,
  readKeepSource,
  sectionAt,
} from './use-keep'

const peaks = { min: new Float32Array(2), max: new Float32Array(2) }
const note = (pitch: number, startSec = 0, durationSec = 1) => ({ pitch, startSec, durationSec, gain: 0.5 })

function ghost(section: number, startSec: number, durationSec: number, extra: Partial<KeepGhost> = {}): KeepGhost {
  return { section, startSec, durationSec, peaks, notes: [], newest: false, ...extra }
}

const painted = (row: number, startSec: number, durationSec: number) =>
  createSampleRegion({ sampleId: 1, name: 'Pad', url: '/pad.wav', startSec, durationSec, row, rows: TAKE_ROWS })

describe('keep sources', () => {
  it('names and explains every channel', () => {
    for (const source of KEEP_SOURCES) {
      expect(KEEP_SOURCE_LABELS[source]).toBeTruthy()
      expect(KEEP_SOURCE_HINTS[source]).toBeTruthy()
    }
  })

  it('lays on the field what was played, and makes a brush of a fold', () => {
    expect(KEEP_SOURCES.filter(keepLands)).toEqual(['keys', 'input'])
  })

  it('remembers the channel, and falls back to the keys', () => {
    const stored = (value: string | null) => ({ getItem: (key: string) => (key === KEEP_SOURCE_KEY ? value : null) })
    expect(readKeepSource(stored('mix'))).toBe('mix')
    expect(readKeepSource(stored('tape'))).toBe('keys')
    expect(readKeepSource(stored(null))).toBe('keys')
    expect(readKeepSource(null)).toBe('keys')
    expect(
      readKeepSource({
        getItem: () => {
          throw new Error('blocked')
        },
      }),
    ).toBe('keys')
  })
})

describe('keptStrokes', () => {
  const sound = { sampleId: takeSampleId(3), name: 'Keys 3', url: takeUrl(takeSampleId(3)), sourceDurationSec: 5 }
  const phrase = (layers: KeptPhrase['layers']): KeptPhrase => ({
    audio: { sampleRate: 48000, channels: [new Float32Array(1)] },
    durationSec: 5,
    notes: [],
    layers,
  })

  it('lays one stroke where the section was played, as long as it was', () => {
    const [stroke] = keptStrokes(
      phrase([{ startSec: 6, durationSec: 5, offsetSec: 0, fadeInSec: 0, fadeOutSec: 0.5 }]),
      sound,
      4,
    )
    expect(stroke).toMatchObject({
      sampleId: sound.sampleId,
      name: 'Keys 3',
      startSec: 6,
      durationSec: 5,
      row: 4,
      rows: TAKE_ROWS,
      offsetSec: 0,
      fadeInSec: 0,
      fadeOutSec: 0.5,
    })
  })

  it('lays a section that ran past the end of the loop as two strokes of the one take, on one line', () => {
    const strokes = keptStrokes(
      phrase([
        { startSec: 29, durationSec: 3, offsetSec: 0, fadeInSec: 0.05, fadeOutSec: 0 },
        { startSec: 0, durationSec: 2, offsetSec: 3, fadeInSec: 0, fadeOutSec: 0 },
      ]),
      sound,
      2,
    )
    expect(strokes.map((stroke) => [stroke.startSec, stroke.durationSec, stroke.offsetSec, stroke.row])).toEqual([
      [29, 3, 0, 2],
      [0, 2, 3, 2],
    ])
    expect(new Set(strokes.map((stroke) => stroke.id)).size).toBe(2)
    expect(strokes.every((stroke) => stroke.startSec + stroke.durationSec <= LOOP_LENGTH_SEC)).toBe(true)
  })
})

describe('keepGhostStrokes', () => {
  it('draws each section on the first line that is free for it, where it would land', () => {
    const strokes = [painted(0, 0, 8)]
    const drawn = keepGhostStrokes([ghost(100, 2, 3), ghost(900, 12, 2, { newest: true })], null, strokes, 3)
    expect(drawn.map((stroke) => [stroke.section, stroke.row, stroke.startSec, stroke.newest])).toEqual([
      [100, 2, 2, false],
      [900, 0, 12, true],
    ])
    expect(drawn.every((stroke) => stroke.colour === 3 && stroke.rows === TAKE_ROWS && !stroke.landing)).toBe(true)
  })

  it('keeps the two pieces of a section that ran past the end of the loop on one line, to one scale', () => {
    const strokes = [painted(0, 0, 4)]
    const drawn = keepGhostStrokes(
      [
        ghost(500, 30, 2, { notes: [note(60)], newest: true }),
        ghost(500, 0, 1, { notes: [note(72)], newest: true }),
      ],
      500,
      strokes,
      1,
    )
    expect(drawn.map((stroke) => stroke.row)).toEqual([2, 2])
    expect(drawn.map((stroke) => stroke.key)).toEqual(['500-0', '500-1'])
    expect(drawn.map((stroke) => stroke.pitches)).toEqual([
      [60, 72],
      [60, 72],
    ])
    // The section a Keep has hold of is on its way onto the field.
    expect(drawn.every((stroke) => stroke.landing)).toBe(true)
  })

  it('draws sections of one playing on one line, where they fade across each other', () => {
    const drawn = keepGhostStrokes([ghost(100, 2, 3), ghost(700, 4.8, 4, { newest: true })], null, [], 1)
    expect(drawn.map((stroke) => stroke.row)).toEqual([0, 0])
    // And the second stays on it once the first is a stroke.
    const kept = [painted(0, 2, 3)]
    expect(keepGhostStrokes([ghost(700, 4.8, 4, { newest: true })], null, kept, 1)[0]!.row).toBe(0)
    expect(KEEP_MEET_SEC).toBeGreaterThan(0.2)
  })

  it('stacks a section that wraps the loop under an earlier one it covers', () => {
    const drawn = keepGhostStrokes(
      [ghost(100, 1, 3), ghost(900, 30, 2, { newest: true }), ghost(900, 0, 2, { newest: true })],
      null,
      [],
      1,
    )
    expect(drawn.map((stroke) => [stroke.section, stroke.row])).toEqual([
      [100, 0],
      [900, 2],
      [900, 2],
    ])
  })

  it('has no scale for a section without notes', () => {
    expect(keepGhostStrokes([ghost(1, 0, 1)], null, [], 1)[0]!.pitches).toBeNull()
  })
})

describe('sectionAt', () => {
  const ghosts = [ghost(100, 2, 3), ghost(900, 12, 2), ghost(900, 0, 1)]

  it('finds the section drawn at a time on the loop', () => {
    expect(sectionAt(ghosts, 3)).toBe(100)
    expect(sectionAt(ghosts, 13.5)).toBe(900)
    expect(sectionAt(ghosts, 0.5)).toBe(900)
    expect(sectionAt(ghosts, 2)).toBe(100)
    expect(sectionAt(ghosts, 5)).toBe(100)
  })

  it('finds none where nothing is drawn', () => {
    expect(sectionAt(ghosts, 8)).toBeNull()
    expect(sectionAt([], 0)).toBeNull()
  })
})
