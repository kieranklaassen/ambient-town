// @vitest-environment jsdom
//
// The chord control's wiring where the page changes the loop under it: an
// undo, a redo, another piece. The panel's own clicks are tested with the
// strip that shows it (`test/device-strip.test.tsx`).

import { act, cleanup, renderHook } from '@testing-library/react'
import { afterEach, describe, expect, it } from 'vitest'

import { DEFAULT_CHORDS, type ChordSetup } from '@/audio/chords'
import { DEFAULT_SCALE_LOCK } from '@/audio/play-tools'

import { useChords } from './use-chords'

afterEach(cleanup)

const DRIFTING: ChordSetup = { ...DEFAULT_CHORDS, drift: true }

/**
 * The chords on a timeline the test places, as the page wires them: what the
 * control writes is the piece's loop from then on, and `load` puts another
 * loop there as an undo, a redo or another piece does.
 */
function chordsOn(first: ChordSetup, seed = 7) {
  const clock = { now: 0, tick: () => {} }
  const place = { sec: 0 }
  const piece = { setup: first }
  const written: ChordSetup[] = []
  const hook = renderHook(
    ({ setup }: { setup: ChordSetup }) =>
      useChords({
        setup,
        scale: DEFAULT_SCALE_LOCK,
        seed,
        onSetupChange: (next) => {
          written.push(next)
          piece.setup = next
        },
        canPlay: () => true,
        now: () => clock.now,
        timeline: () => place.sec,
        noteOn: () => {},
        noteOff: () => {},
        timer: {
          set: (callback) => {
            clock.tick = callback
            return clock
          },
          clear: () => {
            clock.tick = () => {}
          },
        },
      }),
    { initialProps: { setup: first } },
  )
  const tools = () => hook.result.current.tools
  /** Something done on the control; what it wrote is the piece's loop when it returns. */
  const press = (action: () => void) => {
    act(action)
    hook.rerender({ setup: piece.setup })
  }
  return {
    tools,
    written,
    press,
    /** The four chords as the panel shows them. */
    degrees: () => [...tools().setup.degrees],
    /** The timeline is at `seconds` since the piece began. */
    at: (seconds: number) => {
      place.sec = seconds
      act(() => {
        clock.now += 0.05
        clock.tick()
      })
      return [...tools().setup.degrees]
    },
    load: (setup: ChordSetup) => {
      piece.setup = setup
      hook.rerender({ setup })
    },
    /** Another piece takes the field, as the page swaps one in: the chords stop and the piece's loop is the new one's. */
    open: (setup: ChordSetup) => {
      act(() => tools().onPlayingChange(false))
      hook.result.current.forget()
      piece.setup = setup
      hook.rerender({ setup })
    },
  }
}

