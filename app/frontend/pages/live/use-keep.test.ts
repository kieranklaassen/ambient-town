import { describe, expect, it } from 'vitest'

import type { KeptPhrase } from '@/audio/keep-buffer'
import { takeSampleId, takeUrl } from '@/audio/takes'

import { TAKE_ROWS } from './take-rows'
import { LOOP_LENGTH_SEC, createSampleRegion } from './timeline-model'
import {
  KEEP_SOURCES,
  KEEP_SOURCE_HINTS,
  KEEP_SOURCE_KEY,
  KEEP_MEET_SEC,
  KEEP_SOURCE_LABELS,
  KEEP_SOURCE_SAID,
  keepChannels,
  keepGhostStrokes,
  keepLands,
  keptStrokes,
  readKeepSource,
  sameGhostStroke,
  sectionAt,
  type PlayedGhost,
  type KeepGhostStroke,
} from './use-keep'

const peaks = { min: new Float32Array(2), max: new Float32Array(2) }
const note = (pitch: number, startSec = 0, durationSec = 1) => ({ pitch, startSec, durationSec, gain: 0.5 })

function ghost(section: number, startSec: number, durationSec: number, extra: Partial<PlayedGhost> = {}): PlayedGhost {
  return { section, from: 'keys', startSec, durationSec, peaks, notes: [], newest: false, ...extra }
}

const painted = (row: number, startSec: number, durationSec: number) =>
  createSampleRegion({ sampleId: 1, name: 'Pad', url: '/pad.wav', startSec, durationSec, row, rows: TAKE_ROWS })

