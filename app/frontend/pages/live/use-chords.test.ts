// @vitest-environment jsdom
//
// The chord control's wiring where the page changes the loop under it: an
// undo, a redo, another piece. The panel's own clicks are tested with the
// strip that shows it (`test/device-strip.test.tsx`).

import { act, cleanup, renderHook } from '@testing-library/react'
import { afterEach, describe, expect, it } from 'vitest'

import { DEFAULT_CHORDS, type ChordSetup } from '@/audio/chords'
import { DEFAULT_SCALE_LOCK } from '@/audio/play-tools'
import type { ChordsPart } from '@/station/status'

import { useChords, type ChordsMain } from './use-chords'
import { createValueStore } from './value-store'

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

// On a remote the chord player is the main station's: Play and Hold are sent
// to it and shown from what it says. The chords themselves stay an edit.
describe('useChords on a remote', () => {
  function remote(first: ChordsPart | null) {
    const part = createValueStore<ChordsPart | null>(first)
    const sent: { playing?: boolean; hold?: number | null }[] = []
    let taken = true
    const main: ChordsMain = {
      part,
      send: (change) => {
        if (taken) sent.push(change)
        return taken
      },
    }
    const notes: string[] = []
    const edits: string[] = []
    const hook = renderHook(
      ({ main }: { main: ChordsMain | null }) =>
        useChords({
          setup: DEFAULT_CHORDS,
          scale: DEFAULT_SCALE_LOCK,
          seed: 1,
          onSetupChange: (_setup, label) => edits.push(label),
          canPlay: () => true,
          now: () => 0,
          timeline: () => 0,
          noteOn: (note) => notes.push(`on ${note}`),
          noteOff: (note) => notes.push(`off ${note}`),
          timer: { set: () => 0, clear: () => {} },
          main,
        }),
      { initialProps: { main: main as ChordsMain | null } },
    )
    return { hook, part, sent, notes, edits, refuse: () => (taken = false) }
  }

  it('sends Play and Hold to the main station and plays nothing here', () => {
    const { hook, sent, notes } = remote({ playing: false, step: -1, hold: null })
    act(() => hook.result.current.tools.onPlayingChange(true))
    expect(sent).toEqual([{ playing: true }])
    // Nothing is shown before the main station says so.
    expect(hook.result.current.tools.playing).toBe(false)
    expect(notes).toEqual([])
    act(() => hook.result.current.tools.onPlayingChange(false))
    expect(sent).toEqual([{ playing: true }, { playing: false }])
  })

  it('shows what the main station says: playing, the chord that sounds, the chord it stays on', () => {
    const { hook, part, sent } = remote({ playing: true, step: 2, hold: null })
    expect(hook.result.current.tools).toMatchObject({ playing: true, step: 2, hold: null, target: 2 })
    // Hold stays on the chord that sounds there.
    act(() => hook.result.current.tools.onHoldChange(true))
    expect(sent).toEqual([{ hold: 2 }])
    expect(hook.result.current.tools.hold).toBe(null)
    act(() => part.set({ playing: true, step: 2, hold: 2 }))
    expect(hook.result.current.tools).toMatchObject({ hold: 2, step: 2 })
    // Held, the four places are pads; and Hold off lets it run again.
    act(() => hook.result.current.tools.onPick(0))
    act(() => hook.result.current.tools.onHoldChange(false))
    expect(sent).toEqual([{ hold: 2 }, { hold: 0 }, { hold: null }])
  })

  it('shows the chords stopped before the main station has said anything', () => {
    const { hook } = remote(null)
    expect(hook.result.current.tools).toMatchObject({ playing: false, step: -1, hold: null })
  })

  it('leaves an edit of the chords where it was: this station writes it', () => {
    const { hook, sent, edits } = remote({ playing: true, step: 1, hold: null })
    act(() => hook.result.current.tools.onSwap(4))
    expect(edits).toEqual(['Swap chord'])
    expect(sent).toEqual([])
  })

  it('plays here where the press is not the main station\'s, and when this station plays again', () => {
    const { hook, sent, refuse } = remote({ playing: true, step: 1, hold: null })
    // Inside a change of field the page stops its own player: nothing is sent.
    refuse()
    act(() => hook.result.current.tools.onPlayingChange(false))
    expect(sent).toEqual([])
    hook.rerender({ main: null })
    expect(hook.result.current.tools.playing).toBe(false)
    act(() => hook.result.current.tools.onPlayingChange(true))
    expect(hook.result.current.tools.playing).toBe(true)
    expect(sent).toEqual([])
  })
})
