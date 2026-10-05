// @vitest-environment jsdom
import { act, renderHook } from '@testing-library/react'
import { describe, expect, it } from 'vitest'

import { DEFAULT_CHORDS } from '@/audio/chords'
import { DEFAULT_SCALE_LOCK } from '@/audio/play-tools'
import type { ChordsPart } from '@/station/status'

import { useChords, type ChordsMain } from './use-chords'
import { createValueStore } from './value-store'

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
