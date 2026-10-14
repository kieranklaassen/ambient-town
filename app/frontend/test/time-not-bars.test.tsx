// @vitest-environment jsdom
//
// The page reads lengths and places in seconds, and the piece underneath is
// what it was: whole bars at a tempo, every stroke on its beat. This holds a
// saved piece to that: one saved with a tempo and a length that give no round
// number of seconds opens, reads in seconds, takes a length typed in seconds,
// and is written back with the `meta` it came with.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { cleanup, fireEvent, render, screen } from '@testing-library/react'
import type { StorageLike } from '@kieranklaassen/live-mix'
import { afterEach, describe, expect, it } from 'vitest'

import { DEFAULT_BARS, DEFAULT_BPM, setFieldBars, setFieldTempo } from '@/audio/tempo'
import { Arrangement } from '@/pages/live/arrangement'
import { ARRANGEMENT_STORAGE_KEY, readStoredArrangement, storeArrangement } from '@/pages/live/arrangement-storage'
import LengthField from '@/pages/live/length-field'
import { createSampleRegion } from '@/pages/live/timeline-model'

afterEach(() => {
  cleanup()
  // The field's tempo and bars are the module's own: the next file starts from a new piece's.
  setFieldTempo(DEFAULT_BPM)
  setFieldBars(DEFAULT_BARS)
})

function memoryStorage() {
  const items = new Map<string, string>()
  const storage: StorageLike = {
    getItem: (key) => items.get(key) ?? null,
    setItem: (key, value) => void items.set(key, value),
    removeItem: (key) => void items.delete(key),
  }
  return { storage, items }
}

const SAVED_AT = new Date('2026-10-04T12:00:00Z')

/** A piece of twenty bars at 98 bpm, 48.98 s, with strokes on beats that are no round seconds, saved as the page saves it. */
function savedPiece() {
  const { storage, items } = memoryStorage()
  const piece = new Arrangement()
  piece.commit(
    [
      createSampleRegion({ sampleId: 7, name: 'Rain', url: '/rain.wav', startSec: 4, sourceDurationSec: 6, id: 'a' }),
      createSampleRegion({ sampleId: 8, name: 'Bell', url: '/bell.wav', startSec: 21.5, sourceDurationSec: 2, id: 'b' }),
    ],
    'Paint',
  )
  piece.setTempo(98)
  piece.setBars(20)
  expect(storeArrangement(storage, piece.serialize(), SAVED_AT)).toBe(true)
  return { storage, items, text: items.get(ARRANGEMENT_STORAGE_KEY)! }
}

const metaOf = (text: string) => (JSON.parse(text) as { score: { meta: Record<string, unknown> } }).score.meta

describe('a piece saved with a tempo of 98 and twenty bars', () => {
  it('keeps its length in bars and its strokes in beats: what the save holds has no seconds for either', () => {
    const { text } = savedPiece()
    const meta = metaOf(text)
    // The keys a save has always had for them, and whole bars under the one for the length.
    expect(meta.length).toEqual({ bars: 20 })
    // A stroke painted at 4 s and one at 21.5 s, at 120 bpm: beats 8 and 43, whatever the tempo is now.
    expect(meta.beats).toEqual({ a: 8, b: 43 })
    // The whole of it, as it was written before the page read in seconds: the code that writes it was not touched.
    // (`deviceVersions`, `oneChannel` and `reverb` came later, and say nothing of time: `audio/device-versions.ts`,
    // `audio/one-channel.ts`, `REVERB_META` in `audio/arrangement-score.ts`.)
    expect(JSON.stringify(meta)).toBe(
      '{"beats":{"a":8,"b":43},"deviceVersions":{"compressor":2,"filter":2},"length":{"bars":20},"masterLimiter":{"given":true},"mix":{"held":true},"oneChannel":{"pan":2},"reverb":{"mix":0}}',
    )
    expect(JSON.stringify((JSON.parse(text) as { score: { tempo: unknown } }).score.tempo)).toBe('[{"atSec":0,"bpm":98}]')
  })

  it('opens, reads 49 s, and is written back byte for byte as it was saved', () => {
    const { storage, items, text } = savedPiece()
    const opened = new Arrangement(readStoredArrangement(storage) ?? undefined)
    expect(opened.bpm).toBe(98)
    expect(opened.bars).toBe(20)

    render(<LengthField bars={opened.bars} bpm={opened.bpm} onChange={(bars) => opened.setBars(bars)} onDuplicate={() => {}} />)
    const field = screen.getByTestId<HTMLInputElement>('length-field')
    // 20 bars of 2.449 s are 48.98 s: 49, to a tenth.
    expect(field.value).toBe('49')

    // Shown and left alone, the piece is written back as it was: the whole save, its meta in it.
    expect(storeArrangement(storage, opened.serialize(), SAVED_AT)).toBe(true)
    expect(items.get(ARRANGEMENT_STORAGE_KEY)).toBe(text)
  })

  it('takes the length it shows, typed back, as no change at all', () => {
    const { storage, items, text } = savedPiece()
    const opened = new Arrangement(readStoredArrangement(storage) ?? undefined)
    render(<LengthField bars={opened.bars} bpm={opened.bpm} onChange={(bars) => opened.setBars(bars)} onDuplicate={() => {}} />)
    const field = screen.getByTestId<HTMLInputElement>('length-field')
    fireEvent.change(field, { target: { value: '49' } })
    fireEvent.blur(field)
    fireEvent.change(field, { target: { value: '0:49' } })
    fireEvent.blur(field)
    // Nothing was set: there is no step to undo.
    expect(opened.snapshot.canUndo).toBe(false)
    expect(storeArrangement(storage, opened.serialize(), SAVED_AT)).toBe(true)
    expect(items.get(ARRANGEMENT_STORAGE_KEY)).toBe(text)
  })

  it('takes a length typed in seconds as whole bars, and has the meta it came with when the length is put back', () => {
    const { storage, text } = savedPiece()
    const before = JSON.stringify(metaOf(text))
    const opened = new Arrangement(readStoredArrangement(storage) ?? undefined)
    function Piece() {
      return <LengthField bars={opened.bars} bpm={opened.bpm} onChange={(bars) => opened.setBars(bars)} onDuplicate={() => {}} />
    }
    const view = render(<Piece />)
    const type = (seconds: string) => {
      const field = screen.getByTestId<HTMLInputElement>('length-field')
      fireEvent.change(field, { target: { value: seconds } })
      fireEvent.blur(field)
      view.rerender(<Piece />)
      return screen.getByTestId<HTMLInputElement>('length-field').value
    }
    // A minute is 24.5 bars: the piece takes 25, which is 61.2 s, and the save says 25 bars and nothing in seconds.
    expect(type('60')).toBe('61.2')
    expect(opened.bars).toBe(25)
    expect(metaOf(JSON.stringify({ score: JSON.parse(opened.serialize()) })).length).toEqual({ bars: 25 })
    // Back to the length it had.
    expect(type('49')).toBe('49')
    expect(opened.bars).toBe(20)
    expect(JSON.stringify(metaOf(JSON.stringify({ score: JSON.parse(opened.serialize()) })))).toBe(before)
  })
})
