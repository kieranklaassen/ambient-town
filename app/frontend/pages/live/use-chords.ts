import { useEffect, useMemo, useRef, useState } from 'react'

import type { ChordParameters } from '@/audio/chord-engine'
import { ChordPlayer, type ChordTimer } from '@/audio/chord-player'
import {
  chordParameters,
  chordShare,
  driftChords,
  generateChords,
  nudgeChord,
  withChord,
  withColour,
  withFeel,
  type ChordSetup,
} from '@/audio/chords'
import type { ScaleLock } from '@/audio/play-tools'
import type { ChordTools } from './chords-panel'

export interface UseChordsOptions {
  /** The chord loop and its key, as the arrangement holds them. */
  setup: ChordSetup
  scale: ScaleLock
  /**
   * Writes a change of the loop back to the arrangement. `history: false`
   * marks one the app made by itself, which is saved but is no undo step.
   */
  onSetupChange: (setup: ChordSetup, label: string, options?: { history?: boolean }) => void
  /** Whether there is an instrument to play: Play does nothing before audio has started. */
  canPlay: () => boolean
  /** The audio clock, in seconds. */
  now: () => number
  /** Where the timeline is at `clock`; null while it is not playing. */
  timeline: (clock: number) => number | null
  /** `share` is the note's part of the level a key press gets. */
  noteOn: (note: number, share: number) => void
  noteOff: (note: number) => void
  timer?: ChordTimer
  random?: () => number
}

export interface Chords {
  /** What the Chords panel shows and calls. */
  tools: ChordTools
  /** What the export renders: the chords as they sound now, or null while they do not play. */
  playingParameters: ChordParameters | null
}

/**
 * The chord control's wiring: the player on the instrument, the chord the
 * loop stays on, the place edits go to, and the drift. The loop itself lives
 * in the arrangement; every edit here hands a new one back to it.
 */
export function useChords(options: UseChordsOptions): Chords {
  const { setup, scale } = options
  const [playing, setPlaying] = useState(false)
  const [step, setStep] = useState(-1)
  const [hold, setHold] = useState<number | null>(null)
  const [picked, setPicked] = useState<number | null>(null)
  const [drift, setDrift] = useState(false)

  // The player's callbacks outlive a render; they read what is current here.
  const latest = useRef({ options, hold, drift, step, pass: 0 })
  latest.current = { ...latest.current, options, hold, drift }

  const [player] = useState(
    () =>
      new ChordPlayer(chordParameters(setup, scale), {
        now: () => latest.current.options.now(),
        timeline: (clock) => latest.current.options.timeline(clock),
        noteOn: (note, velocity) => latest.current.options.noteOn(note, chordShare(velocity)),
        noteOff: (note) => latest.current.options.noteOff(note),
        onStep: (next, followed) => {
          const state = latest.current
          const previous = state.step
          state.step = next
          setStep(next)
          // The loop came round: with Drift on, one chord moves on. A seek or a
          // restart steps back too, and that is no pass of the loop.
          if (!state.drift || state.hold !== null || !followed || previous < 0 || next < 0 || next >= previous) {
            return
          }
          state.pass += 1
          const { setup: current, scale: key, onSetupChange, random } = state.options
          onSetupChange(driftChords(current, key, state.pass, random), 'Drift', { history: false })
        },
        timer: options.timer,
      }),
  )

  const parameters = useMemo(() => chordParameters(setup, scale, hold), [setup, scale, hold])
  // Assigned as the render happens, not in an effect after it: the click
  // that changed the chord is answered by the player's next tick.
  player.parameters = parameters
  useEffect(() => () => player.stop(), [player])

  // Edits go to the chord the loop stays on, else the one that was clicked,
  // else the one that sounds.
  const target = hold ?? picked ?? Math.max(0, step)
  const change = (next: ChordSetup, label: string) => {
    if (next !== setup) options.onSetupChange(next, label)
  }

  const tools: ChordTools = {
    setup,
    scale,
    playing,
    step: playing ? (hold ?? step) : -1,
    hold,
    target,
    drift,
    onPlayingChange: (on) => {
      if (on && !options.canPlay()) return
      if (on) player.start()
      else player.stop()
      setPlaying(on)
    },
    onHoldChange: (on) => {
      setHold(on ? target : null)
      setPicked(null)
    },
    onDriftChange: setDrift,
    onPick: (slot) => {
      // While the loop stays on a chord the four places are pads: a click moves it there.
      if (hold !== null) setHold(slot)
      else setPicked(picked === slot ? null : slot)
    },
    onGenerate: (replace) =>
      change(
        { ...setup, degrees: generateChords(setup, scale, replace, options.random) },
        replace === null ? 'New chords' : 'Another chord',
      ),
    onSwap: (degree, slot = target) => change(withChord(setup, slot, degree), 'Swap chord'),
    onNudge: (direction) => change(nudgeChord(setup, target, direction), 'Swap chord'),
    onColourChange: (slot, colour) => change(withColour(setup, slot, colour), 'Chord colour'),
    onFeelChange: (feel) => change(withFeel(setup, feel), 'Chord feel'),
    onSetupChange: (patch) => change({ ...setup, ...patch }, 'Chord settings'),
  }

  return { tools, playingParameters: playing ? parameters : null }
}