describe('keep sources', () => {
  it('names and explains every channel', () => {
    for (const source of KEEP_SOURCES) {
      expect(KEEP_SOURCE_LABELS[source]).toBeTruthy()
      expect(KEEP_SOURCE_HINTS[source]).toBeTruthy()
      expect(KEEP_SOURCE_SAID[source]).toBeTruthy()
    }
  })

  it('listens to the keys and the live input together for everything played, and to one channel otherwise', () => {
    expect(KEEP_SOURCES[0]).toBe('played')
    expect(keepChannels('played')).toEqual(['keys', 'input'])
    for (const source of KEEP_SOURCES.slice(1)) expect(keepChannels(source)).toEqual([source])
  })

  it('lays on the field what was played, and makes a brush of a fold', () => {
    expect(KEEP_SOURCES.filter(keepLands)).toEqual(['played', 'keys', 'input'])
  })

  it('remembers the choice, and falls back to everything played', () => {
    const stored = (value: string | null) => ({ getItem: (key: string) => (key === KEEP_SOURCE_KEY ? value : null) })
    expect(readKeepSource(stored('mix'))).toBe('mix')
    expect(readKeepSource(stored('tape'))).toBe('played')
    expect(readKeepSource(stored(null))).toBe('played')
    expect(readKeepSource(null)).toBe('played')
    expect(
      readKeepSource({
        getItem: () => {
          throw new Error('blocked')
        },
      }),
    ).toBe('played')
  })

  it('does not read a choice made while Keep listened to one channel only', () => {
    expect(KEEP_SOURCE_KEY).not.toBe('ambient-live.keep-source')
    expect(readKeepSource({ getItem: (key) => (key === 'ambient-live.keep-source' ? 'keys' : null) })).toBe('played')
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
    const drawn = keepGhostStrokes([ghost(100, 2, 3), ghost(900, 12, 2, { newest: true })], [], strokes, 3)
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
      [{ from: 'keys', section: 500 }],
      strokes,
      1,
    )
    expect(drawn.map((stroke) => stroke.row)).toEqual([2, 2])
    expect(drawn.map((stroke) => stroke.key)).toEqual(['keys-500-0', 'keys-500-1'])
    expect(drawn.map((stroke) => stroke.pitches)).toEqual([
      [60, 72],
      [60, 72],
    ])
    // The section a Keep has hold of is on its way onto the field.
    expect(drawn.every((stroke) => stroke.landing)).toBe(true)
  })

  it('draws sections of one playing on one line, where they fade across each other', () => {
    const drawn = keepGhostStrokes([ghost(100, 2, 3), ghost(700, 4.8, 4, { newest: true })], [], [], 1)
    expect(drawn.map((stroke) => stroke.row)).toEqual([0, 0])
    // And the second stays on it once the first is a stroke.
    const kept = [painted(0, 2, 3)]
    expect(keepGhostStrokes([ghost(700, 4.8, 4, { newest: true })], [], kept, 1)[0]!.row).toBe(0)
    expect(KEEP_MEET_SEC).toBeGreaterThan(0.2)
  })

  it('stacks a section that wraps the loop under an earlier one it covers', () => {
    const drawn = keepGhostStrokes(
      [ghost(100, 1, 3), ghost(900, 30, 2, { newest: true }), ghost(900, 0, 2, { newest: true })],
      [],
      [],
      1,
    )
    expect(drawn.map((stroke) => [stroke.section, stroke.row])).toEqual([
      [100, 0],
      [900, 2],
      [900, 2],
    ])
  })

  it('tells a section of the live input from one of the keys that began on the same frame', () => {
    const drawn = keepGhostStrokes(
      [ghost(100, 2, 3, { notes: [note(60)] }), ghost(100, 2.5, 4, { from: 'input', newest: true })],
      [{ from: 'input', section: 100 }],
      [],
      1,
    )
    // Two sections, the second a line down: they cover the same stretch of the loop.
    expect(drawn.map((stroke) => [stroke.from, stroke.section, stroke.row, stroke.landing])).toEqual([
      ['keys', 100, 0, false],
      ['input', 100, TAKE_ROWS, true],
    ])
    expect(new Set(drawn.map((stroke) => stroke.key)).size).toBe(2)
    expect(drawn[0]!.key).toBe('keys-100-0')
  })

  it('calls the section the window cuts into by the name that lasts, so it stays one box while its start moves on', () => {
    const drawn = (first: number, startSec: number) =>
      keepGhostStrokes(
        [ghost(first, startSec, 3, { lasting: 'to-700' }), ghost(900, 12, 2), ghost(100, 2, 3, { from: 'input', newest: true })],
        [],
        [],
        1,
      )
    const before = drawn(100, 2)
    const after = drawn(160, 2.12)
    expect(before.map((stroke) => stroke.key)).toEqual(['keys-to-700-0', 'keys-900-0', 'input-100-0'])
    expect(after.map((stroke) => stroke.key)).toEqual(before.map((stroke) => stroke.key))
    expect(after.map((stroke) => stroke.section)).toEqual([160, 900, 100])
    // Of the three only the oldest is drawn another way, though each is said anew.
    expect(before.map((stroke, index) => sameGhostStroke(stroke, after[index]!))).toEqual([false, true, true])
  })

  it('leaves the boxes of the other sections what they were when the first of them is gone', () => {
    const ghosts = [ghost(100, 2, 3, { lasting: 'to-700' }), ghost(900, 12, 2), ghost(1500, 16, 2, { newest: true })]
    const keys = (of: PlayedGhost[]) => keepGhostStrokes(of, [], [], 1).map((stroke) => stroke.key)
    expect(keys(ghosts.slice(1))).toEqual(keys(ghosts).slice(1))
  })

  it('tells what is drawn another way from what is only said again', () => {
    const [one] = keepGhostStrokes([ghost(100, 2, 3, { notes: [note(60)] })], [], [], 1)
    const again = { ...one!, peaks: { min: one!.peaks.min.slice(), max: one!.peaks.max.slice() }, notes: one!.notes.map((each) => ({ ...each })) }
    expect(sameGhostStroke(one!, again)).toBe(true)
    const others: Partial<KeepGhostStroke>[] = [
      { section: 101 },
      { startSec: 2.1 },
      { durationSec: 3.1 },
      { row: 4 },
      { newest: !one!.newest },
      { landing: true },
      { colour: 5 },
      { pitches: null },
      { notes: [] },
      { notes: [{ ...one!.notes[0]!, durationSec: 9 }] },
      { peaks: { min: new Float32Array([-0.9]), max: new Float32Array([0.9]) } },
    ]
    for (const other of others) expect(sameGhostStroke(one!, { ...again, ...other }), JSON.stringify(other)).toBe(false)
  })

  it('has no scale for a section without notes', () => {
    expect(keepGhostStrokes([ghost(1, 0, 1)], [], [], 1)[0]!.pitches).toBeNull()
  })
})

describe('sectionAt', () => {
  const ghosts = [ghost(100, 2, 3), ghost(900, 12, 2), ghost(900, 0, 1)]

  it('finds the section drawn at a time on the loop', () => {
    expect(sectionAt(ghosts, 3)).toEqual({ from: 'keys', section: 100 })
    expect(sectionAt(ghosts, 13.5)?.section).toBe(900)
    expect(sectionAt(ghosts, 0.5)?.section).toBe(900)
    expect(sectionAt(ghosts, 2)?.section).toBe(100)
    expect(sectionAt(ghosts, 5)?.section).toBe(100)
  })

  it('finds the one of a channel where the keys and the input both have a section', () => {
    const both = [ghost(100, 2, 3), ghost(400, 3, 3, { from: 'input' })]
    // The input's is listed after the keys': it is the one found when none is named.
    expect(sectionAt(both, 4)).toEqual({ from: 'input', section: 400 })
    expect(sectionAt(both, 4, 'keys')).toEqual({ from: 'keys', section: 100 })
    expect(sectionAt(both, 2.5, 'input')).toBeNull()
  })

  it('finds none where nothing is drawn', () => {
    expect(sectionAt(ghosts, 8)).toBeNull()
    expect(sectionAt([], 0)).toBeNull()
  })
})