describe('useChords under a loop the page changes', () => {
  it('has the chords an undo of an edit under Drift brings back, and a redo the edited ones', () => {
    const chords = chordsOn(DRIFTING)
    chords.press(() => chords.tools().onPlayingChange(true))
    chords.at(1)
    // Eight seconds a chord: 65 s in is the third time round, and two chords have moved on.
    const drifted = chords.at(65)
    expect(drifted).not.toEqual(DRIFTING.degrees)
    const other = (drifted[0] + 1) % 7
    chords.press(() => chords.tools().onSwap(other, 0))
    const edited = chords.degrees()
    expect(edited).toEqual([other, ...drifted.slice(1)])
    expect(chords.written).toHaveLength(1)
    // Undo: the piece has the chords the drift started from again, and this round what it had of them.
    chords.load(DRIFTING)
    expect(chords.degrees()).toEqual(drifted)
    expect(chords.at(70)).toEqual(drifted)
    // Redo: the edit is back, and the drift goes on from it.
    chords.load(chords.written[0])
    expect(chords.degrees()).toEqual(edited)
    expect(chords.at(75)).toEqual(edited)
  })

  it('plays another piece from its own first round, wherever the one before was edited', () => {
    const chords = chordsOn(DRIFTING)
    chords.press(() => chords.tools().onPlayingChange(true))
    chords.at(1)
    const drifted = chords.at(65)
    chords.press(() => chords.tools().onSwap((drifted[0] + 1) % 7, 0))
    // Another piece, whose chords drift too: the page stops the chords for it.
    const other: ChordSetup = { ...DEFAULT_CHORDS, degrees: [0, 4, 5, 3], drift: true }
    const fresh = chordsOn(other)
    fresh.press(() => fresh.tools().onPlayingChange(true))
    fresh.at(1)
    const third = fresh.at(65)
    chords.press(() => chords.tools().onPlayingChange(false))
    chords.load(other)
    // Its timeline is already in the third round when its chords are started.
    chords.press(() => chords.tools().onPlayingChange(true))
    expect(chords.at(65.05)).toEqual(third)
  })

  it('plays a piece opened later with the very chords an edit left from its own first round too', () => {
    const chords = chordsOn(DRIFTING)
    chords.press(() => chords.tools().onPlayingChange(true))
    chords.at(1)
    const drifted = chords.at(65)
    chords.press(() => chords.tools().onSwap((drifted[0] + 1) % 7, 0))
    const edited = chords.written[0]
    // The piece is saved with the edited chords. What it plays in its third round on a page that opens it fresh:
    const fresh = chordsOn(edited)
    fresh.press(() => fresh.tools().onPlayingChange(true))
    fresh.at(1)
    const third = fresh.at(65)
    // Here another piece is opened, then the saved one again, and it is played from the third round on.
    chords.open({ ...DEFAULT_CHORDS, degrees: [0, 4, 5, 3], drift: true })
    chords.open(edited)
    chords.press(() => chords.tools().onPlayingChange(true))
    expect(chords.at(65.05)).toEqual(third)
  })

  it('keeps a held loop on its chords when the piece is gone back in to before an edit', () => {
    const chords = chordsOn(DRIFTING)
    chords.press(() => chords.tools().onPlayingChange(true))
    chords.at(1)
    chords.at(33)
    const drifted = chords.at(65)
    chords.press(() => chords.tools().onSwap((drifted[0] + 1) % 7, 0))
    // Two rounds on from the edit, the loop is held where it has drifted to.
    chords.at(97)
    const later = chords.at(129)
    chords.press(() => chords.tools().onHoldChange(true))
    expect(chords.degrees()).toEqual(later)
    // Back to the first time round, which is before the edit: Hold keeps the loop where it was.
    expect(chords.at(2)).toEqual(later)
  })

  it('has the chords a held loop stood on again when an edit made under Hold is undone rounds later', () => {
    const chords = chordsOn(DRIFTING)
    chords.press(() => chords.tools().onPlayingChange(true))
    chords.at(1)
    chords.at(33)
    const held = chords.at(65)
    expect(held).not.toEqual(DRIFTING.degrees)
    chords.press(() => chords.tools().onHoldChange(true))
    // The four chords come round twice more under the hold, which keeps them as they are.
    chords.at(97)
    expect(chords.at(129)).toEqual(held)
    const other = (held[0] + 1) % 7
    chords.press(() => chords.tools().onSwap(other, 0))
    const edited = chords.degrees()
    expect(edited).toEqual([other, ...held.slice(1)])
    // Undo: the held loop is on the chords it stood on before the edit.
    chords.load(DRIFTING)
    expect(chords.degrees()).toEqual(held)
    expect(chords.at(135)).toEqual(held)
    // Redo: the edit is back.
    chords.load(chords.written[0])
    expect(chords.degrees()).toEqual(edited)
    expect(chords.at(140)).toEqual(edited)
  })

  it('shows a drifted chord put back by hand to the one the piece keeps, though nothing is written', () => {
    const chords = chordsOn(DRIFTING)
    chords.press(() => chords.tools().onPlayingChange(true))
    chords.at(1)
    // The second time round one chord has moved on.
    const drifted = chords.at(33)
    const moved = drifted.findIndex((degree, slot) => degree !== DRIFTING.degrees[slot])
    expect(moved).toBeGreaterThan(0)
    expect(drifted.filter((degree, slot) => degree !== DRIFTING.degrees[slot])).toHaveLength(1)
    // Put back: these are the chords the piece has, so the page is handed nothing new and does not draw again by itself.
    act(() => chords.tools().onSwap(DRIFTING.degrees[moved], moved))
    expect(chords.degrees()).toEqual(DRIFTING.degrees)
    expect(chords.at(34)).toEqual(DRIFTING.degrees)
  })
})
